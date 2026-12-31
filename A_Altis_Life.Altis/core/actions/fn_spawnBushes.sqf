// File: fn_spawnBushes.sqf
// Author: Fitz
// Description: Handles clientside spawning of bonus drug bushes

private _mineMarkers = ["mine_1", "mine_2", "mine_3", "mine_4", "mine_5", "mine_6"];
private _shipwreckMarkers = ["shipwreck_marker_1", "shipwreck_marker_6", "shipwreck_marker_15", "shipwreck_marker_18", "shipwreck_marker_21", "shipwreck_marker_26", "shipwreck_marker_27"];
private _tobaccoField = ["tobacco_1", "tobacco_2", "tobacco_3"];
private _cottonField = ["cotton_1", "cotton_3", "cotton_4"];
private _bombField = ["bomb_field_1", "bomb_field_2"];

private _nearbyMineMarker = _mineMarkers param [_mineMarkers findIf {(player distance (getMarkerPos _x)) < 170}, ""];
private _nearbyShipwreckMarker = _shipwreckMarkers param [_shipwreckMarkers findIf {(player distance (getMarkerPos _x)) < 125}, ""];

private _nearbytobacco = _tobaccoField param [_tobaccoField findIf {(player distance (getMarkerPos _x)) < 125}, ""];
private _nearbycotton = _cottonField param [_cottonField findIf {(player distance (getMarkerPos _x)) < 125}, ""];
private _nearbybomb = _bombField param [_bombField findIf {(player distance (getMarkerPos _x)) < 125}, ""];

private _zone = switch (true) do {
	case (player distance (getMarkerPos "weed_1") < 170): {"weed_1"};
	case (player distance (getMarkerPos "illegal_marker_2_0") < 170): {"illegal_marker_2_0"};
	case (player distance (getMarkerPos "illegal_marker_1_0") < 170): {"illegal_marker_1_0"};
	case (player distance (getMarkerPos "illegal_marker_4_0") < 170): {"illegal_marker_4_0"};
	case (_nearbyMineMarker isNotEqualTo ""): {_nearbyMineMarker};
	case (_nearbyShipwreckMarker isNotEqualTo ""): {_nearbyShipwreckMarker};
	case (player distance (getMarkerPos "bomb_field_1") < 170): {"bomb_field_1"};

	case (player distance (getMarkerPos "tobacco_1") < 170): {"tobacco_1"};
	case (player distance (getMarkerPos "cotton_1") < 170): {"cotton_1"};
	case (player inPolygon life_jailPoly) : {"corrections"};

	case (_nearbytobacco isNotEqualTo ""): {_nearbytobacco};
	case (_nearbycotton isNotEqualTo ""): {_nearbycotton};
	case (_nearbybomb isNotEqualTo ""): {_nearbybomb};

	default {""};
};

if (_zone isEqualTo "") exitWith {};

private _getAsset = {
	params ["_zone"];

	private _quarryRockChances = ["Land_Cliff_stone_small_F", 0.40, "Land_LavaStone_small_F ", 0.50,"Land_Limestone_01_03_F", 0.10];
	private _highQieldRockChances = ["Land_Cliff_stone_small_F", 0.20,"Land_LavaStone_small_F", 0.40,"Land_Limestone_01_03_F", 0.40];
	private _excavationChances = ["Land_garbagebarrel_02_f", 0.20, "Land_woodencrate_01_f", 0.50, "Land_plasticcase_01_small_f", 0.30];
	private _bombRangeChances =  ["Land_GarbageBarrel_02_buried_F", 0.20, "Land_GarbageHeap_01_F", 0.30 , "Land_JunkPile_F", 0.30];

	private _asset = switch (_zone) do {
		case "weed_1" : {"images\g_cannabis.paa"};
		case "illegal_marker_1_0" : {"images\g_poppy.paa"};
		case "cotton_1" : {"images\g_cotton.paa"};
		case "cotton_3" : {"images\g_cotton.paa"};
		case "cotton_4" : {"images\g_cotton.paa"};

		case "corrections" :  {"images\g_cotton.paa"};
		case "tobacco_1" : {"images\g_tobacco.paa"};
		case "tobacco_2" : {"images\g_tobacco.paa"};
		case "tobacco_3" : {"images\g_tobacco.paa"};


		case "mine_1" : {selectRandomWeighted _highQieldRockChances};
		case "mine_2" : {selectRandomWeighted _quarryRockChances};
		case "mine_3" : {selectRandomWeighted _quarryRockChances};
		case "mine_4" : {selectRandomWeighted _quarryRockChances};
		case "mine_5" : {selectRandomWeighted _quarryRockChances};
		case "mine_6" : {selectRandomWeighted _highQieldRockChances};
		case "illegal_marker_4_0" : {"Land_RM_boulder2"};
		case "bomb_field_1" : {selectRandomWeighted _bombRangeChances};
		case "bomb_field_2" : {selectRandomWeighted _bombRangeChances};

		default {selectRandomWeighted _excavationChances};
	};
	_asset;
};

