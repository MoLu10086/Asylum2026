// File: fn_weaponAddons.sqf
// Author: Paratus
params [
	["_shop", "", [""]]
];

// FORMAT: ["ClassName","CustomName",price]
if (_shop isEqualTo "") exitWith {closeDialog 0};
private _copLevel = call life_copLevel;
private _subscriber = call life_subscribed;
if (life_activeSWAT || ((playerSide isEqualTo west) && (player getVariable ["ga_SRTActive",false]))) then {_copLevel = 6;};

// Allow cadets to buy scopes if they want a different one
if (life_activeEnhancedResponse && _copLevel <= 1) then {_copLevel = 2;};

private _ret = switch (_shop) do {
	case "police_weapons": {
		switch (true) do {
			case (_copLevel >= 1): {
				[
					["16Rnd_9x21_Mag","9mm 16Rnd",50],
					["30Rnd_9x21_Mag","9mm 30Rnd",75],
					["30Rnd_9x21_Mag_SMG_02", nil,75],
					["50Rnd_570x28_SMG_03", nil,150],
					["30Rnd_545x39_Mag_F","5.45 30Rnd", 100],
					["30Rnd_556x45_Stanag","5.56 30Rnd",100],
					["30Rnd_556x45_Stanag_Sand","5.56 30Rnd Sand",100],
					["acc_flashlight",nil,125],
					["acc_pointer_IR",nil,125],
					["optic_ACO",nil,125],
					["optic_Aco_smg",nil,125],
					["optic_Holosight",nil,125],
					["optic_Holosight_smg",nil,125],
					["optic_Holosight_smg_blk_F",nil,125],
					["optic_Holosight_blk_F",nil,125]
				];
			};

			default {
				"You are not a Police Officer";
			};
		};
	};

	case "srt_weapons": {
		switch (true) do {
			case (_copLevel >= 1): {
				[
					["16Rnd_9x21_Mag","9mm 16Rnd",0],
					["30Rnd_9x21_Mag","9mm 30Rnd",0],
					["30Rnd_9x21_Mag_SMG_02", nil,0],
					["30Rnd_556x45_Stanag","5.56 30Rnd",0],
					["30Rnd_556x45_Stanag_Sand","5.56 30Rnd Sand",0],
					["acc_flashlight",nil,0],
					["acc_pointer_IR",nil,0],
					["optic_ACO",nil,0],
					["optic_Aco_smg",nil,0],
					["optic_Holosight",nil,0],
					["optic_Holosight_smg",nil,0],
					["optic_Holosight_smg_blk_F",nil,0],
					["optic_Holosight_blk_F",nil,0]
				];
			};

			default {
				"You are not a Police Officer";
			};
		};
	};

	case "bounty": {
		[
			["6Rnd_GreenSignal_F",nil,50],
			["6Rnd_RedSignal_F",nil,50],
			["30Rnd_9x21_Mag","9mm 30Rnd Rubber",75],
			["30Rnd_45ACP_Mag_SMG_01_tracer_green",".45 30Rnd Rubber",75],
			["30Rnd_556x45_Stanag_Tracer_Green","5.56 30Rnd Rubber",100],
			["30Rnd_556x45_Stanag_Sand_Tracer_Green","5.56 30Rnd Rubber Sand",100],
			["optic_ACO_grn_smg",nil,250],
			["optic_ACO_grn",nil,250],
			["optic_ACO",nil,250],
			["optic_ACO_smg",nil,250],
			["optic_Holosight",nil,250],
			["optic_Holosight_blk_F",nil,250],
			["optic_Holosight_khk_F",nil,250],
			["optic_Holosight_smg",nil,250],
			["optic_Holosight_smg_blk_F",nil,250],
			["optic_MRCO",nil,1000],
			["optic_hamr",nil,1000],
			["optic_Hamr_khk_F",nil,1000],
			["optic_Arco",nil,1000],
			["optic_Arco_blk_F",nil,1000],
			["optic_Arco_ghex_F",nil,1000],
			["optic_Arco_AK_blk_F",nil,1000],
			["optic_ERCO_blk_F",nil,1000],
			["optic_ERCO_khk_F",nil,1000],
			["optic_ERCO_snd_F",nil,1000],
			["acc_flashlight",nil,250],
			["acc_pointer_IR",nil,250]
		]
	};

	case "skiptracer": {
		[
			["6Rnd_GreenSignal_F",nil,50],
			["6Rnd_RedSignal_F",nil,50],
			["30Rnd_9x21_Mag","9mm 30Rnd Rubber",50],
			["30Rnd_45ACP_Mag_SMG_01_tracer_green",".45 30Rnd Rubber",75],
			["30Rnd_556x45_Stanag_Tracer_Green","5.56 30Rnd Rubber",100],
			["30Rnd_556x45_Stanag_Sand_Tracer_Green","5.56 30Rnd Rubber Sand",100],
			["30Rnd_65x39_caseless_mag_Tracer","6.5mm 30Rnd Sand Rubber",150],
			["30Rnd_65x39_caseless_khaki_mag_Tracer","6.5mm 30Rnd Khaki Rubber",150],
			["optic_ACO_grn_smg",nil,250],
			["optic_ACO_grn",nil,250],
			["optic_ACO",nil,250],
			["optic_ACO_smg",nil,250],
			["optic_Holosight",nil,250],
			["optic_Holosight_blk_F",nil,250],
			["optic_Holosight_khk_F",nil,250],
			["optic_Holosight_smg",nil,250],
			["optic_Holosight_smg_blk_F",nil,250],
			["optic_MRCO",nil,1000],
			["optic_hamr",nil,1000],
			["optic_Hamr_khk_F",nil,1000],
			["optic_Arco",nil,1000],
			["optic_Arco_blk_F",nil,1000],
			["optic_Arco_ghex_F",nil,1000],
			["optic_Arco_AK_blk_F",nil,1000],
			["optic_ERCO_blk_F",nil,1000],
			["optic_ERCO_khk_F",nil,1000],
			["optic_ERCO_snd_F",nil,1000],
			["acc_flashlight",nil,250],
			["acc_pointer_IR",nil,250]
		]
	};

	case "rebelwep": {
		[
			["6Rnd_GreenSignal_F",nil,50],
			["6Rnd_RedSignal_F",nil,50],
			["10Rnd_9x21_Mag",nil,50],
			["16Rnd_9x21_Mag",nil,50],
			["9Rnd_45ACP_Mag",nil,50],
			["6Rnd_45ACP_Cylinder",nil,50],
			["30Rnd_9x21_Mag",nil,75],
			["30Rnd_9x21_Mag_SMG_02",nil,75],
			["30Rnd_45ACP_Mag_SMG_01",nil,75],
			["30Rnd_45ACP_Mag_SMG_01_tracer_green",nil,75],
			["30Rnd_545x39_Mag_F",nil,100],
			["30Rnd_762x39_Mag_F",nil,150],
			["20Rnd_556x45_UW_mag",nil,100],
			["30Rnd_556x45_Stanag","5.56 30Rnd",100],
			["30Rnd_556x45_Stanag_Sand","5.56 30Rnd Sand",100],
			["30Rnd_580x42_Mag_F",nil,150],
			["50Rnd_570x28_SMG_03",nil,150],
			["30Rnd_65x39_caseless_green",nil,150],
			["30Rnd_65x39_caseless_msbs_mag",nil,150],
			["10Rnd_762x54_Mag",nil,150],
			["20Rnd_762x51_Mag",nil,200],
			["10Rnd_Mk14_762x51_Mag",nil,100],
			["30Rnd_762x39_AK12_Mag_F",nil,200],
			["30Rnd_762x39_AK12_Lush_Mag_F",nil,200],
			["30Rnd_762x39_AK12_Arid_Mag_F",nil,200],
			["75rnd_762x39_AK12_Lush_Mag_F",nil,750],
			["75rnd_762x39_AK12_Mag_F",nil,750],
			["75Rnd_762x39_Mag_F",nil,750],
			["100Rnd_580x42_ghex_Mag_F",nil,1750],
			["100Rnd_580x42_hex_Mag_F",nil,1750],
			["100Rnd_580x42_Mag_F",nil,1750],
			["150Rnd_556x45_Drum_Mag_F",nil,1750],
			["200Rnd_65x39_cased_Box",nil,2500],
			["200Rnd_556x45_Box_F",nil,2500],
			["2Rnd_12Gauge_Slug",nil,100],
			["20Rnd_650x39_Cased_Mag_F",nil,400],
			["150Rnd_762x54_Box_Tracer",nil,20000],
			["RPG32_HE_F",nil,180000],
			["11Rnd_45ACP_Mag",nil,400],
			["optic_Yorris",nil,250],
			["30Rnd_65x39_caseless_mag",nil,250],
			["optic_ACO_grn_smg",nil,250],
			["optic_ACO_grn",nil,250],
			["optic_ACO",nil,250],
			["optic_ACO_smg",nil,250],
			["optic_Holosight",nil,250],
			["optic_Holosight_blk_F",nil,250],
			["optic_Holosight_khk_F",nil,250],
			["optic_Holosight_smg",nil,250],
			["optic_Holosight_smg_blk_F",nil,250],
			["optic_MRCO",nil,1000],
			["optic_hamr",nil,1000],
			["optic_Hamr_khk_F",nil,1000],
			["optic_Arco",nil,1000],
			["optic_Arco_blk_F",nil,1000],
			["optic_Arco_ghex_F",nil,1000],
			["optic_Arco_AK_blk_F",nil,1000],
			["optic_ERCO_blk_F",nil,1000],
			["optic_ERCO_khk_F",nil,1000],
			["optic_ERCO_snd_F",nil,1000],
			["acc_flashlight",nil,250],
			["acc_pointer_IR",nil,250]

		]
	};

	case "union": {
		[
			["6Rnd_GreenSignal_F",nil,50],
			["6Rnd_RedSignal_F",nil,50],
			["10Rnd_9x21_Mag",nil,50],
			["16Rnd_9x21_Mag",nil,50],
			["9Rnd_45ACP_Mag",nil,50],
			["6Rnd_45ACP_Cylinder",nil,50],
			["30Rnd_9x21_Mag",nil,75],
			["30Rnd_9x21_Mag_SMG_02",nil,75],
			["30Rnd_45ACP_Mag_SMG_01",nil,75],
			["30Rnd_45ACP_Mag_SMG_01_tracer_green",nil,75],
			["30Rnd_545x39_Mag_F",nil,100],
			["30Rnd_762x39_Mag_F",nil,150],
			["20Rnd_556x45_UW_mag",nil,100],
			["30Rnd_556x45_Stanag","5.56 30Rnd",100],
			["30Rnd_556x45_Stanag_Sand","5.56 30Rnd Sand",100],
			["30Rnd_580x42_Mag_F",nil,150],
			["50Rnd_570x28_SMG_03",nil,150],
			["30Rnd_65x39_caseless_green",nil,150],
			["30Rnd_65x39_caseless_msbs_mag",nil,150],
			["10Rnd_762x54_Mag",nil,150],
			["20Rnd_762x51_Mag",nil,200],
			["10Rnd_Mk14_762x51_Mag",nil,100],
			["30Rnd_762x39_AK12_Mag_F",nil,200],
			["30Rnd_762x39_AK12_Lush_Mag_F",nil,200],
			["30Rnd_762x39_AK12_Arid_Mag_F",nil,200],
			["75rnd_762x39_AK12_Lush_Mag_F",nil,750],
			["75rnd_762x39_AK12_Mag_F",nil,750],
			["75Rnd_762x39_Mag_F",nil,750],
			["100Rnd_580x42_ghex_Mag_F",nil,1750],
			["100Rnd_580x42_hex_Mag_F",nil,1750],
			["100Rnd_580x42_Mag_F",nil,1750],
			["150Rnd_556x45_Drum_Mag_F",nil,1750],
			["200Rnd_65x39_cased_Box",nil,2500],
			["200Rnd_556x45_Box_F",nil,2500],
			["2Rnd_12Gauge_Slug",nil,100],
			["20Rnd_650x39_Cased_Mag_F",nil,400],
			["150Rnd_762x54_Box_Tracer",nil,20000],
			["RPG32_HE_F",nil,180000],
			["11Rnd_45ACP_Mag",nil,400],
			["optic_Yorris",nil,250],
			["30Rnd_65x39_caseless_mag",nil,250],
			["optic_ACO_grn_smg",nil,250],
			["optic_ACO_grn",nil,250],
			["optic_ACO",nil,250],
			["optic_ACO_smg",nil,250],
			["optic_Holosight",nil,250],
			["optic_Holosight_blk_F",nil,250],
			["optic_Holosight_khk_F",nil,250],
			["optic_Holosight_smg",nil,250],
			["optic_Holosight_smg_blk_F",nil,250],
			["optic_MRCO",nil,1000],
			["optic_hamr",nil,1000],
			["optic_Hamr_khk_F",nil,1000],
			["optic_Arco",nil,1000],
			["optic_Arco_blk_F",nil,1000],
			["optic_Arco_ghex_F",nil,1000],
			["optic_Arco_AK_blk_F",nil,1000],
			["optic_ERCO_blk_F",nil,1000],
			["optic_ERCO_khk_F",nil,1000],
			["optic_ERCO_snd_F",nil,1000],
			["acc_flashlight",nil,250],
			["acc_pointer_IR",nil,250]

		]
	};

	case "turf": {
		[
			["6Rnd_GreenSignal_F",nil,50],
			["6Rnd_RedSignal_F",nil,50],
			["10Rnd_9x21_Mag",nil,50],
			["16Rnd_9x21_Mag",nil,50],
			["9Rnd_45ACP_Mag",nil,50],
			["6Rnd_45ACP_Cylinder",nil,50],
			["30Rnd_9x21_Mag",nil,75],
			["30Rnd_9x21_Mag_SMG_02",nil,75],
			["30Rnd_45ACP_Mag_SMG_01",nil,75],
			["30Rnd_45ACP_Mag_SMG_01_tracer_green",nil,75],
			["30Rnd_545x39_Mag_F",nil,100],
			["20Rnd_556x45_UW_mag",nil,100],
			["30Rnd_556x45_Stanag","5.56 30Rnd",100],
			["30Rnd_556x45_Stanag_Sand","5.56 30Rnd Sand",100],
			["30Rnd_580x42_Mag_F",nil,150],
			["50Rnd_570x28_SMG_03",nil,150],
			["30Rnd_65x39_caseless_green",nil,150],
			["30Rnd_65x39_caseless_msbs_mag",nil,150],
			["10Rnd_762x54_Mag",nil,150],
			["20Rnd_762x51_Mag",nil,200],
			["30Rnd_762x39_AK12_Mag_F",nil,200],
			["30Rnd_762x39_AK12_Lush_Mag_F",nil,200],
			["75rnd_762x39_AK12_Lush_Mag_F",nil,750],
			["75rnd_762x39_AK12_Mag_F",nil,750],
			["75Rnd_762x39_Mag_F",nil,750],
			["100Rnd_580x42_ghex_Mag_F",nil,1750],
			["100Rnd_580x42_hex_Mag_F",nil,1750],
			["100Rnd_580x42_Mag_F",nil,1750],
			["150Rnd_556x45_Drum_Mag_F",nil,1750],
			["200Rnd_65x39_cased_Box",nil,2500],
			["200Rnd_556x45_Box_F",nil,2500],
			["2Rnd_12Gauge_Slug",nil,100],
			["optic_Yorris",nil,250],
			["optic_ACO_grn_smg",nil,250],
			["optic_ACO_grn",nil,250],
			["optic_ACO",nil,250],
			["optic_ACO_smg",nil,250],
			["optic_Holosight",nil,250],
			["optic_Holosight_blk_F",nil,250],
			["optic_Holosight_khk_F",nil,250],
			["optic_Holosight_smg",nil,250],
			["optic_Holosight_smg_blk_F",nil,250],
			["optic_MRCO",nil,1000],
			["optic_hamr",nil,1000],
			["optic_Hamr_khk_F",nil,1000],
			["optic_Arco",nil,1000],
			["optic_Arco_blk_F",nil,1000],
			["optic_Arco_ghex_F",nil,1000],
			["optic_Arco_AK_blk_F",nil,1000],
			["optic_ERCO_blk_F",nil,1000],
			["optic_ERCO_khk_F",nil,1000],
			["optic_ERCO_snd_F",nil,1000],
			["acc_flashlight",nil,250],
			["acc_pointer_IR",nil,250]
		]
	};

	// Started as a copy of the turf list above, so the Paros Gun Store has ammo and optics for
	// the weapons it sells. It is its own list, not derived, so edit it here without touching turf.
	case "gunstorewep": {
		[
			["6Rnd_GreenSignal_F",nil,50],
			["6Rnd_RedSignal_F",nil,50],
			["10Rnd_9x21_Mag",nil,50],
			["16Rnd_9x21_Mag",nil,50],
			["9Rnd_45ACP_Mag",nil,50],
			["6Rnd_45ACP_Cylinder",nil,50],
			["30Rnd_9x21_Mag",nil,75],
			["30Rnd_9x21_Mag_SMG_02",nil,75],
			["30Rnd_45ACP_Mag_SMG_01",nil,75],
			["30Rnd_45ACP_Mag_SMG_01_tracer_green",nil,75],
			["30Rnd_545x39_Mag_F",nil,100],
			["20Rnd_556x45_UW_mag",nil,100],
			["30Rnd_556x45_Stanag","5.56 30Rnd",100],
			["30Rnd_556x45_Stanag_Sand","5.56 30Rnd Sand",100],
			["30Rnd_580x42_Mag_F",nil,150],
			["50Rnd_570x28_SMG_03",nil,150],
			["30Rnd_65x39_caseless_green",nil,150],
			["30Rnd_65x39_caseless_msbs_mag",nil,150],
			["10Rnd_762x54_Mag",nil,150],
			["20Rnd_762x51_Mag",nil,200],
			["30Rnd_762x39_AK12_Mag_F",nil,200],
			["30Rnd_762x39_AK12_Lush_Mag_F",nil,200],
			["75rnd_762x39_AK12_Lush_Mag_F",nil,750],
			["75rnd_762x39_AK12_Mag_F",nil,750],
			["75Rnd_762x39_Mag_F",nil,750],
			["100Rnd_580x42_ghex_Mag_F",nil,1750],
			["100Rnd_580x42_hex_Mag_F",nil,1750],
			["100Rnd_580x42_Mag_F",nil,1750],
			["150Rnd_556x45_Drum_Mag_F",nil,1750],
			["200Rnd_65x39_cased_Box",nil,2500],
			["200Rnd_556x45_Box_F",nil,2500],
			["2Rnd_12Gauge_Slug",nil,100],
			["optic_Yorris",nil,250],
			["optic_ACO_grn_smg",nil,250],
			["optic_ACO_grn",nil,250],
			["optic_ACO",nil,250],
			["optic_ACO_smg",nil,250],
			["optic_Holosight",nil,250],
			["optic_Holosight_blk_F",nil,250],
			["optic_Holosight_khk_F",nil,250],
			["optic_Holosight_smg",nil,250],
			["optic_Holosight_smg_blk_F",nil,250],
			["optic_MRCO",nil,1000],
			["optic_hamr",nil,1000],
			["optic_Hamr_khk_F",nil,1000],
			["optic_Arco",nil,1000],
			["optic_Arco_blk_F",nil,1000],
			["optic_Arco_ghex_F",nil,1000],
			["optic_Arco_AK_blk_F",nil,1000],
			["optic_ERCO_blk_F",nil,1000],
			["optic_ERCO_khk_F",nil,1000],
			["optic_ERCO_snd_F",nil,1000],
			["acc_flashlight",nil,250],
			["acc_pointer_IR",nil,250],
			// Ammunition for the three display cabinet guns. Priced off the rebel counter, and taxed here.
			["10Rnd_338_Mag",nil,10000],
			["150Rnd_762x54_Box",nil,15000],
			["RPG7_F",nil,80000]
		]
	};

	case "gun": {
		[
			["6Rnd_GreenSignal_F",nil,50],
			["6Rnd_RedSignal_F",nil,50],
			["6Rnd_45ACP_Cylinder",nil,50],
			["10Rnd_9x21_Mag",nil,75],
			["16Rnd_9x21_Mag",nil,75],
			["30Rnd_9x21_Mag",nil,100],
			["9Rnd_45ACP_Mag",nil,75],
			["20Rnd_556x45_UW_mag",nil,150],
			["optic_ACO_grn",nil,375],
			["optic_ACO_grn_smg",nil,375],
			["optic_Yorris",nil,125],
			["acc_flashlight_pistol",nil,250]
		]
	};

	case "huntingwep": {
		[
			["6Rnd_GreenSignal_F",nil,50],
			["6Rnd_RedSignal_F",nil,50],
			["6Rnd_45ACP_Cylinder",nil,50],
			["10Rnd_9x21_Mag",nil,50],
			["16Rnd_9x21_Mag",nil,50],
			["30Rnd_9x21_Mag",nil,75],
			["10Rnd_Mk14_762x51_Mag",nil,100],
			["2Rnd_12Gauge_Slug",nil,100],
			["9Rnd_45ACP_Mag",nil,75]
		]
	};

	case "med_basic": {
		[
			["6Rnd_GreenSignal_F",nil,75],
			["6Rnd_RedSignal_F",nil,75]
		]
	};

	default { [] };
};

