/*
    fn_blackJackPhone.sqf  (life_fnc_blackJackPhone)  -- LooneyBin Casino phone app, blackjack CLIENT controller.
    Single multi-mode fn: it is BOTH the phone-app opener/handler AND the server's "render" callback.
    dialog: dialog/casino_blackjack.hpp  (idd 930000).  Engine: server TON_fnc_blackJackPhoneSRV.

    SECURITY: the client NEVER decides a win or credits a payout. It only
      (a) debits the bet from BANK locally before deal/double/split,
      (b) sends the player's INTENT to TON_fnc_blackJackPhoneSRV (server owner 2),
      (c) RENDERS the _view the server returns.
    All payouts arrive server-gated via life_fnc_blackJackPhoneReceive. See fn_blackJackPhoneSRV.sqf for the protocol.

    Dispatch: life_fnc_blackJackPhone receives _this = ["<mode>", <args>].
      "open"                        open the app (gates jailed/restrained/downed/combat/non-civ)
      "betui"                       show the betting screen (chips + DEAL)
      "deal"/"hit"/"stand"/"double"/"split"   button handlers (deal/double/split debit locally first)
      "render"  (server-sent)       args = _view = [_handsView,_dealerView,_activeIdx,_actions,_phase]
      "playagain"                   back to the betting screen
      "exit"                        forfeit any in-progress game (send "quit") then closeDialog

    _view (from server): _handsView = [[cardNames,bet,statusStr,value],...]; _dealerView = [cardNames,shownValue];
      _activeIdx; _actions = [canHit,canStand,canDouble,canSplit]; _phase = "player"|"resolved".
      cardNames are bare ("H10","SA","backside") -> images\casino\<name>.paa.
*/
disableSerialization;
params [["_mode", "open", [""]], ["_args", [], [[]]]];

private _display = findDisplay 930000;

if (isNil "ga_casinoCapped") then { ga_casinoCapped = false };   // session earnings cap hit (shared with the 5-game phone casino + the table casino); synced from the trailing flag on every server render

// ── helpers ──────────────────────────────────────────────────────────────────────────────────────
private _fnNum = { params ["_n"]; [_n] call life_fnc_numberText };                       // comma format

// debit a bet from BANK (returns true on success); keeps the integrity cache in sync
private _fnDebit = {
    params ["_bet"];
    if ([] call life_fnc_checkIntegrity) exitWith { false };
    if (life_atmcash < _bet) exitWith { false };
    life_atmcash = life_atmcash - _bet;
    life_uatmcashCacheC = ((life_atmcash / 2) + 8);
    [1] call life_fnc_ClupdatePartial;
    true
};

// bank-balance bet tier: under $1m can't gamble at all (see _fnGate, matches the phone's casino-access gate);
// $1m-$1.5m caps chips at $25k; $1.5m+ unlocks the full range up to the server-enforced $250k max. On top of
// that, bets over $25k require actually being inside the casino (life_athiraCasino) -- anywhere on the map
// can play the low tier from the phone, but the high-roller chips only light up on-site.
private _fnMaxBet = {
    private _tierMax = if (life_atmcash < 1500000) then { 25000 } else { 250000 };
    if (position player inPolygon life_athiraCasino) then { _tierMax } else { _tierMax min 25000 }
};

// gate: returns "" when the player may gamble, else a rejection message (wanted IS allowed)
private _fnGate = {
    if (ga_casinoCapped) exitWith { "The casino has hit its earnings cap for this restart. Try again after the next restart." };
    if (life_atmcash < 1000000) exitWith { "You need at least $1,000,000 in your bank to gamble on the phone." };
    if ((life_is_arrested isEqualType []) && {(life_is_arrested param [0, 0]) > 0}) exitWith { "You can't gamble from a cell." };
    if (player getVariable ["ga_restrained", false]) exitWith { "Your hands are restrained." };
    if (!alive player || {life_isDowned} || {life_knockout}) exitWith { "You're in no state to gamble." };
    if (life_inCombat) exitWith { "You can't gamble while in combat." };
    if !(playerSide in [civilian, west, independent]) exitWith { "You can't play at the casino right now." };
    ""
};

// paint a card slot from a bare card name and reveal it
private _fnCard = { params ["_ctrl", "_name"]; _ctrl ctrlSetText format ["images\casino\%1.paa", _name]; _ctrl ctrlShow true };

