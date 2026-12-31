
/*
	File: fn_spawnGoldBar.sqf
	Author: Paratus & Pizza Man

	Description:
	On interval, spawn gold bars until no spawn locations are available.
*/

// Init
params [["_count", 1, [0]]];
private _possibleSafes = [];
private _fedSafes = nearestObjects [[16085,16999,0],["Land_Research_house_V1_F"],250];
private _fedSafesSmall = nearestObjects [[16085,16999,0],["Land_Research_HQ_F"],250];
_fedSafes append _fedSafesSmall;

// Add '_count' amount of gold
for "_i" from 1 to _count do {

	{

		// Init
		private _safe = _x;
		private _possibleRelPositions = switch (typeOf _safe) do {
			case "Land_Research_HQ_F": {[[-1.5,1.5,-3], [-1.5,-3,-3], [4.5,-3,-3]]};
			case "Land_Research_house_V1_F": {[[-1.5,3,1], [0,3,1], [1.5,3,1]]};
			default {[]};
		};

		// Find all the gold inside
		private _safeGold = (nearestObjects [_safe, ["Land_Suitcase_F"], ((((boundingBoxReal _safe) select 2) / 2) + 3), true]) select {((_x getVariable ["ga_droppedItems", []]) select 0 select 0) isEqualTo "goldbar"};

		// Check if safe is already full
		if ((count _safeGold) < (count _possibleRelPositions)) then {

			{

				// Init
				private _possibleRelPosition = _x;
				private _goldBarCount = {((_x getVariable ["ga_droppedItems", [""]]) select 0 select 0) isEqualTo "goldbar"} count (nearestObjects [(_safe modelToWorld _possibleRelPosition), ["Land_Suitcase_F"], 1]);

				// Crate is valid
				if (_goldBarCount isEqualTo 0) then {_possibleSafes pushBack [_safe, _possibleRelPosition]};
			} forEach _possibleRelPositions;
		};
	} forEach _fedSafes;

	// Select random safe
	if !(_possibleSafes isEqualTo []) then {

		// Init
		private _selectedSafe = selectRandom _possibleSafes;
		if !(_selectedSafe params ["_safe", "_position"]) exitWith {};

		// Create gold bar
		private _goldBar = "Land_Suitcase_F" createVehicle [10,10,10];
		[_goldBar] call life_fnc_simDisable;

		private _loot = [["goldbar", 1]];

		// Configure gold bar
		_goldBar setDir (floor (random 360));
		_goldBar setVehiclePosition [_safe modelToWorld _position, [], 0, "CAN_COLLIDE"];
		_goldBar setVariable ["ga_droppedItems", _loot, true];
		_goldBar setVariable ["ga_owner", objNull, true];

		// Log gold spawn to server
		diag_log format ["Spawning a gold bar at %1", position _goldBar];
	};
};
