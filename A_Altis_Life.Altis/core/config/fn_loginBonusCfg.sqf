// File: fn_loginBonusCfg.sqf
// Author: Mr. Slick

params [
	["_mode", "", ["", 0]],
	"_toFind"
];

if (_mode isEqualTo "") exitWith {};

// Array Format:
// IDX 0 - SCALAR - Tier IDX (Consecutive Day)
// IDX 1 - ARRAY - loot Array (Item classname, Count)
// IDX 2 - BOOLEAN - Is Virtual
// IDX 3 - BOOLEAN - Is Physical
// IDX 4 - BOOLEAN - Is Vehicle
// IDX 5 - BOOLEAN - Is Weapon

private _tierTable = [
	[0,  ["money", 5000], true, false, false, false],
	[1,  ["U_B_survival_uniform", 1], false, true, false, false],
	[2,  ["hgun_Rook40_F", 2, [], [["30Rnd_9x21_Mag", 10]]], false, false, false, true],
	[3,  ["hgun_Pistol_heavy_02_F", 1, [], [["6Rnd_45ACP_Cylinder", 10]]], false, false, false, true],
	[4,  ["iron_r", 12], true, false, false, false],
	[5,  ["B_Bergen_mcamo_F", 2], false, true, false, false],
	[6,  ["adrenalineShot", 3], true, false, false, false],
	[7,  ["diamondc", 5], true, false, false, false],
	[8,  ["HandGrenade", 2], false, true, false, false],
	[9,  ["C_Hatchback_01_sport_F", 1], false, false, true, false],
	[10, ["V_LegStrapBag_black_F", 3], false, true, false, false],
	[11, ["money", 10000], true, false, false, false],
	[12, ["coffee", 5], true, false, false, false],
	[13, ["arsonistkit", 1], true, false, false, false], //2 Week
	[14, ["V_TacVest_camo", 2], false, true, false, false],
	[15, ["arifle_Katiba_C_F", 1, ["optic_Arco", "acc_flashlight"], [["30Rnd_65x39_caseless_green", 5]]], false, false, false, true],
	[16, ["diamondf", 3], true, false, false, false],
	[17, ["lockpick", 20], true, false, false, false],
	[18, ["money", 10000], true, false, false, false],
	[19, ["doubloon", 35], true, false, false, false],
	[20, ["srifle_DMR_03_multicam_F", 1, ["optic_Arco", "acc_flashlight"], [["20Rnd_762x51_Mag", 10]]], false, false, false, true],
	[21, ["treasure", 1], true, false, false, false],
	[22, ["bloodmoney", 10000], true, false, false, false],
	[23, ["H_Booniehat_dgtl", 3], false, true, false, false],
	[24, ["ignitionbomb", 1], true, false, false, false],
	[25, ["canna_joint", 5], true, false, false, false],
	[26, ["barley", 64], true, false, false, false],
	[27, ["goldnugget", 1], true, false, false, false], //4 Week
	[28, ["arifle_AK12_F", 1, ["optic_Arco", "acc_flashlight"], [["75rnd_762x39_AK12_Mag_F", 3]]], false, false, false, true],
	[29, ["glass", 30], true, false, false, false],
	[30, ["money", 7500], true, false, false, false],
	[31, ["MiniGrenade", 2], false, true, false, false],
	[32, ["rubber", 9], true, false, false, false],
	[33, ["O_T_LSV_02_unarmed_F", 1], false, false, true, false],
	[34, ["srifle_DMR_07_blk_F", 1, ["optic_Arco_blk_F"], [["20Rnd_650x39_Cased_Mag_F", 15]]], false, false, false, true],
	[35, ["bloodmoney", 15000], true, false, false, false],
	[36, ["cocainep", 30], true, false, false, false],
	[37, ["meth", 12], true, false, false, false],
	[38, ["crankp", 12], true, false, false, false],
	[39, ["yeast", 64], true, false, false, false],
	[40, ["giftAdmin", 2], true, false, false, false],
	[41, ["I_C_Offroad_02_LMG_F", 1], false, false, true, false], //6 Week
	[42, ["hydro", 64], true, false, false, false],
	[43, ["phos", 64], true, false, false, false],
	[44, ["ephedrau", 64], true, false, false, false],
	[45, ["money", 19000], true, false, false, false],
	[46, ["LMG_Mk200_F", 1, ["optic_Arco", "acc_flashlight"], [["200Rnd_65x39_cased_Box", 3]]], false, false, false, true],
	[47, ["ruby", 30], true, false, false, false],
	[48, ["sgun_HunterShotgun_01_sawedoff_F", 2, [], [["2Rnd_12Gauge_Slug", 10]]], false, false, false, true],
	[49, ["V_PlateCarrier1_blk", 1], false, true, false, false],
	[50, ["goldnugget", 1], true, false, false, false],
	[51, ["bloodmoney", 20000], true, false, false, false],
	[52, ["remotekillswitch", 1], true, false, false, false],
	[53, ["fuelF", 2], true, false, false, false],
	[54, ["vammo", 2], true, false, false, false],
	[55, ["B_G_Offroad_01_armed_F", 1], false, false, true, false], //8 Week
	[56, ["arifle_MX_Black_F", 1, ["optic_Arco", "acc_flashlight"], []], false, false, false, true],
	[57, ["V_Deckcrew_red_F", 2], false, true, false, false],
	[58, ["money", 12500], true, false, false, false],
	[59, ["SMG_03_TR_black", 1, ["optic_Holosight_smg_blk_F"], [["50Rnd_570x28_SMG_03", 5]]], false, false, false, true],
	[60, ["V_TacVest_camo", 2], false, true, false, false],
	[61, ["I_Truck_02_transport_F", 1], false, false, true, false],
	[62, ["manflesh", 2], true, false, false, false],
	[63, ["HandGrenade", 2], false, true, false, false],
	[64, ["SMG_03_TR_khaki", 1, ["optic_Arco", "acc_flashlight"], [["50Rnd_570x28_SMG_03", 5]]], false, false, false, true],
	[65, ["LMG_03_F", 1, ["optic_Arco", "acc_flashlight"], [["200Rnd_556x45_Box_F", 3]]], false, false, false, true],
	[66, ["diamondc", 10], true, false, false, false],
	[67, ["money", 20000], true, false, false, false],
	[68, ["oilu", 30], true, false, false, false],
	[69, ["V_TacVest_blk_POLICE", 1], false, true, false, false], //10 Week
	[70, ["marijuana", 24], true, false, false, false],
	[71, ["bloodmoney", 25000], true, false, false, false],
	[72, ["srifle_DMR_03_woodland_F", 2, ["optic_Arco", "acc_flashlight"], [["20Rnd_762x51_Mag", 10]]], false, false, false, true],
	[73, ["meth", 20], true, false, false, false],
	[74, ["O_Truck_03_device_F", 1], false, false, true, false],
	[75, ["U_B_FullGhillie_sard", 1], false, true, false, false],
	[76, ["rubber", 10], true, false, false, false],
	[77, ["redgull", 20], true, false, false, false],
	[78, ["arifle_AK12_F", 1, ["optic_Arco", "acc_flashlight"], [["75rnd_762x39_AK12_Mag_F", 5]]], false, false, false, true],
	[79, ["V_TacVest_camo", 2], false, true, false, false],
	[80, ["srifle_DMR_03_tan_F", 2, ["optic_Arco", "acc_flashlight"], [["20Rnd_762x51_Mag", 20]]], false, false, false, true],
	[81, ["money", 20000], true, false, false, false],
	[82, ["C_Tractor_01_F", 1], false, false, true, false],
	[83, ["phonebomb", 1], true, false, false, false], //12 Week
	[84, ["HandGrenade", 4], true, false, false, false],
	[85, ["scotch_3", 15], true, false, false, false],
	[86, ["treasuremap", 1], true, false, false, false],
	[87, ["turtle", 5], true, false, false, false],
	[88, ["O_MRAP_02_F", 1], false, false, true, false],
	[89, ["meth", 26], true, false, false, false],
	[90, ["LMG_Mk200_F", 2, ["optic_Arco", "acc_flashlight"], [["200Rnd_65x39_cased_Box", 6]]], false, false, false, true],
	[91, ["malfleshp", 3], true, false, false, false],
	[92, ["lockpick", 25], true, false, false, false],
	[93, ["B_Bergen_dgtl_F", 2], false, true, false, false],
	[94, ["V_DeckCrew_white_F", 3], false, true, false, false],
	[95, ["money", 20000], true, false, false, false],
	[96, ["bloodmoney", 50000], true, false, false, false],
	[97, ["speedbomb", 1], true, false, false, false], //14 Week
	[98, ["MiniGrenade", 4], false, true, false, false],
	[99, ["srifle_DMR_03_multicam_F", 2, ["optic_Arco", "acc_flashlight"], [["20Rnd_762x51_Mag", 10]]], false, false, false, true],
	[100,["LMG_Zafir_F", 3, ["optic_Arco", "acc_flashlight"], [["150Rnd_762x54_Box", 5]]], false, false, false, true]
];

private "_return";
switch (_mode) do {

	case "getCfg": {_return = _tierTable;};

	case "getTierData": {
		_return = _tierTable param [_tierTable findIf {_toFind isEqualTo (_x param [0, 0])}, []];
	};

	case "get3Tiers": {
		_return = [];
		{
			if ((_x param [0, 0]) in [(_toFind - 1), _toFind, (_toFind + 1)]) then { _return pushBack _x };
		} forEach _tierTable;
	};

};

_return;
