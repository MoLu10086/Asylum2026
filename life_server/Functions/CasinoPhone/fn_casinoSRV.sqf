/*
    TON_fnc_casinoSRV  (LooneyBin -- Casino phone app: Coin Flip / Wheel / Slots / Roulette / Hi-Lo.
    SERVER-AUTHORITATIVE. One engine for all five "simple" casino games; blackjack keeps its own
    TON_fnc_blackJackPhoneSRV (multi-hand state). Modeled 1:1 on that engine's security spine.)

    Client dispatcher: mission core/casinoPhone/fn_casino.sqf sends only the player's INTENT
    ([_game, _action, _data]); this server fn owns every RNG roll and every payout amount. For the
    stateful game (Hi-Lo) the run STATE lives here (GA_casinoHiLo, keyed by uid) so a client can't
    forge a streak or re-roll until it wins. CfgRE: this fn is allowedTargets=2 (client->server). The
    result callbacks (life_fnc_casino render / life_fnc_casinoReceive credit) are server->client =
    exempt from mode=1.

    MONEY MODEL (identical to blackjack): life_atmcash is a CLIENT cache; the client debits the bet
    locally BEFORE each play/deal (can't be server-enforced -- same limit as all cash). So the server
    NETS the game: it only ever CREDITS the server-computed return via the owner-2-gated receiver, NEVER
    echoes a bet, and LOGS every game (-CASINOBET- wager + -CASINO<GG>- net) so economy audits can
    mass-balance wager-in vs payout-out. A cheater who skips the client debit shows up as anomalous
    casino net-gain in the log.

    HOUSE EDGE (deliberately aggressive -- economy sink):
      Coin Flip  ~8%   (win prob 0.46, pays 2x)
      Wheel      ~11%  (weighted, RTP 0.89)
      Slots      ~8%   (3-of-a-kind paytable, RTP ~0.92)
      Roulette   ~5.26% (American double-zero, standard payouts)
      Hi-Lo      ~10% per step (0.90 fair-mult factor -- compounds the longer they push)

    PROTOCOL (client -> TON_fnc_casinoSRV, target 2): [_game, _action, _data, _round]
      ["coinflip","play",[_bet,_pick]]         _pick 0=heads 1=tails
      ["wheel",   "play",[_bet]]
      ["slots",   "play",[_bet]]
      ["roulette","play",[_bet,_betType,_val]] _betType straight/red/black/odd/even/high/low/dozen1..3;
                                               _val = number 0..37 (37="00") for straight, else ignored
      ["hilo",    "deal",[_bet]]               start a run (client debited _bet)
      ["hilo",    "guess",[_dir]]              _dir "hi"/"lo"
      ["hilo",    "cashout",[]]                bank the current return and end the run
      ["hilo",    "quit",[]]                   abandon in-progress run (no payout; bet already debited)
    _round: the client's ga_casRound at send time, echoed back verbatim in the result payload (2nd-to-last
      element, see _render). Bumped by the client every time a game dialog is (re)opened, so a response for
      a round the player already closed/left reads as stale on arrival -- see fn_casino.sqf's "result" case.

    RESULT (server -> client):
      [["result", _game, _payload], "life_fnc_casino", _caller, false] spawn life_fnc_MP
      [[_return], "life_fnc_casinoReceive", _caller, false] spawn life_fnc_MP   (owner-2-gated bank credit)
*/
params [["_game", "", [""]], ["_action", "", [""]], ["_data", [], [[]]], ["_round", -1, [0]]];

private _minBet = 5000;

// -- identity (non-spoofable): derive the actor from remoteExecutedOwner, never from the payload --
private _src = remoteExecutedOwner;
if (_src isEqualTo 0) exitWith {};                        // no server-internal path -- every case is player-driven
private _caller = (allPlayers select { owner _x isEqualTo _src }) param [0, objNull];
if (isNull _caller) exitWith {};                         // spoofed / vanished caller
private _uid = getPlayerUID _caller;
if (_uid isEqualTo "") exitWith {};

// -- location: anywhere on the map can play up to $25k; the $250k high-roller cap only unlocks while
// physically inside the casino (defense-in-depth; client already gates this the same way via _fnMaxBet) --
private _maxBet = if (position _caller inPolygon life_athiraCasino) then { 250000 } else { 25000 };

