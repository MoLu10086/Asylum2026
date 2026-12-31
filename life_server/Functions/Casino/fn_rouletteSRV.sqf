// File: fn_rouletteSRV.sqf
// Author: WitZ
// Description: Black jack server
params [
    ["_caseType", "", [""]],
    ["_data", [], [[]]]
];

switch (_caseType) do {
    case "init": {
        [] spawn {
            private _table = life_rouletteTable;

            private _betTime = 15;

            SRV_rouletteBets = createHashMap;

            private _getPlayers = {
                private _allRoulettePlayers = allPlayers select {_x distance life_rouletteTable < 8 && {_x getVariable ["ga_roulette", false]}};

                _allRoulettePlayers;
            };

            // Random select an item each time
            private _selectRandomColor = ["RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "GREEN"];
            //private _selectRandomColor = ["RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "RED", "BLACK", "GREEN"];
            // for testing private _selectRandomColor = ["RED", "BLACK", "GREEN"];
            //_selectRandomColor = ["RED", "BLACK", "GREEN"];

            // Default position of the colors.
            private _rouletteDefaultPos = ["RED", "BLACK", "RED", "BLACK", "GREEN", "RED", "BLACK", "RED", "BLACK"];
            // Current position of the colors.
            private _rouletteItemPos = +_rouletteDefaultPos;

            private _redPositions = [];
            private _greenPositions = [];
            private _blackPositions = [];

            {
                switch (_x) do {
                    case "RED": {_redPositions pushBack _forEachIndex;};
                    case "GREEN": {_greenPositions pushBack _forEachIndex;};
                    case "BLACK": {_blackPositions pushBack _forEachIndex;};
                    default {};
                };
            } forEach _rouletteDefaultPos;

            _table setVariable ["ga_roulette_data", [_rouletteItemPos], true];

            while {true} do {
                waitUntil {uiSleep 3; ([] call _getPlayers) isNotEqualTo [] && !life_casino_closed};

                private _players = [] call _getPlayers;
                ["startBet", [_betTime]] remoteExec ["life_fnc_roulette", _players];

                private _waitTime = serverTime + _betTime;
                waitUntil {uiSleep 1; serverTime > (_waitTime + 1.5)};

                private _getBets = +SRV_rouletteBets;

                if ((count _getBets) isNotEqualTo 0) then {
                    // Decide winning color with simple math

                    private _selectColor = selectRandom _selectRandomColor;
                    private _colorDefaultPositions = call {
                        if (_selectColor isEqualTo "RED") exitWith {_redPositions};
                        if (_selectColor isEqualTo "GREEN") exitWith {_greenPositions};
                        if (_selectColor isEqualTo "BLACK") exitWith {_blackPositions};
                        if (true) exitWith {_greenPositions};
                    };

                    private _selectRandomColorIndex = selectRandom _colorDefaultPositions;

                    // Move the array to its default positions depending on the previous spin.
                    private _spinToNewRound = 0;
                    private _newRoundDeck = [];
                    private _greenPositon = _rouletteItemPos findIf {_x isEqualTo "GREEN"};

                    if (_greenPositon isEqualTo -1) then {_greenPositon = 0;};

                    if (_greenPositon != 4) then {
                         _newRoundDeck = +_rouletteItemPos;

                        if  (_greenPositon < 4) then {
                            _spinToNewRound = 9 - (4 - _greenPositon);

                            for "_i" from (4 + (_greenPositon + 1)) to 8 do {
                                _newRoundDeck deleteAt ((count _newRoundDeck) - 1);
                            };
                        };

                        if  (_greenPositon > 4) then {
                            _spinToNewRound = (_greenPositon - 4);

                            for "_i" from (_greenPositon - 4) to 8 do {
                                _newRoundDeck deleteAt ((count _newRoundDeck) - 1);
                            };
                        };
                    } else {
                        _spinToNewRound = 9;
                        _newRoundDeck = +_rouletteDefaultPos;
                    };

                    // Add extra rounds to spin for a bit.
                    private _fullRouletteSpins = selectRandom [3,4];

                    private _selectedColorPosition = _selectRandomColorIndex + 1;


                    // Spin till the right item in that round
                    private _spinToWinningColor = 0;
                    if (_selectedColorPosition != 5) then {
                        if (_selectedColorPosition < 5) then {
                            _spinToWinningColor = (5 - _selectedColorPosition) * -1;
                        } else {
                            _spinToWinningColor = _selectedColorPosition - 5;
                        };
                    };

                    private _toAddExtraColor = [_rouletteItemPos select 8];
                    // Predict how the roulette will look like.
                    _rouletteItemPos = +_rouletteDefaultPos;

                    if (_selectRandomColorIndex != 4) then {
                        private _moveArrayCount = 1;

                        if (_selectRandomColorIndex < 4) then {
                            _moveArrayCount = 9 - (4 - _selectRandomColorIndex);
                        } else {
                            _moveArrayCount = _selectRandomColorIndex - 4;
                        };

                        for "_i" from 1 to _moveArrayCount do {
                            private _getItemColor = _rouletteItemPos select 0;

                            _rouletteItemPos pushBack _getItemColor;
                            _rouletteItemPos deleteAt 0;
                        };
                    };

                    // Calculate total spins
                    private _totalItemSpins = _spinToNewRound + (9 * _fullRouletteSpins) + _spinToWinningColor; // + -2

                    // Build the roulette
                    private _buildArray = _toAddExtraColor + _newRoundDeck;

                    for "_i" from 1 to _fullRouletteSpins do {
                        _buildArray = _buildArray + _rouletteDefaultPos;
                    };

                    _buildArray = _buildArray + _rouletteDefaultPos + _rouletteDefaultPos;

                    //_selectColor

                    ["startSpin", [_totalItemSpins, _buildArray, _selectColor]] remoteExec ["life_fnc_roulette", _players];

                    _waitTime = serverTime + 15;
                    waitUntil {uiSleep 1; serverTime > _waitTime};

                    // Update the table with the current set of colors.
                    _table setVariable ["ga_roulette_data", [_rouletteItemPos], true];

                    // Payouts

                    {
                        private _playerObject = _y select 3;

                        if (!isNull _playerObject) then {
                            private _playerUID = getPlayerUID _playerObject;

                            private _betIndex = call {
                                if (_selectColor isEqualTo "RED") exitWith {0};
                                if (_selectColor isEqualTo "GREEN") exitWith {1};
                                if (_selectColor isEqualTo "BLACK") exitWith {2};
                                if (true) exitWith {-1};
                            };

                            if (_betIndex isEqualTo -1) exitWith {};

                            private _betAmount = _y select _betIndex;
                            private _kickPlayer = ["check", _playerUID] call TON_fnc_casinoEarnings;
                            private _totalLoss = (_y select 0) + (_y select 1) + (_y select 2); 

                            if (_betAmount <= 0) then {
                                ["payout", [0, 0, _totalLoss, _kickPlayer]] remoteExec ["life_fnc_roulette", _playerObject];

                                ["remove", _playerUID, _totalLoss] call TON_fnc_casinoEarnings;
                            } else {
                                if (_betAmount > 999999) exitWith {};

                                private _multiplier = call {
                                    if (_selectColor isEqualTo "RED") exitWith {2};
                                    if (_selectColor isEqualTo "GREEN") exitWith {10};
                                    if (_selectColor isEqualTo "BLACK") exitWith {2};
                                    if (true) exitWith {1};
                                };

                                _totalLoss = _totalLoss - _betAmount;
                                ["remove", _playerUID, _totalLoss] call TON_fnc_casinoEarnings;

                                _betAmount = _betAmount * _multiplier;
                                ["add", _playerUID, _betAmount] call TON_fnc_casinoEarnings;
                                ["payout", [1, _betAmount, _totalLoss, _kickPlayer]] remoteExec ["life_fnc_roulette", _playerObject];
                            };
                            
                        };
                    } forEach _getBets;
                    
                    // reset bets
                    SRV_rouletteBets = createHashMap;
                };

                uiSleep 5;
            };
        };
    };

    case "registerBet": {
         _data params [
            ["_playerObject", objNull, [objNull]],
            ["_type", -1, [0]],
            ["_betAmount", 0, [0]]
        ];

        if (isNull _playerObject || _type isEqualTo -1 || _betAmount <= 0 || _betAmount > 999999) exitWith {};
        if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

        private _playerUID = getPlayerUID _playerObject;

        private _getbetPlayer = SRV_rouletteBets getOrDefault [_playerUID, [0, 0, 0, objNull]];
        _getbetPlayer set [_type, (_getbetPlayer select _type) + _betAmount];
        _getbetPlayer set [3, _playerObject];

        SRV_rouletteBets set [_playerUID, _getbetPlayer];
    };
};