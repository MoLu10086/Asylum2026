// File: fn_earthquakeSRV.sqf
// Author: Henry
// Description: Serverside handling of earthquakes

params [
	["_magnitude", 0, [0]],
	["_center", [0, 0, 0], [[]]]
];

format ["-RANDOMEVENT- -LOGGED(%1)- Earthquake Event started", ASY_Server] call A3Log;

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

// Allow for custom quake
_center = if (!(count _center isEqualTo 3) || _center isEqualTo [0, 0, 0]) then {selectRandom _centerPoints} else {_center};
_magnitude = if !(_magnitude in [1, 2, 3, 4, 5]) then {round (random [1, 3, 5])} else {_magnitude};

// Create terrain features
private _smoke = "test_EmptyObjectForSmoke" createVehicle _center;
private _quakeCrack1 = createSimpleObject ["Land_RoadCrack_01_6x2_F", _center];
private _quakeCrack2 = createSimpleObject ["Land_RoadCrack_01_6x2_F", _center];
private _quakeCrack3 = createSimpleObject ["Land_RoadCrack_01_6x2_F", _center];
private _quakeCrater = createVehicle ["Land_ShellCrater_02_extralarge_F", _center, [], 0, "CAN_COLLIDE"];
_quakeCrack1 setDir 0;
_quakeCrack2 setDir 120;
_quakeCrack3 setDir 240;
_quakeCrack1 setObjectScale 20 * _magnitude;
_quakeCrack2 setObjectScale 20 * _magnitude;
_quakeCrack3 setObjectScale 20 * _magnitude;
_quakeCrater setObjectScale 2;

// Create brief cases
private _quakeBriefcase1 = createSimpleObject ["Land_Suitcase_F", [(_center select 0) + 1, (_center select 1), 0]];
private _quakeBriefcase2 = createSimpleObject ["Land_Suitcase_F", [(_center select 0), (_center select 1) + 1, 0]];
private _quakeBriefcase3 = createSimpleObject ["Land_Suitcase_F", [(_center select 0) - 1, (_center select 1), 0]];
private _quakeBriefcase4 = createSimpleObject ["Land_Suitcase_F", [(_center select 0), (_center select 1) - 1, 0]];
_quakeBriefcase1 setPosATL [(_center select 0) + 1, (_center select 1), 1];
_quakeBriefcase2 setPosATL [(_center select 0), (_center select 1) + 1, 1];
_quakeBriefcase3 setPosATL [(_center select 0) - 1, (_center select 1), 1];
_quakeBriefcase4 setPosATL [(_center select 0), (_center select 1) - 1, 1];
_quakeCrater setPosATL [(_center select 0), (_center select 1), 0.75];

// Generate and add virtual loot
{
	_totalItemsV = _magnitude;
	private _lootSpawnedV = [];
	private _lootTableV = [
		["uraniump", (round random [10, 15, 20])],		12,
		["ironore", (round random [15, 20, 25])],		12,
		["diamondc", (round random [10, 15, 20])],		14,
		["diamondf", (round random [5, 10, 15])],		10,
		["copperore", (round random [15, 20, 25])],		12,
		["goldnugget", (round random [1, 2, 3])],		5,
		["treasuremap", (round random [2, 3, 4])],		6,
		["manflesh", (round random [1, 2, 4])],			4,
		["ruby", (round random [15, 20, 25])],			19,
		["element115", 1],									2
	];

	for "_i" from 1 to _totalItemsV do {
		private _itemV = selectRandomWeighted _lootTableV;
		_lootSpawnedV append [[(_itemV select 0), (_itemV select 1)]];
	};
	_x setVariable ["ga_droppedItems", _lootSpawnedV, true];
	[_x, 14400] spawn TON_fnc_setCleanTime;
} forEach [_quakeBriefcase1, _quakeBriefcase2, _quakeBriefcase3, _quakeBriefcase4];

// Notify everyone
[_magnitude, _center] remoteExec ["life_fnc_earthquakeClient", -2];

format ["-RANDOMEVENT- -LOGGED(%1)- Earthquake Event Completed, Magnitude: %1, Center: %2, Loot: %3, %4, %5, %6", _magnitude, _center, _quakeBriefcase1 getVariable ["ga_droppedItems", []], _quakeBriefcase2 getVariable ["ga_droppedItems", []], _quakeBriefcase3 getVariable ["ga_droppedItems", []], _quakeBriefcase4 getVariable ["ga_droppedItems", []]] call A3Log;
