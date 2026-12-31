// File: fn_gangBoatFortress.sqf
// Author: ObiWoki
// Description: Gang Fortress boat, server side.
//   Scheduled by TON_fnc_handleFortresses on an 8 hour cycle. The capture window runs on wall clock
//   minutes (TON_fnc_utcMinutes) so it survives a restart, and progress is written to turfs every tick.
// window runs on wall clock minutes (TON_fnc_utcMinutes) so it survives a restart, and progress
//   Spawned objects are tracked in three buckets rather than one, since this event runs several times a day:
//
//   SRV_gangBoatStructureObjects - the boat's permanent props. Spawned once, never touched.
//   SRV_gangBoatFightObjects     - cover that only exists during a capture window.
//   SRV_gangBoatRebelObjects     - the winning gang's outpost (shops, spawn points).
//
//   The old code appended the outpost to a bucket nothing ever read, so a second capture stacked a second set of shops.
//
// Cases:
//   initCapture [_slot, _endUtc, _data] - open (or reopen) the window until _endUtc.
//   finalize    [_slot, _data]          - the window closed while we were down; just award it.
//
// _data is [[[gangID, points], ...], [flagGangA, flagGangB, flagGangC]].

params [
	["_caseType", "", [""]],
	["_extra", [], [[]]]
];

private _playerSpawnPoint = [10485,10394.1,13.9808]; // Spawnpoint for the player on the boat, currently ATL.
private _tickSeconds = 30;

// serverInit and a resumed initCapture are both spawned on the same frame, so a capture can arrive before
// the hull exists. These defaults keep the teardown helpers safe in any order; SRV_gangBoatReady is what a capture waits on.
if (isNil "SRV_gangBoatStructureObjects") then {SRV_gangBoatStructureObjects = []};
if (isNil "SRV_gangBoatFightObjects") then {SRV_gangBoatFightObjects = []};
if (isNil "SRV_gangBoatRebelObjects") then {SRV_gangBoatRebelObjects = []};
if (isNil "SRV_gangBoatRebelMarkers") then {SRV_gangBoatRebelMarkers = []};
if (isNil "SRV_gangBoatReady") then {SRV_gangBoatReady = false};

private _flagConfig = [
	["A","Flag_Blue_F",[10459.4,10207.8,0],0],
	["B","Flag_Blue_F",[10642.5,10027,0],0],
	["C","Flag_Blue_F",[10962.7,10156.8,0],0]
];

private _relativeBoatObjects = [
	["Land_Cargo10_white_F",[-9.21582,6.67065,7.22101],359.921],
	["Land_Cargo10_white_F",[9.51367,6.69336,7.18139],359.947],
	["Land_FireEscape_01_short_F",[17.2871,11.8674,-0.765038],179.733],
	["Land_FireEscape_01_short_F",[-17.416,15.4639,-0.759277],359.112],
	["Land_Cargo20_white_F",[-7.04492,31.6721,8.79401],359.949],
	["Land_Medevac_house_V1_F",[5.75,32.613,8.21551],359.939],
	["Land_Cargo20_white_F",[0.136719,31.7158,19.1696],359.563],
	["Land_Medevac_HQ_V1_F",[0.0986328,44.9153,8.21302],269.939],
	["Land_Cargo20_white_F",[9.96484,56.2764,15.2314],270.51],
	["Land_Cargo20_white_F",[-10.0684,56.2959,15.232],270.51],
	["Land_Cargo20_grey_F",[-3.96387,-60.2078,10.5049],179.92],
	["Land_Cargo20_military_green_F",[4.32227,-60.2146,10.6422],179.92],
	["Land_Cargo20_light_green_F",[4.36426,-64.5352,10.6722],179.92],
	["Land_Cargo20_grey_F",[-3.83105,-64.6086,10.5396],179.92],
	["Land_FireEscape_01_tall_F",[-8.78809,-74.8518,1.09922],351.207],
	["Land_FireEscape_01_short_F",[-5.14941,92.9912,0.949403],90.468],
	["Land_FireEscape_01_short_F",[8.67285,92.7688,0.923311],90.468],
	["Land_Cargo20_military_green_F",[-3.39648,-92.9329,12.3297],259.059],
	["Land_Cargo20_military_green_F",[3.24512,-92.9399,12.4226],279.328],
	["Land_FireEscape_01_tall_F",[4.44727,-98.3975,1.75456],193.628]
];

