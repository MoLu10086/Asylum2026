// File: fn_zoneCreator.sqf
// Description: Creates the map triggers for the radiation, turf, cartel, resource and hazard zones.

// Radiation Zones
private _uraniumProcessor = createTrigger ["EmptyDetector", getMarkerPos "illegal_marker_4_1", false];
_uraniumProcessor setTriggerArea [300, 300, 0, false];
_uraniumProcessor setTriggerActivation ["ANYPLAYER", "PRESENT", true];
_uraniumProcessor setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] call life_fnc_radiationZone", ""];
_uraniumProcessor setSoundEffect ["$NONE$", "", "", "Owl"];
_uraniumProcessor setTriggerInterval 3;

private _uraniumMine = createTrigger ["EmptyDetector", getMarkerPos "illegal_marker_4_0", false];
_uraniumMine setTriggerArea [200, 200, 0, false];
_uraniumMine setTriggerActivation ["ANYPLAYER", "PRESENT", true];
_uraniumMine setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] call life_fnc_radiationZone", ""];
_uraniumMine setSoundEffect ["$NONE$", "", "", "Owl"];
_uraniumMine setTriggerInterval 3;


// Turf zones
{
	private _markerName = format ["turf_area_%1", _x];
	private _zone = createTrigger ["EmptyDetector", getMarkerPos _markerName, false];
	_zone setTriggerArea [750, 750, 0, false];
	_zone setTriggerActivation ["ANYPLAYER", "PRESENT", true];
	_zone setTriggerInterval 2;
	_zone setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] call life_fnc_enterActiveTurf", ""];
} forEach ["rodo_flag", "syrta_flag", "panagia_flag", "zaros_flag"];

