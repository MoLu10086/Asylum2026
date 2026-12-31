/*
    fn_blackJackPhoneSRV -- Casino phone app blackjack. SERVER-AUTHORITATIVE.
    Description: the client sends only the player's INTENT (deal/hit/stand/double/split); the server owns
    the shuffle, the deal, the dealer AI and the payout. Hand state lives here in GA_bjGames, so a client
    cannot forge a hand, re-deal until it wins, or claim a win. CfgRE: allowedTargets=2 (client->server).

    MONEY MODEL: life_atmcash is a CLIENT cache, so the client debits the bet locally before each deal.
    The server only ever CREDITS the server-computed return via the owner-2-gated receiver, never echoes a
    bet, and LOGS every game's net so economy audits can balance wager-in against payout-out.

    BANK-funded, bet $5k-$250k. Blackjack pays 3:2, dealer stands on 17 including soft 17, no dealer peek,
    full actions (hit/stand/double/split, up to 4 hands). Playable except jailed/restrained/downed/in-combat.

    PROTOCOL (client -> TON_fnc_blackJackPhoneSRV, target 2):
      ["deal",  [_bet]]   start a hand (client already debited _bet)
      ["hit",   []]       hit the active hand
      ["stand", []]       stand the active hand
      ["double",[]]       double the active hand (client already debited another equal bet); 1 card, auto-stand
      ["split", []]       split the active hand (client already debited another base bet)
      ["quit",  []]       abandon (forfeits the in-progress bet; no payout) -- e.g. dialog closed

    RESULT (server -> client):
      ["render", _view] -> life_fnc_blackJackPhone   (draw the table; _view below)
      [_return, _summary] -> life_fnc_blackJackPhoneReceive   (owner-2-gated: life_atmcash += _return)

    _view = [ _handsView, _dealerView, _activeIdx, _actions, _phase ]
      _handsView  = [[cardNames, bet, statusStr, value], ...]     (statusStr: active/stood/busted/blackjack/win/lose/push)
      _dealerView = [cardNames, shownValue]                       (hole card = "backside" until reveal; shownValue=-1 hidden)
      _actions    = [canHit, canStand, canDouble, canSplit]       (for the active hand; all false when resolved)
      _phase      = "player" | "resolved"

    GAME STATE  GA_bjGames get _uid = [_deck, _hands, _dealer, _activeIdx, _phase, _baseBet]
      _hand = [_cards, _bet, _status, _doubled, _splitAce]        (_status: "active"/"stood"/"busted"/"done")
*/
params [["_caseType", "", [""]], ["_data", [], [[]]]];

private _MIN_BET  = 5000;
private _MAX_BET  = 250000;
private _MAX_HANDS = 4;

// ── identity (non-spoofable): derive the actor from remoteExecutedOwner, never from the payload ──
private _src = remoteExecutedOwner;
if (_src isEqualTo 0) exitWith {};                         // no server-internal path -- every case is player-driven
private _caller = (allPlayers select { owner _x isEqualTo _src }) param [0, objNull];
if (isNull _caller) exitWith {};                          // spoofed / vanished caller
private _uid = getPlayerUID _caller;
if (_uid isEqualTo "") exitWith {};

if (isNil "GA_bjGames") then { GA_bjGames = createHashMap; };

// ── anti-spam: light per-uid action cooldown (a human can't click faster than ~4/s; blocks auto-clickers) ──
private _cdVar = format ["GA_bjCD_%1", _uid];
private _now = diag_tickTime;
// "ban"/"quit" are exempt: dropping one here orphans GA_bjGames[uid] and eats the bet on a frozen table.
if (!(_caseType in ["ban","quit"]) && {(_now - (missionNamespace getVariable [_cdVar, -999])) < 0.20}) exitWith {};
// only stamp the clock for throttled actions -- a terminal quit/ban resetting it would drop the next "deal" instead.
if (!(_caseType in ["ban","quit"])) then { missionNamespace setVariable [_cdVar, _now]; };

// ── card / value helpers ──
private _cardName = {   // int 0..51 -> "H10","SA",... matching images\casino\<name>.paa
    params ["_c"];
    (["C","D","H","S"] select (floor (_c / 13))) + (["2","3","4","5","6","7","8","9","10","J","Q","K","A"] select (_c mod 13))
};
private _handVal = {   // best value: aces 11 then reduced to 1 while > 21
    params ["_cards"];
    private _sum = 0; private _aces = 0;
    {
        private _r = _x mod 13;
        if (_r isEqualTo 12) then { _sum = _sum + 11; _aces = _aces + 1; }
        else { _sum = _sum + ((_r + 2) min 10); };
    } forEach _cards;
    while { _sum > 21 && _aces > 0 } do { _sum = _sum - 10; _aces = _aces - 1; };
    _sum
};
private _cardVal10 = { params ["_c"]; private _r = _c mod 13; if (_r isEqualTo 12) then {11} else {(_r + 2) min 10} };  // for split-eligibility (equal value)

