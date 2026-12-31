// File: fn_prisonSys.sqf
// Author: Tonic
// Description: Jails player passed.

params [
	["_unit",objNull,[objNull]],
	["_jailSpawn","",[""]],
	["_jailRelease","",[""]]
];

if (isNull _unit) exitWith {};

// Jail settles the whole account. This ends any parole and puts the charges it was holding back on the
// sheet, so it has to run before the wanted data below is read.
["jailed", getPlayerUID _unit] call TON_fnc_paroleSRV;

private _wantedData = life_wanted_list getOrDefault [getPlayerUID _unit, []];

if (_wantedData isNotEqualTo []) then {
	[_wantedData, _jailSpawn, _jailRelease] remoteExec ["life_fnc_prisonMe", _unit];
} else {
	//[[name _unit, getPlayerUID _unit, [], 999999], _jailSpawn, _jailRelease] remoteExec ["life_fnc_prisonMe", _unit];

	// Unit is is in jail but has no bounty, didnt save?
	[["", "", createHashMap, 0], _jailSpawn, _jailRelease] remoteExec ["life_fnc_prisonMe", _unit];
};