if (playerSide isEqualTo civilian && (player inPolygon life_polygonDomination) && (SRV_dominationEvent select 0) && (SRV_dominationEvent select 5)) then {
	// Launcher rounds
	_ret pushBack ["Titan_AT", nil, 20000];
	_ret pushBack ["Titan_AP", nil, 20000];
	_ret pushBack ["NLAW_F", nil, 20000];
	_ret pushBack ["MRAWS_HEAT_F", nil, 20000];
	_ret pushBack ["MRAWS_HE_F", nil, 20000];
	_ret pushBack ["MRAWS_HEAT55_F", nil, 20000];
	_ret pushBack ["Vorona_HEAT", nil, 20000];
	_ret pushBack ["Vorona_HE", nil, 20000];

	// Low cal sniper rounds
	_ret pushBack ["10Rnd_338_Mag", nil, 5000];
	_ret pushBack ["10Rnd_93x64_DMR_05_Mag", nil, 5000];

	// High cal sniper rounds
	_ret pushBack ["5Rnd_127x108_Mag", nil, 10000];
	_ret pushBack ["5Rnd_127x108_APDS_Mag", nil, 10000];
	_ret pushBack ["7Rnd_408_Mag", nil, 10000];
	_ret pushBack ["10Rnd_127x54_Mag", nil, 10000];

	// LMG mags
	_ret pushBack ["150Rnd_93x64_Mag", nil, 15000];
	_ret pushBack ["130Rnd_338_Mag", nil, 15000];
};



