// File: fn_evidenceAppend.sqf
// Author: Henry
// Description: Adds weapons seized by police to global array

params [
	["_items", [], [[]]],
	["_mode", 0, [0]]
];

if (_items isEqualTo []) exitWith {};

private _maxWeaponAmounts = createHashMapFromArray [
	["hgun_Pistol_Signal_F",56],["hgun_Pistol_01_F",51],["hgun_Rook40_F",63],["hgun_ACPC2_F",73],["hgun_Pistol_heavy_02_F",0],["hgun_P07_F",136],["hgun_P07_khk_F",147],["hgun_P07_blk_F",52],["SMG_05_F",126],["hgun_PDW2000_F",123],
	["SMG_02_F",89],["SMG_01_F",73],["sgun_HunterShotgun_01_sawedoff_F",36],["sgun_HunterShotgun_01_F",88],["SMG_03C_TR_khaki",66],["SMG_03C_TR_camo",79],["SMG_03C_TR_hex",46],["SMG_03C_TR_black",58],["SMG_03_TR_khaki",56],
	["SMG_03_TR_camo",10],["SMG_03_TR_hex",10],["SMG_03_TR_black",10],["arifle_sdar_F",152],["arifle_Mk20_F",10],["arifle_SPAR_01_blk_F",133],["arifle_MXC_Black_F",10],["arifle_MX_Black_F",13],
	["arifle_MSBS65_black_F",104],["arifle_ARX_blk_F",55],["arifle_MXM_Black_F",10],["SMG_03_TR_black",10],["arifle_MSBS65_Mark_black_F",10],["arifle_SPAR_02_blk_F",10],["arifle_MX_GL_Black_F",10],
	["arifle_MSBS65_GL_black_F",97],["hgun_Pistol_heavy_01_green_F",65],["hgun_Pistol_heavy_01_F",56],["arifle_SPAR_03_blk_F",122],["srifle_DMR_03_F",413],["arifle_MX_SW_Black_F",17],
	["arifle_Mk20_plain_F",10],["arifle_Mk20C_plain_F",10],["arifle_TRG20_F",89],["arifle_TRG21_F",56],["arifle_AKS_F",98],["arifle_SPAR_01_khk_F",166],["LMG_Mk200_black_F",13],["LMG_03_F",33],
	["arifle_SPAR_01_snd_F",133],["arifle_MXC_F",155],["arifle_MX_F",111],["arifle_MX_khk_F",121],["arifle_ARX_hex_F",69],["arifle_MXM_khk_F",10],["arifle_MXM_F",56],["arifle_Katiba_F",322],
	["arifle_Katiba_C_F",10],["arifle_MSBS65_Mark_F",222],["arifle_AK12_F",135],["arifle_CTAR_blk_F",10],["srifle_DMR_03_khaki_F",332],["srifle_DMR_03_multicam_F",338],["srifle_DMR_03_tan_F",342],["srifle_DMR_03_woodland_F",307],
	["arifle_SPAR_03_khk_F",154],["srifle_DMR_01_F",451],["srifle_EBR_F",473],["srifle_DMR_06_olive_F",10],["srifle_DMR_06_camo_F",136],["srifle_DMR_06_hunter_F",142],
	["arifle_MX_SW_Black_Pointer_F",10],["arifle_MSBS65_F",36],["arifle_Katiba_GL_F",10],["arifle_SPAR_03_snd_F",122],["arifle_AK12_lush_f",27],["arifle_AK12U_lush_f",54],["arifle_AKM_F",222],
	["LMG_Mk200_F",17],["arifle_RPK12_lush_F",26],["arifle_RPK12_arid_F",24],["launch_RPG7_F",13],["launch_RPG7_F",10],["srifle_DMR_02_F",10],["LMG_Zafir_F",12],["arifle_MX_SW_F",10]
];

