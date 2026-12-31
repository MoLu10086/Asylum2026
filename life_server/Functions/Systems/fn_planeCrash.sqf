// File: fn_planeCrash.sqf
// Author: Henry
// Description: Random Supply Plane crashes

uiSleep (selectRandom [300, 500, 800]);

format ["-RANDOMEVENT- -LOGGED(%1)- Plane Crash Event started", ASY_Server] call A3Log;

// Random Points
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

private _randomCenterPoint = [(selectRandom _centerPoints), 1, 1000, 5, 0, 0.1, 0] call BIS_fnc_findSafePos;

// Spawn crash
private _plane = "Land_HistoricalPlaneWreck_01_F" createVehicle [0, 0, 0];
_plane setPos _randomCenterPoint;
uiSleep 2;
_plane enableSimulationGlobal false;
_plane allowDamage false;

// Spawn Container
private _cratePos = [_randomCenterPoint, 1, 12, 1.5, 0, 0.1, 0, [], [(_randomCenterPoint select 0), (_randomCenterPoint select 1), (_randomCenterPoint select 2) + 1]] call BIS_fnc_findSafePos;
private _crate = "B_CargoNet_01_ammo_F" createVehicle [100, 200, 100];
_crate setPos _cratePos;
waitUntil {uiSleep 1; !(isNull _crate)};
clearWeaponCargoGlobal _crate;
clearMagazineCargoGlobal _crate;
clearBackpackCargoGlobal _crate;
clearItemCargoGlobal _crate;
_crate enableRopeAttach false;

[_plane, 900] call TON_fnc_setCleanTime;
[_crate, 900] call TON_fnc_setCleanTime;

// Physical loot table
private _totalItems = round random [4, 6, 8];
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
	], "50Rnd_570x28_SMG_03", (round random [1, 2, 4])], 9 								//P90s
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
	_crate addItemCargoGlobal _x;
} forEach _lootSpawned;

// Virtual loot table
private _totalItemsV = round random [6, 8, 10];
private _lootSpawnedV = [];
private _lootTableV = [
	["adrenalineShot", (round random [2, 3, 4])], 60,
	["bloodbag", (round random [2, 3, 4])], 60,
	["firstAidKit", (round random [2, 3, 4])], 60,
	["defib", (round random [2, 3, 4])], 50,
	["demoCharge", (round random [1, 2, 3])], 50,
	["lockpick", (round random [10, 15, 20])], 60,
	["redgull", (round random [10, 15, 20])], 60,
	["diamondc", (round random [25, 35, 40])], 60,
	["scotch_0", (round random [30, 35, 40])], 40,
	["scotch_1", (round random [30, 35, 40])], 30,
	["scotch_2", (round random [30, 35, 40])], 20,
	["bank_money", (round random [9000, 12000, 20000])], 25,
	["meth", (round random [10, 15, 20])], 40,
	["oilp", (round random [15, 20, 35])], 40,
	["oilp", (round random [15, 20, 35])], 40,
	// ["bluemeth", (round random [10, 15, 20])], 30,
	// ["cokebrick", (round random [10, 15, 20])], 30,
	["heroinp", (round random [20, 30, 35])], 45,
	["iron_r", (round random [20, 30, 35])], 45,
	["rubber", (round random [6, 8, 12])], 30,
	["turtle", (round random [6, 8, 12])], 30,
	["crankp", (round random [6, 8, 15])], 30,
	["speedbomb", 1], 4,
	["treasure", 1], 4,
	["nitro", 3], 15,
	["diamondf", 5], 15,
	["scotch_2", (round random [15, 20, 35])], 20,
	["moonshine", (round random [15, 20, 35])], 20,
	["goldbar", 1], 8,
	["goldnugget", 1], 12,
	["treasuremap", 1], 8
];

// Generate and add virtual loot
for "_i" from 1 to _totalItemsV do {
	private _itemV = selectRandomWeighted _lootTableV;

	private _index = _lootSpawnedV findIf {(_x select 0) == (_itemV select 0)};
	if (_index isEqualTo -1) then {
		_lootSpawnedV pushBack [(_itemV select 0), (_itemV select 1)];
	} else {
		private _currentAmount = (_lootSpawnedV select _index) select 1;
		(_lootSpawnedV select _index) set [1, _currentAmount + (_itemV select 1)];
	};
};

_crate setVariable ["ga_vehOwners", [["06969420", "Jesse"]], true];
_crate setVariable ["ga_vcap", 1000, true];
_crate setVariable ["ga_supplyPlane", true, true];
_crate setMass 300000;

// Add virtual items & weight for the vehicle
private _totalWeight = 0;
private _itemWeight = 0;
private _vLoot = [_lootSpawnedV, 0];

if !(_vLoot isEqualTo ([[], 0])) then {
	{
		_x params ["_item", "_amount"];
		_itemWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
		_totalWeight = _totalWeight + (_itemWeight * _amount);
	} forEach (_vLoot select 0);

	if !(_totalWeight isEqualTo (_vLoot select 1)) then {
		_vLoot set [1, _totalWeight];
	};
};

_crate setVariable ["ga_vinv", _vLoot, true];

["A plane has recently crashed and may contain illegal items. Secure the crash site and apprehend any looters! Once secure, clean up the crash site and secure the evidence.", "basic"] remoteExec ["life_fnc_handleMessage", west];
["A plane has recently crashed carrying precious cargo! Make your way to the red zone before the police secure the contents or other civilans snatch up the goods!", "basic"] remoteExec ["life_fnc_handleMessage", civilian];

uiSleep 1;

// 300m redzone on crash site location
createMarkerLocal ["plane_crash", _crate];
"plane_crash" setMarkerShapeLocal "ELLIPSE";
"plane_crash" setMarkerSizeLocal [300, 300];
"plane_crash" setMarkerTypeLocal "mil_dot";
"plane_crash" setMarkerBrushLocal "DiagGrid";
"plane_crash" setMarkerColorLocal "ColorRed";
"plane_crash" setMarkerText "Unknown Plane Crash";

createMarkerLocal ["plane_crash2", _crate];
"plane_crash2" setMarkerShapeLocal "ICON";
"plane_crash2" setMarkerTypeLocal "respawn_para";
"plane_crash2" setMarkerSizeLocal [1.3, 1.3];
"plane_crash2" setMarkerColorLocal "ColorBlack";
"plane_crash2" setMarkerText "Unknown Plane Crash";

[_crate, _plane] spawn{
	params [
		["_crate", objNull, [objNull]],
		["_plane", objNull, [objNull]]
	];

	while {alive _crate || !isNull _crate} do {
		"plane_crash" setMarkerPos (getPos _crate);
		"plane_crash2" setMarkerPos (getPos _crate);
		uiSleep 5;
	};

	deleteMarker "plane_crash";
	deleteMarker "plane_crash2";
	deleteVehicle _plane;
	deleteVehicle _crate;
};
format ["-RANDOMEVENT- -LOGGED(%1)- Plane Crash Event Completed", ASY_Server] call A3Log;