if (call life_fnc_isDominationActive) then {
	if (_shop isEqualTo "rebelwep") then {
		_ret pushBack ["10Rnd_338_Mag",nil,10000];
		_ret pushBack ["150Rnd_762x54_Box",nil,10000];
		_ret pushBack ["7Rnd_408_Mag",nil,30000];
		_ret pushBack ["150Rnd_93x64_Mag",nil,75000];
		_ret pushBack ["5Rnd_127x108_Mag",nil,20000];
		_ret pushBack ["130Rnd_338_Mag",nil,90000];

		if (life_bloodMoneyShop) then {
			_ret pushBack ["100Rnd_65x39_caseless_mag",nil,10000];
			_ret pushBack ["100Rnd_65x39_caseless_khaki_mag",nil,10000];
			_ret pushBack ["100Rnd_65x39_caseless_black_mag",nil,10000];
			_ret pushBack ["10Rnd_50BW_Mag_F",nil,100000];
		} else {
			_ret pushBack ["10Rnd_50BW_Mag_F",nil,130000];
		};
	};

};

if (_shop isEqualTo "police_weapons") then {

	if (life_isDetective || life_activeSWAT) then {
		_ret pushBack ["6Rnd_GreenSignal_F",nil,50];
		_ret pushBack ["6Rnd_RedSignal_F",nil,50];
		_ret pushBack ["optic_ACO",nil,250];
		_ret pushBack ["optic_ACO_grn_smg",nil,250];
		_ret pushBack ["optic_ACO_grn",nil,250];
		_ret pushBack ["optic_Holosight_khk_F",nil,250];
		_ret pushBack ["optic_Hamr_khk_F",nil,1000];
		_ret pushBack ["optic_Arco",nil,1000];
		_ret pushBack ["optic_Arco_ghex_F",nil,1000];
		_ret pushBack ["optic_ERCO_khk_F",nil,1000];
		_ret pushBack ["optic_ERCO_snd_F",nil,1000];
		_ret pushBack ["30Rnd_45ACP_Mag_SMG_01",nil,150];
		_ret pushBack ["30Rnd_65x39_caseless_mag","6.5mm 30Rnd Sand",150];
		_ret pushBack ["30Rnd_65x39_caseless_khaki_mag","6.5mm 30Rnd Khaki",150];
		_ret pushBack ["30Rnd_580x42_Mag_F",nil,150];
		_ret pushBack ["10Rnd_762x54_Mag",nil,150];
		_ret pushBack ["30Rnd_762x39_AK12_Mag_F",nil,200];
		_ret pushBack ["30Rnd_762x39_AK12_Mag_F",nil,200];
		_ret pushBack ["30Rnd_762x39_AK12_Lush_Mag_F",nil,200];
		_ret pushBack ["75rnd_762x39_AK12_Lush_Mag_F",nil,750];
		_ret pushBack ["75rnd_762x39_AK12_Mag_F",nil,750];
		_ret pushBack ["75Rnd_762x39_Mag_F",nil,750];
		_ret pushBack ["muzzle_snds_L",nil,500];
		_ret pushBack ["10Rnd_9x21_Mag",nil,50];
		_ret pushBack ["20Rnd_650x39_Cased_Mag_F",nil,250];
		_ret pushBack ["2Rnd_12Gauge_Slug",nil,150];
    };

    // Constable
	if (_copLevel >= 2) then {
		_ret pushBack ["30Rnd_65x39_caseless_black_mag","6.5mm 30Rnd Black",75];
		_ret pushBack ["30Rnd_65x39_caseless_msbs_mag","6.5mm 30Rnd Promet",75];
		_ret pushBack ["20Rnd_556x45_UW_mag",nil,50];
		_ret pushBack ["6Rnd_45ACP_Cylinder",nil,50];
		_ret pushBack ["optic_Yorris",nil,125];
		_ret pushBack ["optic_MRCO",nil,500];
		_ret pushBack ["optic_hamr",nil,500];
		_ret pushBack ["optic_Arco_blk_F",nil,500];
		_ret pushBack ["optic_Arco_AK_blk_F",nil,500];
		_ret pushBack ["optic_ERCO_blk_F",nil,500];
		_ret pushBack ["30Rnd_580x42_Mag_F",nil,500];
		_ret pushBack ["20Rnd_650x39_Cased_Mag_F",nil,500];
		_ret pushBack ["30Rnd_65x39_caseless_green","30Rnd 6.5mm Caseless",150];
		_ret pushBack ["acc_flashlight_pistol",nil,125];
	};

	// Corporal
	if (_copLevel >= 3) then {
		_ret pushBack ["30Rnd_65x39_caseless_green","30Rnd 6.5mm Caseless",150];
	};

	// Sergeant
	if (_copLevel >= 4) then {
		_ret pushBack ["150Rnd_556x45_Drum_Mag_F","5.66 150Rnd Drum",500];
		_ret pushBack ["100Rnd_580x42_ghex_Mag_F",nil,500],
		_ret pushBack ["100Rnd_580x42_hex_Mag_F",nil,500],
		_ret pushBack ["100Rnd_580x42_Mag_F",nil,500],
	};

	// Lieutenant
	if (_copLevel >= 5) then {
		_ret pushBack ["20Rnd_762x51_Mag",nil,100];
		_ret pushBack ["10Rnd_Mk14_762x51_Mag",nil,100];
		_ret pushBack ["11Rnd_45ACP_Mag",nil,25];
		_ret pushBack ["optic_MRD",nil,125];
		_ret pushBack ["optic_MRD_black",nil,125];
	};

	// Captain
	if (_copLevel >= 6) then {
		_ret pushBack ["100Rnd_65x39_caseless_black_mag","6.5mm 100Rnd",1250];
		_ret pushBack ["bipod_01_F_blk",nil,2500];
	};
};

