// File: fn_ignBombSRV.sqf

if !(params [
    ["_vehicle", objNull, [objNull]],
    ["_playerName", "", [""]],
    ["_playerID", "", [""]],
    ["_player", objNull, [objNull]]
]) exitWith {};

if ([_player, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if (_player distance2D _vehicle > 25) exitWith {
    [_player, [153, getText(configFile >> "CfgVehicles" >> typeOf _vehicle >> "displayName"), typeOf _vehicle, (_player distance2d _vehicle)]] spawn TON_fnc_wacServer;
};

_vehicle setVariable ["ga_ignBomb", [_playerName, _playerID, _player]];

_vehicle addEventHandler ["Engine", {
    params ["_vehicle", "_engineState"];

    if (_engineState) then {
        (_vehicle getVariable ["ga_ignBomb", []]) params [
            ["_playerName", "", [""]],
            ["_playerUID", "", [""]],
            ["_playerObj", objNull, [objNull]]
        ];

        if !(isNull _playerObj) then {
            ["explosive_terrorism", _playerObj] call TON_fnc_wantedAdd;
            [[[1, 2], "An ignition bomb planted by you has detonated!"], "life_fnc_broadcast", _playerObj] spawn life_fnc_MP;
        };

        (_vehicle getVariable ["ga_dbInfo", []]) params [
            ["_vehOwner", "", [""]],
            ["_plate", -1, [0]]
        ];

        format ["-IGNITIONBOMB- %1 (%2)'s ignition bomb attached to a %3 was detonated. Plate: %4, vehicle owner: %5, POS: %6.", _playerName, _playerUID, getText (configFile >> "CfgVehicles" >> typeOf _vehicle >> "displayName"), _plate, _vehOwner, getPos _vehicle] call TON_fnc_diagLog;

        private _bomb = "Bo_Mk82" createVehicle [0, 0, 9999];
        private _asy_pos = getPosATL _vehicle;
        _bomb setPosATL _asy_pos;
        _bomb setVelocity [100, 0, 0];

        [[0, format ["An ignition bomb planted by %1 has detonated!", _playerName]], "life_fnc_broadcast", -2] spawn life_fnc_MP;

        ["ignitionbomb", 1] remoteExec ["life_fnc_statArrUpdate", _playerObj];

        if !([_vehicle] call life_fnc_inDomSafezone) then {
            private _nearVehicles = nearestObjects [_vehicle, ["Car", "Truck", "Air", "Ship"], 10];
            { _x setDamage 1 } forEach _nearVehicles;
        };
    }
}];