// ── fetch the caller's game (may be nil) ──
private _game = GA_bjGames getOrDefault [_uid, []];

// forward-declared handles filled below (SQF: privates are visible to the {} blocks that call them)
private _fnRender  = {};
private _fnResolve = {};
private _fnAdvance = {};

// send the current table view to the client
_fnRender = {
    params ["_reveal"];   // true = show dealer hole + values (resolved)
    _game params ["_deck", "_hands", "_dealer", "_activeIdx", "_phase", "_baseBet"];
    private _handsView = _hands apply {
        _x params ["_cards", "_bet", "_status"];
        [(_cards apply { [_x] call _cardName }), _bet, _status, ([_cards] call _handVal)]
    };
    private _dealerView = if (_reveal) then {
        [(_dealer apply { [_x] call _cardName }), ([_dealer] call _handVal)]
    } else {
        // hole hidden: show first card + a backside
        [[([_dealer select 0] call _cardName), "backside"], -1]
    };
    private _actions = [false, false, false, false];
    if (_phase isEqualTo "player") then {
        private _h = _hands select _activeIdx;
        _h params ["_c", "_b", "_st", "_dbl", "_splitAce"];
        private _n = count _c;
        private _canDouble = (_n isEqualTo 2) && {!_splitAce};
        private _canSplit  = (_n isEqualTo 2) && {!_splitAce} && {(count _hands) < _MAX_HANDS}
                             && {([_c select 0] call _cardVal10) isEqualTo ([_c select 1] call _cardVal10)};
        _actions = [true, true, _canDouble, _canSplit];
    };
    private _capped = ["check", _uid] call TON_fnc_casinoEarnings;
    [["render", [_handsView, _dealerView, _activeIdx, _actions, (if (_reveal) then {"resolved"} else {"player"}), _capped]],
        "life_fnc_blackJackPhone", _caller, false] spawn life_fnc_MP;
};

// dealer plays out + score every hand + credit + log + clear
_fnResolve = {
    _game params ["_deck", "_hands", "_dealer", "_activeIdx", "_phase", "_baseBet"];
    // dealer draws to 17 (stands on 17, incl. soft 17)
    while { ([_dealer] call _handVal) < 17 } do { _dealer pushBack (_deck deleteAt 0); };
    private _dVal = [_dealer] call _handVal;
    private _dealerBJ = (count _dealer isEqualTo 2) && {_dVal isEqualTo 21};
    private _dealerBust = _dVal > 21;

    private _totalReturn = 0;
    private _wagered = 0;
    private _totalLost = 0;
    {
        _x params ["_cards", "_bet", "_status", "_dbl", "_splitAce"];
        _wagered = _wagered + _bet;
        private _pVal = [_cards] call _handVal;
        private _natBJ = (count _cards isEqualTo 2) && {_pVal isEqualTo 21} && {!_splitAce} && {(count _hands) isEqualTo 1};
        private _ret = 0; private _res = "lose";
        if (_status isEqualTo "busted" || {_pVal > 21}) then { _ret = 0; _res = "lose"; }
        else {
            if (_natBJ) then {
                if (_dealerBJ) then { _ret = _bet; _res = "push"; }
                else { _ret = _bet + round (_bet * 1.5); _res = "blackjack"; };   // natural blackjack pays 3:2
            } else {
                // A dealer natural used to beat any hand that was not itself a natural, so a player who fought their way
                // to 21 still lost. Score it on totals like the tables do: 21 against 21 is a push.
                if (_dealerBust || {_pVal > _dVal}) then { _ret = _bet * 2; _res = "win"; }
                else {
                    if (_pVal isEqualTo _dVal) then { _ret = _bet; _res = "push"; }
                    else { _ret = 0; _res = "lose"; };
                };
            };
        };
        _x set [2, _res];
        _totalReturn = _totalReturn + _ret;
        if (_res isEqualTo "lose") then { _totalLost = _totalLost + _bet; };
    } forEach _hands;

    private _net = _totalReturn - _wagered;
    ["-CASINOBJ-", _caller, name _caller, format ["net $%1 (wagered $%2, returned $%3, hands %4, dealer %5)", _net, _wagered, _totalReturn, count _hands, _dVal]] call TON_fnc_logIt;
    [_caller, "phone_blackjack", _wagered, _totalReturn] call TON_fnc_casinoTracker;

    // shared session-earnings tally (same TON_fnc_casinoEarnings pool the phone's 5-game engine and the table
    // casino use): add the gross credited return on a win, remove the wagered amount on a hand that lost clean.
    if (_totalReturn > 0) then { ["add", _uid, _totalReturn] call TON_fnc_casinoEarnings; };
    if (_totalLost > 0) then { ["remove", _uid, _totalLost] call TON_fnc_casinoEarnings; };

    _game set [4, "resolved"];
    [true] call _fnRender;                                  // reveal + show per-hand results
    if (_totalReturn > 0) then {
        [[_totalReturn], "life_fnc_blackJackPhoneReceive", _caller, false] spawn life_fnc_MP;
    };
    GA_bjGames deleteAt _uid;                               // game over -- clear server state
};

