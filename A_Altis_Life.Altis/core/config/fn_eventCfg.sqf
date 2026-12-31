// File: fn_eventCfg.sqf
// Author: Solarmender

// NOTE: All events have to use the location framework for right now. If they don't, the gui will throw errors.

params [
	["_mode", "", [""]],
	["_param", -1, [0, ""]]
];

// IDX 0 - SCALAR - Unique event ID
// IDX 1 - STRING - Event display name
// IDX 2 - ARRAY - Event location ID's
// IDX 3 - SCRIPT - Script to start the event (_this will be the locationID selected by the admin. use [_locationID] call life_fnc_eventCfg to get the position)
// IDX 4 - BOOLEAN - DEVELOPER ONLY ( FOR WIP EVENTS)
private _eventList = [
	[1, "Gun Game", [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17], {[[1, objNull, _this], "TON_fnc_eventGunGameSRV", 2] spawn life_fnc_MP;}, false],
	[2, "Battle Royale", [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17], {[[_this], "TON_fnc_eventBRSRV", 2] spawn life_fnc_MP;}, false],
	[3, "Domination", [100], {[["initCapture"], "TON_fnc_SRVdominationEvent", 2] spawn life_fnc_MP;}, true],
	[4, "Graveyard", [50], {[[1, objNull, _this], "TON_fnc_eventGraveyardSRV", 2] spawn life_fnc_MP;}, true],
	[5, "PURGE", [18,19,20,21], {[[_this], "TON_fnc_eventPurgeSRV", 2] spawn life_fnc_MP;}, true],
	// [6, "NATHQ>????", [!@#!@#!@#!@], {[[1, objNull, _this], "NIL", 2] spawn life_fnc_MP;}, false]
	[7, "Smirnoff Jumping Event", [1000], {[[1, objNull, _this], "TON_fnc_eventSmirnoffJumpSRV", 2] spawn life_fnc_MP;}, false]
];


// IDX 0 - SCALAR - Unique location ID
// IDX 1 - STRING - Location display name
// IDX 2 - SCALAR - Coordinates of event
private _locationList = [
	[1, "Molos (DP17)", [27000,23210,0]],
	[2, "Galati (DP5)", [10332,19059,0]],
	[3, "Hunting Grounds", [14200,22169,0]],
	[4, "Factory (Lakka)", [12623,16384,0]],
	[5, "Shoreline Ruins", [21381,10931,0]],
	[6, "Mountain", [6358,12358,0]],
	[7, "Power Plant (Chop Shop)", [15370,16034,0]],
	[8, "Charkia Oil Processor", [18315,15531,0]],
	[9, "Buoy Graveyard", [21817,6268,0]],
	[10, "Resort", [3583,14464,0]],
	[11, "Military Outpost", [23569,21101,0]],
	[12, "Salt Flats", [23115,18423,0]],
	[13, "Land Bridge", [2675,22094,0]],
	[14, "Kavala Castle", [3054.781,13199.787,0]],
	[15, "Skiptracer Racetrack", [5479.19,15000.8,0]],
	[16, "Hairpin Turn", [8700.26,15891.2,0]],
	[17, "Kavala Checkpoint", [4498.3,14038.9,0]],

	// major towns
	[18, "Kavala Square", [3650.41,13111.3,0]],
	[19, "Athira Square", [14042.3,18747.9,0]],
	[20, "Pyrgos Square", [16756.7,12516.5,0]],
	[21, "Sofia Square", [25705.4,21367.9,0]],

	// [19, "Admin Island", [13602,12098,0]], cartel problems
	[50, "Halloween Graveyard", [9662,15856,0]], // Halloween Event Only
	[100, "Drug Peninsula",  [12659,13314.5,0]], // Domination Only
//	[101, "Warzone Island", [10197.795,7287.634,0]], // Domination Only
	//[102, "Arms (Church)", [10691.475,9279.781,0]] // Domination Only

	// Custom locations for specific events
	[1000, "Smirnoff BH Kavala",  [5465.98,14997,0]]

];

if (_mode == "") exitWith {};

private "_return";
switch (_mode) do {
	case "getEvents": {
		_return = _eventList;
	};
	case "getEventLocationRows": {
		private _eventLocations = (_eventList param [_eventList findIf {(_x select 0) isEqualTo _param}, []]) param [2, []];

		_return = [];
		{
			if ((_x select 0) in _eventLocations) then {_return pushBack _x};
		} forEach _locationList;

		/*
		// Check for the arms map in domination
		if (_param == 3) then {
			// Arms Cartel Flag
			private _flagObject = missionNamespace getVariable "arms_flag";

			// [11208,8714,0] is the position of the OG Arms Cap.
			private _toDeleteID = if (((getPos _flagObject) distance [11208,8714,0]) <= 50) then {30} else {31};
			private _toDeleteIdx = _return findIf {(_x select 0) isEqualTo _toDeleteID};

			if !(_toDeleteIdx isEqualTo -1) then {_return deleteAt _toDeleteIdx};
		};
		*/
	};
	case "getEventByID": {
		 _return = [];
		{
      		if (_param isEqualTo (_x select 0)) exitWith {_return = _x};
    	} forEach _eventList;
	};
	case "getLocationByID": {
		{
      		if (_param isEqualTo (_x select 0)) exitWith {_return = _x};
    	} forEach _locationList;
	};
};

_return;
