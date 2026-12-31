// File: fn_treasureChestCreate.sqf
// Author: Henry
// Description: Generate a treasure spot on the map locally.

// Error check
if !(isNil "life_treasureSpot") exitWith {};

// Init
life_treasureSpot = [nil, nil];

// Find treasure location that is on a beach
private _treasureLocation = [[worldSize / 2, worldSize / 2, 0], 1, (worldSize / 2), 1, 0, 0, 1, [[[8466,25101], 1000]], [[0, 0, 0],[0, 0, 0]]] call BIS_fnc_findSafePos;

// Move the map position offset from the actual treasure position
private _treasureSpotRandom = [((_treasureLocation select 0) + random [-100, 0, 100]), ((_treasureLocation select 1) + random [-100, 0, 100])];

// Set global
life_treasureSpot = [_treasureLocation, _treasureSpotRandom];

// Create treasure chest
private _asy_pos = [((life_treasureSpot select 0) select 0), ((life_treasureSpot select 0) select 1), 0];
private _treasureChest = "Box_Syndicate_WpsLaunch_F" createVehicleLocal _asy_pos;
_treasureChest allowDamage false;
_treasureChest setPos _asy_pos;
_treasureChest setVariable ["ga_owner", player];

private _virutalInventory = [
	["treasure", 1]
];

_treasureChest setVariable ["ga_droppedItems", _virutalInventory];

// Clear inventory
clearWeaponCargo _treasureChest;
clearMagazineCargo _treasureChest;
clearBackpackCargo _treasureChest;
clearItemCargo _treasureChest;

// Delete chest
_treasureChest spawn{

	// Wait for treasure to be found
	waitUntil {uiSleep 0.5; ((_this getVariable ["ga_droppedItems", []]) isEqualTo []);};

	// Cleanup
	deleteVehicle _this;
	life_treasureSpot = nil;
};
