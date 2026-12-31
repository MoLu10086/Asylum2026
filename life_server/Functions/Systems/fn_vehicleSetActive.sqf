// File: fn_vehicleSetActive.sqf
// Author: Jesse "tkcjesse"
// When vehicle is pulled from garage set it to be active in the database

params [
	["_playerObj", objNull, [objNull]],
	["_plate", -1, [0]],
	["_vehicle", objNull, [objNull]]
];

if (isNull _playerObj) exitWith {};

private _uid = getPlayerUID _playerObj;
private _side = switch (side _playerObj) do {
	case west: { if (call life_fnc_isDominationActive) then {"srt"} else {"cop"}; };
	case civilian: {"civ"};
	case independent: {"med"};
	default {""};
};

if (_uid isEqualTo "" || _side isEqualTo "" || _plate isEqualTo -1) exitWith {};

[_vehicle] call life_fnc_clearVehicleAmmo;

private _query = format ["UPDATE vehicles SET active='%1' WHERE pid='%2' AND plate='%3' AND side='%4'", ASY_Server, _uid, _plate, _side];
[_query, 1] call RDB_fnc_asyncCall;