// advance to the next actionable hand; if none, dealer plays + resolve
_fnAdvance = {
    _game params ["_deck", "_hands", "_dealer", "_activeIdx", "_phase", "_baseBet"];
    private _next = -1;
    for "_i" from 0 to (count _hands) - 1 do {
        if (((_hands select _i) select 2) isEqualTo "active") exitWith { _next = _i; };
    };
    if (_next isEqualTo -1) then { call _fnResolve; }
    else { _game set [3, _next]; [false] call _fnRender; };
};

switch (_caseType) do {

    // ── DEAL: validate bet, shuffle, deal, check naturals, else hand control to the player ──
    case "deal": {
        if ((!isNil "GA_bjBanned") && {GA_bjBanned getOrDefault [_uid, false]}) exitWith {   // self-excluded -> server refuses (defense-in-depth; the phone app is already gated client-side)
            ["-CASINOBAN-", _caller, name _caller, "blocked deal (self-excluded)"] call TON_fnc_logIt;
        };
        // session earnings cap, shared with the phone's 5-game engine + the table casino (TON_fnc_casinoEarnings).
        // Defense-in-depth -- a legit client already stops itself via ga_casinoCapped.
        if (["check", _uid] call TON_fnc_casinoEarnings) exitWith {
            ["-CASINOBAN-", _caller, name _caller, "blocked deal (session earnings cap reached)"] call TON_fnc_logIt;
        };
        if (_game isNotEqualTo [] && {(_game param [4,""]) isEqualTo "player"}) exitWith {};   // finish the hand in progress
        // location: anywhere on the map can deal up to $25k; the $250k high-roller cap only unlocks inside the
        // casino. Not re-checked on hit/stand/double/split, so a player desynced out mid-hand is not stuck.
        private _maxBet = if (position _caller inPolygon life_athiraCasino) then { _MAX_BET } else { 25000 };
        private _bet = round (_data param [0, 0]);
        if (_bet < _MIN_BET) exitWith {};
        _bet = _bet min _maxBet;

        // fresh single-deck shuffle each hand (no counting)
        private _deck = []; for "_i" from 0 to 51 do { _deck pushBack _i; };
        for "_i" from 51 to 1 step -1 do {
            private _j = floor random (_i + 1);
            private _t = _deck select _i; _deck set [_i, _deck select _j]; _deck set [_j, _t];
        };
        private _p = [_deck deleteAt 0, _deck deleteAt 0];
        private _dealer = [_deck deleteAt 0, _deck deleteAt 0];
        private _hands = [[_p, _bet, "active", false, false]];
        _game = [_deck, _hands, _dealer, 0, "player", _bet];
        GA_bjGames set [_uid, _game];

        ["-CASINOBET-", _caller, name _caller, format ["$%1 blackjack deal", _bet]] call TON_fnc_logIt;

        // Only a PLAYER natural settles the hand on the deal. There is no dealer peek: the casino tables let
        // everyone play their hand out, so a dealer 21 no longer takes the bet before the player has acted.
        private _pBJ = ([_p] call _handVal) isEqualTo 21;
        if (_pBJ) then { call _fnResolve; }
        else { [false] call _fnRender; };
    };

    // ── BAN: player self-excludes from the casino (Settings "Casino Ban"). _uid is server-derived (non-spoofable). ──
    case "ban": {
        if (isNil "GA_bjBanned") then { GA_bjBanned = createHashMap };
        GA_bjBanned set [_uid, true];
        GA_bjGames deleteAt _uid;                                        // abort any hand in progress
        private _san = { (format ["%1", _this]) splitString "\'""" joinString "" };   // SQLi guard (asyncCall is unparameterized) -- _uid is a Steam64 anyway
        [format ["UPDATE players SET casino_banned='1' WHERE playerid='%1'", _uid call _san], 1] call RDB_fnc_asyncCall;
        ["-CASINOBAN-", _caller, name _caller, "self-excluded from casino"] call TON_fnc_logIt;
    };

    // ── HIT ──
    case "hit": {
        if (_game isEqualTo [] || {(_game param [4,""]) isNotEqualTo "player"}) exitWith {};
        _game params ["_deck", "_hands", "_dealer", "_activeIdx"];
        private _h = _hands select _activeIdx;
        if ((_h select 2) isNotEqualTo "active") exitWith {};
        (_h select 0) pushBack (_deck deleteAt 0);
        if (([_h select 0] call _handVal) > 21) then { _h set [2, "busted"]; call _fnAdvance; }
        else { [false] call _fnRender; };
    };

    // ── STAND ──
    case "stand": {
        if (_game isEqualTo [] || {(_game param [4,""]) isNotEqualTo "player"}) exitWith {};
        _game params ["_deck", "_hands", "_dealer", "_activeIdx"];
        private _h = _hands select _activeIdx;
        if ((_h select 2) isNotEqualTo "active") exitWith {};
        _h set [2, "stood"];
        call _fnAdvance;
    };

    // ── DOUBLE: 2-card hand only, +1 card, auto-stand. Client already debited the extra bet. ──
    case "double": {
        if (_game isEqualTo [] || {(_game param [4,""]) isNotEqualTo "player"}) exitWith {};
        _game params ["_deck", "_hands", "_dealer", "_activeIdx"];
        private _h = _hands select _activeIdx;
        if ((_h select 2) isNotEqualTo "active" || {(count (_h select 0)) isNotEqualTo 2} || {_h select 4}) exitWith {};
        _h set [1, (_h select 1) * 2];                       // double the bet
        _h set [3, true];
        (_h select 0) pushBack (_deck deleteAt 0);
        if (([_h select 0] call _handVal) > 21) then { _h set [2, "busted"]; } else { _h set [2, "stood"]; };
        call _fnAdvance;
    };

    // ── SPLIT: 2 equal-value cards, < MAX hands. New hand = base bet. Split aces get 1 card + auto-stand. ──
    case "split": {
        if (_game isEqualTo [] || {(_game param [4,""]) isNotEqualTo "player"}) exitWith {};
        _game params ["_deck", "_hands", "_dealer", "_activeIdx", "_phase", "_baseBet"];
        private _h = _hands select _activeIdx;
        _h params ["_cards", "_bet", "_status", "_dbl", "_splitAce"];
        if (_status isNotEqualTo "active" || {(count _cards) isNotEqualTo 2} || {_splitAce}
            || {(count _hands) >= _MAX_HANDS}
            || {([_cards select 0] call _cardVal10) isNotEqualTo ([_cards select 1] call _cardVal10)}) exitWith {};
        private _isAce = (((_cards select 0) mod 13) isEqualTo 12);
        private _c2 = _cards deleteAt 1;                     // second card starts the new hand
        (_h select 0) pushBack (_deck deleteAt 0);           // deal to the first hand
        private _new = [[_c2, _deck deleteAt 0], _baseBet, "active", false, _isAce];   // and to the new hand
        _hands set [_activeIdx, _h];
        _hands insert [_activeIdx + 1, [_new]];              // keep play order
        if (_isAce) then {                                    // split aces: one card each, both auto-stand
            _h set [2, "stood"]; _h set [4, true];
            (_hands select (_activeIdx + 1)) set [2, "stood"];
            call _fnAdvance;
        } else {
            [false] call _fnRender;
        };
    };

    // ── QUIT: abandon the in-progress game (bet already debited client-side; no payout) ──
    case "quit": {
        if (_game isNotEqualTo []) then {
            private _abandonedBet = _game param [5, 0];
            ["-CASINOBJ-", _caller, name _caller, format ["net $-%1 (abandoned in-progress blackjack)", _abandonedBet]] call TON_fnc_logIt;
            if (_abandonedBet > 0) then { [_caller, "phone_blackjack", _abandonedBet, 0] call TON_fnc_casinoTracker; };
            if (_abandonedBet > 0) then { ["remove", _uid, _abandonedBet] call TON_fnc_casinoEarnings; };
            GA_bjGames deleteAt _uid;
        };
    };

    default { diag_log format ["[Casino] unhandled blackjack case: %1", _caseType]; };
};
