// File: fn_recipeDetail.sqf
// Author: Paratus
// Description: Returns an array of virtual items which are required for crafting the given item class.

params [
	["_item", "", [""]]
];

private _items = switch (_item) do {
	// Vehicles

	case "C_Hatchback_01_F": {					[["life_inv_iron_r", 1], ["life_inv_oilp", 1]] };
	case "C_Offroad_01_F": {					[["life_inv_iron_r", 1], ["life_inv_oilp", 1]] };
	case "C_SUV_01_F": {						[["life_inv_iron_r", 1], ["life_inv_oilp", 1]] };
	case "C_Offroad_02_unarmed_F": {			[["life_inv_iron_r", 1], ["life_inv_oilp", 1], ["life_inv_glass", 1]] };
	case "C_Offroad_01_covered_F": {			[["life_inv_iron_r", 1], ["life_inv_oilp", 1], ["life_inv_glass", 1]] };
	case "C_Hatchback_01_sport_F": {			[["life_inv_rubber", 1], ["life_inv_iron_r", 5],  ["life_inv_oilp", 2]] };
	case "C_Van_01_transport_F": {				[["life_inv_iron_r", 5], ["life_inv_oilp", 1]] };
	case "C_Van_01_fuel_F": {					[["life_inv_iron_r", 5], ["life_inv_oilp", 1], ["life_inv_glass", 1]] };
	case "C_Van_01_box_F": {					[["life_inv_iron_r", 5], ["life_inv_oilp", 2]] };
	case "C_Van_02_vehicle_F": {				[["life_inv_iron_r", 7], ["life_inv_oilp", 2], ["life_inv_rubber", 1], ["life_inv_glass", 2]] };
	case "C_Van_02_transport_F": {				[["life_inv_iron_r", 7], ["life_inv_oilp", 2], ["life_inv_rubber", 1], ["life_inv_glass", 2]] };
	case "C_Heli_Light_01_civil_F": {			[["life_inv_diamondf", 1], ["life_inv_rubber", 5], ["life_inv_glass", 6], ["life_inv_oilp", 10]] };  // blueprint: ["life_inv_bp_refinedComponents", 3]
	case "I_Heli_Transport_02_F": {				[["life_cash", 15000], ["life_inv_diamondf", 2], ["life_inv_glass", 8], ["life_inv_rubber", 10], ["life_inv_oilp", 20]] };  // blueprint: ["life_inv_bp_rotorAssembly", 4]
	case "B_Heli_Light_01_F": {					[["life_inv_rubber", 4], ["life_inv_glass", 4], ["life_inv_diamondc", 10], ["life_inv_oilp", 10]] };  // blueprint: ["life_inv_bp_refinedComponents", 3]
	case "B_G_Offroad_01_F": {					[["life_inv_ironore", 1], ["life_inv_oilp", 1]] };
	case "B_G_Offroad_01_armed_F": {			[["life_cash", 25000], ["life_inv_diamondf", 2], ["life_inv_iron_r", 20], ["life_inv_oilp", 10], ["life_inv_rubber", 2]] };  // blueprint: ["life_inv_bp_armorPlating", 3]
	case "O_LSV_02_armed_F": {					[["life_cash", 30000], ["life_inv_diamondf", 2], ["life_inv_iron_r", 30], ["life_inv_oilp", 10], ["life_inv_rubber", 4]] };  // blueprint: ["life_inv_bp_armorPlating", 4]
	case "I_C_Offroad_02_LMG_F": {				[["life_cash", 10000], ["life_inv_diamondf", 1], ["life_inv_iron_r", 10], ["life_inv_oilp", 5], ["life_inv_rubber", 2]] };  // blueprint: ["life_inv_bp_armorPlating", 3]
	case "O_T_LSV_02_unarmed_F": {				[["life_inv_diamondf", 1], ["life_inv_iron_r", 5], ["life_inv_oilp", 3], ["life_inv_rubber", 1], ["life_inv_glass", 3]] };
	case "B_T_LSV_01_unarmed_F": {				[["life_inv_diamondf", 1], ["life_inv_iron_r", 5], ["life_inv_oilp", 3], ["life_inv_rubber", 1], ["life_inv_glass", 3]] };
	case "O_MRAP_02_F": {						[["life_cash", 20000], ["life_inv_diamondf", 2], ["life_inv_glass", 10], ["life_inv_iron_r", 30], ["life_inv_oilp", 10], ["life_inv_rubber", 5]] };  // blueprint: ["life_inv_bp_armorPlating", 4]
	case "B_MRAP_01_F": {						[["life_cash", 15000], ["life_inv_diamondf", 1], ["life_inv_glass", 5], ["life_inv_iron_r", 20], ["life_inv_oilp", 5], ["life_inv_rubber", 3]] };  // blueprint: ["life_inv_bp_armorPlating", 3]
	case "I_Heli_light_03_unarmed_F": {			[["life_cash", 10000], ["life_inv_diamondf", 1], ["life_inv_glass", 8], ["life_inv_diamondc", 10], ["life_inv_oilp", 5], ["life_inv_rubber", 2]] };  // blueprint: ["life_inv_bp_rotorAssembly", 3]
	case "I_Heli_light_03_F": {					[["life_cash", 10000], ["life_inv_diamondf", 1], ["life_inv_glass", 8], ["life_inv_diamondc", 10], ["life_inv_oilp", 5], ["life_inv_rubber", 2]] };  // blueprint: ["life_inv_bp_rotorAssembly", 3]
	case "O_Heli_Light_02_unarmed_F": {			[["life_cash", 15000], ["life_inv_diamondf", 1], ["life_inv_glass", 8], ["life_inv_diamondc", 10], ["life_inv_oilp", 5], ["life_inv_rubber", 4]] };  // blueprint: ["life_inv_bp_rotorAssembly", 3]
	case "O_Heli_Transport_04_F": {				[["life_cash", 45000], ["life_inv_diamondf", 1], ["life_inv_glass", 7], ["life_inv_diamondc", 20], ["life_inv_oilp", 10], ["life_inv_rubber", 10]] };  // blueprint: ["life_inv_bp_rotorAssembly", 4]
	case "O_Heli_Transport_04_bench_F": {		[["life_cash", 32000], ["life_inv_diamondf", 1], ["life_inv_glass", 7], ["life_inv_diamondc", 20], ["life_inv_oilp", 10], ["life_inv_rubber", 10]] };  // blueprint: ["life_inv_bp_rotorAssembly", 4]

	// Both Hurons need a completed blueprint, combined from 3 fragments at the Blueprint Workshop NPC.
	case "B_Heli_Transport_03_black_F": {		[["life_cash", 250000], ["life_inv_bp_huronC", 1]] };
	case "B_Heli_Transport_03_unarmed_green_F": {	[["life_cash", 250000], ["life_inv_bp_huronC", 1]] };
	case "I_Truck_02_transport_F": {			[["life_inv_iron_r", 10], ["life_inv_oilp", 2], ["life_inv_rubber", 1]] };
	case "I_Truck_02_covered_F": {				[["life_inv_iron_r", 12], ["life_inv_oilp", 2], ["life_inv_rubber", 1]] };
	case "C_Truck_02_fuel_F": {					[["life_inv_iron_r", 11], ["life_inv_oilp", 2], ["life_inv_rubber", 1], ["life_inv_glass", 2]] };
	case "B_Truck_01_transport_F": {			[["life_inv_iron_r", 12], ["life_inv_oilp", 2], ["life_inv_rubber", 1]] };
	case "B_Truck_01_box_F": {					[["life_inv_iron_r", 20], ["life_inv_oilp", 3], ["life_inv_rubber", 2]] };
	case "B_Truck_01_fuel_F": {					[["life_inv_iron_r", 16], ["life_inv_oilp", 3], ["life_inv_rubber", 1], ["life_inv_glass", 2]] };
	case "O_Truck_03_device_F": {				[["life_cash", 8000], ["life_inv_iron_r", 20], ["life_inv_oilp", 5], ["life_inv_rubber", 3], ["life_inv_glass", 3]] };
	case "O_Truck_03_transport_F": {			[["life_cash", 8000], ["life_inv_iron_r", 20], ["life_inv_oilp", 5], ["life_inv_rubber", 3], ["life_inv_glass", 3]] };
	case "O_Truck_03_ammo_F": {					[["life_cash", 8000], ["life_inv_iron_r", 20], ["life_inv_oilp", 5], ["life_inv_rubber", 3], ["life_inv_glass", 3]] };
	case "O_Truck_03_fuel_F": {					[["life_cash", 8000], ["life_inv_iron_r", 20], ["life_inv_oilp", 5], ["life_inv_rubber", 3], ["life_inv_glass", 3]] };
	// Ammo

	case "30Rnd_580x42_Mag_F": {				[["life_inv_heroinu", 1]] };
	case "30Rnd_65x39_caseless_green": {		[["life_inv_heroinu", 1]] };
	case "10Rnd_762x54_Mag": {					[["life_inv_cocaine", 1]] };
	case "20Rnd_762x51_Mag": {					[["life_inv_cocaine", 1]] };
	case "30Rnd_762x39_Mag_F": {				[["life_inv_cocaine", 2]] };
	case "9Rnd_45ACP_Mag": {					[["life_inv_ironore", 1]] };
	case "30Rnd_45ACP_Mag_SMG_01": {			[["life_inv_ironore", 1]] };
	case "30Rnd_556x45_Stanag": {				[["life_inv_ironore", 2]] };
	case "30Rnd_9x21_Mag": {					[["life_inv_ironore", 1]] };
	case "RPG7_F": {							[["life_cash", 45000], ["life_inv_uraniump", 5], ["life_inv_salvage", 5], ["life_inv_rubber", 1]] };  // blueprint: ["life_inv_bp_guidanceModule", 4]
	case "launch_RPG7_F": {						[["life_cash", 5000], ["life_inv_uraniump", 3], ["life_inv_diamond", 2], ["life_inv_rubber", 2]] };
	case "HandGrenade": {						[["life_inv_salvage", 3], ["life_inv_rubber", 1]] };


	// Guns
	case "hgun_PDW2000_F": {					[["life_inv_ironore", 10], ["life_inv_copper_r", 5]] };
	case "hgun_ACPC2_F": {						[["life_inv_ironore", 6], ["life_inv_copper_r", 2]] };
	case "hgun_Pistol_Signal_F": {				[["life_inv_ironore", 1], ["life_inv_copper_r", 1]] };
	case "hgun_Pistol_01_F": {					[["life_inv_ironore", 3], ["life_inv_copper_r", 1]] };
	case "hgun_Rook40_F": {						[["life_inv_ironore", 4], ["life_inv_copper_r", 2]] };
	case "hgun_Pistol_heavy_02_F": {			[["life_inv_ironore", 6], ["life_inv_copper_r", 2]] };
	case "SMG_02_F": {							[["life_inv_ironore", 8], ["life_inv_salt_r", 5]] };
	case "SMG_01_F": {							[["life_inv_ironore", 10], ["life_inv_salt_r", 7]] };
	case "SMG_05_F": {							[["life_inv_ironore", 7], ["life_inv_salt_r", 4]] };
	case "sgun_HunterShotgun_01_sawedoff_F": {	[["life_inv_ironore", 12], ["life_inv_salt_r", 8]] };
	case "sgun_HunterShotgun_01_F": {			[["life_inv_ironore", 15], ["life_inv_salt_r", 10]] };
	case "arifle_sdar_F": {						[["life_inv_ironore", 9], ["life_inv_salt_r", 6]] };
	case "arifle_Mk20_plain_F": {				[["life_inv_ironore", 9], ["life_inv_salt_r", 6]] };
	case "arifle_Mk20C_plain_F": {				[["life_inv_ironore", 9], ["life_inv_salt_r", 6]] };
	case "arifle_TRG21_F": {					[["life_inv_ironore", 9], ["life_inv_salt_r", 6]] };
	case "arifle_CTAR_GL_hex_F": {				[["life_inv_ironore", 13], ["life_inv_salt_r", 9]] };
	case "arifle_CTAR_GL_ghex_F": {				[["life_inv_ironore", 13], ["life_inv_salt_r", 9]] };
	case "arifle_ARX_hex_F": {					[["life_inv_ironore", 15], ["life_inv_salt_r", 10]] };
	case "arifle_ARX_ghex_F": {					[["life_inv_ironore", 15], ["life_inv_salt_r", 10]] };
	case "arifle_CTAR_blk_F": {					[["life_inv_ironore", 2], ["life_inv_heroinu", 5]] };
	case "arifle_CTAR_hex_F": {					[["life_inv_ironore", 2], ["life_inv_heroinu", 5]] };
	case "arifle_CTAR_ghex_F": {				[["life_inv_ironore", 2], ["life_inv_heroinu", 5]] };
	case "arifle_AKS_F": {						[["life_inv_ironore", 2], ["life_inv_heroinu", 4]] };
	case "arifle_CTAR_GL_blk_F": {				[["life_inv_ironore", 2], ["life_inv_heroinu", 7]] };
	case "arifle_Katiba_C_F": {					[["life_inv_ironore", 2], ["life_inv_heroinu", 7]] };
	case "arifle_Katiba_F": {					[["life_inv_ironore", 2], ["life_inv_heroinu", 7]] };
	case "srifle_DMR_06_hunter_F": {			[["life_inv_ironore", 2], ["life_inv_heroinu", 7]] };
	case "srifle_DMR_01_F": {					[["life_inv_diamond", 2], ["life_inv_cocaine", 10]] };
	case "srifle_EBR_F": {						[["life_inv_diamond", 4], ["life_inv_cocaine", 12]] };
	case "srifle_DMR_03_khaki_F": {				[["life_inv_diamond", 5], ["life_inv_cocaine", 12]] };
	case "srifle_DMR_03_multicam_F": {			[["life_inv_diamond", 5], ["life_inv_cocaine", 12]] };
	case "srifle_DMR_03_tan_F": {				[["life_inv_diamond", 5], ["life_inv_cocaine", 12]] };
	case "srifle_DMR_03_woodland_F": {			[["life_inv_diamond", 5], ["life_inv_cocaine", 12]] };
	case "srifle_DMR_06_olive_F": {				[["life_inv_diamond", 4], ["life_inv_cocaine", 12]] };
	case "srifle_DMR_06_camo_F": {				[["life_inv_diamond", 4], ["life_inv_cocaine", 12]] };
	case "arifle_AKM_F": {						[["life_inv_diamond", 2], ["life_inv_cocaine", 12]] };
	case "arifle_AK12_F": {						[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "arifle_AK12_lush_F": {				[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "arifle_AK12_arid_F": {				[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "arifle_AK12U_F": {					[["life_inv_diamond", 4], ["life_inv_cocaine", 12]] };
	case "arifle_AK12U_lush_f": {				[["life_inv_diamond", 4], ["life_inv_cocaine", 12]] };
	case "arifle_AK12U_arid_F": {				[["life_inv_diamond", 4], ["life_inv_cocaine", 12]] };
	case "arifle_Katiba_GL_F": {				[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "arifle_MSBS65_F": {					[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "arifle_MSBS65_Mark_F": {				[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "SMG_03C_TR_khaki": {					[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "SMG_03_TR_khaki": {					[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "arifle_SPAR_03_khk_F": {				[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "arifle_SPAR_03_snd_F": {				[["life_inv_diamond", 3], ["life_inv_cocaine", 12]] };
	case "arifle_SPAR_01_khk_F": {				[["life_inv_diamond", 2], ["life_inv_heroinu", 7]] };
	case "arifle_SPAR_01_snd_F": {				[["life_inv_diamond", 2], ["life_inv_heroinu", 7]] };
	case "arifle_MX_F": {						[["life_inv_diamond", 2], ["life_inv_cocaine", 7]] };
	case "arifle_MX_khk_F": {					[["life_inv_diamond", 2], ["life_inv_cocaine", 7]] };
	case "LMG_03_F": {							[["life_cash", 5000], ["life_inv_diamond", 2], ["life_inv_meth", 8]] };  // blueprint: ["life_inv_bp_machinedReceiver", 4]
	case "LMG_Mk200_F": {						[["life_cash", 2500], ["life_inv_diamond", 2], ["life_inv_meth", 6]] };  // blueprint: ["life_inv_bp_machinedReceiver", 3]
	case "srifle_DMR_07_hex_F": {				[["life_inv_diamond", 2], ["life_inv_heroinu", 8]] };  // blueprint: ["life_inv_bp_precisionBarrel", 3]
	case "srifle_DMR_07_ghex_F": {				[["life_inv_diamond", 2], ["life_inv_heroinu", 8]] };  // blueprint: ["life_inv_bp_precisionBarrel", 3]
	case "srifle_DMR_07_blk_F": {				[["life_inv_diamond", 2], ["life_inv_heroinu", 8]] };  // blueprint: ["life_inv_bp_precisionBarrel", 3]

	// Optics
	case "optic_ACO": {							[["life_inv_salt_r", 1]] };
	case "optic_Holosight": {					[["life_inv_salt_r", 1]] };
	case "optic_MRCO": {						[["life_inv_copper_r", 1], ["life_inv_glass", 2]] };
	case "optic_ERCO_blk_F": {					[["life_inv_copper_r", 1], ["life_inv_glass", 2]] };
	case "optic_Arco": {						[["life_inv_copper_r", 1], ["life_inv_glass", 2]] };
	case "optic_hamr": {						[["life_inv_copper_r", 1], ["life_inv_glass", 2]] };
	// Clothing
	case "V_PlateCarrier1_blk": {				[["life_inv_copper_r", 10], ["life_inv_rubber", 2]] };
	case "V_PlateCarrier1_rgr_noflag_F": {		[["life_inv_copper_r", 10], ["life_inv_rubber", 2]] };
	case "V_PlateCarrier1_tna_F": {				[["life_inv_copper_r", 10], ["life_inv_rubber", 2]] };
	case "V_PlateCarrier1_wdl": {				[["life_inv_copper_r", 10], ["life_inv_rubber", 2]] };
	case "V_CarrierRigKBT_01_EAF_F": {			[["life_inv_copper_r", 10], ["life_inv_rubber", 2]] };
	case "V_CarrierRigKBT_01_Olive_F": {		[["life_inv_copper_r", 10], ["life_inv_rubber", 2]] };
	case "V_CarrierRigKBT_01_light_Olive_F": {	[["life_inv_copper_r", 10], ["life_inv_rubber", 2]] };
	case "V_TacVest_blk": {						[["life_inv_iron_r", 3], ["life_inv_rubber", 1]] };
	case "V_TacVest_brn": {						[["life_inv_iron_r", 3], ["life_inv_rubber", 1]] };
	case "V_TacVest_camo": {					[["life_inv_iron_r", 3], ["life_inv_rubber", 1]] };
	case "V_TacVest_khk": {						[["life_inv_iron_r", 3], ["life_inv_rubber", 1]] };
	case "V_TacVest_oli": {						[["life_inv_iron_r", 3], ["life_inv_rubber", 1]] };
	case "V_TacVestIR_blk": {					[["life_inv_iron_r", 3], ["life_inv_rubber", 1]] };
	case "V_HarnessOGL_brn": {					[["life_cash", 50000], ["life_inv_goldnugget", 1], ["life_inv_uraniump", 5], ["life_inv_rubber", 3]] };  // blueprint: ["life_inv_bp_ballisticWeave", 4]


	default {[]}
};

_items;
