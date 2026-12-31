// File: fn_stopEscorting.sqf
// Description: Stops player from escorting another player

private _escortee = life_escort;

if (isNull _escortee) exitWith {};
if !(_escortee getVariable ["ga_escorting",false]) exitWith {};

_escortee setVariable ["ga_escorting", nil, true];
player setVariable ["ga_escortObj", nil];
detach _escortee;

life_escort = objNull;