private _fightItems = [
	["Land_Cargo10_sand_F",[5.01953,64.1587,8.7676],359.954],
	["Land_Cargo20_grey_F",[-6.82129,64.28,8.7445],180.573],
	["Land_Cargo20_white_F",[-8.69238,71.0171,8.72619],90.024],
	["Land_Cargo20_military_green_F",[8.73438,75.29,8.62894],90.241],
	["Land_Cargo20_yellow_F",[-6.63965,82.8242,8.70463],180.078],
	["Land_Cargo20_light_green_F",[6.91016,82.8555,8.64493],360.206],
	["Land_Cargo20_blue_F",[6.89258,87.5486,8.68917],360.206],
	["Land_Cargo20_red_F",[-6.63281,87.6609,8.63458],179.61]
];

private _rebelItems = [
	["Land_VR_Shape_01_cube_1m_F",[0.0722656,75.1079,9],349,"AIR"],
	["Land_VR_Shape_01_cube_1m_F",[27.5801,98.7808,0.219517],34,"CAR"],
	["Land_VR_Shape_01_cube_1m_F",[25.6973,82.1533,0.133381],350,"CAR"],
	["Land_MultiScreenComputer_01_black_F",[-1.02832,-37.2061,19.3142],238.864],
	["B_T_Soldier_unarmed_F",[4.04883,53.5618,8.80212],18.3404],
	["B_G_Soldier_unarmed_F",[7.41211,60.7493,8.781],275.712]
];

private _fnc_gangName = {
	params ["_gangID"];
	if (_gangID <= 0) exitWith {""};
	private _row = [format ["SELECT name FROM gangs WHERE id='%1'", _gangID], 2] call RDB_fnc_asyncCall;
	if !(_row isEqualType []) exitWith {""};
	_row param [0, "", [""]]
};

private _fnc_unpackScores = {
	params ["_packed"];
	private _out = [];
	{
		if (_x isEqualType [] && {count _x >= 2}) then {
			private _gangID = _x param [0, -1, [0]];
			private _points = _x param [1, 0, [0]];
			if (_gangID > 0) then {_out pushBack [_gangID, [_gangID] call _fnc_gangName, _points]};
		};
	} forEach _packed;
	_out
};

private _fnc_saveProgress = {
	params ["_slot", "_end", "_scores", "_flags"];
	private _packedScores = _scores apply {[_x select 0, _x select 2]};
	private _packedFlags = _flags apply {(_x getVariable ["ga_boatflag_data", ["", -1, "Uncontrolled"]]) param [1, -1, [0]]};
	[format ["UPDATE turfs SET event_slot='%1', event_end='%2', event_data='%3' WHERE server='%4' AND name='boatfortress'", _slot, _end, str [_packedScores, _packedFlags], ASY_Server], 1] call RDB_fnc_asyncCall;
};

private _fnc_clearProgress = {
	[format ["UPDATE turfs SET event_slot='-1', event_end='0', event_data='' WHERE server='%1' AND name='boatfortress'", ASY_Server], 1] call RDB_fnc_asyncCall;
};

