// File: fn_clothing_dive.sqf
// Author: Tonic
// Description: Master configuration file for Altis Diving Shop.

params [
	["_filter", 0, [0]]
];

//Shop Title Name
ctrlSetText [3103, "Steve's Diving Shop"];

// Array Format:
// IDX 0 - STRING - Classname
// IDX 1 - STRING - Custom Display Name (Use nil for configFile name to be used)
// IDX 2 - SCALAR - Base Price of item
// IDX 3 - STRING - Path to custom texture (Leave empty for no custom texture)

private _ret = [];

switch (_filter) do
{
	//Uniforms
	case 0:
	{
		_ret = [
			["U_B_Wetsuit",nil,250]
		];
		if (call life_donorLevel >= 4) then {
			_ret pushBack ["U_O_Wetsuit",nil,250];	
		};
		if (call life_donorLevel >= 5) then {
			_ret pushBack ["U_I_Wetsuit",nil,250];
		};
		if (36 in life_lootRewards) then {
			_ret pushBack ["U_B_Wetsuit","Dark Water Wetsuit",250,"images\lc4_dark_1.jpg"];
		};
	};

	//Hats
	case 1:
	{
		_ret = [
		];
	};

	//Glasses
	case 2:
	{
		_ret = [
			["G_Diving",nil,50]
		];
	};

	//Vest
	case 3:
	{
		_ret = [
			["V_RebreatherB",nil,500]
		];
		if (call life_donorLevel >= 4) then {
			_ret pushBack ["V_RebreatherIR",nil,500];
		};
	};

	//Backpacks
	case 4:
	{
		_ret = [
			["B_SCBA_01_F",nil,500]
		];
	};
};

// Speed Racer talent
if !(_filter isEqualTo 5) then {
	_ret append ([_filter] call life_fnc_clothing_kart);
};

_ret;