private _maxVirtualnAmounts = createHashMapFromArray [
	["adrenalineShot",100],["agingbarrel",100],["airalarm",100],["medDrop",100],["apple",100],["bagwalllong",100],["bagwallround",100],["bagwallshort",100],["bank_money",2000000],["barGate",100],["barley",1500],["beer",500],
	["berry",100],["blindfold",100],["bloodbag",100],["boltCutter",30],["campfire",100],["caralarm",100],["catshark",100],["chicken",100],["chickenp",100],["cncBarrier",100],["cncBarrierL",100],
	["coffee",100],["cocaine",800],["cocainep",100],["cokebrick",120],["oysteru",406],["oysterp",331],["oysterfry",234],["phonebomb",14],["remotekillswitch",30],["arsonistkit",16],["copperore",100],["copper_r",100],
	["corn",100],["crank",631],["crankp",551],["debitcard",100],["defib",100],["demoCharge",25],["diamond",100],["diamondc",100],["diamondf",100],["dog",91],["dogp",100],["donerkebab",100],["donuts",100],["doubloon",100],
	["drill",25],["ducttape",100],["methcocktail",1036],["ephedra",1519],["excavator",100],["fuelE",100],["fuelF",100],["firstAidKit",100],["giftAdmin",1],["giftHallo",1],["giftXmas",1],["glass",100],["goat",100],["goatp",100],
	["goldbar",34],["goldnugget",54],["heroinp",521],["heroinu",1511],["henbane",1456],["hydro",100],["ironore",100],["iron_r",100],
	["kebab",100],["ladder",100],["money",100],["bloodmoney",100],["lockpick",1005],
	["mackerel",100],["cannabis",2112],["marijuana",987],["marijuanam",566],["cannas_0",521],["cannai_0",536],["cannas_1",421],["cannai_1",401],
	["cannas_2",100],["cannai_2",100],["cannas_3",0],["cannai_3",0],["canna_dab",0],["canna_bong",100],["canna_rig",100],["canna_prejoint",100],["canna_vape",100],["canna_papers",100],["canna_joint",100],
	["manflesh",100],["manfleshp",100],["humanscalp",100],["meth",488],
	["metaldetector",100],["bluemeth",336],["mullet",100],["nitro",100],["oilb",100],["oilp",100],["oilu",100],["ornate",100],["painkillers",100],["patientbag",9],["peach",100],["pearl",100],
	["phos",100],["pickaxe",100],["plank",100],["plankh",100],["plankl",100],["plate",100],["protest",100],["plateMetal",100],["rabbit",100],["rabbitp",100],["razorwire",100],["redburger",100],["redgull",100],["roadBarrier",100],
	["roadBarrierSmall",100],["roadCone",100],["roadConelight",100],["rock",100],["rubber",100],["ruby",100],["rye",100],["salema",100],["salt",100],["salt_r",100],["saltwater",100],["sand",100],["scotch_0",587],["scotch_1",503],
	["scotch_2",403],["scotch_3",322],["shank",100],["sheep",100],["sheepp",100],["sickle",100],["silverpiece",100],["skinningknife",100],["snake",100],["snakep",100],["soda",100],["speedbomb",17],["ignitionbomb",26],["spikeStrip",100],
	["spraycan",100],["storage1",0],["storage2",0],["tbacon",100],["tent1",100],["tent2",100],["timber",100],["timberh",100],["timberl",100],["tracker",100],["treasure",25],["treasuremap",25],["tuna",100],["turtle",233],
	["thermite",25],["usb",25],["uraniumu",100],["uraniump",100],["element115",100],["turtlesoup",100],["vammo",100],["water",100],["woodaxe",100],["yeast",1000],["ziptie",100],["moonshinehash",321],["moonshine",349],["moonshinep",300]
];

switch (_mode) do {

	// Weapons
	case 1: {
		{
			private _item = _x;
			private _addItem = false;

			// isWeapon
			if (isClass (configFile >> "CfgWeapons" >> _item)) then {
				private _badGuns = ["556x45","9x21"];
				private _badGunsMags = (configFile >> "CfgWeapons" >> _item >> "magazines") call BIS_fnc_getCfgData;
				// Add 6.5mm and higher
				if (_badGunsMags findIf {((_badGuns select 0) in _x) || ((_badGuns select 1) in _x)} isEqualTo -1) then {
					_addItem = true;
				};
			};

			if (_addItem) then {
				private _index = SRV_evidence_ploot findIf {(_x param [0, ""]) isEqualTo _item};

				if (_index isEqualTo -1) then {
					SRV_evidence_ploot pushBack [_item, 1];
				} else {
					private _currentAmount = (SRV_evidence_ploot param [_index, []]) param [1, 0];
					private _maxAmount = _maxWeaponAmounts getOrDefault [_item, 0]; // To prevent a huge loot stash when its not done for years.

					if (_maxAmount != 0) then {
						if ((_currentAmount + 1) <= _maxAmount) then {
							(SRV_evidence_ploot param [_index, []]) set [1, _currentAmount + 1];
						};
					};
				};
			};
		} forEach _items;

		profileNamespace setVariable ["serv_pLoot", SRV_evidence_ploot];
	};

	// Virtual items
	case 2: {
		{
			_x params [
				["_item", "", [""]],
				["_amount", 0, [0]]
			];

			if ((_item isNotEqualTo "" && _amount isNotEqualTo 0) && !(_item in ["uraniumu", "demoCharge", "boltCutter"])) then {
				private _index = SRV_evidence_vloot findIf {(_x param [0, ""]) isEqualTo _item};

				if (_index isEqualTo -1) then {
					SRV_evidence_vloot pushBack [_item, _amount];
				} else {
					private _currentAmount = (SRV_evidence_vloot param [_index, []]) param [1, 0];
					private _maxAmount = _maxVirtualnAmounts getOrDefault [_item, 0]; // To prevent a huge loot stash when its not done for years.

					if (_maxAmount != 0) then {
						if ((_currentAmount + _amount) <= _maxAmount) then {
							(SRV_evidence_vloot param [_index, []]) set [1, _currentAmount + _amount];
						};
					};
				};
			};
		} forEach _items;

		profileNamespace setVariable ["serv_vLoot", SRV_evidence_vloot];
	};

	default {};
};
