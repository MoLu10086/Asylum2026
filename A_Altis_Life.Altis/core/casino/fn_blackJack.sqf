// File: fn_blackJack.sqf
// Author: WitZ
// Description: Black jack client
params [
    ["_caseType", "", ["", []]],
    ["_data", [], [[]]]
];

private _cardDealSpeed = 0.5; // Speed when a cards spawns in and goes to the player/dealer. Also needs serverside adjustments.
private _betOptions = [10000, 15000, 20000, 25000, 40000, 50000, 75000, 100000, 250000];
private _cardPosArray = [
    [0.475 + 0.277 + 0.277, 0.7 - 0.02 - 0.07],
    [0.475 + 0.277, 0.7 - 0.02],
    [0.475, 0.7],
    [0.475 - 0.277, 0.7 - 0.02],
    [0.475 - 0.277 - 0.277, 0.7 - 0.02 - 0.07],
    [0.475, 0.1]
];

life_blackJackCardArray = [
    // Clubs
    ["C2", 2],
    ["C3", 3],
    ["C4", 4],
    ["C5", 5],
    ["C6", 6],
    ["C7", 7],
    ["C8", 8],
    ["C9", 9],
    ["C10", 10],
    ["CJ", 10],
    ["CQ", 10],
    ["CK", 10],
    ["CA", 1],

    // Diamonds
    ["D2", 2],
    ["D3", 3],
    ["D4", 4],
    ["D5", 5],
    ["D6", 6],
    ["D7", 7],
    ["D8", 8],
    ["D9", 9],
    ["D10", 10],
    ["DJ", 10],
    ["DQ", 10],
    ["DK", 10],
    ["DA", 1],

    // Hearts
    ["H2", 2],
    ["H3", 3],
    ["H4", 4],
    ["H5", 5],
    ["H6", 6],
    ["H7", 7],
    ["H8", 8],
    ["H9", 9],
    ["H10", 10],
    ["HJ", 10],
    ["HQ", 10],
    ["HK", 10],
    ["HA", 1],

    // Spades
    ["S2", 2],
    ["S3", 3],
    ["S4", 4],
    ["S5", 5],
    ["S6", 6],
    ["S7", 7],
    ["S8", 8],
    ["S9", 9],
    ["S10", 10],
    ["SJ", 10],
    ["SQ", 10],
    ["SK", 10],
    ["SA", 1]
];

private _getCardTotal = {
    params ["_playerCards"];

    private _totalCardCount = 0;
    private _aceCount = 0;

    {
        private _card = _x;
        private _cardIndex = life_blackJackCardArray findIf {(_x select 0) isEqualTo _card};
        if (_cardIndex != -1) then {
            private _cardValue = (life_blackJackCardArray select _cardIndex) select 1;

            if (_cardValue isEqualTo 1) then {
                _cardValue = 11;
                _aceCount = _aceCount + 1;
            };

            _totalCardCount = _totalCardCount + _cardValue;
        };
    } forEach _playerCards;

    if (_totalCardCount > 21 && _aceCount > 0) then {
        _totalCardCount = _totalCardCount - (10 * _aceCount);
    };

    _totalCardCount;
};

private _updatePlayerNames = {
    disableSerialization;
    private _asy_display = findDisplay 7700;
    if (isNull _asy_display) exitWith {};

    private _bjPlayer1 = _asy_display displayCtrl 7711;
    private _bjPlayer2 = _asy_display displayCtrl 7712;
    private _bjPlayer3 = _asy_display displayCtrl 7713;
    private _bjPlayer4 = _asy_display displayCtrl 7714;
    private _bjPlayer5 = _asy_display displayCtrl 7715;

    {
        private _ctrl = _x;
        private _seat = _forEachIndex + 1;
        private _playerObject = life_casino_bj_tableObject getVariable [format["ga_blackjack_p%1", _seat], [objNull]] select 0;

        if (isNull _playerObject) then {
            _ctrl ctrlSetStructuredText parseText format ["<t size='0.8' font='PuristaSemibold'>%1</t>", "---"];
        } else {
            _ctrl ctrlSetStructuredText parseText format ["<t size='0.8' font='PuristaSemibold'>%1</t>", name _playerObject];
        };
    } forEach [_bjPlayer1, _bjPlayer2, _bjPlayer3, _bjPlayer4, _bjPlayer5];
};

