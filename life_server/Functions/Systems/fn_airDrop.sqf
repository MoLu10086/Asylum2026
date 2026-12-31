// File: fn_airDrop.sqf
// Author: Henry
// Description: Battlegrounds style airdrop script, called when a cartel is captured

params [
	["_gangID", 0, [0]]
];

// limits drops to 20 min apart
if (life_airDrop_last > serverTime - 1200) exitWith {};
if ((serverCycleLength - (serverTime - serverStartTime)) <= 900) exitWith {}; // If about to restart, dont show

// 14% drop rate
if !((floor (random 7)) isEqualTo 0) exitWith {};

// Limit to 1 drop on map
if !(isNull rebelAirDrop) then {
	deleteVehicle rebelAirDrop;
	deleteMarker "AirDrop1";
	deleteMarker "AirDrop2";
};

// Reset variables
life_airDrop_last = serverTime + 150;
publicVariable "life_airDrop_last";

[[0, 1], "The rebels are dropping an airdrop filled with weapons! Look up for a plane!"] remoteExec ["life_fnc_broadcast", civilian];

// Compacted Path Generator
private _centerPoints = [
	[10998, 12013, 0],
	[9990, 7993, 0],
	[8002, 14996, 0],
	[11994, 17974, 0],
	[20989, 14721, 0],
	[23009, 18201, 0],
	[19004, 11026, 0],
	[6966, 18985, 0],
	[15984, 19005, 0],
	[5999, 13006, 0],
	[9993, 14025, 0],
	[7988, 13014, 0],
	[11994, 15997, 0],
	[9993, 16992, 0],
	[18998, 13002, 0],
	[16996, 9996, 0],
	[19003, 9003, 0],
	[21003, 12003, 0],
	[16993, 16010, 0],
	[20000, 18004, 0],
	[21988, 16010, 0],
	[23001, 20005, 0],
	[23988, 22012, 0],
	[26998, 22005, 0],
	[12014, 20013, 0],
	[9969, 20001, 0],
	[13997, 21006, 0],
	[4990, 15983, 0],
	[6996, 17017, 0],
	[14005, 17007, 0],
	[12005, 8013, 0],
	[10996, 8996, 0],
	[20995, 7491, 0],
	[18987, 15006, 0],
	[7985,22627,0]
];

private _randomCenterPoint = [(selectRandom _centerPoints), 1, 1000, 1, 0, 0, 0, [], [[16993, 16010, 0], [16993, 16010, 0]]] call BIS_fnc_findSafePos;

private _randomDirection = floor (random 360);
private _fixedDistance = 5000;

private _startPoint = [
	floor ((_randomCenterPoint select 0) - (cos (_randomDirection) * _fixedDistance)),
	floor ((_randomCenterPoint select 1) - (sin (_randomDirection) * _fixedDistance)),
	400
];
private _endPoint = [
	floor ((_randomCenterPoint select 0) + (cos (_randomDirection) * _fixedDistance)),
	floor ((_randomCenterPoint select 1) + (sin (_randomDirection) * _fixedDistance)),
	400
];

// Spawn airplane on path
[_startPoint,_endPoint, 400, "LIMITED", "B_T_VTOL_01_infantry_F", CIVILIAN] call BIS_fnc_ambientFlyBy;
private _airplane = (_startPoint nearEntities ["B_T_VTOL_01_infantry_F", 500]) param [0, objNull]; //credit to gnashes

[_airplane, 900] call TON_fnc_setCleanTime;
_airplane allowDammage false;

uisleep 90;

// Spawn airdrop
rebelAirDrop = "B_CargoNet_01_ammo_F" createVehicle [0, 0, 0];
clearWeaponCargoGlobal rebelAirDrop;
clearMagazineCargoGlobal rebelAirDrop;
clearBackpackCargoGlobal rebelAirDrop;
clearItemCargoGlobal rebelAirDrop;
rebelAirDrop enableRopeAttach false;

// Set variable
rebelAirDrop setVariable ["ga_rebelAirDrop", true, true];

[_airplane] spawn{
	params ["_airplane"];

	// Spawn parachute
	private _parachute = "B_Parachute_02_F" createVehicle [0, 0, 0];
	rebelAirDrop setPos [(getPos _airplane) select 0, (getPos _airplane) select 1, 350];
	_parachute setPos (getPos rebelAirDrop);
	_parachute attachTo [rebelAirDrop];

	uiSleep 1.5;
	detach _parachute;
	rebelAirDrop attachTo [_parachute, [0, 0, 1]];
};

