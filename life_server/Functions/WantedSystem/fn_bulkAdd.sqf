// File: fn_bulkAdd.sqf
// Author: Tonic
// Description: Adds all the players saved crimes to the wanted list
params [
	["_uid", "", [""]],
	["_name", "", [""]],
	["_crimes", createHashMap, [createHashMap]]
];

if (_uid isEqualTo "" || _name isEqualTo "") exitWith {};

// Check to see if wanted, then wipe them so you can add back all crimes, or add back none if pardoned on a diff server
life_wanted_list deleteAt _uid;

private _wantedAmount = [_crimes] call life_fnc_getWantedAmount;
if (_wantedAmount < 1) exitWith {};

life_wanted_list set [_uid, [_name, _uid, _crimes, _wantedAmount]];