private _updateCardCount = {
    params ["_playerDeck", "_seat"];

    disableSerialization;
    private _asy_display = findDisplay 7700;
    if (isNull _asy_display) exitWith {};

    private _bjPlayer1 = _asy_display displayCtrl 7711;
    private _bjPlayer2 = _asy_display displayCtrl 7712;
    private _bjPlayer3 = _asy_display displayCtrl 7713;
    private _bjPlayer4 = _asy_display displayCtrl 7714;
    private _bjPlayer5 = _asy_display displayCtrl 7715;

    private _playerObject = life_casino_bj_tableObject getVariable [format["ga_blackjack_p%1", _seat], [objNull]] select 0;
    private _ctrl = [_bjPlayer1, _bjPlayer2, _bjPlayer3, _bjPlayer4, _bjPlayer5] select (_seat - 1);

    private _cardCount = [_playerDeck] call _getCardTotal;

    private _color = call {
        if (_cardCount > 21) exitWith {"#ff0000"};
        if (_cardCount isEqualTo 21) exitWith {"#ffb300"};
        if (true) exitWith {"#ffffff"};
    };

    _ctrl ctrlSetStructuredText parseText format ["<t size='0.8' font='PuristaSemibold'>%2<br/><t color='%1'>%3</t></t>", _color, name _playerObject, _cardCount];
};

private _updateDealerCount = {
    params ["_dealerDeck"];

    disableSerialization;
    private _asy_display = findDisplay 7700;
    if (isNull _asy_display) exitWith {};

    private _bjDealer = _asy_display displayCtrl 7716;

    private _cardCount = 0;

    if (_dealerDeck isEqualTo 0) then {
        _cardCount = "";
    } else {
        _cardCount = [_dealerDeck] call _getCardTotal;
    };

    private _color = call {
        if (_cardCount isEqualTo "") exitWith {"#ffffff"};
        if (_cardCount > 21) exitWith {"#ff0000"};
        if (_cardCount isEqualTo 21) exitWith {"#ffb300"};
        if (true) exitWith {"#ffffff"};
    };

    _bjDealer ctrlSetStructuredText parseText format ["<t size='0.8' color='%1' font='PuristaSemibold'>%2</t>", _color, _cardCount];
};

private _updateBottomBar = {
    private _asy_display = findDisplay 7700;
    if (isNull _asy_display) exitWith {};

    private _bjBarText = _asy_display displayCtrl 7710;
    _bjBarText ctrlSetStructuredText parseText format ["<t size = '0.8' font='PuristaSemibold'>Asylum - Blackjack - Table %1 - Cash: $%2</t>", life_casino_bj_tableNumber, [life_cash] call life_fnc_numberText];
};

private _addCtrlToArray = {
    params ["_ctrl", "_seat"];
    _seat = _seat - 1;

    private _dataArray = life_blackjack_ctrlCards select _seat;
    _dataArray pushBack _ctrl;

    life_blackjack_ctrlCards set [_seat, _dataArray];
};

private _getCardIcon = {
    params ["_card"];

    private _cardIcon = format ["images\casino\%1.paa", _card];

    _cardIcon;
};

// addAction setup
if (_caseType isEqualType []) then {
    _data = _caseType select 1;
    _caseType = _caseType select 0;
};

