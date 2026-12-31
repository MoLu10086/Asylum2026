// File: fn_roulette.sqf
// Author: WitZ
// Description: Roulette client
params [
    ["_caseType", "", ["", []]],
    ["_data", [], [[]]]
];

private _betOptions = [5000, 10000, 15000, 25000, 50000, 100000];

private _getRouletteIcon = {
    params ["_color"];

     private _return = call {
        if (_color isEqualTo "RED") exitWith {"images\casino\roulette_red.paa"};
        if (_color isEqualTo "GREEN") exitWith {"images\casino\roulette_green.paa"};
        if (_color isEqualTo "BLACK") exitWith {"images\casino\roulette_black.paa"};
        if (true) exitWith {"images\casino\roulette_green.paa"};
    };

    _return;
};

private _resetBetAmounts = {
     private _asy_display = findDisplay 7800;
    if (isNull _asy_display) exitWith {};

    private _redText= _asy_display displayCtrl 7814;
    private _greenText= _asy_display displayCtrl 7815;
    private _blackText= _asy_display displayCtrl 7816;

    private _textArray = ["RED", "GREEN", "BLACK"];

    { _x ctrlSetStructuredText parseText format ["<t size='0.8' font='PuristaSemibold'>%1</t>", _textArray select _forEachIndex]; } forEach [_redText, _greenText, _blackText];
};

private _updateBottomBar = {
    private _asy_display = findDisplay 7800;
    if (isNull _asy_display) exitWith {};

    private _bjBarText = _asy_display displayCtrl 7822;
    _bjBarText ctrlSetStructuredText parseText format ["<t size = '0.8' font='PuristaSemibold'>Asylum - Roulette - Cash: $%1</t>", [life_cash] call life_fnc_numberText];
};