// Spawns one of the object tables above relative to the boat hull. Returns
// [objects, markers, weaponShop, vehicleShop, spawnPoints].
private _fnc_spawnSet = {
	params ["_set"];

	private _boatObj = life_gangBoatFortressObject;
	private _objects = [];
	private _markers = [];
	private _weaponShop = objNull;
	private _vehicleShop = objNull;
	private _spawnPoints = [];
	private _vehSpawnCount = 1;

	{
		_x params [
			["_objectCfg", "", [""]],
			["_relativePosition", [], [[]]],
			["_dir", 0, [0]],
			["_type", "", [""]]
		];

		private _position = ASLToATL (AGLToASL (_boatObj modelToWorld _relativePosition));
		private _object = createVehicle [_objectCfg, _position, [], 0, "CAN_COLLIDE"];
		_object enableSimulationGlobal false;
		_object allowDamage false;
		_object setDir (life_gangBoatDir + _dir);
		_object setPosATL _position;

		switch (_objectCfg) do {
			case ("Land_Medevac_HQ_V1_F"): { _object enableSimulationGlobal true; };
			case ("Land_Medevac_house_V1_F"): { _object enableSimulationGlobal true; };
			case ("B_T_Soldier_unarmed_F"): { _weaponShop = _object; };
			case ("B_G_Soldier_unarmed_F"): { _vehicleShop = _object; };
			case ("Land_VR_Shape_01_cube_1m_F"): {
				_object hideObjectGlobal true;

				private _markerName = if (_type isEqualTo "AIR") then {"gangboatrebel_air_1"} else {format ["gangboatrebel_g_%1", _vehSpawnCount]};

				private _marker = createMarkerLocal [_markerName, getPosATL _object];
				_marker setMarkerDir _dir;

				_spawnPoints pushBack _markerName;
				_markers pushBack _markerName;

				_vehSpawnCount = _vehSpawnCount + 1;
			};
		};

		_objects pushBack _object;
	} forEach _set;

	[_objects, _markers, _weaponShop, _vehicleShop, _spawnPoints]
};

// Removes the winning gang's outpost. Has to run before a new capture window opens, otherwise
// the next award stacks a second set of shops on top of this one.
private _fnc_clearRebelItems = {
	{ if (!isNull _x) then {deleteVehicle _x} } forEach SRV_gangBoatRebelObjects;
	{ deleteMarker _x } forEach SRV_gangBoatRebelMarkers;

	SRV_gangBoatRebelObjects = [];
	SRV_gangBoatRebelMarkers = [];

	deleteMarker "gangboat_area";

	// Nil rather than [], the same way TON_fnc_setupSafeRebels drops SRV_tempGangRebel - clients only guard against nil.
	SRV_gangBoatShops = nil;
	publicVariable "SRV_gangBoatShops";
};

private _fnc_clearFightItems = {
	{ if (!isNull _x) then {deleteVehicle _x} } forEach SRV_gangBoatFightObjects;
	SRV_gangBoatFightObjects = [];
};

private _fnc_spawnRebelItems = {
	([_rebelItems] call _fnc_spawnSet) params ["_objects", "_markers", "_weaponShop", "_vehicleShop", "_spawnPoints"];

	SRV_gangBoatRebelObjects = _objects;
	SRV_gangBoatRebelMarkers = _markers;

	SRV_gangBoatShops = [_weaponShop, _vehicleShop, _spawnPoints, _playerSpawnPoint];
	publicVariable "SRV_gangBoatShops";

	private _marker = createMarker ["gangboat_area", life_gangBoatLocation];
	_marker setMarkerShapeLocal "ELLIPSE";
	_marker setMarkerSizeLocal [150, 150];
	_marker setMarkerTypeLocal "mil_dot";
	_marker setMarkerBrushLocal "DiagGrid";
	_marker setMarkerColorLocal "ColorRed";
	_marker setMarkerText "Gangboat Area";
};

