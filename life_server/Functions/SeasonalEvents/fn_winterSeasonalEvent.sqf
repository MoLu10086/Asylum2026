// Author: WitZ
// File: fn_winterSeasonalEvent.sqf
// Description: Santa is coming.

// Santa sledge crash
private _height = 175;
private _startPoint = [1478.81,14000.91,200];
private _red = "#(rgb,8,8,3)color(0.259,0.004,0.004,1)";
private _green = "#(rgb,8,8,3)color(0.004,0.259,0.008,1)";

private _wayPointOrder = [
	[[3957.42,13584.5,200],"LIMITED"],[[1729.48,14065.6,200],"FULL"],[[4336.61,12775,200],"LIMITED"],[[12366.1,17723,200],"FULL"],[[15266.8,19403.7,200],"LIMITED"],[[12853,20405.4,200],"LIMITED"],[[15509,16858.3,200],"LIMITED"],[[16353.4,13949.9,200],"FULL"],[[17099.7,11550.8,200],"LIMITED"],[[24918.5,20307.4,200],"FULL"],[[25790.5,21530.5,200],"LIMITED"]
];

private _lastPoint = [
	[13215.3,19068.2,200],[12888.8,18040.7,200],[13944.6,17637.1,200],[7958.25,17584.5,200],[6167.89,12969.9,200],[10136.3,13333.2,200],[10854.4,9519.02,200],[16951.2,19104.6,200],[18207.7,17000,200],[19215.2,16096.7,200],[18787,13541.6,200],[20064.5,17727.3,200],[19262.3,12602,200],[19773.3,11421,200],[10303.5,14956.7,200],[11243.6,17062.2,200]
];

private _crashLocation = selectRandom _lastPoint;
_wayPointOrder pushBack [_crashLocation,"LIMITED"];

uiSleep (selectRandom [1800, 2900, 3600, 4000]);

waitUntil {uiSleep 30; (count allPlayers >= 50)};

format ["-RANDOMEVENT- -LOGGED(%1)- Winter Event Started", ASY_Server] call A3Log;

["<t align='center'><t color='#ff33cc' size='1.5' align='center'>WINTER EVENT</t><br/><br/>Santa Claus has arrived in the lands of Altis! He is bringing joy and good cheer to the people of the island. <br/><br/>Santa Claus will be flying over all the major cities!</t>", "event"] remoteExec ["life_fnc_handleMessage", civilian];

[objNull, "eventSanta", true] remoteExec ["life_fnc_playSound", civilian];

// Create the vehicle
private _direction = _startPoint getDir ((_wayPointOrder select 0) select 0);
private _vehicleContainer = [_startPoint, _direction, "B_T_VTOL_01_infantry_F", civilian] call BIS_fnc_spawnVehicle;
_vehicleContainer params ["_vehicle", "_vehicleCrew", "_vehicleGroup"];

[_vehicle, 3600] call TON_fnc_setCleanTime;

_vehicle allowDammage false;
_vehicle disableAi "TARGET";
_vehicle disableAi "AUTOTARGET";
_vehicle setCaptive true;
_vehicleGroup allowFleeing 0;

_vehicle flyInHeight _height;

_vehicle lock 2;

{ _x allowDammage false; } forEach (crew _vehicle); 

clearWeaponCargoGlobal _vehicle;
clearMagazineCargoGlobal _vehicle;
clearBackpackCargoGlobal _vehicle;
clearItemCargoGlobal _vehicle;

// Waypoints
{
	_x params ["_pos", "_speed"];

	private _waypoint = _vehicleGroup addWaypoint [_pos, 0, _forEachIndex + 1];
	_waypoint setWaypointType "MOVE";
	_waypoint setWaypointBehaviour "CARELESS";
	_waypoint setWaypointCombatMode "BLUE";
	_waypoint setWaypointSpeed _speed;
} forEach _waypointOrder;

_vehicle setObjectTextureGlobal [0, _red];
_vehicle setObjectTextureGlobal [1, _green];
_vehicle setObjectTextureGlobal [2, _green];
_vehicle setObjectTextureGlobal [3, _red];

