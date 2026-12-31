// File: fn_initCokeCastle.sqf

if (ASY_Server isEqualTo 2) exitWith {};

// Init
private _newCastleParts = [
	// ["a3\structures_f\dominants\castle\castle_01_house_ruin_f.p3d",117.951,[12293.6,8888.2,-2.1283]],
	// ["a3\structures_f\dominants\castle\castle_01_church_ruin_f.p3d",23.2961,[12295,8903.8,-2.2]],
	// ["a3\structures_f\dominants\castle\castle_01_tower_ruins_f.p3d",294.266,[12305,8895.7,-1.5]],
	// ["a3\structures_f\dominants\castle\castle_01_wall_15_f.p3d",33.671,[12313.9,8895.6,-6]],
	//["a3\structures_f\dominants\castle\castle_01_wall_15_f.p3d",130.803,[12319.5,8896.2,-3.21988]],
	// ["a3\structures_f\dominants\castle\castle_01_wall_01_f.p3d",117.656,[12321.7,8882.7,-2.8]],
	// ["a3\structures_f\dominants\castle\castle_01_house_ruin_f.p3d",5.0471,[12291.8,8925.5,-0.499512]],
	// ["a3\structures_f\dominants\castle\castle_01_house_ruin_f.p3d",299.559,[12341.9,8879.3,2.25]],
	// ["a3\structures_f\dominants\castle\castle_01_church_ruin_f.p3d",298.114,[12339.9,8866.7,-0.7]],
	//["a3\structures_f\dominants\castle\castle_01_wall_07_f.p3d",292.419,[12238.7,8903.1,-2]],
	// ["a3\structures_f\dominants\castle\castle_01_wall_04_f.p3d",204.325,[12287,8834.2,-3.95563]],
	//["a3\structures_f\dominants\castle\castle_01_wall_15_f.p3d",45.6015,[12236,8875.9,-2.25836]],
	// ["a3\structures_f\dominants\castle\castle_01_church_ruin_f.p3d",29.7648,[12342.7,8847.1,-0.845703]],
	//["a3\structures_f\dominants\castle\castle_01_wall_02_f.p3d",112.317,[12326,8815.3,-3.1814]],
	// ["a3\rocks_f\sharp\sharprock_wallh.p3d",20,[12340,8865.43,-19]],
	["a3\structures_f\dominants\castle\castle_01_wall_14_f.p3d",356.864,[12312.9,8937.1,-5.55444]],
	["a3\structures_f\dominants\castle\castle_01_wall_09_f.p3d",88.6775,[12267.7,8941,-1.363556]],
	["a3\rocks_f\sharp\sharprock_spike.p3d",25,[12292,8952,-15]],
	["a3\rocks_f\sharp\sharprock_spike.p3d",25,[12244,8923.52,-5]]
];

// Hide objects
{
	hideObjectGlobal _x;
} forEach (nearestTerrainObjects [[12295,8894.38,0.00144958], [], 150]);

// Create objects
{
  _x params ["_xObject", "_xDir", "_xPos"];
	private _asy_obj = createSimpleObject [_xObject, _xPos, false];
	_asy_obj setPosATL _xPos;
	_asy_obj setDir _xDir;
} forEach _newCastleParts;