// Award the boat from a finished score table.
private _fnc_award = {
	params ["_scores"];

	private _winningGang = [-1, "", 0];
	{
		if ((_x select 2) > (_winningGang select 2)) then {_winningGang = _x};
	} forEach _scores;

	_winningGang params ["_gangID", "_gangName", "_pointsTotal"];

	(life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) params [
		["_heldByID", -1, [0]],
		["_heldByName", "Uncontrolled", [""]]
	];

	// Nobody scored: the current holder keeps it. Wiping ownership on every uncontested window would strip whoever won the last contested one.
	if (_gangID <= 0 || {_pointsTotal <= 0}) exitWith {
		life_gangBoatFortressObject setVariable ["ga_gang_fortress_data", [_heldByID, _heldByName, false], true];
		"gangboat_label" setMarkerText format [" Gang Boat - %1", _heldByName];
		format ["-GANGFORTRESSSRV- -LOGGED(%1)- Gang Boat window closed with no scoring gang. Still held by (%2)(%3)", ASY_Server, _heldByID, _heldByName] call A3Log;
		false
	};

	if (_gangName isEqualTo "") then {_gangName = [_gangID] call _fnc_gangName};
	if (_gangName isEqualTo "") then {_gangName = "Unknown"};

	private _winningGangMembers = [_gangID] call life_fnc_getOnlineMembers;
	private _nearbyParticipants = _winningGangMembers + (allPlayers select {_x distance2D life_gangBoatFortressObject <= 800 && alive _x && side _x isEqualTo civilian});
	_nearbyParticipants = _nearbyParticipants arrayIntersect _nearbyParticipants;

	[format ["%1 has conquered the Gang Boat of Altis! With a total amount of points of %2", _gangName, _pointsTotal], "gang_fortress_long"] remoteExec ["life_fnc_handleMessage", civilian];
	[4, format ["%1 has conquered the Gang Boat of Altis", _gangName]] remoteExec ["life_fnc_broadcast", civilian];

	[objNull, "fortressEnding", true] remoteExec ["life_fnc_playSound", _nearbyParticipants];
	[getPosATL life_gangBoatFortressObject, 30, {true}, format ["%1 Has Conquered The Gang Boat Of Altis", _gangName], 50, 100, (random 360), 0] remoteExec ["life_fnc_uavCinematic", _nearbyParticipants];

	"gangboat_label" setMarkerText format [" Gang Boat - %1", _gangName];
	life_gangBoatFortressObject setVariable ["ga_gang_fortress_data", [_gangID, _gangName, false], true];

	[format ["UPDATE turfs SET gang_id='%1', gang_name='%2' WHERE server='%3' AND name='boatfortress'", _gangID, [_gangName] call RDB_fnc_mresString, ASY_Server], 1] call RDB_fnc_asyncCall;

	format ["-GANGFORTRESSSRV- -LOGGED(%1)- Gang Boat Capture Event Ended. Winners: %2 (%3)", ASY_Server, _gangName, _gangID] call A3Log;

	uiSleep 15;

	[format ["Your gang has captured the coveted Gang Boat of Altis!<br/><br/>You now have your personal floating rebel outpost! It will be available in 10 minutes!"], "gang_fortress_long"] remoteExec ["life_fnc_handleMessage", _winningGangMembers];

	[2, 75] remoteExec ["life_fnc_updateRemoteStat", _winningGangMembers];
	[350, true] remoteExec ["life_fnc_addInfamy", _winningGangMembers];

	true
};

