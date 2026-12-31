// File: fn_blackMarketCfg.sqf
// Description: Black market drug houses - every zone produces its drug into a stash
//   whether anybody holds it or not, and only the gang holding the flag can empty
//   it. An uncontrolled zone is worth taking for whatever has piled up in it.
//
//   Taking the flag does not hand the zone over. The first grab opens a contest
//   window that anybody can take the flag during; whoever holds it when the window
//   closes keeps the zone for the lockout. Same shape as the gang turfs.
//
//   Nothing here persists. Every zone starts a restart uncontrolled with an empty
//   stash, so each cycle is a fresh fight for them.

params [
	["_mode", "", [""]],
	["_toFind", "", ["", 0]]
];

// [id, display name, position, drug produced, marker colour when held]
// The drug is the PROCESSED item in every case - these zones hand out the finished article.
private _zones = [
	["bm_meth",    "Meth House",    [21802, 11362, 0], "meth"],
	["bm_heroin",  "Heroin House",  [23624, 23638, 0], "heroinp"],
	["bm_cocaine", "Cocaine House", [12239, 21104, 0], "cocainep"]
];

private _return = switch (_mode) do {
	case "zones": {_zones};

	case "zone": {
		_zones param [_zones findIf {(_x select 0) isEqualTo _toFind}, []]
	};

	// How long standing at the flag takes to take it, seconds. Every grab costs
	// this, the ones during a contest window included.
	case "captureSeconds": {60};

	// How long a contest window stays open once somebody first takes the flag; whoever holds it when the clock runs out keeps the zone.
	case "contestSeconds": {900};

	// How long the winner of a contest is left alone afterwards. No new window can
	// be opened on them until this is up.
	case "lockoutSeconds": {2700};

	// Stash cap as WEIGHT, not item count - same units as a vehicle trunk. Cocaine weighs 3, so a cocaine zone tops out at 166. A full zone stops paying.
	case "stashCap": {500};

	// How far from the flag you have to be to capture, collect or seize.
	case "useRange": {12};

	// The zone drawn on the map, radius in metres. The flag itself still has to be reached to do anything.
	case "zoneRadius": {300};

	// The compound built around every flag, identical at all three, spawned at runtime to avoid colliding with map work. [classname, offset from flag [east, north, up], direction]. Exported from Eden with MapConverter\blackMarketPropsExport.sqf.
	case "props": {[
		["Land_i_Stone_HouseBig_V2_F", [-0.89, -1.82, 0.02], 358],
		["Land_HBarrier_Big_F", [-7.69, -12.55, 0.02], 0],
		["Land_HBarrier_Big_F", [-12.77, -9.33, 0.02], 90.6],
		["Land_HBarrier_Big_F", [-12.88, 6.05, 0.02], 88.7],
		["Land_HBarrier_Big_F", [-9.78, 11.21, 0.02], 179.3],
		["Land_HBarrier_Big_F", [14.33, -6.51, 0.02], 268.8],
		["Land_HBarrier_Big_F", [11.22, -11.66, 0.02], 359.3],
		["Land_HBarrier_Big_F", [8.36, 11.9, 0.02], 177.5],
		["Land_HBarrier_Big_F", [13.58, 8.9, 0.02], 268.1],
		["Land_Cargo_Patrol_V1_F", [-8.01, -7.94, 0.02], 0],
		["Land_Cargo20_military_ruins_F", [8.72, 7.8, 0.02], 202.8],
		["Land_Caravan_01_green_F", [17.09, 8.74, 0.02], 0],
		["Land_LampStreet_small_F", [12.83, -8.94, 0.02], 0],
		["Land_Sign_WarningUnexplodedAmmo_F", [-14.3, -5.66, 0.02], 87.9],
		["CargoNet_01_box_F", [-10.95, 9.18, 0.02], 0],
		["CargoNet_01_box_F", [-10.86, 7.27, 0.02], 0],
		["CargoNet_01_box_F", [-9.07, 8.2, 0.02], 0]
	]};

	// One drug per tick, and the tick shortens as the server fills up.
	// [population below this, seconds between drugs]
	case "tickSeconds": {
		private _population = count allPlayers;

		switch (true) do {
			case (_population < 30): {120};
			case (_population < 60): {90};
			default {45};
		}
	};

	default {0};
};

_return;
