// File: fn_shopLootCfg.sqf
// Description: What the three robbable shop vaults are stocked with when the back gate is breached.

params [
	["_shopKey", "", [""]]
];

/*
	Per shop: [virtual capacity, physical capacity, virtual pulls, physical pulls, virtual table,
	          physical table, physical sets, virtual sets]

	Capacity is the weight a tab holds, and a capacity of 0 hides that tab entirely, so a vault can be
	virtual-only, physical-only or both. Pulls is how many times a table gets rolled; the virtual count
	gains one more pull per cop online.
	Both tables are selectRandomWeighted format -- [item, count], weight, [item, count], weight, and so on.
	Any count may be a [min, max] pair instead of a fixed number, rolled fresh each time it spawns.
	Virtual entries are life_inv_* names, physical entries are classnames that have a CfgWeights weight.
	Sets are optional and separate from the pulls: [min draws, max draws, weighted table]. Each draw takes
	one whole set -- [[item, count], ...] -- so a gun and ammunition that fits it always arrive together.
	Repeat draws of the same set stack. A one-entry table drawn once is how a vault guarantees loot.
	Capacity grows to fit whatever spawned, and everything left is wiped when the gate re-locks, so stock
	it as generously as you like.
*/

switch (_shopKey) do {

	// Virtual only, so the physical tab never appears on this one
	case ("blueprint"): {
		[
			600, 0, 10, 0,
			[
				["silverpiece", 3], 30, // 34.1%
				["doubloon", 2], 20, // 22.7%
				["lockpick", 2], 20, // 22.7%
				["goldbar", 1], 10, // 11.4%
				["bp_huronF1", 1], 2, // 2.3%
				["bp_huronF2", 1], 2, // 2.3%
				["bp_huronF3", 1], 2, // 2.3%
				["treasuremap", 1], 2 // 2.3%
			],
			[],
			[],
			[]
		]
	};

	// The only vault that stocks both tabs
	case ("pawn"): {
		[
			600, 600, 10, 4,
			[
				["jewelRolex", 1], 12, // 10.2%
				["jewelAP", 1], 12, // 10.2%
				["jewelRing", 1], 12, // 10.2%
				["jewelBling", 1], 12, // 10.2%
				["jewelDiamonds", 1], 8, // 6.8%
				["jewelGoldBag", 1], 8, // 6.8%
				["silverpiece", 3], 16, // 13.6%
				["lockpick", 2], 15, // 12.7%
				["spikeStrip", [1, 2]], 10, // 8.5%
				["vammo", [1, 2]], 8, // 6.8%
				["goldbar", 1], 4, // 3.4%
				["jewelHope", 1], 1 // 0.8%
			],
			[
				["ItemWatch", 1], 25, // 25%
				["ItemGPS", 1], 20, // 20%
				["Binocular", 1], 15, // 15%
				["optic_Aco", 1], 12, // 12%
				["B_AssaultPack_blk", 1], 10, // 10%
				["V_Rangemaster_belt", 1], 8, // 8%
				["Rangefinder", 1], 6, // 6%
				["NVGoggles", 1], 4 // 4%
			],
			[
				// Four to eight sets. Percentages are the odds of a given set turning up at least once
				// across the 4-8 range, not the odds of a single draw.
				4, 8,
				[
					// Street guns a fence would actually take, each with magazines
					[["hgun_Rook40_F", 1], ["16Rnd_9x21_Mag", 3]], 20, // 58%
					[["hgun_Pistol_01_F", 1], ["10Rnd_9x21_Mag", 3]], 20, // 58%
					[["SMG_05_F", 1], ["30Rnd_9x21_Mag_SMG_02", 2]], 16, // 49%
					[["SMG_01_F", 1], ["30Rnd_45ACP_Mag_SMG_01", 2]], 16, // 49%
					[["arifle_Mk20_plain_F", 1], ["30Rnd_556x45_Stanag", 2]], 14, // 45%
					[["arifle_TRG21_F", 1], ["30Rnd_556x45_Stanag", 2]], 14, // 45%
					[["sgun_HunterShotgun_01_sawedoff_F", 1], ["2Rnd_12Gauge_Pellets", 6]], 12, // 40%
					[["hgun_PDW2000_F", 1], ["30Rnd_9x21_Mag", 2]], 12, // 40%

					// Stolen APD gear, cop level 4 and below. Some turns up in a quarter of vaults, a given piece rarely.
					[["SMG_02_F", 1], ["30Rnd_9x21_Mag_SMG_02", 2]], 3, // 12%
					[["arifle_SPAR_01_blk_F", 1], ["30Rnd_556x45_Stanag", 2]], 3, // 12%
					[["arifle_MXC_Black_F", 1], ["30Rnd_65x39_caseless_mag", 2]], 2, // 8%
					[["arifle_CTAR_blk_F", 1], ["30Rnd_580x42_Mag_F", 2]], 2, // 8%
					[["arifle_MXM_Black_F", 1], ["30Rnd_65x39_caseless_mag", 2]], 2, // 8%
					[["MiniGrenade", [2, 3]]], 2, // 8%

					// Stolen APD uniform, one piece at a time -- a full disguise takes a lot of robberies
					[["U_Rangemaster", 1]], 2, // 8%
					[["V_TacVest_blk_POLICE", 1]], 2, // 8%
					[["H_Cap_police", 1]], 2, // 8%

					// The rebel suicide vest, 125,000 at the clothing shop
					[["V_HarnessOGL_brn", 1]], 2 // 8%
				]
			],
			[
				// One draw of a one-entry table, so every pawn vault holds gold
				1, 1,
				[
					[["goldbar", [1, 4]]], 1
				]
			]
		]
	};

	case ("gunstore"): {
		[
			600, 600, 0, 6,
			[],
			[
				["16Rnd_9x21_Mag", 3], 25, // 21.6%
				["30Rnd_556x45_Stanag", 2], 20, // 17.2%
				["11Rnd_45ACP_Mag", 3], 15, // 12.9%
				["hgun_P07_F", 1], 12, // 10.3%
				["hgun_Rook40_F", 1], 12, // 10.3%
				["FirstAidKit", 2], 10, // 8.6%
				["arifle_TRG20_F", 1], 6, // 5.2%
				["arifle_Mk20C_plain_F", 1], 4, // 3.4%
				["30Rnd_65x39_caseless_mag", 2], 4, // 3.4%
				["acc_flashlight", 1], 8 // 6.9%
			],
			[
				// Eight to fourteen loot sets, mostly rebel shop stock. Percentages are the odds of a given
				// set turning up at least once across the 8-14 range, not the odds of a single draw.
				8, 14,
				[
					[["arifle_Katiba_F", 1], ["30Rnd_65x39_caseless_green", 2]], 20, // 54%
					[["arifle_AKM_F", 1], ["30Rnd_762x39_Mag_F", 2]], 20, // 54%
					[["arifle_AKS_F", 1], ["30Rnd_545x39_Mag_F", 2]], 20, // 54%
					[["arifle_TRG21_F", 1], ["30Rnd_556x45_Stanag", 2]], 18, // 50%
					[["arifle_SPAR_01_khk_F", 1], ["30Rnd_556x45_Stanag", 2]], 18, // 50%
					[["arifle_CTAR_blk_F", 1], ["30Rnd_580x42_Mag_F", 2]], 18, // 50%
					[["arifle_ARX_hex_F", 1], ["30Rnd_65x39_caseless_green", 2]], 16, // 46%
					[["arifle_MSBS65_F", 1], ["30Rnd_65x39_caseless_msbs_mag", 2]], 14, // 42%
					[["arifle_AK12_F", 1], ["30Rnd_762x39_Mag_F", 2]], 14, // 42%
					[["SMG_03_TR_khaki", 1], ["50Rnd_570x28_SMG_03", 2]], 14, // 42%
					[["sgun_HunterShotgun_01_F", 1], ["2Rnd_12Gauge_Pellets", 6]], 12, // 37%
					[["srifle_DMR_06_hunter_F", 1], ["20Rnd_762x51_Mag", 2]], 12, // 37%
					[["srifle_DMR_01_F", 1], ["10Rnd_762x54_Mag", 3]], 12, // 37%
					[["LMG_Mk200_F", 1], ["200Rnd_65x39_cased_Box", 1]], 12, // 37%
					[["srifle_DMR_07_blk_F", 1], ["20Rnd_650x39_Cased_Mag_F", 2]], 10, // 32%
					[["arifle_SPAR_03_khk_F", 1], ["20Rnd_762x51_Mag", 2]], 10, // 32%
					[["srifle_EBR_F", 1], ["20Rnd_762x51_Mag", 2]], 8, // 26%
					[["srifle_DMR_03_khaki_F", 1], ["20Rnd_762x51_Mag", 2]], 8, // 26%
					[["arifle_RPK12_arid_F", 1], ["75Rnd_762x39_Mag_F", 2]], 6, // 20%

					// Grenades come as a loose handful rather than paired with anything
					[["MiniGrenade", [2, 3]]], 10, // 32%
					[["HandGrenade", [2, 3]]], 8, // 26%

					// Top shelf. The Zafir is the rarest thing in the vault by a wide margin.
					[["launch_RPG7_F", 1], ["RPG7_F", 2]], 7, // 23%
					[["srifle_DMR_02_F", 1], ["10Rnd_338_Mag", 3]], 3, // 11%
					[["LMG_Zafir_F", 1], ["150Rnd_762x54_Box", 2]], 2 // 7%
				]
			],
			[
				// One draw of a one-entry table, so the vault always holds exactly this
				1, 1,
				[
					[["vammo", 1], ["lockpick", [8, 15]], ["weapDrop", [1, 2]], ["goldbar", [1, 3]], ["ammo", 1]], 1
				]
			]
		]
	};

	default {[100, 0, 0, 0, [], [], [], []]};
};