if (playerSide isEqualTo civilian) then {
	// Cartel Zones
	{
		private _markerName = format ["%1_cartel", _x];
		private _zone = createTrigger ["EmptyDetector", getMarkerPos _markerName, false];
		_zone setTriggerArea [50, 50, 0, false];
		_zone setTriggerActivation ["CIV", "PRESENT", true];
		_zone setTriggerInterval 1;
		private _statements = "(vehicle player) in thislist && !(player getVariable ['ga_isBountyHunter', false]) && license_civ_rebel && (vehicle player isEqualTo player) && !(toLower(primaryWeapon player) in life_nonCartelGuns) && ((count life_gang_data) > 0) && !life_capturingCartel";
		if (_x isEqualTo "arms") then {_statements = _statements + "&& !(call life_fnc_isDominationActive)"};
		_zone setTriggerStatements [_statements, format ["[""%1""] spawn life_fnc_captureCartel",_x],""];
	} forEach ["arms", "drug", "oil", "wongs"];

	// Evidence Lockup
	evidenceTrigger = createTrigger ["EmptyDetector", [20892, 19227, 0], false];
	evidenceTrigger setTriggerArea [200, 200, 0, false];
	evidenceTrigger setTriggerActivation ["CIV", "PRESENT", true];
	evidenceTrigger setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] call life_fnc_evidenceDefense", ""];
	evidenceTrigger setSoundEffect ["$NONE$", "", "", ""]; // Find electocution sound
	evidenceTrigger setTriggerInterval 2;

	//Fort/Boat security
	//Boat
	if (SRV_fortBoatLocked select 1) then {
	boatTrigger = createTrigger ["EmptyDetector", [10493.9,10377.6,0], false];
	boatTrigger setTriggerArea [200, 200, 0, false];
	boatTrigger setTriggerActivation ["CIV", "PRESENT", true];
	boatTrigger setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] call life_fnc_fortDefense", ""];
	boatTrigger setSoundEffect ["$NONE$", "", "", ""]; // Find electocution sound
	boatTrigger setTriggerInterval 2;
	};

	if (SRV_fortBoatLocked select 0) then {
	//Fort
	fortTrigger = createTrigger ["EmptyDetector", [12478.3,15186.7,0], false];
	fortTrigger setTriggerArea [200, 200, 0, false];
	fortTrigger setTriggerActivation ["CIV", "PRESENT", true];
	fortTrigger setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] call life_fnc_fortDefense", ""];
	fortTrigger setSoundEffect ["$NONE$", "", "", ""]; // Find electocution sound
	fortTrigger setTriggerInterval 2;
	};

	//Weed Plants
	private _weedField = createTrigger ["EmptyDetector", getMarkerPos "weed_1", false];
	_weedField setTriggerArea [100, 100, 0, false];
	_weedField setTriggerActivation ["ANYPLAYER", "PRESENT", true];
	_weedField setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	_weedField setTriggerInterval 5;

	//Poppies
	private _heroinField = createTrigger ["EmptyDetector", getMarkerPos "illegal_marker_1_0", false];
	_heroinField setTriggerArea [100, 100, 0, false];
	_heroinField setTriggerActivation ["ANYPLAYER", "PRESENT", true];
	_heroinField setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	_heroinField setTriggerInterval 5;

	//Cotton
	{
		private _markerName = format ["cotton_%1", _x];
		private _cotton = createTrigger ["EmptyDetector", getMarkerPos _markerName, false];
		_cotton setTriggerArea [100, 100, 0, false];
		_cotton setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		_cotton setTriggerInterval 5;
		_cotton setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	} forEach [1,3,4];

	//Tobacco
	{
		private _markerName = format ["tobacco_%1", _x];
		private _tobacco = createTrigger ["EmptyDetector", getMarkerPos _markerName, false];
		_tobacco setTriggerArea [100, 100, 0, false];
		_tobacco setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		_tobacco setTriggerInterval 5;
		_tobacco setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	} forEach [1,2,3];

	//Arms Range
	{
		private _markerName = format ["bomb_field_%1", _x];
		private _bomb = createTrigger ["EmptyDetector", getMarkerPos _markerName, false];
		_bomb setTriggerArea [100, 100, 0, false];
		_bomb setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		_bomb setTriggerInterval 5;
		_bomb setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	} forEach [1,2];

	//Uranium Mine
	private _uraniumMine = createTrigger ["EmptyDetector", getMarkerPos "illegal_marker_4_0", false];
	_uraniumMine setTriggerArea [100, 100, 0, false];
	_uraniumMine setTriggerActivation ["ANYPLAYER", "PRESENT", true];
	_uraniumMine setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	_uraniumMine setTriggerInterval 5;

	//Coke pit
	private _cokepit = createTrigger ["EmptyDetector", [14591.8,20760,0.00143814], false];
	_cokepit setTriggerArea [4, 5, 2.0940981, true];
	_cokepit setTriggerActivation ["CIV", "PRESENT", true];
	_cokepit setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[true] spawn life_fnc_cocainePit", "[false] spawn life_fnc_cocainePit"];
	_cokepit setTriggerInterval 1;

	//Coke Trees
	private _cokeTrees = createTrigger ["EmptyDetector", getMarkerPos "illegal_marker_2_0", false];
	_cokeTrees setTriggerArea [100, 100, 0, false];
	_cokeTrees setTriggerActivation ["ANYPLAYER", "PRESENT", true];
	_cokeTrees setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	_cokeTrees setTriggerInterval 5;

	//Jail Pit
	private _jailCotton = createTrigger ["EmptyDetector", getMarkerPos "corrections", false];
	_jailCotton setTriggerArea [100, 100, 0, false];
	_jailCotton setTriggerActivation ["ANYPLAYER", "PRESENT", true];
	_jailCotton setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	_jailCotton setTriggerInterval 15;

	// Mines
	{
		private _markerName = format ["mine_%1", _x];
		private _zone = createTrigger ["EmptyDetector", getMarkerPos _markerName, false];
		_zone setTriggerArea [100, 100, 0, false];
		_zone setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		_zone setTriggerInterval 5;
		_zone setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	} forEach [1,2,3,4,5,6];

	// Excavation Sites
	{
		private _markerName = format ["shipwreck_marker_%1", _x];
		private _zone = createTrigger ["EmptyDetector", getMarkerPos _markerName, false];
		_zone setTriggerArea [100, 100, 0, false];
		_zone setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		_zone setTriggerInterval 10;
		_zone setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] spawn life_fnc_spawnBushes", "[] call life_fnc_deleteBushes"];
	} forEach [1, 6, 15, 18, 21, 26, 27];

	// gangBoat defence systems
	// The trigger is always built now. It used to be skipped when the boat was under capture as this
	// client connected, and was never rebuilt, so anyone who joined in that window stayed immune all session.
	// life_fnc_gangBoatDefense decides whether the defences are live at the moment of entry.
	if (!isNil "life_gangBoatFortressObject") then {
		gangBoatTrigger = createTrigger ["EmptyDetector", life_gangBoatFortressObject, false];
		gangBoatTrigger setTriggerArea [150, 150, 0, false];
		gangBoatTrigger setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		gangBoatTrigger setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[thisList, thisTrigger] call life_fnc_gangBoatDefense", ""];
		gangBoatTrigger setTriggerInterval 2;
	};


	// Hunting grounds
	huntingGrounds = createTrigger ["EmptyDetector", [14254, 21937, 0], false];
	huntingGrounds setTriggerArea [500, 500, 0, false];
	huntingGrounds setTriggerActivation ["CIV", "PRESENT", true];
	huntingGrounds setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "[[thisList, thisTrigger], 'TON_fnc_huntingGrounds', 2, false, true] call life_fnc_MP;", ""];
	huntingGrounds setSoundEffect ["$NONE$", "", "", "Owl"];
	huntingGrounds setTriggerInterval 5;

	// Speed Cameras
	{
		_x params ["_coords", "_area", "_speedlimit", "_areaName"];
		private _zone = createTrigger ["EmptyDetector", _coords, false];
		_zone setTriggerArea _area;
		_zone setTriggerActivation ["CIV", "PRESENT", true];
		_zone setTriggerStatements [ format ["this && (vehicle player) in thislist && (speed player) > %1", _speedlimit], format ["['%1', speed player, %2] spawn life_fnc_speedCamera", _areaName, _speedlimit], ""];
		_zone setTriggerInterval 1;
	} forEach [
		[[3618, 13116.8, 0], [10, 40, 5.464, true, 10], 50, "Kavala Square"],
		[[4496.78, 14037.7, 0], [10, 30, 56.8217, true, 10], 80, "Outside Kavala"],
		[[12440.3, 15878.2, 0], [10, 40, 82.631, true, 10], 50, "Lakka"],
		[[14365.6, 18023.7, 0], [15, 40, 332.915, true, 10], 80, "Outside Athira"],
		[[21399, 17288.5, 0], [10, 40, 45.062, true, 10], 80, "Paros"],
		[[23312.5, 19724, 0], [10, 40, 54.424, true, 10], 80, "Highway Patrol"],
		[[17186.3, 13096.8, 0], [10, 40, 20.351, true, 10], 50, "Pyrgos"],
		[[20746.1, 8970.15, 0], [10, 40, 145.139, true, 10], 80, "Panagia"],
		[[7640.39, 16192.2, 0], [10, 20, 279.822, true, 10], 80, "Kore"],
		[[19937.9, 11554.5, 0], [10, 40, 157.139, true, 10], 80, "Chalkeia"],
		[[16701.7, 15669.4, 0], [10, 40, 128.351, true, 10], 80, "The Federal Reserve"]
	];
};

