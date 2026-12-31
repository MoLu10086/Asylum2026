#include "..\..\macro.h"
// File: fn_adminSpawnEventRebelCrate.sqf
// Description: Spawns a free rebel crate for admin-run events

if ((call life_adminLevel) < 3) exitWith {["Insufficient permissions", "basic"] spawn life_fnc_handleMessage;};
if (scriptAvailable(10)) exitWith {["Wait a bit before spawning a crate again", "basic"] spawn life_fnc_handleMessage;};

["Spawning in an Event Rebel Crate...", "basic"] spawn life_fnc_handleMessage;

private _cratePos = getPosATL player;
[[player, _cratePos], "TON_fnc_createEventRebelCrate", 2] spawn life_fnc_MP;

[["-ADMINACTION-", player, profileName, format ["spawned an Event Rebel Crate at POS: %1", _cratePos]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
