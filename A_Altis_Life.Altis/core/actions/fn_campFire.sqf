// File: fn_campFire.sqf
// Author: Henry
// Description: Builds a little fire to cook with.

// Error checks
if !(isNull objectParent player) exitWith {["Starting a fire in a vehicle is hazardous to your health!", "basic"] spawn life_fnc_handleMessage;};
if ((count (nearestObjects [player, ["Land_Campfire_F"], 25]) > 0) || (count (nearestObjects [player, ["MetalBarrel_burning_F"], 25]) > 0)) exitWith {["There's already a campfire nearby!", "basic"] spawn life_fnc_handleMessage};

// 1 meter safety zone around buildings so you can't spawn kill or block roads
private _asy_pos = [(getPos player), 1, 5, 1, 0, 0, 0, [], [0, 0, 50]] call BIS_fnc_findSafePos;

if (_asy_pos isEqualTo 0) exitWith {["You cannot place this here"] spawn life_fnc_handleMessage};

// Can't find a safe spot
if (isOnRoad _asy_pos || _asy_pos isEqualTo [0, 0, 50]) exitWith {["The fire would be too close to a road or building to setup safely!", "basic"] spawn life_fnc_handleMessage;};

// Burning barrels inside cities, campfires outside of cities
private _barrel = if ((player distance (getMarkerPos "city") < 1000) || (player distance (getMarkerPos "civ_spawn_2") < 1100) || (player distance (getMarkerPos "civ_spawn_3") < 500) || (player distance (getMarkerPos "civ_spawn_4") < 500)) then {true} else {false};

if ([false, "campfire", 1] call life_fnc_handleInv) then {

	private _obj_main = if !(_barrel) then {
		"Land_Campfire_F" createVehicle _asy_pos;
	} else {
		"MetalBarrel_burning_F" createVehicle _asy_pos;
	};

	["You build yourself a little fire nearby to cook with.", "basic"] spawn life_fnc_handleMessage;

	// Cleanup after 15 min
	_obj_main setVariable ["ga_owner", player, true];
	[[_obj_main, 900], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;
};