// KOS zone warnings
// Illegal zones have a marker and ellipse, filter just the marker so there isn't duplicate triggers
// TODO - maybe add to cartels and free fire zones
{

	private _warningTriggerSize = switch (true) do {
		case ("drugrunner" in _x) : {50}; // drug runner
		case ("Dealer" in _x || "turf_drug" in _x || "wong_" in _x) : {6}; // drug dealer
		default {300}; // default
	};

	private _zone = createTrigger ["EmptyDetector", getMarkerPos _x, false];
	_zone setTriggerArea [_warningTriggerSize, _warningTriggerSize, 0, false];
	_zone setTriggerActivation ["ANYPLAYER", "PRESENT", true];
	_zone setTriggerInterval 3;
	_zone setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "['You are entering a KOS (Kill on Sight) Zone! RDM rules do not apply here and you may be killed without warning! Proceed at your own risk!', 'shortwarning'] spawn life_fnc_handleMessage; if (life_passivemode) then {['disable', [2]] spawn life_fnc_passiveMode;};", ""];
} forEach life_warningMarkers;

// Ambient life warning
{
	private _zone = createTrigger ["EmptyDetector", getMarkerPos _x, false];
	_zone setTriggerArea [300, 300, 0, false];
	_zone setTriggerActivation ["ANYPLAYER", "PRESENT", true];
	_zone setTriggerInterval 2;
	_zone setTriggerStatements ["(((this && ((vehicle player) in thisList)) || (player in thisList))) && !(environmentEnabled select 0)", "enableEnvironment [true, life_envSounds];", "enableEnvironment [life_ambientLifeEnabled, life_envSounds];"];
} forEach ["turtle_1", "turtle_2", "turtle_3"];
