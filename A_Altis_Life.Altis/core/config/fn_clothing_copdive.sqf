// File: fn_clothing_copdive.sqf
// Author: Tonic
// Description: Master configuration file for Altis Diving Shop.

params [
	["_filter", 0, [0]]
];
// Classname, Custom Display name (use nil for Cfg->DisplayName, price

// Shop Title Name
ctrlSetText [3103, "Cop Diving Shop"];

private _ret = [];
switch (_filter) do {
	// Uniforms
	case 0:
	{
		_ret = [
			["U_B_Wetsuit", nil, 250]
		];
		if (call life_donorLevel >= 4) then {
			_ret pushBack ["U_O_Wetsuit", nil, 250];
		};
		if (call life_donorLevel >= 5) then {
			_ret pushBack ["U_I_Wetsuit", nil, 250];
		};
		if (36 in life_lootRewards) then {
			_ret pushBack ["U_B_Wetsuit", "Dark Water Wetsuit", 250, "images\lc4_dark_1.jpg"];
		};
	};

	// Hats
	case 1: {
		_ret = [];
	};

	// Glasses
	case 2: {
		_ret = [
			["G_Diving", nil, 150]
		];
	};

	// Vest
	case 3: {
		_ret = [
			["V_RebreatherB", nil, 500]
		];
		if (call life_donorLevel >= 4) then {
			_ret pushBack ["V_RebreatherIR", nil, 500];
		};
	};

	// Backpacks
	case 4: {
		_ret = [];
	};
};

_ret;