switch (_caseType) do {
    case "init": {
        _data params [
            ["_table", objNull, [objNull]]
        ];

        if (isNull _table) exitWith {};

        if (life_casino_closed) exitWith {["The Asylum Casino is currently closed.", "basic"] spawn life_fnc_handleMessage;};
        if (life_casino_playing) exitWith {};
        if (playerSide != civilian) exitWith {["You cannot gamble while on duty! Wtf...", "basic"] spawn life_fnc_handleMessage;};
        if (life_casino_banned || {["check"] call life_fnc_casinoBan}) exitWith {["You are currently banned from the casino for this restart!", "basic"] spawn life_fnc_handleMessage;};

        life_casino_playing = true;
        life_roulette_first = true;
        life_casino_bet = false;
        life_casino_tableObject = _table;
        // RED, GREEN, BLACK
        life_roulette_bets = [0, 0, 0];
        life_casino_track = [0, 0];

        player setVariable ["ga_roulette", true, true];

        private _targetDirection = vectorDir _table;
        private _camera = "camera" camCreate (_table modelToWorld [0, 0.001, 3.8]);
        _camera camSetDir [-(_targetDirection select 0), -(_targetDirection select 1), -1000000];
        _camera cameraEffect ["internal", "back"];
        showCinemaBorder false;
        _camera camCommit 0;

        // Animate camera
        private _transitionDuration = 1;
        _camera camSetPos (_table modelToWorld [0, 0.001, 3.5]);
        _camera camCommit _transitionDuration;
        waitUntil {camCommitted _camera};

        life_casino_cam = _camera;

        createDialog "life_roulette";
        waitUntil {!isNull (findDisplay 7800)};

        disableSerialization;

        private _asy_display = findDisplay 7800;
        _asy_display displaySetEventHandler ["keyDown", "_this call life_fnc_displayHandler"];

        private _item1 = _asy_display displayCtrl 7801;
        private _item2 = _asy_display displayCtrl 7802;
        private _item3 = _asy_display displayCtrl 7803;
        private _item4 = _asy_display displayCtrl 7804;
        private _item5 = _asy_display displayCtrl 7805;
        private _item6 = _asy_display displayCtrl 7806;
        private _item7 = _asy_display displayCtrl 7807;
        private _item8 = _asy_display displayCtrl 7808;
        private _item9 = _asy_display displayCtrl 7809;

        private _betInput = _asy_display displayCtrl 7810;
        private _betRed = _asy_display displayCtrl 7811;
        private _betGreen = _asy_display displayCtrl 7812;
        private _betBlack = _asy_display displayCtrl 7813;

        private _exitTable = _asy_display displayCtrl 7823;

        private _rBack = _asy_display displayCtrl 7817;
        private _rTimer = _asy_display displayCtrl 7818;
        private _rText = _asy_display displayCtrl 7819;
        private _rBetBack = _asy_display displayCtrl 7820;
        private _rBetList = _asy_display displayCtrl 7821;

        private _rLine = _asy_display displayCtrl 7824;


        //_exitTable ctrlEnable false;
        _betRed ctrlEnable false;
        _betGreen ctrlEnable false;
        _betBlack ctrlEnable false;

        { _x ctrlShow false; } forEach [_rBack, _rTimer, _rText, _rBetBack, _rBetList];

        _rLine ctrlSetText "images\lootline.paa";

        [] call _resetBetAmounts;

        private _currentRouletteItems = _table getVariable ["ga_roulette_data", [[]]] select 0;
        if (_currentRouletteItems isEqualTo []) exitWith {["Could not get table data.", "basic"] spawn life_fnc_handleMessage;};

        life_rouletteItemArray = [];
        life_rouletteItemPosArray = [];
        life_rouletteCtrlPosCache = [1,2,3,4,5,6,7,8,9];

        {
            private _rouletteItem = _currentRouletteItems select _forEachIndex;
            _x ctrlSetText format ["%1", [_rouletteItem] call _getRouletteIcon];

            life_rouletteItemArray pushBack _x;
            life_rouletteItemPosArray pushBack (ctrlPosition _x);
        } forEach [_item1, _item2, _item3, _item4, _item5, _item6, _item7, _item8, _item9];

        {
            private _index = _rBetList lbAdd format ["$%1", [_x] call life_fnc_numberText];
            _rBetList lbSetValue [_index, _x];
        } forEach _betOptions;

        [] call _updateBottomBar;

        ["You joined the table, waiting for the next game!", "basic"] spawn life_fnc_handleMessage;

    };

    case "startBet": {
        _data params [
            ["_timer", 10, [0]]
        ];

        if (!life_casino_playing) exitWith {};
        // Start bet
        disableSerialization;

        private _asy_display = findDisplay 7800;
        if (isNull _asy_display) exitWith {};

        private _item1 = _asy_display displayCtrl 7801;
        private _item2 = _asy_display displayCtrl 7802;
        private _item3 = _asy_display displayCtrl 7803;
        private _item4 = _asy_display displayCtrl 7804;
        private _item5 = _asy_display displayCtrl 7805;
        private _item6 = _asy_display displayCtrl 7806;
        private _item7 = _asy_display displayCtrl 7807;
        private _item8 = _asy_display displayCtrl 7808;
        private _item9 = _asy_display displayCtrl 7809;

        private _betInput = _asy_display displayCtrl 7810;
        private _betRed = _asy_display displayCtrl 7811;
        private _betGreen = _asy_display displayCtrl 7812;
        private _betBlack = _asy_display displayCtrl 7813;

        private _exitTable = _asy_display displayCtrl 7823;


        private _rBack = _asy_display displayCtrl 7817;
        private _rTimer = _asy_display displayCtrl 7818;
        private _rText = _asy_display displayCtrl 7819;
        private _rBetBack = _asy_display displayCtrl 7820;
        private _rBetList = _asy_display displayCtrl 7821;

        life_casino_bet = true;

        _exitTable ctrlEnable true;
        _rText ctrlSetStructuredText parseText "Place your bet.";

        // Force update on first bet screen so its def synced.
        if (life_roulette_first) then {
            life_roulette_first = false;

            private _currentRouletteItems = life_casino_tableObject getVariable ["ga_roulette_data", [[]]] select 0;
            if (_currentRouletteItems isEqualTo []) exitWith {};

            {
                private _rouletteItem = _currentRouletteItems select _forEachIndex;
                _x ctrlSetText format ["%1", [_rouletteItem] call _getRouletteIcon];

            } forEach [_item1, _item2, _item3, _item4, _item5, _item6, _item7, _item8, _item9];
        };


        [_timer] spawn {
            params ["_timer"];

            private _counter = _timer;

            disableSerialization;

            private _asy_display = findDisplay 7800;
            if (isNull _asy_display) exitWith {};

            private _rBack = _asy_display displayCtrl 7817;
            private _rTimer = _asy_display displayCtrl 7818;
            private _rText = _asy_display displayCtrl 7819;
            private _rBetBack = _asy_display displayCtrl 7820;
            private _rBetList = _asy_display displayCtrl 7821;
            private _betRed = _asy_display displayCtrl 7811;
            private _betGreen = _asy_display displayCtrl 7812;
            private _betBlack = _asy_display displayCtrl 7813;

            for "_i" from 0 to _timer do {
                if (!life_casino_bet || isNull _asy_display) exitWith {};
                _rTimer ctrlSetStructuredText parseText format ["%1", _counter];
                _counter = _counter - 1;
                uiSleep 0.95;
            };

            if (isNull _asy_display) exitWith {};

            if (life_casino_bet) then {
                life_casino_bet = false;
                _betRed ctrlEnable false;
                _betGreen ctrlEnable false;
                _betBlack ctrlEnable false;

                { _x ctrlShow false; } forEach [_rBack, _rTimer, _rText, _rBetBack, _rBetList];
            };
        };

        [] call _resetBetAmounts;

        _betRed ctrlEnable true;
        _betGreen ctrlEnable true;
        _betBlack ctrlEnable true;

        { _x ctrlShow true; } forEach [_rBack, _rTimer, _rText, _rBetBack, _rBetList];

    };

    case "placeBet": {
       _data params [
            ["_type", -1, [0]]
        ];

        if (_type isEqualTo -1) exitWith {};
        if (!life_casino_playing) exitWith {};

        disableSerialization;

        private _asy_display = findDisplay 7800;
        if (isNull _asy_display) exitWith {};

        private _redText= _asy_display displayCtrl 7814;
        private _greenText= _asy_display displayCtrl 7815;
        private _blackText= _asy_display displayCtrl 7816;
        private _exitTable = _asy_display displayCtrl 7823;
        private _rBetList = _asy_display displayCtrl 7821;

        private _amount = _rBetList lbValue (lbCurSel _rBetList);

        if (_amount isEqualTo -1 || !(_amount in _betOptions)) exitWith {["You did not select an amount!", "basic"] spawn life_fnc_handleMessage;};
        if (_amount > 999999) exitWith {};
        if (_amount <= 0) exitWith {};
        if (_amount > life_cash) exitWith {["You do not have enough cash to bet this amount!", "basic"] spawn life_fnc_handleMessage;};
        if (!life_casino_bet) exitWith {};

        private _currentBet = life_roulette_bets select _type;
        if ((_amount + _currentBet) > 100000) exitWith {["You cannot bet more than $100.000 on a single color!", "basic"] spawn life_fnc_handleMessage;};

        if ([] call life_fnc_checkIntegrity) exitWith {};

        life_cash = (round(life_cash - _amount)) max 0;
        life_ucashCacheC = ((life_cash / 2) + 5);

        [0] call life_fnc_ClupdatePartial;

        _exitTable ctrlEnable false;

        life_casino_track set [0, (life_casino_track select 0) + _amount];

        ["registerBet", [player, _type, _amount]] remoteExec ["TON_fnc_rouletteSRV", 2];

        private _textArray = ["RED", "GREEN", "BLACK"];

        switch (_type) do {
            case 0: {
                private _newAmount = (life_roulette_bets select 0) + _amount;
                life_roulette_bets set [0, _newAmount];

                 _redText ctrlSetStructuredText parseText format ["<t size='0.8' font='PuristaSemibold'>RED ($%1)</t>", [_newAmount] call life_fnc_numberText];
            };

            case 1: {
                private _newAmount = (life_roulette_bets select 1) + _amount;
                life_roulette_bets set [1, _newAmount];

                _greenText ctrlSetStructuredText parseText format ["<t size='0.8' font='PuristaSemibold'>GREEN ($%1)</t>", [_newAmount] call life_fnc_numberText];
            };

            case 2: {
                private _newAmount = (life_roulette_bets select 2) + _amount;
                life_roulette_bets set [2, _newAmount];

                _blackText ctrlSetStructuredText parseText format ["<t size='0.8' font='PuristaSemibold'>BLACK ($%1)</t>", [_newAmount] call life_fnc_numberText];
            };

            default {};
        };

        [format ["You placed a bet of $%1.", [_amount] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

        [["-CASINOROULETTE-", player, profileName, format ["put in a bet of %1 on %2", [_amount] call life_fnc_numberText, _textArray select _type]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

        [] call _updateBottomBar;
    };

    case "startSpin": {
       _data params [
            ["_toSpinCount", 0, [0]],
            ["_itemQueue", [], [[]]],
            ["_winning", "", [""]]
        ];

        if (!life_casino_playing) exitWith {};

        //systemChat _winning;

        life_roulette_bets = [0, 0, 0];

        disableSerialization;

        private _asy_display = findDisplay 7800;
        if (isNull _asy_display) exitWith {};

        private _item1 = _asy_display displayCtrl 7801;
        private _item2 = _asy_display displayCtrl 7802;
        private _item3 = _asy_display displayCtrl 7803;
        private _item4 = _asy_display displayCtrl 7804;
        private _item5 = _asy_display displayCtrl 7805;
        private _item6 = _asy_display displayCtrl 7806;
        private _item7 = _asy_display displayCtrl 7807;
        private _item8 = _asy_display displayCtrl 7808;
        private _item9 = _asy_display displayCtrl 7809;
        private _betInput = _asy_display displayCtrl 7810;
        private _betRed = _asy_display displayCtrl 7811;
        private _betGreen = _asy_display displayCtrl 7812;
        private _betBlack = _asy_display displayCtrl 7813;
        private _exitTable = _asy_display displayCtrl 7823;

        _exitTable ctrlEnable false;

        //private _ctrlPosCache = [1,2,3,4,5,6,7,8,9];
        private _sleepDelay = 0.5;

        _toSpinCount = _toSpinCount - 1;

        for "_i" from 0 to _toSpinCount do {
            {
                private _lootItemPos = life_rouletteCtrlPosCache select _forEachIndex;
                private _newPos = 1;

                switch (_lootItemPos) do {
                    case 1: {
                        _x ctrlSetPosition (life_rouletteItemPosArray select 8);
                        _newPos = 9;

                        // Some work around for the last item at the last tick.
                        if (_i isEqualTo _toSpinCount) then {
                            [_x] spawn {
                                params ["_item1"];
                                uiSleep 0.4;
                                _item1 ctrlSetFade 0.6;
                                _item1 ctrlCommit 0.8;

                            };
                        };
                    };

                    case 2: {
                        private _fadeValue = if (_i isEqualTo _toSpinCount) then {0.6} else {1};

                        _x ctrlSetPosition (life_rouletteItemPosArray select 0);
                        _x ctrlSetFade _fadeValue;
                        _newPos = 1;
                    };

                    case 3: {
                        _x ctrlSetPosition (life_rouletteItemPosArray select 1);
                        _newPos = 2;
                    };

                    // Winning item position at the end,in the center.
                    case 4: {
                        _x ctrlSetPosition (life_rouletteItemPosArray select 2);
                        _newPos = 3;
                    };

                    case 5: {
                        _x ctrlSetPosition (life_rouletteItemPosArray select 3);
                        _newPos = 4;
                    };

                    case 6: {
                        _x ctrlSetPosition (life_rouletteItemPosArray select 4);
                        _newPos = 5;
                    };

                    case 7: {
                        _x ctrlSetPosition (life_rouletteItemPosArray select 5);
                        _newPos = 6;
                    };

                    case 8: {
                        _x ctrlSetPosition (life_rouletteItemPosArray select 6);
                        _newPos = 7;
                    };

                    case 9: {
                        _x ctrlSetPosition (life_rouletteItemPosArray select 7);

                        // Next reward in queue
                        private _rouletteItem = _itemQueue select _i;

                        _x ctrlSetText format ["%1", [_rouletteItem] call _getRouletteIcon];
                        _x ctrlSetFade 0;

                        _newPos = 8;
                    };
                };

                life_rouletteCtrlPosCache set [_forEachIndex, _newPos];

                if (_i isEqualTo _toSpinCount && _lootItemPos isEqualTo 1) then {
                    _x ctrlCommit 0;
                } else {
                    _x ctrlCommit _sleepDelay;
                };
            } forEach life_rouletteItemArray;

            uiSleep _sleepDelay;

            playSound "loottick";

            // Speed it up at start.
            if (_i in [0,1]) then {_sleepDelay = _sleepDelay - 0.2;};

            // Slow it down at end.
            if ((_toSpinCount - _i) <= 12) then {_sleepDelay = _sleepDelay + 0.05;};
            if ((_toSpinCount - _i) <= 5) then {_sleepDelay = _sleepDelay + 0.05;};
            if ((_toSpinCount - _i) <= 1) then {_sleepDelay = _sleepDelay + 0.3;};
        };
    };

    case "payout": {
        _data params [
            ["_type", -1, [0]],
            ["_payout", 0, [0]],
            ["_loss", 0, [0]],
            ["_kickPlayer", false, [false]]
        ];

        if ([] call life_fnc_checkSender) exitWith {};
        if ([] call life_fnc_checkIntegrity) exitWith {};
        if (_type isEqualTo -1) exitWith {};

        disableSerialization;

        private _asy_display = findDisplay 7800;
        if (isNull _asy_display) exitWith {};

        private _exitTable = _asy_display displayCtrl 7823;

        switch (_type) do {
            case 0: {
                if (_loss > 0) then {
                    ["casinoloss", _loss] call life_fnc_statArrUpdate;
                    ["You lost your bet.", "basic"] spawn life_fnc_handleMessage;
                };
            };

            case 1: {
                ["casinogain", _payout] call life_fnc_statArrUpdate;

                life_cash = (round(life_cash + _payout)) max 0;
                life_ucashCacheC = ((life_cash / 2) + 5);

                [["-CASINOROULETTE-", player, profileName, format ["received $%1 for winning.", [_payout] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

                [format ["You won $%1", [_payout] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

                if (_loss > 0) then {
                    ["casinoloss", _loss] call life_fnc_statArrUpdate;
                };

                uiSleep 0.01;

                [0] call life_fnc_ClupdatePartial;
            };

            default {};
        };

        life_casino_track set [1, (life_casino_track select 1) + _payout];

        _exitTable ctrlEnable true;

        if (_kickPlayer) exitWith {
            ["ban"] call life_fnc_casinoBan;
            ["exitGame"] call life_fnc_roulette;
        };

        if (life_casino_closed) exitWith {
            ["exitGame"] call life_fnc_roulette;
            ["The Casino is now closed!", "basic"] spawn life_fnc_handleMessage;
        };

        [] call _updateBottomBar;

        uiSleep 2;

        [] call _resetBetAmounts;
    };

    case "exitGame": {
        life_casino_playing = false;
        life_rouletteItemArray = [];
        life_rouletteItemPosArray = [];
        life_casino_tableObject = objNull;
        life_roulette_first = nil;
        life_roulette_bets = nil;

        player setVariable ["ga_roulette", false, true];

        closeDialog 0;

        life_casino_cam cameraEffect ["terminate","back"];
        camDestroy life_casino_cam;
        life_casino_cam = nil;

        if ((call life_adminLevel) < 2) then {
            [player, "roulette", life_casino_track select 0, life_casino_track select 1] remoteExec ["TON_fnc_casinoTracker", 2];
        };

        life_casino_track = [0, 0];
    };
};