[_vehicle] spawn {
	params["_vehicle"];

	private _marker = createMarkerLocal ["santatracker", _vehicle];
	_marker setMarkerTypeLocal "mil_dot";
	_marker setMarkerColorLocal "ColorGreen";
	_marker setMarkerText "Santa Claus";

	while {true} do {
		if (isNull _vehicle || isNull (driver _vehicle)) exitWith {deleteMarker _marker};

		_marker setMarkerPos _vehicle;

		uiSleep 10;
	};
};

private _totalWaypoints = count (waypoints _vehicleGroup);
private _timer = time;

// Wait for vehicle to be at end location
waitUntil {uiSleep 5; (currentWaypoint _vehicleGroup) >= _totalWaypoints && {(_vehicle distance2D _crashLocation) <= 450 || (getPosATL _vehicle) select 2 < 5 || (time - _timer) > 120}};


private _getDriver = driver _vehicle;
_getDriver forceWeaponFire ["CMFlareLauncher_Triples", "AIBurst"];
_getDriver action ["LandGear", _vehicle];


{ _vehicle deleteVehicleCrew _x } forEach (crew _vehicle); 

_vehicle setDamage [0.9, false];
_vehicle setFuel 0;


["<t align='center'><t color='#ff33cc' size='1.5' align='center'>WINTER EVENT</t><br/><br/>Santa's sledge has been shot down by the government's air defenses, but luckily Santa Claus was unharmed. <br/><br/>The crash location will soon be marked on your map.</t>", "event"] remoteExec ["life_fnc_handleMessage", civilian];

[_vehicle, 3600] call TON_fnc_setCleanTime;


_timer = time;
waitUntil {uiSleep 3; (getPosATL _vehicle) select 2 < 2.5 || (time - _timer) > 35};

_vehicle setVelocity [0, 0, 0];

_timer = time;
waitUntil {uiSleep 3; (getPosATL _vehicle) select 2 < 2.5 || (time - _timer) > 15};

_vehicle setVelocity [0, 0, 0];
_vehicle animateDoor ['Door_1_source', 1];

uiSleep 3;

_vehicle enableSimulationGlobal false;

uiSleep 1;

private _marker = createMarkerLocal ["Santa1", _vehicle];
_marker setMarkerShapeLocal "ELLIPSE";
_marker setMarkerSizeLocal [300, 300];
_marker setMarkerTypeLocal "mil_dot";
_marker setMarkerBrushLocal "DiagGrid";
_marker setMarkerColor "ColorEAST";

_marker = createMarkerLocal ["Santa2", _vehicle];
_marker setMarkerShapeLocal "ICON";
_marker setMarkerTypeLocal "mil_warning";
_marker setMarkerSizeLocal [1.3, 1.3];
_marker setMarkerColorLocal "ColorRed";
_marker setMarkerText " Santa crash location";

// Loot
private _crates = [[-10.8418,10.3075,0],[9.75,17.4464,0],[12.1445,-11.5829,0],[-5.11914,-15.3663,0]];

private _totalPlayers = count allPlayers;
_totalCrates = switch (true) do {
	case (_totalPlayers >= 75): {4};
	case (_totalPlayers >= 50): {3};
	case (_totalPlayers >= 25): {2};
	default {1};
};

private _selectedCrates = [];
for "_i" from 1 to _totalCrates do {
	private _randomCrate = selectRandom _crates;
	_selectedCrates pushBack _randomCrate;

	_crates deleteAt (_crates find _randomCrate);
};

