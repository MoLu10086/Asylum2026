// File: fn_loginBonusSRV.sqf
// Author: Mr. Slick
// Description:

params [
    ["_caseType", "", [""]],
    "_loginData"
];

switch (_caseType) do {

    // Spawned from fn_updateRequest only on civ
    case ("fetchPlayerData"): {

        _loginData params [
            ["_playerUID", "", [""]],
            ["_playerObj", objNull, [objNull]]
        ];

        if ((_playerUID isEqualTo "") || (isNull _playerObj)) exitWith {};

        // Create a row if we need to
        private _queryResult = [format ["SELECT playerUID FROM login_bonus WHERE playerUID='%1'", _playerUID], 2, true] call RDB_fnc_asyncCall;
        if (_queryResult isEqualTo []) then {
            [format ["INSERT INTO login_bonus (playerUID, started_date, last_online, previous_gift_opened) VALUES('%1', CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP(), SUBDATE(CURDATE(),1))", _playerUID], 1] call RDB_fnc_asyncCall;
        };

        ([format ["SELECT DATEDIFF(NOW(), last_online), DATEDIFF(NOW(), previous_gift_opened), DATEDIFF(NOW(), started_date) FROM login_bonus WHERE playerUID='%1'", _playerUID], 2] call RDB_fnc_asyncCall) params [
            ["_daysSinceLastOnline", 0],
            ["_daysSinceLastGift", 0],
            ["_consecutiveDays", 0]
        ];

        private _needsGift = (_daysSinceLastGift >= 1);
        private _wipeProgress = (_daysSinceLastOnline >= 2);

        if ((_wipeProgress) || (_consecutiveDays >= 101)) then {
            [format ["UPDATE login_bonus SET started_date=CURRENT_TIMESTAMP(), previous_gift_opened=SUBDATE(CURDATE(),1) WHERE playerUID='%1'", _playerUID], 1] call RDB_fnc_asyncCall;
            _consecutiveDays = 0;
        };

        [format ["UPDATE login_bonus SET last_online=CURRENT_TIMESTAMP() WHERE playerUID='%1'", _playerUID], 1] call RDB_fnc_asyncCall;

        ["life_loginBonusData", [_playerUID, _consecutiveDays, _needsGift, _wipeProgress]] remoteExecCall ["life_fnc_netSetVar", _playerObj];
    };

    // RE'd when a player opens a gift
    case ("updatePlayerData"): {

        _loginData params [
          ["_playerUID", "", [""]],
          ["_consecutiveDays", 0, [0]]
        ];

        private _query = if (_consecutiveDays isEqualTo 0) then {
            format ["UPDATE login_bonus SET last_online=CURRENT_TIMESTAMP(), started_date=CURRENT_TIMESTAMP(), previous_gift_opened=CURRENT_TIMESTAMP() WHERE playerUID='%1'", _playerUID]
        } else {
            format ["UPDATE login_bonus SET last_online=CURRENT_TIMESTAMP(), previous_gift_opened=CURRENT_TIMESTAMP() WHERE playerUID='%1'", _playerUID]
        };

        [_query, 1] call RDB_fnc_asyncCall;
    };

    // RE'd when a player's gift is a vehicle
    case ("giveCar"): {

        _loginData params [
          ["_playerUID", "", [""]],
          ["_playerObj", objNull, [objNull]],
          ["_classname", "", [""]]
        ];

        if ((_playerUID isEqualTo "") || (isNull _playerObj)) exitWith {};

        private _plate = round (random 999998);
        private _color = 0;
        private _alarm = 0;
        private _side = "civ";

        private _type = switch (true) do {
            case (_classname in ["C_Kart_01_Blu_F", "C_Kart_01_Fuel_F", "C_Kart_01_Red_F", "C_Kart_01_Vrana_F"]): {"Kart"};
            case (_classname isKindOf "Car"): {"Car"};
        	case (_classname isKindOf "Air"): {"Air"};
        	case (_classname isKindOf "Ship"): {"Ship"};
        };

        private _query = format ["INSERT INTO vehicles (side, classname, type, pid, alive, active, virt_inv, color, plate, phys_inv, mods) VALUES ('%1', '%2', '%3', '%4', '1', '%7', '""[[],0]""', '%5', '%6', '""[[],0]""', '""[%8]""')", _side, _classname, _type, _playerUID, _color, _plate, 0, _alarm];
        [_query, 1] spawn RDB_fnc_asyncCall;
    };
};