if (_shop isEqualTo "skiptracer") then {
	if (23 in life_honor_talents) then {
		_ret pushBack ["30Rnd_556x45_Stanag","5.56mm 30Rnd Spar Lethal",150];
		_ret pushBack ["30Rnd_65x39_caseless_mag","6.5mm 30Rnd Sand Lethal",150];
		_ret pushBack ["30Rnd_65x39_caseless_khaki_mag","6.5mm 30Rnd Kakhi Lethal",150];
		if (_subscriber) then {
			_ret pushBack ["30Rnd_65x39_caseless_black_mag","6.5mm 30Rnd Black Lethal",150];
		}
	};
	if (_subscriber) then {
		_ret pushBack ["30Rnd_65x39_caseless_black_mag_Tracer","6.5mm 30Rnd Black Rubber",150];
	}
};

if (_shop isEqualTo "rebelwep") then {
	if (life_bloodMoneyShop) then {
		_ret pushBack ["RPG7_F", nil, 80000];
		_ret pushBack ["150Rnd_762x54_Box",nil,10000];  //zaf Mags
	} else {
		_ret pushBack ["RPG7_F", nil, 80000];
	};
};

if (_shop isEqualTo "srt_weapons") then {
	// SRT only (dom server)
	if (player getVariable ["ga_SRTActive",false]) then {
		_ret pushBack ["6Rnd_GreenSignal_F",nil,0];
		_ret pushBack ["6Rnd_RedSignal_F",nil,0];
		_ret pushBack ["optic_ACO",nil,0];
		_ret pushBack ["optic_ACO_grn_smg",nil,0];
		_ret pushBack ["optic_ACO_grn",nil,0];
		_ret pushBack ["optic_Holosight_khk_F",nil,0];
		_ret pushBack ["optic_Hamr_khk_F",nil,0];
		_ret pushBack ["optic_Arco",nil,0];
		_ret pushBack ["optic_Arco_ghex_F",nil,0];
		_ret pushBack ["optic_ERCO_khk_F",nil,0];
		_ret pushBack ["optic_ERCO_snd_F",nil,0];
		_ret pushBack ["30Rnd_45ACP_Mag_SMG_01",nil,0];
		_ret pushBack ["30Rnd_65x39_caseless_green","30Rnd 6.5mm Caseless",0];
		_ret pushBack ["30Rnd_65x39_caseless_mag","6.5mm 30Rnd Sand",0];
		_ret pushBack ["30Rnd_65x39_caseless_khaki_mag","6.5mm 30Rnd Khaki",0];
		_ret pushBack ["30Rnd_580x42_Mag_F",nil,0];
		_ret pushBack ["10Rnd_762x54_Mag",nil,0];
		_ret pushBack ["30Rnd_762x39_AK12_Mag_F",nil,0];
		_ret pushBack ["30Rnd_762x39_AK12_Mag_F",nil,0];
		_ret pushBack ["30Rnd_762x39_AK12_Lush_Mag_F",nil,0];
		_ret pushBack ["75rnd_762x39_AK12_Lush_Mag_F",nil,0];
		_ret pushBack ["75rnd_762x39_AK12_Mag_F",nil,0];
		_ret pushBack ["75Rnd_762x39_Mag_F",nil,0];
		_ret pushBack ["muzzle_snds_L",nil,0];
		_ret pushBack ["30Rnd_65x39_caseless_black_mag","6.5mm 30Rnd Black",0];
		_ret pushBack ["30Rnd_65x39_caseless_msbs_mag","6.5mm 30Rnd Promet",0];
		_ret pushBack ["20Rnd_556x45_UW_mag",nil,0];
		_ret pushBack ["optic_MRCO",nil,0];
		_ret pushBack ["optic_hamr",nil,0];
		_ret pushBack ["optic_Arco_blk_F",nil,0];
		_ret pushBack ["optic_Arco_AK_blk_F",nil,0];
		_ret pushBack ["optic_ERCO_blk_F",nil,0];
		_ret pushBack ["acc_pointer_IR",nil,0];
		_ret pushBack ["150Rnd_556x45_Drum_Mag_F","5.66 150Rnd Drum",0];
		_ret pushBack ["optic_Yorris",nil,0];
		_ret pushBack ["6Rnd_45ACP_Cylinder",nil,0];
		_ret pushBack ["acc_flashlight_pistol",nil,0];
		_ret pushBack ["20Rnd_762x51_Mag",nil,0];
		_ret pushBack ["10Rnd_Mk14_762x51_Mag",nil,0];
		_ret pushBack ["11Rnd_45ACP_Mag",nil,0];
		_ret pushBack ["optic_MRD",nil,0];
		_ret pushBack ["optic_MRD_black",nil,0];
		_ret pushBack ["100Rnd_65x39_caseless_black_mag","6.5mm 100Rnd",0];
		_ret pushBack ["bipod_01_F_blk",nil,0];
		_ret pushBack ["20Rnd_650x39_Cased_Mag_F",nil,0];
		_ret pushBack ["200Rnd_65x39_cased_Box_Tracer_Red",nil,0];
		_ret pushBack ["10Rnd_338_Mag",nil,0];
		_ret pushBack ["150Rnd_762x54_Box_Tracer",nil,0];
		_ret pushBack ["130Rnd_338_Mag",nil,0];
		_ret pushBack ["200Rnd_556x45_Box_Tracer_Red_F",nil,0];
	};
};

_ret;