private _lootFunction = {
	params["_crate"];

	// Physical loot
	private _totalItems = round random [2, 4, 6];
	private _lootSpawned = [];
	private _lootTable = [
		["LMG_Zafir_F", "150Rnd_762x54_Box", selectRandom [1, 2]], 3,
		["V_HarnessOGL_brn", nil, nil], 3,
		["LMG_Mk200_F", "200Rnd_65x39_cased_Box", (round random [1, 2, 4])], 7,
		[selectRandom ["HandGrenade","MiniGrenade"], nil, nil], 7, //Grenades
		["arifle_Katiba_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 13,
		["arifle_ARX_hex_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 13,
		["LMG_03_F", "200Rnd_556x45_Box_F", (round random [1, 2, 4])], 6,
		["launch_RPG7_F", "RPG7_F", (round random [1, 1, 3])], 5,
		[selectRandom ["srifle_DMR_03_multicam_F","srifle_EBR_F","arifle_SPAR_03_snd_F"], "20Rnd_762x51_Mag", (round random [5, 7, 10])], 13,
		["arifle_AK12_F", "75rnd_762x39_AK12_Mag_F", (round random [2, 3, 4])], 8,
		[selectRandom ["arifle_MXM_F","arifle_MX_F"], "30Rnd_65x39_caseless_mag", (round random [1, 2, 4])], 13,
		[selectRandom ["SMG_03C_TR_khaki","SMG_03_TR_khaki"], "50Rnd_570x28_SMG_03", (round random [1, 2, 4])], 9
	];

	for "_i" from 1 to _totalItems do {
		private _item = selectRandomWeighted _lootTable;
		_lootSpawned append [[(_item select 0), 1]];
		if (!isNil {_item select 1;}) then {
			_lootSpawned append [[_item select 1, _item select 2]];
		};
		_lootSpawned append [[selectRandom ["optic_Arco_blk_F", "optic_MRCO", "optic_hamr"], 1]];
	};

	{
		_crate addItemCargoGlobal _x;
	} forEach _lootSpawned;

	// Virtual loot
	private _totalItemsV = round random [3, 5, 8];
	private _lootSpawnedV = [];
	private _lootTableV = [
		["redgull", (round random [10, 15, 20])], 20,
		["lockpick", (round random [10, 15, 20])], 30,
		["bloodbag", (round random [10, 15, 20])], 15,
		["firstAidKit", (round random [10, 15, 20])], 15,
		["goldnugget", 1], 4,
		["goldbar", 1], 2,
		["speedbomb", 1], 3,
		["ignitionbomb", 1], 3,
		["remotekillswitch", 1], 5,
		["phonebomb", 1], 3
	];

	for "_i" from 1 to _totalItemsV do {
		private _itemV = selectRandomWeighted _lootTableV;
		_lootSpawnedV append [[(_itemV select 0), (_itemV select 1)]];
	};

	_crate setVariable ["ga_vinv", [_lootSpawnedV, 1000], true];
};

SRV_winterEvent = [true, serverTime];
publicVariable "SRV_winterEvent";

private _eventCleanup = [_vehicle];

{
	private _pos = _vehicle modelToWorld _x;
	private _crate = "I_E_CargoNet_01_ammo_F" createVehicle _pos;

	waitUntil { uiSleep 0.1; !isNull _crate };

	_crate allowDammage false;
	_crate enableRopeAttach false;

	clearWeaponCargoGlobal _crate;
	clearMagazineCargoGlobal _crate;
	clearBackpackCargoGlobal _crate;
	clearItemCargoGlobal _crate;

 	_crate setVariable ["ga_santaLoot", true, true];
	_crate setVariable ["ga_vehOwners", [["76561198990000001", "Asylum"]], true];
	_crate setVariable ["ga_vcap", 500, true];

	[_crate] call _lootFunction;

	_crate setObjectTextureGlobal [0, _red];
	_crate setObjectTextureGlobal [1, _red];
	_crate setObjectTextureGlobal [2, _green];

	_eventCleanup pushBack _crate;
} forEach _selectedCrates;

["<t align='center'><t color='#ff33cc' size='1.5' align='center'>WINTER EVENT</t><br/><br/>Some of the locked crates have fallen out of the wreckage, they will automatically unlock in 10 minutes. <br/><br/>Grab all the loot before it disappears!</t>", "event"] remoteExec ["life_fnc_handleMessage", civilian];

uiSleep 3600;

["<t align='center'><t color='#ff33cc' size='1.5' align='center'>WINTER EVENT</t><br/><br/>Santa Claus had to leave the island of Altis, he said goodbye to the citizens of Altis and set off to repair his sledge. He promised to come back next year and bring more presents. <br/><br/>Happy Christmas everyone!</t>", "event"] remoteExec ["life_fnc_handleMessage", civilian];

{
	if (!isNull _x) then {
		deleteVehicle _x;
	};
} forEach _eventCleanup;

{ deleteMarker _x } forEach ["Santa1", "Santa2"];

format ["-RANDOMEVENT- -LOGGED(%1)- Winter Event Completed", ASY_Server] call A3Log;