// -- self-exclusion (casino-wide; same map/column blackjack uses) --
if ((!isNil "GA_bjBanned") && {GA_bjBanned getOrDefault [_uid, false]}) exitWith {
    ["-CASINOBAN-", _caller, name _caller, format ["blocked %1 (self-excluded)", _game]] call TON_fnc_logIt;
};

// -- session earnings cap (SHARED with the table casino: same TON_fnc_casinoEarnings variable/$5,000,000 cap) --
// defense-in-depth only -- a legit client already stops itself client-side (ga_casinoCapped, synced from the
// capped flag on every render) before it ever debits a bet. This just refuses a tampered client's request.
if (["check", _uid] call TON_fnc_casinoEarnings) exitWith {
    ["-CASINOBAN-", _caller, name _caller, format ["blocked %1 (session earnings cap reached)", _game]] call TON_fnc_logIt;
};

// -- anti-spam: light per-uid cooldown (a human can't click faster than ~4/s; blocks auto-clickers) --
// cashout/quit are exempt -- dropping one here would orphan GA_casinoHiLo[uid] and eat the bet on a frozen table.
private _cdVar = format ["GA_casinoCD_%1", _uid];
private _now = diag_tickTime;
if (!(_action in ["cashout","quit"]) && {(_now - (missionNamespace getVariable [_cdVar, -999])) < 0.20}) exitWith {};
// only stamp the clock for throttled actions -- a cashout/quit resetting it would drop the next "deal" instead.
if (!(_action in ["cashout","quit"])) then { missionNamespace setVariable [_cdVar, _now]; };

// -- shared helpers --
private _clampBet = { params ["_b"]; _b = round _b; if (_b < _minBet) then { -1 } else { _b min _maxBet } };
// _credit/_forfeit also feed the shared session-earnings tally: "add" what's credited on a win, "remove" the
// bet on a clean loss. Pushes/refunds don't touch the tally.
private _credit   = { params ["_ret"]; if (_ret > 0) then { [[_ret], "life_fnc_casinoReceive", _caller, false] spawn life_fnc_MP; ["add", _uid, _ret] call TON_fnc_casinoEarnings; }; };
private _forfeit  = { params ["_amt"]; if (_amt > 0) then { ["remove", _uid, _amt] call TON_fnc_casinoEarnings; }; };
// round always appended second-to-last, capped flag last -- client strips both generically before per-game
// param parsing (extra trailing array elements are harmless to an SQF `params` call, which only reads what
// it declares), so this stays a drop-in addition with no change to any of the per-game payload shapes below.
private _render   = { params ["_g", "_payload"]; private _capped = ["check", _uid] call TON_fnc_casinoEarnings; [["result", [_g, _payload + [_round, _capped]]], "life_fnc_casino", _caller, false] spawn life_fnc_MP; };   // _this = ["result",[game,payload]] -> client _mode="result", _args=[game,payload]
private _san      = { (format ["%1", _this]) splitString "\'""" joinString "" };   // SQLi guard for unparameterized asyncCall (_uid is a Steam64 anyway)
private _uidSql   = _uid call _san;

