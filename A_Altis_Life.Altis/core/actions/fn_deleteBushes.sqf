// File: fn_deleteBushes.sqf
// Author: Fitz
// Description: Handles clientside deletion of bonus drug bushes

{
	deleteVehicle _x;
} forEach life_spawnedGatherObjects;

life_spawnedGatherObjects = [];
life_gather_spawned = false;
life_gather_spawned_time = -1000;