switch (_caseType) do {
	case "serverInit": {
		SRV_gangBoatReady = false;

		life_gangBoatFortressObject hideObject true;

		(life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) params [
			["_gangID", -1, [0]],
			["_gangName", "Uncontrolled", [""]]
		];

		private _spawnLocation = [[10497.2,10368.1,0.0000867844], 348.344];

		life_gangBoatLocation = _spawnLocation select 0;
		life_gangBoatDir = _spawnLocation select 1;

		["spawnBoat", _spawnLocation] spawn TON_fnc_gangBoatFortress;
	};

	case "spawnBoat": {
		_extra params [
			["_boatLocation", [0,0,0], [[]]],
			["_boatDir", 0, [0]]
		];

		if (life_gangBoatFortressObject getVariable ["isSpawned", false]) exitWith {};
		life_gangBoatFortressObject setVariable ["isSpawned", true];

		(life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) params [
			["_gangID", -1, [0]],
			["_gangName", "Uncontrolled", [""]]
		];

		private _markerName = "gangboat_label";

		createMarker [_markerName, _boatLocation];
		_markerName setMarkerColor "ColorRed";
		_markerName setMarkerType "loc_boat";
		_markerName setMarkerText format [" Gang Boat - %1", _gangName];

		life_gangBoatFortressObject hideObject false;

		private _boatObj = life_gangBoatFortressObject;

		_boatObj setDir _boatDir;
		_boatObj setPosWorld _boatLocation;
		[_boatObj] call BIS_fnc_destroyer01PosUpdate;

		uiSleep 1;

		// The hull props always go up. The outpost only goes up if somebody owns the boat; if it
		// is unowned the fight cover is spawned instead, ready for the next window.
		SRV_gangBoatStructureObjects = ([_relativeBoatObjects] call _fnc_spawnSet) select 0;

		if (_gangID isEqualTo -1) then {
			SRV_gangBoatFightObjects = ([_fightItems] call _fnc_spawnSet) select 0;
		} else {
			call _fnc_spawnRebelItems;
		};

		SRV_gangBoatReady = true;
	};

	// The window closed while the server was down. Award it from whatever we managed to save.
	case "finalize": {
		_extra params [
			["_slot", -1, [0]],
			["_data", [], [[]]]
		];

		waitUntil {uiSleep 1; SRV_gangBoatReady};

		call _fnc_clearProgress;

		private _packedScores = _data param [0, [], [[]]];
		private _awarded = [[_packedScores] call _fnc_unpackScores] call _fnc_award;

		if (_awarded) then {
			call _fnc_clearFightItems;
			call _fnc_clearRebelItems;
			call _fnc_spawnRebelItems;
		};
	};

	case "initCapture": {
		_extra params [
			["_slot", -1, [0]],
			["_endUtc", 0, [0]],
			["_data", [], [[]]]
		];

		if (_endUtc <= (call TON_fnc_utcMinutes)) exitWith {};

		waitUntil {uiSleep 1; SRV_gangBoatReady};
		if (_endUtc <= (call TON_fnc_utcMinutes)) exitWith {};

		format ["-GANGFORTRESSSRV- -LOGGED(%1)- Gang Boat Capture Event Started (slot %2)", ASY_Server, _slot] call A3Log;

		// Mark the boat contested for the duration. life_fnc_spawnPointCfg offers the owning gang a spawn on the
		// boat whenever this flag is false, so without it the previous owner drops straight onto the deck they are
		// defending. Unlike the land fortress the owner is kept rather than blanked: the lockout reads it.
		(life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) params [
			["_heldByID", -1, [0]],
			["_heldByName", "Uncontrolled", [""]]
		];
		life_gangBoatFortressObject setVariable ["ga_gang_fortress_data", [_heldByID, _heldByName, true], true];

		// The previous owner's outpost comes down for the duration and the fight cover goes up.
		call _fnc_clearRebelItems;
		call _fnc_clearFightItems;
		SRV_gangBoatFightObjects = ([_fightItems] call _fnc_spawnSet) select 0;

		private _packedScores = _data param [0, [], [[]]];
		private _packedFlags = _data param [1, [], [[]]];

		private _flagArray = [];
		private _markerArray = [];

		{
			_x params ["_captureTarget", "_objectCfg", "_position", "_dir"];

			private _object = createVehicle [_objectCfg, _position, [], 0, "CAN_COLLIDE"];
			_object allowDamage false;
			_object enableSimulationGlobal false;
			_object setDir _dir;
			_object setPosATL _position;

			// Restore whoever held this flag before the restart, if anyone did.
			private _flagGangID = _packedFlags param [_forEachIndex, -1, [0]];
			private _flagGangName = if (_flagGangID > 0) then {[_flagGangID] call _fnc_gangName} else {"Uncontrolled"};
			if (_flagGangName isEqualTo "") then {_flagGangName = "Uncontrolled"};

			_object setVariable ["ga_boatflag_data", [_captureTarget, _flagGangID, _flagGangName], true];
			_flagArray pushBack _object;

			private _marker = createMarker [format ["boat_capture_label_%1", _captureTarget], _position];
			_marker setMarkerColorLocal "ColorWhite";
			_marker setMarkerTypeLocal "mil_flag";
			_marker setMarkerText format ["%1 - %2", _captureTarget, _flagGangName];

			_markerArray pushBack _marker;
		} forEach _flagConfig;

		["gangboatfortress"] call TON_fnc_setupSafeRebels;

		uiSleep 1;

		SRV_gangBoatFortressData = [true, _flagArray, [_packedScores] call _fnc_unpackScores];
		publicVariable "SRV_gangBoatFortressData";

		["initMessages"] remoteExec ["life_fnc_initGangBoatClient", civilian];

		"gangboat_label" setMarkerText format ["Gang Boat - (Contested)"];

		while {(call TON_fnc_utcMinutes) < _endUtc} do {

			// A gang that already holds the Gang Fortress cannot score here. Flag ownership is set client side, so
			// this is the backstop: a flag taken by a locked out gang is handed straight back.
			private _blockedGangID = (gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) param [0, -1, [0]];

			private _gangsData = SRV_gangBoatFortressData select 2;

			{
				(_x getVariable ["ga_boatflag_data", ["", -1, "Uncontrolled"]]) params [
					["_captureTarget", "", [""]],
					["_gangID", -1, [0]],
					["_gangName", "Uncontrolled", [""]]
				];

				if (_blockedGangID > 0 && {_gangID isEqualTo _blockedGangID}) then {
					_x setVariable ["ga_boatflag_data", [_captureTarget, -1, "Uncontrolled"], true];
					format ["-GANGFORTRESSSRV- -LOGGED(%1)- flag %2 released: (%3)%4 holds the Gang Fortress and cannot contest the boat", ASY_Server, _captureTarget, _gangID, _gangName] call A3Log;
					_gangID = -1;
					_gangName = "Uncontrolled";
				};

				(format ["boat_capture_label_%1", _captureTarget]) setMarkerText (format ["%1 - %2", _captureTarget, _gangName]);

				if (_gangID != -1) then {
					private _index = _gangsData findIf {_gangID isEqualTo (_x select 0)};

					if (_index isEqualTo -1) then {
						_gangsData pushBack [_gangID, _gangName, 1];
					} else {
						private _storedPoints = (_gangsData select _index) select 2;
						_gangsData set [_index, [_gangID, _gangName, _storedPoints + 1]];
					};
				};
			} forEach _flagArray;

			SRV_gangBoatFortressData set [2, _gangsData];
			publicVariable "SRV_gangBoatFortressData";

			[_slot, _endUtc, _gangsData, _flagArray] call _fnc_saveProgress;

			uiSleep _tickSeconds;
		};

		SRV_gangBoatFortressData set [0, false];
		publicVariable "SRV_gangBoatFortressData";

		call _fnc_clearProgress;

		private _awarded = [SRV_gangBoatFortressData select 2] call _fnc_award;

		{ if (!isNull _x) then {deleteVehicle _x} } forEach _flagArray;
		{ deleteMarker _x } forEach _markerArray;

		// Back to the idle shape life_server\init.sqf publishes. life_fnc_trackMarkers walks this flag list
		// whenever the map is open, so leaving the deleted objects in place would have it polling nulls.
		SRV_gangBoatFortressData = [false, []];
		publicVariable "SRV_gangBoatFortressData";

		["cleanup"] call TON_fnc_setupSafeRebels;

		// The outpost lands ten minutes after the fight, as before. If the server restarts inside
		// that window, serverInit sees the new owner in turfs and spawns it on the way back up.
		if (_awarded) then {
			uiSleep 600;

			call _fnc_clearFightItems;
			call _fnc_spawnRebelItems;

			["initGangShops"] remoteExec ["life_fnc_initGangBoatClient", civilian];
		} else {
			// Nobody scored, so the previous holder kept the boat - but initCapture tore their outpost down for the
			// fight. Put it back, or they lose their shops and spawn points until the next server restart.
			private _stillHeldByID = (life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) param [0, -1, [0]];

			if (_stillHeldByID > 0) then {
				call _fnc_clearFightItems;
				call _fnc_spawnRebelItems;

				["initGangShops"] remoteExec ["life_fnc_initGangBoatClient", civilian];
			};
		};
	};
};
