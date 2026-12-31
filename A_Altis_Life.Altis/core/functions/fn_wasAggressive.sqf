// File: fn_wasAggressive.sqf
// Author: WitZ
// Description: Executed from onPlayerKilled to killer to check if player was red.
params [
	["_killed", objNull, [objNull]]
];

if (isNull _killed || {alive _killed}) exitWith {};

private _aggressiveTimer = _killed getVariable ["ga_aggressive", -300];
private _wasAggressive = _aggressiveTimer > (time - 300);

if (_wasAggressive) then {
	[["-AGGRESSION-", player, profileName, format["killed %1 (%2) and this player was aggressive (red). Length: %3 seconds", name _killed, getPlayerUID _killed, time - _aggressiveTimer]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};