// File: initTurfs.sqf
// Initalize turfs on server start
private _query = format ["SELECT name, gang_id, gang_name FROM turfs WHERE server='%1' AND NOT name='fortress' AND NOT name='boatfortress'", ASY_Server];
private _result = [_query, 2, true] call RDB_fnc_asyncCall;
private _turfs = _result;

{
	_x params ["_turf", "_gangID", "_gangName"];
	private _flag = missionNamespace getVariable format ["%1_flag", _turf];
	_flag setVariable ["ga_turf_data", [_gangID, _gangName, false, "Unknown"], true];
} forEach _turfs;

// Randomized Turf Locations
// -- [flag pos, vehicle npc, vehicle dir, shop npc, shop dir, car spawn, car dir, heli spawn, heli dir]
private _panagiaConfig =  selectRandom [
	[[20510.5,8930.56,0.00999451], [20543.4,8905.8,0.159], 240,  [20542.3,8907.31,0.162998], 240, [20522.8,8922.75], 329,   [20544.6,8888], 56.3],
	[[20519.5,8789.47,0],          [20513.7,8798.61,0],    160,  [20512.1,8797.99,0],        160, [20506.2,8786.65], 341.8, [20511.1,8760.93], 216.3],
	[[20399.5,8852.08,0],          [20390.2,8847.25,0],    147,  [20388.7,8846.42,0],        147, [20400.3,8832.53], 72.4,  [20365.1,8844.96], 288],
	[[20682.7,8866.37,0.281258],   [20671.8,8859.98,0],    14.5, [20673.4,8859.45,0],       14.5, [20666.3,8854.04], 287.8, [20693.9,8896.96], 19]
];

panagia_flag setPos (_panagiaConfig select 0);
panagia_car setDir (_panagiaConfig select 2);
panagia_car setPos (_panagiaConfig select 1);
panagia_shop setDir (_panagiaConfig select 4);
panagia_shop setPos (_panagiaConfig select 3);
"turf_label_panagia_flag" setMarkerPos (_panagiaConfig select 0);
"civ_air_9" setMarkerPos (_panagiaConfig select 7);
"civ_air_9" setMarkerDir (_panagiaConfig select 8);
"civ_g_25" setMarkerPos (_panagiaConfig select 5);
"civ_g_25" setMarkerDir (_panagiaConfig select 6);

private _zarosConfig = selectRandom [
	[[8945.81,12086.2,0.0409966], [8951.01,12072.5,0], 359, [8952.67,12072.1,0], 359, [8929.25,12120],   274.610, [8917.63,12054.4], 0],
	[[9029.6,11933.8,0.0409966],  [9032.88,11915.5,0], 350, [9034.53,11915.1,0], 350, [9036.22,11904.5], 81.417,  [9046.35,11958.4], 283.759],
	[[9311.06,11941.6,0],         [9303.93,11935.8,0], 280, [9304,11937.8,0],    280, [9303.51,11926.3], 273.4,   [9318.53,11976.5], 0],
	[[9453,11723.5,0],            [9445.82,11723.9,0], 79,  [9446.17,11722.2,0], 79,  [9463.96,11722.5], 346,     [9478.02,11692.8], 82.5]
];

zaros_flag setPos (_zarosConfig select 0);
zaros_car setDir (_zarosConfig select 2);
zaros_car setPos (_zarosConfig select 1);
zaros_shop setDir (_zarosConfig select 4);
zaros_shop setPos (_zarosConfig select 3);
"turf_label_zaros_flag" setMarkerPos (_zarosConfig select 0);
"civ_air_20" setMarkerPos (_zarosConfig select 7);
"civ_air_20" setMarkerDir (_zarosConfig select 8);
"civ_g_84" setMarkerPos (_zarosConfig select 5);
"civ_g_84" setMarkerDir (_zarosConfig select 6);

private _syrtaConfig = selectRandom [
	[[8587.95,18318.4,0], [8574.84,18306.4,0], 16.4, [8576.07,18305.8,0], 16.4, [8560.08,18306.3],   295, [8547.73,18325.9], 103.8]
];

syrta_flag setPos (_syrtaConfig select 0);
syrta_car setDir (_syrtaConfig select 2);
syrta_car setPos (_syrtaConfig select 1);
syrta_shop setDir (_syrtaConfig select 4);
syrta_shop setPos (_syrtaConfig select 3);
"turf_label_syrta_flag" setMarkerPos (_syrtaConfig select 0);
"civ_air_8" setMarkerPos (_syrtaConfig select 7);
"civ_air_8" setMarkerDir (_syrtaConfig select 8);
"civ_g_23" setMarkerPos (_syrtaConfig select 5);
"civ_g_23" setMarkerDir (_syrtaConfig select 6);

private _rodoConfig =  selectRandom [
	[[18768.6,16678.4,-0.00200272], [18779.8,16688.4,0],        229, [18778.6,16689.8,0],      229, [18759.9,16671.4], 336,   [18753.9,16686], 333.5],
	[[18827.4,16526.1,0],           [18832.2,16514.9,0],        1.7, [18833.9,16514.9,0],      1.7, [18820.1,16505.9], 269.5, [18838.7,16498], 182],
	[[18682.8,16567.8,0],           [18683,16570.7,0],          235, [18682,16572,0],      235, [18651.2,16569.4], 49,    [18650.4,16552.9], 337],
	[[18875.6,16665.8,0],           [18865.7,16663.3,0.147409], 256, [18865.5,16665,0.157606], 256, [18855.5,16639.2], 305,   [18840.1,16646.3]]
];
rodo_flag setPos (_rodoConfig select 0);
rodo_car setDir (_rodoConfig select 2);
rodo_car setPos (_rodoConfig select 1);
rodo_shop setDir (_rodoConfig select 4);
rodo_shop setPos (_rodoConfig select 3);
"turf_label_rodo_flag" setMarkerPos (_rodoConfig select 0);
"civ_air_11" setMarkerPos (_rodoConfig select 7);
"civ_air_11" setMarkerDir (_rodoConfig select 8);
"civ_g_28" setMarkerPos (_rodoConfig select 5);
"civ_g_28" setMarkerDir (_rodoConfig select 6);

rodo_flag setVariable ["captureCooldownEnd", -1850, true];
syrta_flag setVariable ["captureCooldownEnd", -1850, true];
panagia_flag setVariable ["captureCooldownEnd", -1850, true];
zaros_flag setVariable ["captureCooldownEnd", -1850, true];

// Handle turf pops
private _toCap = [zaros_flag, rodo_flag, syrta_flag, panagia_flag];
private _delay = random [1530, 1700, 1880];

while {count _toCap > 0} do {
	uiSleep _delay;

	// Make random turf capturable
	private _selectedTurf = selectRandom _toCap;
	_toCap deleteAt (_toCap findIf {_x isEqualTo _selectedTurf});

	_selectedTurf getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] params [
		["_gangID", -1, [0]],
		["_gangName", "Unknown", [""]],
		["_active", false, [false]],
		["_playerCapturer", "Unknown", [""]]
	];

	[_selectedTurf] spawn TON_fnc_turfSRV;
};