[] call life_fnc_deleteBushes;

private _sprite = _zone in ["illegal_marker_1_0", "weed_1","cotton_1","tobacco_1","corrections","tobacco_2","tobacco_3","cotton_3","cotton_4"];
private _radius = 75;
private _maximumSpawns = 45;
private _cocaine = (player distance (getMarkerPos "illegal_marker_2_0") < 170);
if (_zone isEqualTo "corrections") then {_radius = 35; _maximumSpawns = 32; };

life_gather_spawned = true;

while {life_gather_spawned} do {
	if ((time - life_gather_spawned_time) > 60) then {
		private _spawned = count life_spawnedGatherObjects;
		private _amountToSpawn = _maximumSpawns - _spawned;

		for "_i" from 1 to _amountToSpawn do {
			private _pos = getMarkerPos _zone getPos [random [1, 30, _radius], random [0, 179, 359]];
			if (_zone == "corrections") then {
				_pos = [16734.5,13617.1,0];
				_pos set [0, (_pos select 0) + ((random 29) - 14)];
				_pos set [1, (_pos select 1) + ((random 29) - 14)];
			};
			private _asset = [_zone] call _getAsset;

			//Coke Trees
			if (_cocaine) then {

				//private _asy_pos = [[11564,16342.2,0.00143814], 1, 50, 0.5, 0, 0, 0, [], [11564,16342.2,0.00143814]] call BIS_fnc_findSafePos;
				//_asy_pos set [2,37.5];

				private _asy_obj = createSimpleObject ["a3\vegetation_f_exp\crop\t_cacao_ripe_f.p3d", _pos, true];
				_asy_obj setObjectScale random [1, 1.5, 2];
				_asy_obj setPosATL [(_pos select 0), (_pos select 1), 0];
				life_spawnedGatherObjects pushBack _asy_obj;

			};

			if !(_cocaine) then {

			if !(_sprite) then {
				private _asy_obj = _asset createVehicleLocal _pos;
				_asy_obj enableSimulation false;
				_asy_obj allowDamage false;
				_asy_obj setVectorUp [0,0,1];
				player reveal _asy_obj;

				life_spawnedGatherObjects pushBack _asy_obj;
			} else {
				for "_s" from 0 to 3 do {
					private _asy_obj = "UserTexture_1x2_F" createVehicleLocal _pos;
					_asy_obj setPos [getPos _asy_obj select 0, getPos _asy_obj select 1, 0.2];
					_asy_obj setObjectTexture [0, _asset];
					_asy_obj setDir ((_s * 90) + 45);
					_asy_obj enableSimulation false;
					_asy_obj allowDamage false;
					_asy_obj setVectorUp [0,0,1];
					player reveal _asy_obj;
					life_spawnedGatherObjects pushBack _asy_obj;
				};
			};
		};

		life_gather_spawned_time = time;
	};

	uiSleep 5;
};
};