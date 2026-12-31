// File: fn_chistmasTreePresentsCfg.sqf
// Author: ObiWoki
// desc: Loot table scheduled for a refresh next year.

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
	[5, ["giftXmas", 5], true, false, false, false],
	[6, ["goldbar", 1], true, false, false, false],
	[7, ["money", 25000], true, false, false, false],
	[8, ["arsonistkit", 2], true, false, false, false],
	[9, ["cocainep", 20], true, false, false, false],
	[10, ["giftXmas", 5], true, false, false, false],
	[11, ["money", 25000], true, false, false, false],
	[12, ["phonebomb", 1], true, false, false, false],
	[13, ["ied", 2], true, false, false, false],
	[14, ["money", 25000], true, false, false, false],
	[15, ["C_Hatchback_01_sport_F", 1], false, false, true, false],
	[16, ["speedbomb", 1], true, false, false, false],
	[17, ["arsonistkit", 1], true, false, false, false],
	[18, ["remotekillswitch", 1], true, false, false, false],
	[19, ["money", 20000], true, false, false, false],
	[20, ["goldnugget", 1], true, false, false, false],
	[21, ["speedbomb", 1], true, false, false, false],
	[22, ["V_HarnessOGL_brn", 2], false, true, false, false],
	[23, ["MiniGrenade", 4], false, true, false, false],
	[24, ["diamondf", 5], true, false, false, false],
	[25, ["LMG_Mk200_F", 1, ["optic_Arco", "acc_flashlight"], [["200Rnd_65x39_cased_Box", 3]]], false, false, false, true],
	[26, ["C_Tractor_01_F", 1], false, false, true, false],
	[27, ["giftXmas", 4], true, false, false, false],
	[28, ["money", 20000], true, false, false, false],
	[29, ["giftXmas", 5], true, false, false, false],
	[30, ["LMG_Zafir_F", 3, ["optic_Arco", "acc_flashlight"], [["150Rnd_762x54_Box", 5]]], false, false, false, true],
	[31, ["B_G_Offroad_01_armed_F", 1], false, false, true, false]
];

private "_return";
switch (_mode) do {

	case "getCfg": {_return = _tierTable;};

	case "getTierData": {
		_return = _tierTable param [_tierTable findIf {_toFind isEqualTo (_x param [0, 0])}, []];
	};
};

_return;
