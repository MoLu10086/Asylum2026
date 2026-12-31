// File: fn_gangGarageSetActive.sqf
// Author: Mr. Slick
// When vehicle is pulled from garage set it to be active in the database

params [
	["_gangID", 0, [0]],
	["_playerObj", objNull, [objNull]],
	["_playerUID", "", [""]],
	["_plate", -1, [0]],
	["_vehicle", objNull, [objNull]]
];

private _playerInGang = (_playerObj in ([_gangID] call life_fnc_getOnlineMembers));

if (_gangID isEqualTo 0 || isNull _playerObj || _playerUID isEqualTo "" || !_playerInGang) exitWith {};

private _side = switch (side _playerObj) do {
	case civilian: {"civ"};
	default {""};
};

if (_playerUID isEqualTo "" || _side isEqualTo "" || _plate isEqualTo -1) exitWith {};

[_vehicle] call life_fnc_clearVehicleAmmo;

private _query = format ["UPDATE vehicles SET active='%1' WHERE gangid='%2' AND plate='%3' AND side='%4'", ASY_Server, _gangID, _plate, _side];
[_query, 1] call RDB_fnc_asyncCall;