// Physical loot table
private _totalItems = round random [2, 4, 6];
private _lootSpawned = [];
private _lootTable = [
	["V_HarnessOGL_brn", nil, nil], 5,													//Suicide vest
	[selectRandom [
		"HandGrenade",
		"MiniGrenade"
	], nil, nil], 7, 																	//Grenades
	["arifle_Katiba_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 13, 	//Katiba
	["arifle_ARX_hex_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 13, 	//Type 115
	["LMG_Mk200_F", "200Rnd_65x39_cased_Box", (round random [1, 2, 4])], 7, 			//MK200
	["LMG_03_F", "200Rnd_556x45_Box_F", (round random [1, 2, 4])], 7, 					//LIM
	["launch_RPG7_F", "RPG7_F", (round random [1, 1, 3])], 5, 							//RPG-7
	[selectRandom [
		"srifle_DMR_03_multicam_F",
		"srifle_EBR_F",
		"arifle_SPAR_03_snd_F"
	], "20Rnd_762x51_Mag", (round random [5, 7, 10])], 13, 								//762mm rifles
	["arifle_AK12_F", "75rnd_762x39_AK12_Mag_F", (round random [2, 3, 4])], 8, 			//AK-12
	[selectRandom [
		"arifle_MXC_Black_F",
		"arifle_MX_F"
	], "30Rnd_65x39_caseless_mag", (round random [1, 2, 4])], 13, 						//BH rifles
	[selectRandom [
		"SMG_03C_TR_khaki",
		"SMG_03_TR_khaki"
	], "50Rnd_570x28_SMG_03", (round random [1, 2, 4])], 9, 								//P90s
	[selectRandom [
		"arifle_MSBS65_Mark_F",
		"arifle_MSBS65_F"
	], "30Rnd_65x39_caseless_msbs_mag", (round random [2, 4, 6])], 9 								// CMR's
];

// Generate and add physical loot
for "_i" from 1 to _totalItems do {
	private _item = selectRandomWeighted _lootTable;
	_lootSpawned append [[(_item select 0), 1]];
	if (!isNil {_item select 1;}) then {
		_lootSpawned append [[_item select 1, _item select 2]];
	};
	_lootSpawned append [[selectRandom ["optic_Arco_blk_F", "optic_MRCO", "optic_hamr"], 1]];
};

{
	rebelAirDrop addItemCargoGlobal _x;
} forEach _lootSpawned;

// Virtual loot table
private _totalItemsV = round random [3, 5, 8];
private _lootSpawnedV = [];
private _lootTableV = [
	["lockpick", (round random [10, 15, 20])], 48,
	["redgull", (round random [10, 15, 20])], 24,
	["bloodbag", (round random [10, 15, 20])], 24,
	["firstAidKit", (round random [10, 15, 20])], 24,
	["speedbomb", 1], 4
];

// Generate and add virtual loot
for "_i" from 1 to _totalItemsV do {
	private _itemV = selectRandomWeighted _lootTableV;
	_lootSpawnedV append [[(_itemV select 0), (_itemV select 1)]];
};

rebelAirDrop setVariable ["ga_vehOwners", [["76561198990000001", "Asylum"]], true];
rebelAirDrop setVariable ["ga_vcap", 500, true];
rebelAirDrop setVariable ["ga_vinv", [_lootSpawnedV, 1000], true];

_airplane allowDamage true;
private _aiCrew = crew _airplane;
{_x setDamage 1;} forEach _aiCrew;

[[0, 1], "The plane was shot down and is dropping an airdrop! Go fight for it in the red zone!"] remoteExec ["life_fnc_broadcast", civilian];

uiSleep 1;

// Temporary 300m redzone on airdrop location
createMarkerLocal ["AirDrop1", rebelAirDrop];
"AirDrop1" setMarkerShapeLocal "ELLIPSE";
"AirDrop1" setMarkerSizeLocal [300, 300];
"AirDrop1" setMarkerTypeLocal "mil_dot";
"AirDrop1" setMarkerBrushLocal "DiagGrid";
"AirDrop1" setMarkerColorLocal "ColorRed";
"AirDrop1" setMarkerText "Rebel Airdrop";

createMarkerLocal ["AirDrop2", rebelAirDrop];
"AirDrop2" setMarkerShapeLocal "ICON";
"AirDrop2" setMarkerTypeLocal "respawn_para";
"AirDrop2" setMarkerSizeLocal [1.3, 1.3];
"AirDrop2" setMarkerColorLocal "ColorBlack";
"AirDrop2" setMarkerText "Rebel Airdrop";

waitUntil {uiSleep 3; ((getPosATL rebelAirDrop) select 2) < 70};

// Attach smoke1 and flare1
private _flare1 = "F_20mm_White" createVehicle [0, 0, 0];
_flare1 attachTo [rebelAirDrop, [0, 0, 1.5]];
private _smoke1 = "SmokeShellRed" createVehicle [0, 0, 0];
_smoke1 attachTo [rebelAirDrop, [0, 0, 1]];

waitUntil {uiSleep 3; (getPosATL rebelAirDrop select 2 < 15)};

// Attach smoke2 and flare2
private _flare2 = "F_20mm_White" createVehicle [0, 0, 0];
_flare2 attachTo [rebelAirDrop, [0, 0, 1.5]];
private _smoke2 = "SmokeShellRed" createVehicle [0, 0, 0];
_smoke2 attachTo [rebelAirDrop, [0, 0, 1]];

[[0, 1], "The rebel crate has landed! It will unlock itself in 10 minutes!"] remoteExec ["life_fnc_broadcast", civilian];

[] spawn{
	while {alive rebelAirDrop} do {
		"AirDrop1" setMarkerPos (getPos rebelAirDrop);
		"AirDrop2" setMarkerPos (getPos rebelAirDrop);

		// Teleport it back to land
		if (surfaceIsWater (getPos rebelAirDrop)) then {
			private _landArea = [(getPos rebelAirDrop), 1, 1000, 1, 0, 0, 0, [], [[12629, 8033, 5], [12629, 8033, 5]]] call BIS_fnc_findSafePos;
			rebelAirDrop setPos [_landArea select 0, _landArea select 1, 10];
		};
		uiSleep 5;
	};
};

uiSleep 10;
rebelAirDrop setMass 300000;
format ["-RANDOMEVENT- -LOGGED(%1)- Rebel Air Drop Event Completed", ASY_Server] call A3Log;