// hide every dynamic table control (dealer cards + value, all 4 hands' panel/cards/value/bet, banner, play-again)
private _fnReset = {
    { (_display displayCtrl _x) ctrlShow false } forEach [930020, 930021, 930022, 930023, 930024, 930025, 930026, 930027, 930012, 930230];
    {
        private _base = _x;
        { (_display displayCtrl (_base + _x)) ctrlShow false } forEach [0, 1, 2, 3, 4, 5, 10];
    } forEach [930100, 930120, 930140, 930160];
};

switch (toLower _mode) do {

    // ── OPEN: gate, create the dialog, wire buttons once, show the betting screen ──
    case "open": {
        private _gate = call _fnGate;
        if (_gate isNotEqualTo "") exitWith { [_gate, "basic"] spawn life_fnc_handleMessage };
        if (isNil "ga_bjBet") then { ga_bjBet = 5000 };
        ga_bjInGame = false;

        private _newLoad = if (isNull (findDisplay 930000)) then {
            createDialog "life_blackjack_menu";
            waitUntil { !isNull (findDisplay 930000) };
            [findDisplay 930000] spawn life_fnc_p_updateMenu;   // phone status bar (clock/cash), same as money menu
            true
        } else { false };
        _display = findDisplay 930000;
        if (isNull _display) exitWith {};

        if (_newLoad) then {   // wire game buttons ONCE (fn_money _newLoad guard)
            (_display displayCtrl 930210) ctrlAddEventHandler ["ButtonClick", { ['deal']      call life_fnc_blackJackPhone }];
            (_display displayCtrl 930220) ctrlAddEventHandler ["ButtonClick", { ['hit']       call life_fnc_blackJackPhone }];
            (_display displayCtrl 930221) ctrlAddEventHandler ["ButtonClick", { ['stand']     call life_fnc_blackJackPhone }];
            (_display displayCtrl 930222) ctrlAddEventHandler ["ButtonClick", { ['double']    call life_fnc_blackJackPhone }];
            (_display displayCtrl 930223) ctrlAddEventHandler ["ButtonClick", { ['split']     call life_fnc_blackJackPhone }];
            (_display displayCtrl 930230) ctrlAddEventHandler ["ButtonClick", { ['playAgain'] call life_fnc_blackJackPhone }];
            // < LOBBY: close (onUnload forfeits any in-progress hand) then reopen the casino game-select landing.
            // Two-tap forfeit confirm when a hand is in progress, surfacing the stake so a mis-click doesn't destroy the bet.
            (_display displayCtrl 930240) ctrlAddEventHandler ["ButtonClick", {
                if (missionNamespace getVariable ["ga_bjInGame", false]) then {
                    private _last = missionNamespace getVariable ["ga_bjLeaveConfirm", -999];
                    if ((diag_tickTime - _last) > 4) exitWith {
                        ga_bjLeaveConfirm = diag_tickTime;   // FIRST tap: warn + arm, don't close
                        [format ["Leaving forfeits your $%1 blackjack stake. Tap < LOBBY again to confirm.", [ga_bjBet] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
                    };
                };
                ga_bjLeaveConfirm = -999;   // SECOND tap (or not in a hand): leave
                closeDialog 0; [] spawn { uiSleep 0.05; ['landing', []] call life_fnc_casino };
            }];
            {
                private _amt = _x;
                (_display displayCtrl (930200 + _forEachIndex)) ctrlAddEventHandler ["ButtonClick", compile format ["ga_bjBet = %1; ['betUI'] call life_fnc_blackJackPhone", _amt]];
            } forEach [5000, 10000, 25000, 50000, 100000, 250000];
            // capture each hand-control's BASE x once (for split-centering in render)
            private _bx = [];
            { private _b = _x; { _bx pushBack [_b + _x, (ctrlPosition (_display displayCtrl (_b + _x))) select 0]; } forEach [0,1,2,3,4,5,10]; } forEach [930100,930120,930140,930160];
            uiNamespace setVariable ["ga_bjBaseX", _bx];
        };

        ['betUI'] call life_fnc_blackJackPhone;
    };

    // ── BET UI: chips + DEAL visible; hide the action/result/dealer controls; highlight selected chip ──
    case "betui": {
        if (isNull _display) exitWith {};
        if (missionNamespace getVariable ["ga_bjInGame", false]) exitWith {};   // a stray chip click can't re-open the betting screen mid-hand
        if (isNil "ga_bjBet") then { ga_bjBet = 5000 };
        private _maxBet = [] call _fnMaxBet;
        ga_bjBet = (ga_bjBet max 5000) min _maxBet;
        ga_bjInGame = false;

        call _fnReset;
        { (_display displayCtrl _x) ctrlShow true } forEach [930200, 930201, 930202, 930203, 930204, 930205, 930206, 930210];
        { (_display displayCtrl _x) ctrlEnable true } forEach [930200, 930201, 930202, 930203, 930204, 930205, 930210];   // re-enable the full betting group (deal disables it)
        { (_display displayCtrl _x) ctrlShow false } forEach [930220, 930221, 930222, 930223, 930012, 930230, 930020];

        // bank-balance tier: under $1.5m, grey out any chip above the tier max
        { if (_x > _maxBet) then { (_display displayCtrl (930200 + _forEachIndex)) ctrlEnable false; }; } forEach [5000, 10000, 25000, 50000, 100000, 250000];

        {   // chip highlight (gold = selected)
            (_display displayCtrl (930200 + _forEachIndex)) ctrlSetBackgroundColor (if (_x isEqualTo ga_bjBet) then { [0.72, 0.55, 0.15, 1] } else { [0.15, 0.22, 0.35, 1] });
        } forEach [5000, 10000, 25000, 50000, 100000, 250000];

        (_display displayCtrl 930206) ctrlSetStructuredText parseText format ["<t size='1.15' align='center'>Bet:  $%1</t>", [ga_bjBet] call _fnNum];
        (_display displayCtrl 930010) ctrlSetStructuredText parseText format ["<t size='1.0' align='left'>BANK  $%1</t>", [life_atmcash] call _fnNum];
        (_display displayCtrl 930011) ctrlSetStructuredText parseText format ["<t size='1.0' align='right'>BET  $%1</t>", [ga_bjBet] call _fnNum];
    };

    // ── DEAL: re-gate, debit the bet locally, then send intent (server owns the deal) ──
    case "deal": {
        if (isNull _display) exitWith {};
        private _gate = call _fnGate;
        if (_gate isNotEqualTo "") exitWith { [_gate, "basic"] spawn life_fnc_handleMessage };
        private _bet = (ga_bjBet max 5000) min ([] call _fnMaxBet);
        ga_bjBet = _bet;
        if !([_bet] call _fnDebit) exitWith { ["Not enough bank funds for that bet.", "basic"] spawn life_fnc_handleMessage };
        { (_display displayCtrl _x) ctrlEnable false } forEach [930200, 930201, 930202, 930203, 930204, 930205, 930210];   // debounce the ENTIRE betting group -- a chip re-click must not resurrect DEAL mid-deal (double-debit)
        ga_bjInGame = true;
        [["deal", [_bet]], "TON_fnc_blackJackPhoneSRV", 2] spawn life_fnc_MP;
    };

    // ── HIT / STAND: no debit, just send intent (debounce the action pad) ──
    case "hit": {
        if (isNull _display) exitWith {};
        { (_display displayCtrl _x) ctrlEnable false } forEach [930220, 930221, 930222, 930223];
        [["hit", []], "TON_fnc_blackJackPhoneSRV", 2] spawn life_fnc_MP;
    };
    case "stand": {
        if (isNull _display) exitWith {};
        { (_display displayCtrl _x) ctrlEnable false } forEach [930220, 930221, 930222, 930223];
        [["stand", []], "TON_fnc_blackJackPhoneSRV", 2] spawn life_fnc_MP;
    };

    // ── DOUBLE: debit the ACTIVE hand's current bet (cached from the last render) then send ──
    case "double": {
        if (isNull _display) exitWith {};
        private _gate = call _fnGate;
        if (_gate isNotEqualTo "") exitWith { [_gate, "basic"] spawn life_fnc_handleMessage };
        private _bet = ga_bjActiveBet;
        if !([_bet] call _fnDebit) exitWith { ["Not enough bank to double.", "basic"] spawn life_fnc_handleMessage };
        { (_display displayCtrl _x) ctrlEnable false } forEach [930220, 930221, 930222, 930223];
        [["double", []], "TON_fnc_blackJackPhoneSRV", 2] spawn life_fnc_MP;
    };

    // ── SPLIT: debit the active hand's base bet (== its bet field on an untouched 2-card hand) then send ──
    case "split": {
        if (isNull _display) exitWith {};
        private _gate = call _fnGate;
        if (_gate isNotEqualTo "") exitWith { [_gate, "basic"] spawn life_fnc_handleMessage };
        private _bet = ga_bjActiveBet;
        if !([_bet] call _fnDebit) exitWith { ["Not enough bank to split.", "basic"] spawn life_fnc_handleMessage };
        { (_display displayCtrl _x) ctrlEnable false } forEach [930220, 930221, 930222, 930223];
        [["split", []], "TON_fnc_blackJackPhoneSRV", 2] spawn life_fnc_MP;
    };

    // ── RENDER (server-sent): draw the table. NEVER credits money -- just draws _view. ──
    case "render": {
        if (isNull _display) exitWith {};
        _args params [["_handsView", []], ["_dealerView", [[], -1]], ["_activeIdx", -1], ["_actions", [false, false, false, false]], ["_phase", "player"], ["_capped", false]];
        ga_casinoCapped = _capped;
        ga_bjLastView = _args;
        ga_bjActiveBet = if (_activeIdx >= 0 && {_activeIdx < count _handsView}) then { (_handsView select _activeIdx) select 1 } else { ga_bjBet };

        call _fnReset;
        { (_display displayCtrl _x) ctrlShow false } forEach [930200, 930201, 930202, 930203, 930204, 930205, 930206, 930210];   // hide betting group

        // card-fan helper: lay N cards centered on _cxPx within _budgetPx (side-by-side for 2, tighter fan for more)
        private _fnFan = {
            params ["_slots", "_names", "_cxPx", "_budgetPx"];
            private _n = count _names; if (_n == 0) exitWith {};
            private _cw = 5.573 * pixelGrid * pixelW;                                  // 0.072*77.4 card width
            private _step = (_cw * 0.94) min ((_budgetPx - _cw) / (1 max (_n - 1)));
            private _startX = _cxPx - (((_n - 1) * _step + _cw) / 2);
            {
                private _cc = _slots select (_forEachIndex min ((count _slots) - 1));
                private _cp = ctrlPosition _cc;
                _cc ctrlSetPosition [_startX + _forEachIndex * _step, _cp select 1, _cw, _cp select 3];
                _cc ctrlCommit 0;
                [_cc, _x] call _fnCard;
            } forEach _names;
        };
        // dealer row (centered on the phone)
        _dealerView params ["_dCards", "_dShown"];
        [([930021,930022,930023,930024,930025,930026,930027] apply {_display displayCtrl _x}), _dCards, (safezoneX + 0.5*safezoneW), (0.34 * 77.4 * pixelGrid * pixelW)] call _fnFan;
        (_display displayCtrl 930020) ctrlShow true;
        (_display displayCtrl 930020) ctrlSetStructuredText parseText (if (_dShown < 0) then { "<t size='1.1' align='center'>Dealer</t>" } else { format ["<t size='1.1' align='center'>Dealer: %1</t>", _dShown] });

        // player hands (up to 4 columns)
        private _bases = [930100, 930120, 930140, 930160];
        // split-centering: shift the whole hand group left so N hands sit centered (panel step 0.143 phone-frac, PW=77.4)
        private _dx = -((count _handsView) - 1) * 5.535 * pixelGrid * pixelW;
        private _bxArr = uiNamespace getVariable ["ga_bjBaseX", []];
        private _fnShiftX = {
            params ["_c", "_idc"];
            private _i = _bxArr findIf { (_x select 0) isEqualTo _idc };
            if (_i < 0) exitWith {};
            private _p = ctrlPosition _c;
            _c ctrlSetPosition [((_bxArr select _i) select 1) + _dx, _p select 1, _p select 2, _p select 3];
            _c ctrlCommit 0;
        };
        {
            _x params ["_cards", "_bet", "_status", "_value"];
            private _base  = _bases select _forEachIndex;
            private _panel = _display displayCtrl _base;
            _panel ctrlShow true;
            { private _off = _x; [(_display displayCtrl (_base + _off)), (_base + _off)] call _fnShiftX; } forEach [0,10];   // shift panel+value; cards fanned below
            _panel ctrlSetBackgroundColor [0, 0, 0, 0];

            // fan this hand's cards centered on its (shifted) panel; narrower budget when split so hands don't collide
            private _handCx = (ctrlPosition _panel select 0) + (ctrlPosition _panel select 2) / 2;
            private _pbudget = (if ((count _handsView) <= 1) then { 0.22 } else { 0.135 }) * 77.4 * pixelGrid * pixelW;
            [([1,2,3,4,5] apply {_display displayCtrl (_base + _x)}), _cards, _handCx, _pbudget] call _fnFan;

            private _vCtrl = _display displayCtrl (_base + 10);
            _vCtrl ctrlShow true;
            _vCtrl ctrlSetStructuredText parseText format ["<t size='1.0' align='center'>%1</t>", _value];
        } forEach _handsView;

        if (_phase isEqualTo "player") then {
            _actions params ["_cH", "_cS", "_cD", "_cP"];
            { (_display displayCtrl _x) ctrlShow true } forEach [930220, 930221, 930222, 930223];
            (_display displayCtrl 930220) ctrlEnable _cH;
            (_display displayCtrl 930221) ctrlEnable _cS;
            (_display displayCtrl 930222) ctrlEnable _cD;
            (_display displayCtrl 930223) ctrlEnable _cP;
            (_display displayCtrl 930012) ctrlShow false;
            (_display displayCtrl 930230) ctrlShow false;
            ga_bjInGame = true;
        } else {
            // resolved: hide the action pad, show the result banner (display-only net) + DEAL AGAIN
            { (_display displayCtrl _x) ctrlShow false } forEach [930220, 930221, 930222, 930223];
            private _net = 0;
            {
                _x params ["", "_bet", "_status"];
                switch (_status) do {
                    case "win":       { _net = _net + _bet };
                    case "blackjack": { _net = _net + round (_bet * 1.5) };   // 3:2 natural -- MATCH the server credit (fn_blackJackPhoneSRV.sqf pays _bet + round(_bet*1.5)); the old 1.2 (6:5) under-reported every natural on-screen
                    case "push":      { };
                    default { _net = _net - _bet };   // lose / busted
                };
            } forEach _handsView;
            private _bText = switch (true) do {
                case (_net > 0): { format ["<t size='2.1' color='#4fcf6a' align='center'>YOU WIN  +$%1</t>", [_net] call _fnNum] };
                case (_net < 0): { format ["<t size='2.1' color='#e05555' align='center'>DEALER WINS  -$%1</t>", [abs _net] call _fnNum] };
                default { "<t size='2.1' color='#dddddd' align='center'>PUSH</t>" };
            };
            (_display displayCtrl 930012) ctrlShow true;
            (_display displayCtrl 930012) ctrlSetStructuredText parseText _bText;
            (_display displayCtrl 930230) ctrlShow true;
            (_display displayCtrl 930230) ctrlEnable true;
            ga_bjInGame = false;
        };

        (_display displayCtrl 930010) ctrlShow true;
        (_display displayCtrl 930011) ctrlShow true;
        (_display displayCtrl 930010) ctrlSetStructuredText parseText format ["<t size='1.0' align='left'>BANK  $%1</t>", [life_atmcash] call _fnNum];
        (_display displayCtrl 930011) ctrlSetStructuredText parseText format ["<t size='1.0' align='right'>BET  $%1</t>", [ga_bjBet] call _fnNum];
    };

    // ── PLAY AGAIN: clear the table, back to the betting screen ──
    case "playagain": {
        if (isNull _display) exitWith {};
        ['betUI'] call life_fnc_blackJackPhone;
    };

    // ── EXIT: forfeit any in-progress game (server clears GA_bjGames) then close ──
    case "exit": {
        [["quit", []], "TON_fnc_blackJackPhoneSRV", 2] spawn life_fnc_MP;   // no-op server-side if no game exists
        ga_bjInGame = false;
        closeDialog 0;
    };

    default { diag_log format ["[LooneyBin][blackjack] unhandled client mode: %1", _mode]; };
};
