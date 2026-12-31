// File: fn_handleTagged.sqf
// Author: Paratus
// Description: Been tagged, yo!

params [
	["_unit",objNull,[objNull]]
];

private _asy_dmg = player;
_asy_dmg setDamage 0;

if (life_istagged) exitWith {};

player allowDamage false;
player setVariable ["ga_laserTagged", true, true];
life_istagged = true;
[[player],"TON_fnc_laserEliminated",2] spawn life_fnc_MP;
disableUserInput true;

private _asy_obj = "Land_ClutterCutter_small_F" createVehicle (getPosATL player);
_asy_obj setPosATL (getPosATL player);
player attachTo [_asy_obj, [0,0,0]];
player playMove "AmovPercMstpSsurWnonDnon_AmovPercMstpSnonWnonDnon";

private _toSend = ((getMarkerPos "lasertag") nearEntities ["CAManBase", 35]) select {isPlayer _x && alive _x};
[[0, format ["%1 was tagged by %2.", profileName, name _unit]],"life_fnc_broadcast",_toSend] spawn life_fnc_MP;

uiSleep 5;

disableUserInput false;
detach player;
deleteVehicle _asy_obj;

player setPos (player getVariable ["ga_laserPos", getMarkerPos "city"]);
[player] joinSilent life_old_group;

life_laser_inprogress = false;
life_istagged = false;
uiSleep 2;
player allowDamage true;