switch (toLower _game) do {

    // ============================================================ COIN FLIP ============================================================
    // Even-money look, 8% edge: win probability 0.46, correct guess returns 2x the bet. _pick 0=heads 1=tails.
    case "coinflip": {
        if (_action isNotEqualTo "play") exitWith {};
        private _bet = [_data param [0, 0]] call _clampBet;
        if (_bet < 0) exitWith {};
        private _pick = (_data param [1, 0]) call { params ["_p"]; if (_p isEqualType 0 && {_p in [0,1]}) then {_p} else {0} };
        ["-CASINOBET-", _caller, name _caller, format ["$%1 coinflip", _bet]] call TON_fnc_logIt;

        // server owns the flip: win with prob 0.46. The SHOWN face is the outcome the player experiences:
        // if they win, the coin landed on their pick; if they lose, it landed on the other side.
        private _win  = (random 1) < 0.46;
        private _face = if (_win) then { _pick } else { 1 - _pick };
        private _ret  = if (_win) then { _bet * 2 } else { 0 };
        private _net  = _ret - _bet;
        ["-CASINOCF-", _caller, name _caller, format ["net $%1 (coinflip, wagered $%2, returned $%3, pick %4, face %5)", _net, _bet, _ret, _pick, _face]] call TON_fnc_logIt;
        [_caller, "phone_coinflip", _bet, _ret] call TON_fnc_casinoTracker;

        if (!_win) then { [_bet] call _forfeit; };
        [_ret] call _credit;   // credit the server-computed return only (0 on a loss); bet was debited client-side -- BEFORE render so its capped flag reflects this round
        ["coinflip", [_win, _pick, _face, _bet, _ret, _net]] call _render;
    };

    // ============================================================ WHEEL SPIN (daily PRIZE wheel) ============================================================
    // Owner 2026-07-07: NOT a bet game. One FREE spin per 24h (players.wheel_last_free), then $50k/spin (client-debited).
    // Prize pool (weighted /1000): cash 1k-200k (skew-low) | 1k-10k civ XP | Ifrit | Qilin | Blackfish (to garage).
    // 12 visual segments map to prize types; the server rolls the PRIZE by weight, then lands the wheel on a
    // matching segment (visual only). Vehicles are INSERTed into the personal garage.
    //   ["wheel","checkfree",[]]   -> render ["status", isFree, cost]
    //   ["wheel","spin",[wantFree]] -> deliver + render ["spin", seg, prize, cash, xp, label, wasFree]
    case "wheel": {
        private _wheelCost = 50000;
        private _freeSql = format ["SELECT (wheel_last_free IS NULL OR wheel_last_free < (NOW() - INTERVAL 24 HOUR)) FROM players WHERE playerid='%1'", _uidSql];

        switch (toLower _action) do {
            case "checkfree": {
                private _r = [_freeSql, 2] call RDB_fnc_asyncCall;
                private _free = if (_r isEqualType [] && {count _r > 0}) then { ((_r select 0) param [0, 0]) isEqualTo 1 } else { false };
                ["wheel", ["status", _free, _wheelCost]] call _render;
            };

            case "spin": {
                // Authoritative free/paid check (never trusts the client's wantFree), guarded against a race between the free-spin read and the write that commits it.
                if (isNil "GA_casinoWheelFreeMem") then { GA_casinoWheelFreeMem = createHashMap; };
                private _r = [_freeSql, 2] call RDB_fnc_asyncCall;
                private _dbFree = if (_r isEqualType [] && {count _r > 0}) then { ((_r select 0) param [0, 0]) isEqualTo 1 } else { false };
                private _memClaim = GA_casinoWheelFreeMem getOrDefault [_uid, -99999];
                private _free = _dbFree && {(_now - _memClaim) > 5};   // in-memory claim covers the DB write-lag window
                private _cost = if (_free) then { 0 } else { _wheelCost };
                if (_free) then {
                    GA_casinoWheelFreeMem set [_uid, _now];   // claim synchronously, BEFORE the async UPDATE can suspend
                    [format ["UPDATE players SET wheel_last_free = NOW() WHERE playerid='%1'", _uidSql], 1] call RDB_fnc_asyncCall;
                };
                ["-CASINOBET-", _caller, name _caller, format ["$%1 wheel (%2)", _cost, if (_free) then {"free daily"} else {"paid"}]] call TON_fnc_logIt;

                // roll the prize by weight (tunable); "bust" triggers a server-wide DRUG BUST (all illegal drugs
                // +12% sell for 5 min) instead of a personal payout.
                private _prizes  = ["cash", "bust", "ifrit", "qilin", "blackfish"];
                private _weights = [700, 225, 40, 25, 10];
                private _prize = _prizes selectRandomWeighted _weights;   // BINARY syntax (arr selectRandomWeighted weights); the [arr,weights] form is invalid

                // Caps per-player daily vehicle jackpots; over the cap the win downgrades to cash (decided here, before _seg, so the wheel lands on a cash segment).
                if (_prize in ["ifrit","qilin","blackfish"]) then {
                    if (isNil "GA_casinoVehDay") then { GA_casinoVehDay = createHashMap; };
                    private _dayKey = format ["%1-%2-%3", date select 0, date select 1, date select 2];
                    private _rec = GA_casinoVehDay getOrDefault [_uid, ["", 0]];
                    private _cnt = if ((_rec select 0) isEqualTo _dayKey) then { _rec select 1 } else { 0 };
                    if (_cnt >= 3) then {
                        ["-CASINOVEH-", _caller, name _caller, format ["net $0 (daily vehicle-jackpot cap %1 hit -> %2 downgraded to cash)", _cnt, _prize]] call TON_fnc_logIt;
                        _prize = "cash";
                    } else {
                        GA_casinoVehDay set [_uid, [_dayKey, _cnt + 1]];
                    };
                };

                // pick a wheel SEGMENT of that prize type (visual landing target) -- MUST match the wheel art SEG order
                private _segMap = ["cash","bust","cash","ifrit","cash","bust","cash","qilin","cash","bust","cash","blackfish"];
                private _segs = []; { if (_x isEqualTo _prize) then { _segs pushBack _forEachIndex; }; } forEach _segMap;
                private _seg = selectRandom _segs;

                private _cashWon = 0; private _xpWon = 0; private _veh = ""; private _label = "";
                switch (_prize) do {
                    case "cash":      { _cashWon = 1000 + floor (((random 1) ^ 3) * 199000); _label = format ["$%1", _cashWon]; };   // skew-low (avg ~50k)
                    case "bust": {
                        // server-wide DRUG BUST, non-stacking: a win while one's already running is a no-op for the
                        // event (only this player is told it's active) -- the 12% never doubles up.
                        if (serverTime >= (missionNamespace getVariable ["GA_drugBustUntil", 0])) then {
                            GA_drugBustUntil = serverTime + 300;
                            publicVariable "GA_drugBustUntil";
                            ["<t size='1.35' color='#e0b000'>DRUG BUST!</t><br/>All drug prices are +12% server-wide for 5 minutes -- sell now!", "servernotice"] remoteExec ["life_fnc_handleMessage", -2];
                            ["-CASINOWH-", _caller, name _caller, "triggered a server-wide DRUG BUST (+12% drug sell, 5min)"] call TON_fnc_logIt;
                            // announce the end -- but only if it wasn't superseded/extended (guard against a handoff bust)
                            private _endAt = GA_drugBustUntil;
                            [_endAt] spawn { params ["_e"]; uiSleep 300; if (serverTime >= (GA_drugBustUntil - 1) && {GA_drugBustUntil isEqualTo _e}) then { ["<t size='1.2' color='#c0c0c0'>The Drug Bust has ended.</t>", "servernotice"] remoteExec ["life_fnc_handleMessage", -2]; }; };
                            _label = "DRUG BUST";
                        } else {
                            ["-CASINOWH-", _caller, name _caller, "won wheel BUST during an active bust -- not stacked"] call TON_fnc_logIt;
                            _label = "DRUG BUST ACTIVE";   // already running -> tell only this player, no global notify
                        };
                    };
                    case "ifrit":     { _veh = "O_MRAP_02_F";            _label = "IFRIT"; };
                    case "qilin":     { _veh = "O_LSV_02_armed_F";       _label = "QILIN"; };
                    case "blackfish": { _veh = "B_T_VTOL_01_infantry_F"; _label = "BLACKFISH"; };   // matches fn_vehicleConfig cop_air
                };

                // deliver: cash -> bank (server-gated credit); vehicle -> garage INSERT (active=0); XP -> client-side
                if (_cashWon > 0) then { [_cashWon] call _credit; } else { [_cost] call _forfeit; };   // paid spin, no cash (vehicle/bust/free) -> the cost counts as a session loss
                if (_veh isNotEqualTo "") then {
                    private _type = switch (true) do { case (_veh isKindOf "Air"): {"Air"}; case (_veh isKindOf "Ship"): {"Ship"}; default {"Car"} };
                    private _plate = round (random [100000, 550000, 999999]);
                    // virt_inv/phys_inv/mods match our vehicles table schema
                    [format ["INSERT INTO vehicles (side, classname, type, pid, alive, active, virt_inv, color, plate, phys_inv, mods) VALUES ('civ', '%1', '%2', '%3', '1', '0', '""[[],0]""', '0', '%4', '""[[],0]""', '""[]""')", _veh, _type, _uidSql, _plate], 1] call RDB_fnc_asyncCall;
                    // book the vehicle's assessed value as its own faucet row -- the -CASINOWH- row below only carries the cash side
                    private _vehVal = switch (_prize) do { case "ifrit": {1250000}; case "qilin": {2000000}; case "blackfish": {5000000}; default {0} };
                    ["-CASINOVEH-", _caller, name _caller, format ["net $%1 (wheel jackpot %2 to garage, assessed asset value; $%3 cost booked in -CASINOWH-)", _vehVal, _label, _cost]] call TON_fnc_logIt;
                };

                private _net = _cashWon - _cost;   // money side only (vehicle/XP aren't cash); paid spins net negative = economy sink
                ["-CASINOWH-", _caller, name _caller, format ["net $%1 (wheel, cost $%2, won %3, free %4)", _net, _cost, _label, _free]] call TON_fnc_logIt;
                [_caller, "phone_wheel", _cost, _cashWon] call TON_fnc_casinoTracker;
                ["wheel", ["spin", _seg, _prize, _cashWon, _xpWon, _label, _free]] call _render;
            };

            default {};
        };
    };

    // ============================================================ SLOTS ============================================================
    // 3 independent weighted reels, pay 3-of-a-kind only. Symbols 0..4 = cherry/lemon/bell/bar/seven.
    // Return multiples: cherry 9x, lemon 12x, bell 22x, bar 45x, seven 150x. RTP ~0.92 (8% edge). Cherry-dominant
    // weighting keeps the deep jackpot (seven) rare; independent reels give an authentic near-miss feel.
    case "slots": {
        if (_action isNotEqualTo "play") exitWith {};
        private _bet = [_data param [0, 0]] call _clampBet;
        if (_bet < 0) exitWith {};
        ["-CASINOBET-", _caller, name _caller, format ["$%1 slots", _bet]] call TON_fnc_logIt;

        private _syms    = [0, 1, 2, 3, 4];
        private _weights = [7, 5, 4, 3, 1];
        private _pay     = [9, 12, 22, 45, 150];   // 3-of-a-kind return multiple, indexed by symbol
        private _r1 = _syms selectRandomWeighted _weights;
        private _r2 = _syms selectRandomWeighted _weights;
        private _r3 = _syms selectRandomWeighted _weights;
        private _mult = if (_r1 isEqualTo _r2 && {_r2 isEqualTo _r3}) then { _pay select _r1 } else { 0 };
        private _ret  = _bet * _mult;
        private _net  = _ret - _bet;
        ["-CASINOSL-", _caller, name _caller, format ["net $%1 (slots, wagered $%2, returned $%3, reels [%4,%5,%6], mult %7x)", _net, _bet, _ret, _r1, _r2, _r3, _mult]] call TON_fnc_logIt;
        [_caller, "phone_slots", _bet, _ret] call TON_fnc_casinoTracker;

        if (_mult isEqualTo 0) then { [_bet] call _forfeit; };
        [_ret] call _credit;   // BEFORE render so its capped flag reflects this round
        ["slots", [[_r1, _r2, _r3], _mult, _bet, _ret, _net]] call _render;
    };

    // ============================================================ ROULETTE ============================================================
    // American double-zero wheel: 38 pockets (0, 00, 1..36). TWO green pockets (0 and 00) -> uniform 5.26% house
    // edge on every bet type. Protocol: _betVal 0..36 for a number, 37="00".
    //   straight 35:1 (return 36x) | red/black/odd/even/high/low 1:1 (2x) | dozen 2:1 (3x)
    case "roulette": {
        if (_action isNotEqualTo "play") exitWith {};
        private _bet = [_data param [0, 0]] call _clampBet;
        if (_bet < 0) exitWith {};
        private _betType = toLower (_data param [1, ""]);
        private _betVal  = round (_data param [2, -1]);
        ["-CASINOBET-", _caller, name _caller, format ["$%1 roulette %2 %3", _bet, _betType, _betVal]] call TON_fnc_logIt;

        // a malformed straight (bad pocket number) is only reachable by a tampered client -- resolve it as a
        // normal loss (never refund; that'd be a cheater-only faucet) so the table doesn't soft-lock.
        if (_betType isEqualTo "straight" && {!(_betVal in [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37])}) exitWith {
            ["-CASINORL-", _caller, name _caller, format ["net $-%1 (roulette LOSS -- malformed straight val %2, no payout)", _bet, _betVal]] call TON_fnc_logIt;
            [_caller, "phone_roulette", _bet, 0] call TON_fnc_casinoTracker;
            [_bet] call _forfeit;
            ["roulette", [0, false, true, false, _bet, 0, (0 - _bet), _betType]] call _render;
        };

        private _spin = floor (random 38);                                        // 0..37 (37 = "00")
        private _redNums = [1,3,5,7,9,12,14,16,18,19,21,23,25,27,30,32,34,36];
        private _isGreen = (_spin isEqualTo 0) || {_spin isEqualTo 37};            // two green pockets: 0 and 00
        private _isRed   = (_spin in _redNums);
        private _dozen = switch (true) do {
            case (_spin >= 1 && {_spin <= 12}):  { 1 };
            case (_spin >= 13 && {_spin <= 24}): { 2 };
            case (_spin >= 25 && {_spin <= 36}): { 3 };
            default { 0 };                                                         // 0 and 00 -> no dozen
        };
        private _win = false; private _mult = 0;
        if (_betType isEqualTo "straight") then {
            _win = (_betVal isEqualTo _spin); _mult = 36;                          // a straight on 0 or 00 (37) wins on its own pocket
        } else {
            if (!_isGreen) then {                                                  // every outside bet loses on 0 AND 00
                switch (_betType) do {
                    case "red":    { _win = _isRed;                    _mult = 2; };
                    case "black":  { _win = !_isRed;                   _mult = 2; };
                    case "odd":    { _win = (_spin % 2) isEqualTo 1;   _mult = 2; };
                    case "even":   { _win = (_spin % 2) isEqualTo 0;   _mult = 2; };
                    case "low":    { _win = (_spin <= 18);             _mult = 2; };   // 1-18
                    case "high":   { _win = (_spin >= 19);            _mult = 2; };   // 19-36
                    case "dozen1": { _win = (_dozen isEqualTo 1);      _mult = 3; };
                    case "dozen2": { _win = (_dozen isEqualTo 2);      _mult = 3; };
                    case "dozen3": { _win = (_dozen isEqualTo 3);      _mult = 3; };
                    default {};
                };
            };
        };
        private _ret = if (_win) then { _bet * _mult } else { 0 };
        private _net = _ret - _bet;
        ["-CASINORL-", _caller, name _caller, format ["net $%1 (roulette, wagered $%2, returned $%3, spin %4, bet %5 %6)", _net, _bet, _ret, _spin, _betType, _betVal]] call TON_fnc_logIt;
        [_caller, "phone_roulette", _bet, _ret] call TON_fnc_casinoTracker;

        if (!_win) then { [_bet] call _forfeit; };
        [_ret] call _credit;   // BEFORE render so its capped flag reflects this round
        ["roulette", [_spin, _isRed, _isGreen, _win, _bet, _ret, _net, _betType]] call _render;
    };

    // ============================================================ HI-LO ============================================================
    // Server keeps the run in GA_casinoHiLo[_uid] = [_curCard(0..51), _mult(accumulated return multiple), _bet].
    // Each correct guess grows _mult by (0.90 / P(correct)) -- a 10% edge per step that compounds. Cash out any
    // time to bank _bet*_mult; a wrong guess ends the run with nothing. Ties are impossible by design -- the next
    // card is always resampled until its RANK differs from the current one (suit can still repeat/match).
    case "hilo": {
        if (isNil "GA_casinoHiLo") then { GA_casinoHiLo = createHashMap; };
        private _rank = { params ["_c"]; _c mod 13 };   // 0..12 (2..A). Suits ignored for probability.
        private _run  = GA_casinoHiLo getOrDefault [_uid, []];
        // cash-out value. A pre-guess cash-out (mult 1.0) is penalised to 50% -- otherwise dealing, peeking the
        // card, and bailing on a bad one would be a risk-free +EV peek. Any correct guess pushes mult >=1.05.
        private _cashOf = { params ["_m", "_b"]; if (_m <= 1.0) then { round (_b * 0.5) } else { round (_b * _m) } };

        switch (toLower _action) do {
            case "deal": {
                private _bet = [_data param [0, 0]] call _clampBet;
                if (_bet < 0) exitWith {};
                if (_run isNotEqualTo []) exitWith {};   // finish the run in progress first
                private _c = floor (random 52);
                GA_casinoHiLo set [_uid, [_c, 1.0, _bet]];
                ["-CASINOBET-", _caller, name _caller, format ["$%1 hilo", _bet]] call TON_fnc_logIt;
                // _payload = [_phase, _card, _mult, _bet, _potentialReturn(penalised pre-guess), _lastCard, _result]
                ["hilo", ["play", _c, 1.0, _bet, ([1.0, _bet] call _cashOf), -1, ""]] call _render;
            };

            case "guess": {
                if (_run isEqualTo []) exitWith {};
                _run params ["_cur", "_mult", "_bet"];
                private _dir = toLower (_data param [0, ""]);
                if !(_dir in ["hi", "lo"]) exitWith {};
                private _curR = [_cur] call _rank;
                // P(correct) by RANK over the remaining conceptual deck (fresh 52 each draw; suits ignored):
                //   higher = strictly greater rank; lower = strictly lower rank. No tie case -- see _next below,
                //   so the denominator is 12 (the OTHER ranks), not 13.
                private _higherCount = 12 - _curR;   // ranks strictly above (0..12 scale)
                private _lowerCount  = _curR;         // ranks strictly below
                private _pCorrect = (if (_dir isEqualTo "hi") then { _higherCount } else { _lowerCount }) / 12;
                // resample until the rank differs from _curR -- guarantees a decisive higher/lower, never a tie
                // (same-suit or even the exact same card CAN still come up on the first roll; only the RANK is
                // excluded on repeat draws). ~7.7% resample chance per try, so this virtually always settles in 1-2.
                private _next = floor (random 52);
                private _nextR = [_next] call _rank;
                private _tries = 0;
                while { _nextR isEqualTo _curR && {_tries < 50} } do {
                    _next = floor (random 52);
                    _nextR = [_next] call _rank;
                    _tries = _tries + 1;
                };
                private _correct = if (_dir isEqualTo "hi") then { _nextR > _curR } else { _nextR < _curR };

                if (!_correct || {_pCorrect <= 0}) then {
                    // wrong guess (or an impossible call, e.g. "higher" on an Ace) -> run over, no payout
                    private _lostBet = _bet;
                    ["-CASINOHL-", _caller, name _caller, format ["net $-%1 (hilo, wagered $%2, returned $0, busted at mult %3)", _lostBet, _lostBet, _mult]] call TON_fnc_logIt;
                    [_caller, "phone_hilo", _lostBet, 0] call TON_fnc_casinoTracker;
                    [_lostBet] call _forfeit;
                    GA_casinoHiLo deleteAt _uid;
                    ["hilo", ["bust", _next, _mult, _bet, 0, _cur, "lose"]] call _render;
                } else {
                    // Floored so every correct guess grows the pot, even on a very safe (high-probability) call.
                    private _step = (0.90 / _pCorrect) max 1.05;
                    // Caps the accumulated multiplier at 30x, matching slots' single-spin cap.
                    _mult = (_mult * _step) min 30;
                    GA_casinoHiLo set [_uid, [_next, _mult, _bet]];
                    private _pot = [_mult, _bet] call _cashOf;
                    ["hilo", ["play", _next, _mult, _bet, _pot, _cur, "win"]] call _render;
                };
            };

            case "cashout": {
                if (_run isEqualTo []) exitWith {};
                _run params ["_cur", "_mult", "_bet"];
                private _ret = [_mult, _bet] call _cashOf;   // pre-guess cash-out (mult 1.0) -> 50% penalty; else bet*mult
                private _net = _ret - _bet;
                ["-CASINOHL-", _caller, name _caller, format ["net $%1 (hilo, wagered $%2, returned $%3, cashed out at mult %4)", _net, _bet, _ret, _mult]] call TON_fnc_logIt;
                [_caller, "phone_hilo", _bet, _ret] call TON_fnc_casinoTracker;
                GA_casinoHiLo deleteAt _uid;
                [_ret] call _credit;
                ["hilo", ["cashout", _cur, _mult, _bet, _ret, -1, "cashout"]] call _render;
            };

            case "quit": {
                if (_run isNotEqualTo []) then {
                    _run params ["_cur", "_mult", "_bet"];
                    ["-CASINOHL-", _caller, name _caller, format ["net $-%1 (hilo, abandoned in-progress run at mult %2)", _bet, _mult]] call TON_fnc_logIt;
                    [_caller, "phone_hilo", _bet, 0] call TON_fnc_casinoTracker;
                    [_bet] call _forfeit;
                    GA_casinoHiLo deleteAt _uid;
                };
            };

            default {};
        };
    };

    default { diag_log format ["[Casino] unhandled game: %1", _game]; };
};
