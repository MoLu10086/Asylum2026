// File: fn_blackJackSRV.sqf
// Author: WitZ
// Description: Black jack server
params [
    ["_caseType", "", [""]],
    ["_data", [], [[]]]
];

private _blackJackThread = {
    params [
        ["_table", objNull, [objNull]],
        ["_tableNumber", -1, [0]]
    ];

    if (isNull _table || _tableNumber isEqualTo -1) exitWith {};

    diag_log format ["BLACKJACK [%1] >> Table started!", _tableNumber];

    private _betTime = 10;
    private _handTime = 10;
    private _cardDealSpeed = 0.5;
    private _waitForPlayersTime = 8;

    // Create deck
    private _selectDeck = [];

    { _selectDeck pushBack (_x select 0); } forEach SRV_blackJackCardArray;

    private _createDeck = [];
    for "_i" from 1 to 6 do { _createDeck = _createDeck + _selectDeck; };

    // Functions
    private _shuffleCards = {
        params ["_cards"];

        private _newCards = +_cards;

        private _return = [];
        private _cnt = count _newCards;

        for "_i" from 1 to _cnt do 
        {
            _return pushBack (_newCards deleteAt floor random (_cnt + 1 - _i));
        };

        _return;
    };

    private _checkIfPlayers = {
        params ["_table"];

        private _return = false;

        for "_i" from 1 to 5 do {
            private _object = (_table getVariable [format["ga_blackjack_p%1", _i], [objNull]]) select 0;

            if (!isNull _object) exitWith {_return = true;};
        };

        _return;
    };

    private _getPlayers = {
        params [
            ["_table", objNull, [objNull]], 
            ["_getAll", false, [false]]
        ];

        private _return = [];

        for "_i" from 1 to 5 do {
            private _dataArray = _table getVariable [format["ga_blackjack_p%1", _i], [objNull, 0]];

            if (!isNull (_dataArray select 0) && {(_dataArray select 1) > 0 || _getAll}) then {_return pushBack (_dataArray select 0)};
        };

        _return;
    };

    private _getSeats = {
        params ["_table"];

        private _return = [];

        for "_i" from 1 to 5 do {
            private _dataArray = _table getVariable [format["ga_blackjack_p%1", _i], [objNull, 0]];
            if (!isNull (_dataArray select 0) && {(_dataArray select 1) > 0}) then {_return pushBack _i};

            //private _object = (_table getVariable [format["ga_blackjack_p%1", _i], [objNull]]) select 0;
            //if (!isNull _object && ) then {_return pushBack _i};
        };

        _return;
    };

    private _getPlayerBets = {
        params ["_table"];

        private _return = [];

        for "_i" from 1 to 5 do {
            private _objectVars = _table getVariable [format["ga_blackjack_p%1", _i], [objNull, 0]];

            if (!isNull (_objectVars select 0) && (_objectVars select 1) > 0) then {
                _return pushBack (_objectVars select 1);
            } else {
                _return pushBack 0;
            };
        };

        _return;
    };

    private _getCardTotal = {
        params ["_playerCards"];

        private _totalCardCount = 0;
        private _aceCount = 0;

        {
            private _card = _x;
            private _cardIndex = SRV_blackJackCardArray findIf {(_x select 0) isEqualTo _card};
            if (_cardIndex != -1) then {
                private _cardValue = (SRV_blackJackCardArray select _cardIndex) select 1;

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

    private _clearBets = {
        params ["_table"];

        for "_i" from 1 to 5 do {
            private _dataArray = _table getVariable [format["ga_blackjack_p%1", _i], [objNull]];
            _dataArray set [1, 0];
            _table setVariable [format["ga_blackjack_p%1", _i], _dataArray]
        };
    };

    // Get player choice for a table.
    private _getPlayerAction = {
        params ["_tableNumber"];

        private _return = switch (_tableNumber) do {
            case 1: {life_blackJackTableAction_1 select 1};
            case 2: {life_blackJackTableAction_2 select 1};
            case 3: {life_blackJackTableAction_3 select 1};
            case 4: {life_blackJackTableAction_4 select 1};
            default {""};
        };

        _return;
    };

    private _setPlayerAction = {
        params ["_tableNumber", "_playerObject"];

        switch (_tableNumber) do {
            case 1: {life_blackJackTableAction_1 = [_playerObject, ""];};
            case 2: {life_blackJackTableAction_2 = [_playerObject, ""];};
            case 3: {life_blackJackTableAction_3 = [_playerObject, ""];};
            case 4: {life_blackJackTableAction_4 = [_playerObject, ""];};
            default {};
        };
    };

    // Reset place choice for a table
    private _resetPlayerAction = {
        params ["_tableNumber"];

        switch (_tableNumber) do {
            case 1: {life_blackJackTableAction_1 = [objNull, ""];};
            case 2: {life_blackJackTableAction_2 = [objNull, ""];};
            case 3: {life_blackJackTableAction_3 = [objNull, ""];};
            case 4: {life_blackJackTableAction_4 = [objNull, ""];};
            default {};
        };
    };

    // Init the table
    _table setVariable ["ga_blackjack_data", [_tableNumber, false], true];

    for "_i" from 1 to 5 do {
        _table setVariable [format["ga_blackjack_p%1", _i], [objNull, 0], true];
    };

    private _cardDeck = [_createDeck] call _shuffleCards;

    while {true} do {
        // Opened
        if (true) then {
            _table setVariable ["ga_blackjack_data", [_tableNumber, true], true];

            //if ((count _cardDeck) <= 80) then {_cardDeck = [_createDeck] call _shuffleCards;};
            _cardDeck = [_createDeck] call _shuffleCards;

            while {true} do {
                waitUntil {uiSleep 3; [_table] call _checkIfPlayers && !life_casino_closed};

                uiSleep _waitForPlayersTime;

                if ([_table] call _checkIfPlayers) exitWith {};
            };

            // Close the table
            _table setVariable ["ga_blackjack_data", [_tableNumber, false], true];


            uiSleep 1;

            // Start the betting stage
            private _players = [_table, true] call _getPlayers;

            ["startBet", [_betTime]] remoteExec ["life_fnc_blackJack", _players];

            private _waitTime = serverTime + _betTime;
            waitUntil {uiSleep 1; serverTime > (_waitTime + 1.5)};

            private _getBets = [_table] call _getPlayerBets;

            private _betPlaced = false;
            {
                if (_x > 0) exitWith {_betPlaced = true;};
            } forEach _getBets;

            if (!_betPlaced) exitWith {};

            private _takenSeats = [_table] call _getSeats;
            _takenSeats pushBack 6;
            private _players = [_table] call _getPlayers;

            // Give out the cards
            private _playerCards = [[], [], [], [], [], []];
            private _countWaitTime = 1;

            // BJ Chance
            private _houseBJ = false;
            private _househighCard = false;

            //if ((random 100) < 10) then {_houseBJ = true;};

            // if (!_houseBJ) then {
            //     if ((random 100) < 30) then {_househighCard = true;};
            // };

            private _allTen = SRV_blackJackCardArray select {(_x select 1) isEqualTo 10};
            private _allTenArray = _allTen apply {_x select 0};

            private _allAce = SRV_blackJackCardArray select {(_x select 1) isEqualTo 1};
            private _allAceArray = _allAce apply {_x select 0};

            private _bjArray = if ((random 10) > 5) then {[_allTenArray, _allAceArray]} else {[_allAceArray, _allTenArray]};

            for "_j" from 1 to 2 do {
                for "_i" from 1 to 6 do {
                    private _selectCards = _playerCards select (_i - 1);

                    if (_i in _takenSeats) then {

                        if (_i isEqualTo 6 && {_houseBJ}) then {
                            private _card = "";
                            private _attempts = 0; 

                            while {true} do {
                                private _cardToFind = selectRandom (_bjArray select (_j - 1));
                                private _cardIndex = _cardDeck findIf {_x isEqualTo _cardToFind};

                                if (_cardIndex != -1) then {
                                    _card = _cardDeck select _cardIndex;
                                    _selectCards pushBack _card;
                                    _cardDeck deleteAt _cardIndex;
                                };

                                if (_card != "") exitWith {};
                                if (_attempts > 20) exitWith {};

                                _attempts = _attempts + 1;
                            };

                            if (_card isEqualTo "") then {
                                private _card = _cardDeck select 0;
                                _selectCards pushBack _card;
                                _cardDeck deleteAt 0;

                                _houseBJ = false;
                            };
                        } else {
                            if (_i isEqualTo 6 && {_j isEqualTo 1 && _househighCard}) then {
                                private _card = "";
                                private _attempts = 0;

                                while {true} do {
                                    private _cardToFind = selectRandom (_allTenArray + _allAceArray);
                                    private _cardIndex = _cardDeck findIf {_x isEqualTo _cardToFind};

                                    if (_cardIndex != -1) then {
                                        _card = _cardDeck select _cardIndex;
                                        _selectCards pushBack _card;
                                        _cardDeck deleteAt _cardIndex;
                                    };

                                    if (_card != "") exitWith {};
                                    if (_attempts > 20) exitWith {};

                                    _attempts = _attempts + 1;
                                };

                                if (_card isEqualTo "") then {
                                    private _card = _cardDeck select 0;
                                    _selectCards pushBack _card;
                                    _cardDeck deleteAt 0;

                                    _househighCard = false;
                                };
                            } else {
                                // Normal way
                                private _card = _cardDeck select 0;
                                _selectCards pushBack _card;
                                _cardDeck deleteAt 0;
                            };
                        };

                        _countWaitTime = _countWaitTime + _cardDealSpeed + 0.05;
                    };

                    _playerCards set [_i - 1, _selectCards];
                };
            };

            //diag_log format[">>> BJ >>> houseBJ: %1 | Highcard: %2", _houseBJ, _househighCard];

            // Send it to every player to show animation.
            ["dealCards", [_playerCards]] remoteExec ["life_fnc_blackJack", _players];

            _waitTime = serverTime + _countWaitTime;
            waitUntil {uiSleep 1; serverTime > _waitTime};

            // Start the player choices
            // Loop thru all seats, check if seat is used...
            {
                private _seatNumber = _x;

                if (_seatNumber in _takenSeats) then {
                    // There is a player!
                    private _playerObject = _table getVariable [format["ga_blackjack_p%1", _seatNumber], [objNull]] select 0;

                    if (!isNull _playerObject) then {
                        while {true} do {
                            // Get current player card hand.
                            private _selectCards = _playerCards select (_seatNumber - 1);
                            private _canDouble = ((count _selectCards) <= 2);

                            private _isBlackJack = ([_selectCards] call _getCardTotal) isEqualTo 21;
                            if (_isBlackJack) exitWith {};

                            [_tableNumber, _playerObject] call _setPlayerAction;

                            _players = [_table] call _getPlayers;
                            ["makeChoice", [_seatNumber, _playerObject, 10, _canDouble]] remoteExec ["life_fnc_blackJack", _players];

                            _waitTime = serverTime + 11.5;
                            waitUntil {uiSleep 1; serverTime > _waitTime || ([_tableNumber] call _getPlayerAction) != ""};

                            private _playerAction = [_tableNumber] call _getPlayerAction;
                            if (_playerAction isEqualTo "") exitWith {};

                            private _nextTurn = false;

                            switch (_playerAction) do {
                                case "hit": {
                                    // Give the player a new card. Loop
                                    private _card = _cardDeck select 0;
                                    _selectCards pushBack _card;
                                    _cardDeck deleteAt 0;

                                    _playerCards set [_seatNumber - 1, _selectCards];

                                    _players = [_table] call _getPlayers;
                                    ["addCard", [_seatNumber, _playerObject, _selectCards]] remoteExec ["life_fnc_blackJack", _players];

                                    uiSleep (_cardDealSpeed + 1);
                                };

                                case "stand": {
                                    // Do nothing. Continue
                                    _nextTurn = true;
                                };

                                case "double": {
                                    // Double bet and give only one card. Continue
                                    private _card = _cardDeck select 0;
                                    _selectCards pushBack _card;
                                    _cardDeck deleteAt 0;

                                    _playerCards set [_seatNumber - 1, _selectCards];

                                    // Doubl bet
                                    private _currentBet = _getBets select (_seatNumber - 1);
                                    _getBets set [_seatNumber - 1, _currentBet * 2];

                                    _players = [_table] call _getPlayers;
                                    ["addCard", [_seatNumber, _playerObject, _selectCards]] remoteExec ["life_fnc_blackJack", _players];

                                    uiSleep (_cardDealSpeed + 1);

                                    _nextTurn = true;
                                };

                                case "split": {
                                    // Complicated
                                    _nextTurn = true;
                                };

                                case "": {
                                    // No choice was given or was toooo late = stand. Continue
                                    _nextTurn = true;
                                };

                                default {_nextTurn = true;};
                            };

                            // reset the choice.
                            [_tableNumber] call _resetPlayerAction;

                            private _totalCardCount = [_selectCards] call _getCardTotal;

                            if (_totalCardCount > 21) exitWith {
                                // Busted!
                                _players = [_table] call _getPlayers;
                                ["bustPlayer", [_seatNumber, _playerObject]] remoteExec ["life_fnc_blackJack", _players];
                            };

                            if (_totalCardCount isEqualTo 21) exitWith {
                                 // Blackjack!
                                //_players = [_table] call _getPlayers;
                                //["blackJackPlayer", [_seatNumber, _playerObject]] remoteExec ["life_fnc_blackJack", _players];
                            };

                            if (_nextTurn) exitWith {};
                        };
                    };
                };
            } forEach [1,2,3,4,5];

            // rotate card

            // keep drawing cards if <= 16

            private _selectCardsDealer = _playerCards select 5; // dealer

            while {true} do {
                private _totalCardCount = [_selectCardsDealer] call _getCardTotal;

                if (_totalCardCount > 16) exitWith {}; // must draw <= 16

                private _card = _cardDeck select 0;
                _selectCardsDealer pushBack _card;
                _cardDeck deleteAt 0;

                _playerCards set [5, _selectCardsDealer];

                uiSleep 0.05;
            };

            ["addCardDealer", [_selectCardsDealer]] remoteExec ["life_fnc_blackJack", _players];

            _waitTime = serverTime + (count _selectCardsDealer) + 2;
            waitUntil {uiSleep 1; serverTime > _waitTime};

            uiSleep 2;

            // Payouts
            private _dealerCount = [_selectCardsDealer] call _getCardTotal;

            {
                 private _seatNumber = _x;

                if (_seatNumber in _takenSeats) then {
                    private _playerObject = _table getVariable [format["ga_blackjack_p%1", _seatNumber], [objNull]] select 0;
                    private _playerBet = _getBets select (_seatNumber - 1);

                    if (!isNull _playerObject && _playerBet > 0) then {
                        private _playerUID = getPlayerUID _playerObject;
                        private _playerCount = [_playerCards select (_seatNumber - 1)] call _getCardTotal;
                        private _playertotalCards = count (_playerCards select (_seatNumber - 1));

                        private _kickPlayer = ["check", _playerUID] call TON_fnc_casinoEarnings;

                        if (_playerCount > 21) exitWith {
                            // Player Busted
                            ["endGame", [1, 0, _playerBet, _kickPlayer]] remoteExec ["life_fnc_blackJack", _playerObject];

                            ["remove", _playerUID, _playerBet] call TON_fnc_casinoEarnings;
                        };

                        if (_dealerCount > 21 && _playerCount > 0 && _playerCount isNotEqualTo 21) exitWith {
                            // Dealer Busted, player has no bj. Player wins.
                            ["endGame", [2, _playerBet * 2, 0, _kickPlayer]] remoteExec ["life_fnc_blackJack", _playerObject];

                            ["add", _playerUID, _playerBet * 2] call TON_fnc_casinoEarnings;
                        };

                        if (_playerCount isEqualTo 21 && _dealerCount isNotEqualTo 21) exitWith {
                            // Player has Black jack
                            if (_playertotalCards isEqualTo 2) then {
                                ["endGame", [3, _playerBet * 2.5, 0, _kickPlayer]] remoteExec ["life_fnc_blackJack", _playerObject];
                                ["add", _playerUID, _playerBet * 2.5] call TON_fnc_casinoEarnings;
                            } else {
                                ["endGame", [4, _playerBet * 2, 0, _kickPlayer]] remoteExec ["life_fnc_blackJack", _playerObject];
                                ["add", _playerUID, _playerBet * 2] call TON_fnc_casinoEarnings;
                            };
                        };

                        if (_playerCount isEqualTo _dealerCount) exitWith {
                            // Even, return money.
                            ["endGame", [5, _playerBet, 0, _kickPlayer]] remoteExec ["life_fnc_blackJack", _playerObject];

                            //["add", _playerUID, _playerBet] call TON_fnc_casinoEarnings;
                        };

                        if (_playerCount > _dealerCount) exitWith {
                            // Higher then dealer, player wins.
                            ["endGame", [6, _playerBet * 2, 0, _kickPlayer]] remoteExec ["life_fnc_blackJack", _playerObject];

                            ["add", _playerUID, _playerBet * 2] call TON_fnc_casinoEarnings;
                        };

                        if (_playerCount < _dealerCount && _playerCount > 0) exitWith {
                            // Dealer has higher, player loses.
                            ["endGame", [7, 0, _playerBet, _kickPlayer]] remoteExec ["life_fnc_blackJack", _playerObject];

                            ["remove", _playerUID, _playerBet] call TON_fnc_casinoEarnings;
                        };

                        ["endGame", [8, 0, _playerBet, _kickPlayer]] remoteExec ["life_fnc_blackJack", _playerObject];
                    };
                };
            } forEach [1,2,3,4,5];

            // Clear all bets
            [_table] call _clearBets;

        };
    };
};

switch (_caseType) do {
    case "init": {
        // Table 1 - temp
        // private _table = createVehicle ["Land_BriefingRoomDesk_01_F",  [14715.3,16264.2,0.00143814], [], 0, "NONE"];
        // _table allowDamage false;
        // _table enableSimulationGlobal false;
        // _table setVectorUp [0,0,1];
        // _table setObjectTextureGlobal [0, 'images\casino\casinoBlackjack11.jpg'];
        
        // life_blackJackTable_1 = _table;
        // publicVariable "life_blackJackTable_1";

        // // Table 1 - temp
        // private _table2 = createVehicle ["Land_BriefingRoomDesk_01_F",  [14720.3,16264.2,0.00143814], [], 0, "NONE"];
        // _table2 allowDamage false;
        // _table2 enableSimulationGlobal false;
        // _table2 setVectorUp [0,0,1];
        // _table2 setObjectTextureGlobal [0, 'images\casino\casinoBlackjack11.jpg'];
        
        // life_blackJackTable_2 = _table2;
        // publicVariable "life_blackJackTable_2";

        // Used for player decision
        life_blackJackTableAction_1 = [objNull, ""];
        life_blackJackTableAction_2 = [objNull, ""];
        life_blackJackTableAction_3 = [objNull, ""];
        life_blackJackTableAction_4 = [objNull, ""];

        SRV_blackJackCardArray = [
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

        // Start table thread IDX1: Table Object; IDX2: Table number
        [life_blackJackTable_1, 1] spawn _blackJackThread;
        [life_blackJackTable_2, 2] spawn _blackJackThread;
        [life_blackJackTable_3, 3] spawn _blackJackThread;
        [life_blackJackTable_4, 4] spawn _blackJackThread;
    };

    case "registerBet": {
        // Deal the cards.
        _data params [
            ["_playerObject", objNull, [objNull]],
            ["_tableObject", objNull, [objNull]],
            ["_betAmount", 0, [0]]
        ];

        if (isNull _playerObject || isNull _tableObject || _betAmount <= 0 || _betAmount > 999999) exitWith {};
        if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

        private _playerSeat = -1;

        for "_i" from 1 to 5 do {
            private _object = _tableObject getVariable [format["ga_blackjack_p%1", _i], [objNull]] select 0;

            if (!isNull _object && {_playerObject isEqualTo _object}) exitWith {_playerSeat = _i;};
        };

        if (_playerSeat isEqualTo -1) exitWith {};

        private _dataArray = _tableObject getVariable [format["ga_blackjack_p%1", _playerSeat], [objNull, 0]];
        _dataArray set [1, _betAmount];

        _tableObject setVariable [format["ga_blackjack_p%1", _playerSeat], _dataArray, true];
    };

    case "sendChoice": {
        _data params [
            ["_playerObject", objNull, [objNull]],
            ["_tableNumber", -1, [0]],
            ["_action", "", [""]]
        ];

        if (isNull _playerObject || _tableNumber isEqualTo -1 || _action isEqualTo "") exitWith {};
        if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

        if !(_action in ["hit", "stand", "double", "split"]) exitWith {};

        //TABLES
        switch (_tableNumber) do {
            case 1: {
                if ((life_blackJackTableAction_1 select 0) isNotEqualTo _playerObject) exitWith {};

                life_blackJackTableAction_1 = [life_blackJackTableAction_1 select 0, _action]; 
            };

            case 2: {
                if ((life_blackJackTableAction_2 select 0) isNotEqualTo _playerObject) exitWith {};

                life_blackJackTableAction_2 = [life_blackJackTableAction_2 select 0, _action]; 
            };

            case 3: {
                if ((life_blackJackTableAction_3 select 0) isNotEqualTo _playerObject) exitWith {};

                life_blackJackTableAction_3 = [life_blackJackTableAction_3 select 0, _action]; 
            };

            case 4: {
                if ((life_blackJackTableAction_4 select 0) isNotEqualTo _playerObject) exitWith {};

                life_blackJackTableAction_4 = [life_blackJackTableAction_4 select 0, _action]; 
            };
        };
    };
};