switch (_caseType) do {
	case "init": {
        _data params [
            ["_table", objNull, [objNull]],
            ["_seatNumber", 0, [0]]
        ];

        // Player joined the table, wait for the bet stage.
        if (isNull _table) exitWith {};
        (_table getVariable ["ga_blackjack_data", [-1, false]]) params [
            ["_tableNumber", -1, [0]],
            ["_joinAble", false, [false]]
        ];

        if (life_casino_closed) exitWith {["The Asylum Casino is currently closed.", "basic"] spawn life_fnc_handleMessage;};
        if (life_casino_playing) exitWith {};
        if (playerSide != civilian) exitWith {["You cannot gamble while on duty! Wtf...", "basic"] spawn life_fnc_handleMessage;};
        if (life_casino_banned || {["check"] call life_fnc_casinoBan}) exitWith {["You are currently banned from the casino for this restart!", "basic"] spawn life_fnc_handleMessage;};
        if (!_joinAble) exitWith {["You cannot join this table yet, wait for the next game!", "basic"] spawn life_fnc_handleMessage;};
        if (((_table getVariable [format["ga_blackjack_p%1", _seatNumber], [objNull, 0]]) select 0) isNotEqualTo objNull) exitWith {["Someone is already sitting at this seat.", "basic"] spawn life_fnc_handleMessage;};

        _table setVariable [format["ga_blackjack_p%1", _seatNumber], [player, 0], true];

        life_casino_playing = true;
        life_casino_bj_choose = false;
        life_casino_bj_tableObject = _table;
        life_casino_bj_tableNumber = _tableNumber;
        life_casino_bj_seat = _seatNumber;
        life_casino_bj_bet = false;
        life_blackjack_ctrlCards = [[], [], [], [], [], []];
        life_casino_bj_noBet = 0;
        life_casino_track = [0, 0];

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

        createDialog "life_blackjack";
        waitUntil {!isNull (findDisplay 7700)};

        disableSerialization;

        private _asy_display = findDisplay 7700;
        _asy_display displaySetEventHandler ["keyDown", "_this call life_fnc_displayHandler"];

        private _bjHit = _asy_display displayCtrl 7701;
        private _bjStand = _asy_display displayCtrl 7702;
        private _bjDouble = _asy_display displayCtrl 7703;
        private _bjSplit = _asy_display displayCtrl 7704;
        private _bjTimer = _asy_display displayCtrl 7705;
        private _bjText = _asy_display displayCtrl 7706;
        private _bjBetList = _asy_display displayCtrl 7707;
        private _bjBet = _asy_display displayCtrl 7708;
        private _bjBarText = _asy_display displayCtrl 7710;

        private _bjBetBack = _asy_display displayCtrl 7720;
        private _bjChoiceBack = _asy_display displayCtrl 7721;
        private _bjTimeBack = _asy_display displayCtrl 7722;

        _bjSplit ctrlEnable false;

        { _x ctrlShow false; } forEach [_bjHit, _bjStand, _bjDouble, _bjSplit, _bjTimer, _bjText, _bjBetList, _bjBet, _bjBetBack, _bjChoiceBack, _bjTimeBack];

        [] call _updateBottomBar;

        {
            private _index = _bjBetList lbAdd format ["$%1", [_x] call life_fnc_numberText];
            _bjBetList lbSetValue [_index, _x];
        } forEach _betOptions;

        ["You joined the table, the game will start shortly!", "basic"] spawn life_fnc_handleMessage;

        uiSleep 0.1;

        if (isNull _asy_display) exitWith {["exitGame"] call life_fnc_blackJack;};

        [] call _updatePlayerNames;

        uiSleep (random 2);

        if (((_table getVariable [format["ga_blackjack_p%1", _seatNumber], [objNull, 0]]) select 0) isNotEqualTo player) exitWith {["Another player is sitting at this seat?.", "basic"] spawn life_fnc_handleMessage;};
    };

    case "startBet": {
        _data params [
            ["_timer", 10, [0]]
        ];

        if (!life_casino_playing) exitWith {};

        [] call _updatePlayerNames;

        // Show bet menu
        disableSerialization;
        private _asy_display = findDisplay 7700;
        if (isNull _asy_display) exitWith {};

        private _bjTimer = _asy_display displayCtrl 7705;
        private _bjText = _asy_display displayCtrl 7706;
        private _bjBetList = _asy_display displayCtrl 7707;
        private _bjBet = _asy_display displayCtrl 7708;
        private _bjBetBack = _asy_display displayCtrl 7720;
        private _bjTimeBack = _asy_display displayCtrl 7722;
        private _bjExit =_asy_display displayCtrl 7709;

        _bjExit ctrlEnable false;
        _bjText ctrlSetStructuredText parseText "Place your bet.";

         life_casino_bj_bet = true;

        [_timer] spawn {
            params ["_timer"];

            private _counter = _timer;

            disableSerialization;

            private _asy_display = findDisplay 7700;
            if (isNull _asy_display) exitWith {};

            private _bjTimer = _asy_display displayCtrl 7705;
            private _bjText = _asy_display displayCtrl 7706;
            private _bjBetList = _asy_display displayCtrl 7707;
            private _bjBet = _asy_display displayCtrl 7708;
            private _bjBetBack = _asy_display displayCtrl 7720;
            private _bjTimeBack = _asy_display displayCtrl 7722;
            private _bjExit =_asy_display displayCtrl 7709;

            for "_i" from 0 to _timer do {
                if (!life_casino_bj_bet) exitWith {};
                _bjTimer ctrlSetStructuredText parseText format ["%1", _counter];
                _counter = _counter - 1;
                uiSleep 0.95;
            };

            if (life_casino_bj_bet) then {
                life_casino_bj_bet = false;
                { _x ctrlShow false; } forEach [_bjTimer, _bjText, _bjBetList, _bjBet, _bjBetBack, _bjTimeBack];

                life_casino_bj_noBet = life_casino_bj_noBet + 1;

                _bjExit ctrlEnable true;

                if (life_casino_bj_noBet isEqualTo 2) then {
                    ["exitGame"] call life_fnc_blackJack;
                    ["You were kicked from the table since you did not put any bet in.", "basic"] spawn life_fnc_handleMessage;
                };
            };
        };

        { _x ctrlShow true; } forEach [_bjTimer, _bjText, _bjBetList, _bjBet, _bjBetBack, _bjTimeBack];
    };

    case "placeBet": {
        if (!life_casino_playing) exitWith {};

        disableSerialization;
        private _asy_display = findDisplay 7700;
        if (isNull _asy_display) exitWith {};

        private _bjTimer = _asy_display displayCtrl 7705;
        private _bjText = _asy_display displayCtrl 7706;
        private _bjBetList = _asy_display displayCtrl 7707;
        private _bjBet = _asy_display displayCtrl 7708;
        private _bjBetBack = _asy_display displayCtrl 7720;
        private _bjTimeBack = _asy_display displayCtrl 7722;

        private _amount = _bjBetList lbValue (lbCurSel _bjBetList);
        if (_amount isEqualTo -1 || !(_amount in _betOptions)) exitWith {["You did not select an amount!", "basic"] spawn life_fnc_handleMessage;};

        if (_amount > 999999) exitWith {};
        if (_amount <= 0) exitWith {};
        if (_amount > life_cash) exitWith {["You do not have enough cash to bet this amount!", "basic"] spawn life_fnc_handleMessage;};
        if (!life_casino_bj_bet) exitWith {};
        life_casino_bj_bet = false;

        if ([] call life_fnc_checkIntegrity) exitWith {};

        life_cash = (round(life_cash - _amount)) max 0;
        life_ucashCacheC = ((life_cash / 2) + 5);

        [0] call life_fnc_ClupdatePartial;

        { _x ctrlShow false; } forEach [_bjTimer, _bjText, _bjBetList, _bjBet, _bjBetBack, _bjTimeBack];

        ["registerBet", [player, life_casino_bj_tableObject, _amount]] remoteExec ["TON_fnc_blackJackSRV", 2];

        life_casino_bj_noBet = 0;
        life_casino_track set [0, (life_casino_track select 0) + _amount];

        [format ["You placed a bet of $%1.", [_amount] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

        [["-CASINOBLACKJACK-", player, profileName, format ["put in a bet of %1", [_amount] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

        [] call _updateBottomBar;
    };

    case "dealCards": {
        // Player received data to shuffle the cards, lets animate them
        _data params [
            ["_playerCards", [], [[]]]
        ];

        if (!life_casino_playing) exitWith {};

        disableSerialization;

        private _asy_display = findDisplay 7700;
        if (isNull _asy_display) exitWith {};

        for "_i" from 1 to 2 do {
            private _round = _i;
            for "_j" from 1 to 6 do {
                private _seat = _j;

                private _cards = _playerCards select (_seat - 1);
                if (_cards isNotEqualTo []) then {
                    private _currentCard = _cards select (_round - 1);

                    private _cardCtrl = _asy_display ctrlCreate ["RscPicture", -1];
                    _cardCtrl ctrlSetPosition [1, 0.2, 0.05, 0.12];
                    _cardCtrl ctrlCommit 0;

                    if (_seat isEqualTo 6 && _round isEqualTo 2) then {
                        _cardCtrl ctrlSetText "images\casino\backside.paa";
                      } else {
                        _cardCtrl ctrlSetText ([_currentCard] call _getCardIcon);
                    };

                    private _cardPos = _cardPosArray select (_seat - 1);
                    private _movePos = (_round - 1) * 0.015;

                    _cardCtrl ctrlSetPosition [(_cardPos select 0) + _movePos, (_cardPos select 1) - _movePos, 0.05, 0.12];
                    _cardCtrl ctrlCommit _cardDealSpeed;

                    [_cardCtrl, _seat] call _addCtrlToArray;

                    uiSleep _cardDealSpeed;

                    if (_seat isEqualTo 6) then {
                        if (_round isEqualTo 1) then {
                            [[_cards select 0]] call _updateDealerCount;
                        };
                    } else {
                        if (_round isEqualTo 1) then {
                            [[_cards select 0], _seat] call _updateCardCount;
                        } else {
                            [_cards, _seat] call _updateCardCount;
                        };
                    };
                };
            };
        };
    };

    case "makeChoice": {
        _data params [
            ["_seatNumber", -1, [0]],
            ["_currentPlayer", objNull, [objNull]],
            ["_timer", 10, [0]],
            ["_canDouble", false, [false]]
        ];

        if (!life_casino_playing) exitWith {};

        if (_currentPlayer isEqualTo player) then {
            // Its this players turn, show options etc.
            disableSerialization;
            private _asy_display = findDisplay 7700;

            if (isNull _asy_display) exitWith {};

            private _bjHit = _asy_display displayCtrl 7701;
            private _bjStand = _asy_display displayCtrl 7702;
            private _bjDouble = _asy_display displayCtrl 7703;
            private _bjSplit = _asy_display displayCtrl 7704;
            private _bjTimer = _asy_display displayCtrl 7705;
            private _bjText = _asy_display displayCtrl 7706;
            private _bjChoiceBack = _asy_display displayCtrl 7721;

            _bjText ctrlSetStructuredText parseText "Make your decision!";

            life_casino_bj_choose = true;

            [_timer] spawn {
                params ["_timer"];

                private _counter = _timer;

                disableSerialization;

                private _asy_display = findDisplay 7700;
                if (isNull _asy_display) exitWith {};

                private _bjHit = _asy_display displayCtrl 7701;
                private _bjStand = _asy_display displayCtrl 7702;
                private _bjDouble = _asy_display displayCtrl 7703;
                private _bjSplit = _asy_display displayCtrl 7704;
                private _bjTimer = _asy_display displayCtrl 7705;
                private _bjText = _asy_display displayCtrl 7706;
                private _bjChoiceBack = _asy_display displayCtrl 7721;

                for "_i" from 0 to _timer do {
                    if (!life_casino_bj_choose) exitWith {};
                    _bjTimer ctrlSetStructuredText parseText format ["%1", _counter];
                    _counter = _counter - 1;
                    uiSleep 0.95;
                };

                if (life_casino_bj_choose) then {
                    life_casino_bj_choose = false;

                    { _x ctrlShow false; } forEach [_bjHit, _bjStand, _bjDouble, _bjSplit, _bjTimer, _bjText, _bjChoiceBack];
                };
            };

            if (_canDouble) then {
                _bjDouble ctrlEnable true;
            } else {
                _bjDouble ctrlEnable false;
            };

            { _x ctrlShow true; } forEach [_bjHit, _bjStand, _bjDouble, _bjSplit, _bjTimer, _bjText, _bjChoiceBack];
        } else {
            // Its NOT the players turn, mark the playing player etc.
        };
    };

    case "sendChoice": {
        _data params [
            ["_action", "", [""]]
        ];

        if (!life_casino_playing) exitWith {};
        if (!life_casino_bj_choose) exitWith {};
        if !(_action in ["hit", "stand", "double", "split"]) exitWith {};

        private _exit = false;
        if (_action isEqualTo "double") then {
            private _currentBet = (life_casino_bj_tableObject getVariable [format["ga_blackjack_p%1", life_casino_bj_seat], [player, 0]]) select 1;
            if (_currentBet <= 0) exitWith {_exit = true;};
            if (_currentBet >= 999999) exitWith {_exit = true;};
            if (_currentBet > life_cash) exitWith {_exit = true; ["You do not have enough money to double!", "basic"] spawn life_fnc_handleMessage;};

            if ([] call life_fnc_checkIntegrity) exitWith {};

            life_cash = (round(life_cash - _currentBet)) max 0;
            life_ucashCacheC = ((life_cash / 2) + 5);

            [0] call life_fnc_ClupdatePartial;

            [["-CASINOBLACKJACK-", player, profileName, format ["put in an extra bet of %1 (double down)", [_currentBet] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

            life_casino_track set [0, (life_casino_track select 0) + _currentBet];

            [] call _updateBottomBar;
        };

        if (_exit) exitWith {};

        life_casino_bj_choose = false;

        disableSerialization;
        private _asy_display = findDisplay 7700;

        if (isNull _asy_display) exitWith {};

        private _bjHit = _asy_display displayCtrl 7701;
        private _bjStand = _asy_display displayCtrl 7702;
        private _bjDouble = _asy_display displayCtrl 7703;
        private _bjSplit = _asy_display displayCtrl 7704;
        private _bjTimer = _asy_display displayCtrl 7705;
        private _bjText = _asy_display displayCtrl 7706;
        private _bjChoiceBack = _asy_display displayCtrl 7721;

        { _x ctrlShow false; } forEach [_bjHit, _bjStand, _bjDouble, _bjSplit, _bjTimer, _bjText, _bjChoiceBack];

        ["sendChoice", [player, life_casino_bj_tableNumber, _action]] remoteExec ["TON_fnc_blackJackSRV", 2];

        [format["You decided to %1.", _action], "basic"] spawn life_fnc_handleMessage;
    };

    case "bustPlayer": {
        _data params [
            ["_seatNumber", -1, [0]],
            ["_currentPlayer", objNull, [objNull]]

        ];

        if (!life_casino_playing) exitWith {};

        if (player isEqualTo _currentPlayer) then {
            ["You busted!", "basic"] spawn life_fnc_handleMessage;
        };
    };

    case "addCard": {
        // Add card to the correct player for everyone.
        _data params [
            ["_seatNumber", -1, [0]],
            ["_currentPlayer", objNull, [objNull]],
            ["_playerDeck", [], [[]]]
        ];

        if (!life_casino_playing) exitWith {};

        disableSerialization;
        private _asy_display = findDisplay 7700;

        if (isNull _asy_display) exitWith {};

        private _totalCurrentCards = (count _playerDeck) - 1;
        private _toAddCard = _playerDeck select ((count _playerDeck) - 1);

        private _cardCtrl = _asy_display ctrlCreate ["RscPicture", -1];
        _cardCtrl ctrlSetPosition [1, 0.2, 0.05, 0.12];
        _cardCtrl ctrlCommit 0;

        _cardCtrl ctrlSetText ([_toAddCard] call _getCardIcon);

        private _cardPos = _cardPosArray select (_seatNumber - 1);
        private _movePos = _totalCurrentCards * 0.015;

        [_cardCtrl, _seatNumber] call _addCtrlToArray;

        _cardCtrl ctrlSetPosition [(_cardPos select 0) + _movePos, (_cardPos select 1) - _movePos, 0.05, 0.12];
        _cardCtrl ctrlCommit _cardDealSpeed;

        uiSleep _cardDealSpeed;

        [_playerDeck, _seatNumber] call _updateCardCount;
    };

    case "addCardDealer": {
        // Add card to the correct player for everyone.
        _data params [
            ["_dealerDeck", [], [[]]]
        ];

        if (!life_casino_playing) exitWith {};

        disableSerialization;
        private _asy_display = findDisplay 7700;

        if (isNull _asy_display) exitWith {};

        // Show the hidden card,

        private _hiddenCardCtrl = (life_blackjack_ctrlCards select 5) select 1;
        private _hiddenCardCtrlPos = ctrlPosition _hiddenCardCtrl;
        private _hiddenCardCtrlPos2 = +_hiddenCardCtrlPos;

        _hiddenCardCtrlPos2 set [0, (_hiddenCardCtrlPos2 select 0) + 0.15];

        _hiddenCardCtrl ctrlSetPosition _hiddenCardCtrlPos2;
        _hiddenCardCtrl ctrlCommit 0.8;

        uiSleep 0.8;

        _hiddenCardCtrl ctrlSetText ([_dealerDeck select 1] call _getCardIcon);
        _hiddenCardCtrl ctrlSetPosition _hiddenCardCtrlPos;
        _hiddenCardCtrl ctrlCommit 0.8;

        uiSleep 0.8;

        [[_dealerDeck select 0, _dealerDeck select 1]] call _updateDealerCount;

        private _totalCurrentCards = 2;

        if ((count _dealerDeck) > 2) then {
            for "_i" from 2 to ((count _dealerDeck) - 1) do {
                private _card = _dealerDeck select _i;

                private _cardCtrl = _asy_display ctrlCreate ["RscPicture", -1];
                _cardCtrl ctrlSetPosition [1, 0.2, 0.05, 0.12];
                _cardCtrl ctrlCommit 0;

                _cardCtrl ctrlSetText ([_card] call _getCardIcon);

                private _cardPos = _cardPosArray select (6 - 1);
                private _movePos = _totalCurrentCards * 0.015;
                _totalCurrentCards = _totalCurrentCards + 1;

                _cardCtrl ctrlSetPosition [(_cardPos select 0) + _movePos, (_cardPos select 1) - _movePos, 0.05, 0.12];
                _cardCtrl ctrlCommit _cardDealSpeed;

                [_cardCtrl, 6] call _addCtrlToArray;

                uiSleep _cardDealSpeed;

                private _selectedCards = [];
                for "_i" from 0 to _totalCurrentCards do {
                    _selectedCards pushBack (_dealerDeck select _i);
                };

                [_selectedCards] call _updateDealerCount;
            };
        };
    };

    case "endGame": {
        _data params [
            ["_id", -1, [0]],
            ["_payout", 0, [0]],
            ["_loss", 0, [0]],
            ["_kickPlayer", false, [false]]
        ];

        if ([] call life_fnc_checkSender) exitWith {};
        if ([] call life_fnc_checkIntegrity) exitWith {};
        if (!life_casino_playing) exitWith {};

        uiSleep 0.1;

        switch (_id) do {
            case 1: {
                ["casinoloss", _loss] call life_fnc_statArrUpdate;
                ["Since you busted, you lost your bet.", "basic"] spawn life_fnc_handleMessage;
            };

            case 2: {
                ["casinogain", _payout] call life_fnc_statArrUpdate;
                [format ["You won $%1 since the dealer busted.", [_payout] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

                life_cash = (round(life_cash + _payout)) max 0;
                life_ucashCacheC = ((life_cash / 2) + 5);

                [["-CASINOBLACKJACK-", player, profileName, format ["received $%1 for winning.", [_payout] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
            };

            case 3: {
                ["casinogain", _payout] call life_fnc_statArrUpdate;
                [format ["You won $%1 with a blackjack!", [_payout] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

                life_cash = (round(life_cash + _payout)) max 0;
                life_ucashCacheC = ((life_cash / 2) + 5);

                [["-CASINOBLACKJACK-", player, profileName, format ["received $%1 for winning.", [_payout] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
            };

            case 4: {
                ["casinogain", _payout] call life_fnc_statArrUpdate;
                [format ["You won $%1!", [_payout] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

                life_cash = (round(life_cash + _payout)) max 0;
                life_ucashCacheC = ((life_cash / 2) + 5);

                [["-CASINOBLACKJACK-", player, profileName, format ["received $%1 for winning.", [_payout] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
            };

            case 5: {
                ["casinogain", _payout] call life_fnc_statArrUpdate;
                [format ["You received your orignal bet back of $%1", [_payout] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

                life_cash = (round(life_cash + _payout)) max 0;
                life_ucashCacheC = ((life_cash / 2) + 5);

                [["-CASINOBLACKJACK-", player, profileName, format ["received $%1 for winning.", [_payout] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
            };

            case 6: {
                ["casinogain", _payout] call life_fnc_statArrUpdate;
                [format ["You won $%1", [_payout] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

                life_cash = (round(life_cash + _payout)) max 0;
                life_ucashCacheC = ((life_cash / 2) + 5);

                [["-CASINOBLACKJACK-", player, profileName, format ["received $%1 for winning.", [_payout] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
            };

            case 7: {
                ["casinoloss", _loss] call life_fnc_statArrUpdate;
                ["You lost your bet.", "basic"] spawn life_fnc_handleMessage;
            };

            case 8: {
                ["casinoloss", _loss] call life_fnc_statArrUpdate;
                ["You lost for some reason.", "basic"] spawn life_fnc_handleMessage;
            };

            default {};
        };

        life_casino_track set [1, (life_casino_track select 1) + _payout];

        uiSleep 0.01;

        [0] call life_fnc_ClupdatePartial;

        {
            private _array = _x;

            {
                if (!isNull _x) then {
                    ctrlDelete _x;
                };
            } forEach _array;

        } forEach life_blackjack_ctrlCards;

        life_blackjack_ctrlCards = [[], [], [], [], [], []];

        [0] call _updateDealerCount;
        [] call _updatePlayerNames;
        [] call _updateBottomBar;

        disableSerialization;

        private _asy_display = findDisplay 7700;

        if (isNull _asy_display) exitWith {};

        private _bjHit = _asy_display displayCtrl 7701;
        private _bjStand = _asy_display displayCtrl 7702;
        private _bjDouble = _asy_display displayCtrl 7703;
        private _bjSplit = _asy_display displayCtrl 7704;
        private _bjTimer = _asy_display displayCtrl 7705;
        private _bjText = _asy_display displayCtrl 7706;
        private _bjExit =_asy_display displayCtrl 7709;

        _bjExit ctrlEnable true;

        { _x ctrlShow false; } forEach [_bjHit, _bjStand, _bjDouble, _bjSplit, _bjTimer, _bjText];

        if (_kickPlayer) exitWith {
            ["ban"] call life_fnc_casinoBan;
            ["exitGame"] call life_fnc_blackJack;
        };

        if (life_casino_closed) exitWith {
            ["exitGame"] call life_fnc_roulette;
            ["The Casino is now closed!", "basic"] spawn life_fnc_handleMessage;
        };
    };

    case "exitGame": {
        if (life_casino_bj_bet || life_casino_bj_choose) exitWith {};

        life_casino_bj_tableObject setVariable [format["ga_blackjack_p%1", life_casino_bj_seat], [objnull, 0], true];
        life_casino_playing = false;
        life_casino_bj_choose = false;
        life_casino_bj_tableObject = objNull;
        life_casino_bj_tableNumber = 0;
        life_casino_bj_seat = 0;
        life_casino_bj_bet = false;
        life_blackjack_ctrlCards = [[], [], [], [], [], []];

        closeDialog 0;

        life_casino_cam cameraEffect ["terminate","back"];
        camDestroy life_casino_cam;
        life_casino_cam = nil;

        if ((call life_adminLevel) < 2) then {
            [player, "blackjack", life_casino_track select 0, life_casino_track select 1] remoteExec ["TON_fnc_casinoTracker", 2];
        };

        life_casino_track = [0, 0];
    };
};