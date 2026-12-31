// File: fn_setPrison.sqf
// Author: Jesse "tkcjesse"
// Description: Put the player in jail before the client sends info, so they can't Alt+F4 out of it.
params [
	["_uid","",[""]]
];

if (_uid isEqualTo "") exitWith {};

[format ["UPDATE players SET arrested='[1,0,0]' WHERE playerid='%1'", _uid], 1] call RDB_fnc_asyncCall;
