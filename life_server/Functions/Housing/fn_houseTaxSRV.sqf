// File: fn_houseTaxSRV.sqf
// Author: WitZ
// Description: House tax stuff.
params [
    ["_caseType", "", [""]],
    ["_data", [], [[]]]
];

switch (_caseType) do {
	case ("initHouseTax"): {
	    _data params [
            ["_playerObject", objNull, [objNull]],
            ["_ownedHouses", [], [[]]]
        ];

        if (_ownedHouses isEqualTo []) exitWith {};

        waitUntil {uiSleep 2; SRV_HousesSetup};

        private _warningCount = 0;

        {
            private _houseObject = _x;
            private _houseID = _houseObject getVariable ["ga_houseID", -1];

            if (_houseID isNotEqualTo -1) then {
    			if (_houseObject in SRV_housesTaxChecked) then {
                    ([format ["SELECT taxPlaytime FROM %1 WHERE id='%2'", SRV_houseTable, _houseID], 2] call RDB_fnc_asyncCall) params [
                        ["_playtime", 0, [0]]
                    ];

                    private _houseData = _houseObject getVariable ["ga_house_tax", [false, false, 0, 0]];

                    _houseData set [2, _playtime];
                    _houseObject setVariable ["ga_house_tax", _houseData, true];
                } else {
                    ([format ["SELECT taxPlaytime, DATEDIFF(NOW(), taxLastPayed) FROM %1 WHERE id='%2'", SRV_houseTable, _houseID], 2] call RDB_fnc_asyncCall) params [
                        ["_playtime", 0, [0]],
                        ["_lastPayed", 0, [0]]
                    ];

                    if (_lastPayed < 0) then { _lastPayed = 0; };

                    // 1: Overdue (for locking out houses)
                    // 2: Can pay tax Overdue
                    // 3: Earned playtime while having the house
                    // 4: Last time payed diff

                    private _canPayTax = if (_lastPayed >= 5) then {true} else {false};
                    private _overdue = if (_lastPayed > 30) then {true} else {false};

                    if (_lastPayed >= 27) then {
                        _warningCount = _warningCount + 1;
                    };

                    _houseObject setVariable ["ga_house_tax", [_overdue, _canPayTax, _playtime, _lastPayed], true];

                    SRV_housesTaxChecked pushBack _houseObject;
                };
            };
        } forEach _ownedHouses;

        if (_warningCount > 0) then {
            ["houseTaxReminder", [_warningCount]] remoteExec ["life_fnc_manageHouseTax", _playerObject]
        };
	};

    case ("paySingleHouse"): {
        _data params [
            ["_playerObject", objNull, [objNull]],
            ["_houseObject", objNull, [objNull]],
            ["_houseID", -1, [0]]
        ];

        if (isNull _playerObject) exitWith {};
        if (remoteExecutedOwner isEqualTo 0) exitWith {};
        if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

        private _uid = getPlayerUID _playerObject;
        if (_uid isEqualTo "") exitWith {};

        if (isNull _houseObject) exitWith {};
        if (_houseID isEqualTo -1) exitWith {};

        _query = format ["UPDATE %1 SET taxLastPayed = NOW(), taxPlaytime = 0 WHERE id = '%2' AND pid='%3'", SRV_houseTable, _houseID, _uid];
        [_query, 1] call RDB_fnc_asyncCall;

        _houseObject setVariable ["ga_house_tax", [false, false, 0, 0], true];

        [["life_houseTxn",false],"life_fnc_netSetVar",remoteExecutedOwner,false] spawn life_fnc_MP;

        ["You have successfully paid your taxes for your house!", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
    };

    case ("payAllHouses"): {
        _data params [
            ["_playerObject", objNull, [objNull]],
            ["_houses", [], [[]]]
        ];

        if (isNull _playerObject) exitWith {};
        if (remoteExecutedOwner isEqualTo 0) exitWith {};
        if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

        private _uid = getPlayerUID _playerObject;
        if (_uid isEqualTo "") exitWith {};

        if (_houses isEqualTo []) exitWith {};

        {
            if (_forEachIndex > 5) exitWith {}; // Safety

            _x params ["_houseObject", "_houseID"];

            if (_houseID isNotEqualTo -1) then {
                _query = format ["UPDATE %1 SET taxLastPayed = NOW(), taxPlaytime = 0 WHERE id = '%2' AND pid='%3'", SRV_houseTable, _houseID, _uid];
                [_query, 1] call RDB_fnc_asyncCall;

                _houseObject setVariable ["ga_house_tax", [false, false, 0, 0], true];

                uiSleep 0.1;
            };
        } forEach _houses;

        [["life_houseTxn",false],"life_fnc_netSetVar",remoteExecutedOwner,false] spawn life_fnc_MP;

        [format ["You have successfully paid taxes for %1 house(s)!", count _houses], "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
    };

    case ("updateHouseTime"): {
        _data params [
            ["_playerObject", objNull, [objNull]]
        ];

        if (isNull _playerObject) exitWith {};
        if (remoteExecutedOwner isEqualTo 0) exitWith {};
        if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

        private _uid = getPlayerUID _playerObject;
        if (_uid isEqualTo "") exitWith {};

        _query = format ["UPDATE %1 SET taxPlaytime = taxPlaytime + 10 WHERE pid='%2' AND owned='1'", SRV_houseTable, _uid];
        [_query, 1] call RDB_fnc_asyncCall;

    };

	default {};
};