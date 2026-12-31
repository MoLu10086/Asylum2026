#include "..\..\macro.h"
// File: fn_adminCrate.sqf
// Author: WitZ
// Description: Spawn admin crate with stuff.
params [
	["_type", -1, [0]]
];

if ((call life_adminLevel) < 3) exitWith {["Insufficient permissions", "basic"] spawn life_fnc_handleMessage;};
if (_type isEqualTo -1) exitWith {};

// ID - SIDE - NAME - PHYS ARRAY - VIRT ARRAY
private _lootArray = [
	[0, west, "Cop MKs", [["srifle_DMR_03_F", 20], ["20Rnd_762x51_Mag", 300]], [["firstAidKit", 20]]]
];

private _lootIndex = _lootArray findIf {(_x select 0) isEqualTo _type && (_x select 1) isEqualTo (side player)};
if (_lootIndex isEqualTo -1) exitWith {["You cannot spawn this type of crate.", "basic"] spawn life_fnc_handleMessage;};
if (scriptAvailable(10)) exitWith {["Wait a bit before spawning a crate again"] spawn life_fnc_handleMessage;};

private _spawnLoot = _lootArray select _lootIndex;

["Spawning in a crate...", "basic"] spawn life_fnc_handleMessage;

private _cratePos = getPosATL player;
[[player, _cratePos, _spawnLoot], "TON_fnc_createAdminCrate", 2] spawn life_fnc_MP;

[["-ADMINACTION-", player, profileName, format["spawned an admin crate (%1) at POS: %2", _spawnLoot select 2,_cratePos]], "TON_fnc_logIt", 2] spawn life_fnc_MP;