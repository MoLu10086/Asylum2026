// File: fn_wantedRemove.sqf
// Author: Tonic
// Description: Removes a person from the wanted list.
params [
	["_uid","",[""]]
];

if (_uid isEqualTo "") exitWith {};

life_wanted_list deleteAt _uid;
