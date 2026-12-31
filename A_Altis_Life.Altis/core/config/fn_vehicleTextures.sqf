// File: fn_vehicleTextures

params [
	["_mode", "", [""]],
	"_toFind"
];

if (_mode isEqualTo "") exitWith {};
if (_mode == "colorname" && _toFind isEqualTo -1) exitWith {"Default"};

private _subscriber = if (call life_subscribed) then {[getPlayerUID player]} else {[]};
private _hasWolfPack = if (20 in life_achievements) then {[getPlayerUID player]} else {[]};
private _hasCarnage = if (getPlayerUID player in [SRV_dominationLastTopKillsUID]) then {[getPlayerUID player]} else {[]};
private _wonLastDomination = if (getPlayerUID player in SRV_dominationLastWinnersUIDs) then {[getPlayerUID player]} else {[]};
private _wonDomAndIsSub = if ((call life_subscribed) && ((A_stats_dominationStats param [3, 0]) >= 1)) then {[getPlayerUID player]} else {[]};
private _won3DomsAndIsSub = if ((call life_subscribed) && ((A_stats_dominationStats param [3, 0]) >= 3)) then {[getPlayerUID player]} else {[]};
private _gangData = if (isNil "life_gang_data") then {[]} else {life_gang_data};
private _gangSkinArray = _gangData param [4, [[],[]]] select 1;
// private _careerRacer = if (489 in life_completedLifetimeQuests) then {[getPlayerUID player]} else {[]}; No idea why this doesn't work

// IDX 0 - SCALAR - Index for Color (saves in db)
// IDX 1 - STRING - Vehicle Classname
// IDX 2 - ARRAY of Strings - [shopFlags](allows for same skin to be used on multiple sides)
// IDX 3 - ARRAY of Strings - Special Vendor Specific
// IDX 4 - SCALAR - CopLevel
// IDX 5 - SCALAR - MedicLevel
// IDX 6 - SCALAR - AdminLevel
// IDX 7 - SCALAR - DonatorLevel
// IDX 8 - SCALAR - LootCrateID (-1 default)
// IDX 9 - ARRAY of UIDS - Specific PIDS that can access
// IDX 10 - STRING - Color Name to Display in shops, etc.
// IDX 11 - ARRAY of textures - Textures 1/2/3/4/????
// IDX 12 - ARRAY of rvmats - RVMAT 1/2/3/4/????

private "_return";
private _textureArray = [
// Quad Bike
	// [0, "B_Quadbike_01_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Brown", "\A3\Soft_F\Quadbike_01\Data\Quadbike_01_co.paa"],
	[1, "B_Quadbike_01_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Digi Desert", ["\A3\Soft_F\Quadbike_01\Data\quadbike_01_opfor_co.paa"], []],
	[2, "B_Quadbike_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Black", ["\A3\Soft_F_beta\Quadbike_01\Data\quadbike_01_civ_black_co.paa"], []],
	[3, "B_Quadbike_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blue", ["\A3\Soft_F_beta\Quadbike_01\Data\quadbike_01_civ_blue_co.paa"], []],
	[4, "B_Quadbike_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Red", ["\A3\Soft_F_beta\Quadbike_01\Data\quadbike_01_civ_red_co.paa"], []],
	[5, "B_Quadbike_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["\A3\Soft_F_beta\Quadbike_01\Data\quadbike_01_civ_white_co.paa"], []],
	[6, "B_Quadbike_01_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Digi Green", ["\A3\Soft_F_beta\Quadbike_01\Data\quadbike_01_indp_co.paa"], []],
	[7, "B_Quadbike_01_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Hunter Camo", ["\a3\soft_f_gamma\Quadbike_01\data\quadbike_01_indp_hunter_co.paa"], []],
	[8, "B_Quadbike_01_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Rebel Camo", ["\a3\soft_f_gamma\Quadbike_01\data\quadbike_01_indp_hunter_co.paa"], []],

// Quad Bike
	[0, "I_Quadbike_01_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police", ["\A3\Soft_F\Quadbike_01\Data\Quadbike_01_co.paa"], []],
	[1, "I_Quadbike_01_F", ["cop"], "", 0, 0, 0, 3, -1, [], "Forest Ranger", ["\A3\Soft_F_Enoch\Quadbike_01\Data\Quadbike_01_ranger_CO.paa","\A3\Soft_F_Enoch\Quadbike_01\Data\Quadbike_01_wheel_ranger_CO.paa"], []],

// Quad Bike (Black)
	[0, "C_Quadbike_01_black_F", ["med"], "", 0, 0, 0, 0, -1, [], "Fire/EMT", ["images\med_quad.jpg"], []],

// Tractor
	[0, "C_Tractor_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Default", ["a3\soft_f_enoch\tractor_01\data\tractor_01_2_blue_co.paa"], []],
	[2, "C_Tractor_01_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[3, "C_Tractor_01_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[4, "C_Tractor_01_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat"]],

// Hatchback
	[0, "C_Hatchback_01_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [], "Beige", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_base01_co.paa"], []],
	[1, "C_Hatchback_01_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [], "Green", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_base02_co.paa"], []],
	[2, "C_Hatchback_01_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [], "Blue", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_base03_co.paa"], []],
	[3, "C_Hatchback_01_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [], "Dark Blue", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_base04_co.paa"], []],
	[4, "C_Hatchback_01_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [], "Yellow", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_base06_co.paa"], []],
	[5, "C_Hatchback_01_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [], "White", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_base07_co.paa"], []],
	[6, "C_Hatchback_01_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [], "Grey", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_base08_co.paa"], []],
	[7, "C_Hatchback_01_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [], "Black", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_base09_co.paa"], []],


// Offroad
	[0, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Red", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_co.paa"], []],
	[1, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Yellow", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE01_CO.paa"], []],
	[2, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE02_CO.paa"], []],
	[3, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blue", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE03_CO.paa"], []],
	[4, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Dark Red", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE04_CO.paa"], []],
	[5, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blue / White", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE05_CO.paa"], []],
	[6, "C_Offroad_01_F", ["fed"], "", 0, 0, 0, 0, -1, [], "Black", ["#(ai,64,64,1)Fresnel(0.3,3)"], []],
	[7, "C_Offroad_01_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police", ["images\police_offroad.jpg"], []],
	[8, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Taxi", ["#(argb,8,8,3)color(0.6,0.3,0.01,1)"], []],
	[9, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 1, -1, [], "Donor Purple", ["#(argb,8,8,3)color(0.1,0,0.1,1)"], []],
	[10, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Donor Pink", ["#(argb,8,8,3)color(0.2,0,0.2,1)"], []],
	[11, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Donor Sky", ["#(argb,8,8,3)color(0,0.1,0.3,1)"], []],
	[12, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Donor Red", ["#(argb,8,8,3)color(0.5,0,0,1)"], []],
	[13, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Donor Yellow", ["#(argb,8,8,3)color(0.3,0.3,0,1)"], []],
	[14, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Donor Lime", ["#(argb,8,8,3)color(0,0.5,0,1)"], []],
	[15, "C_Offroad_01_F", ["med"], "", 0, 1, 0, 0, -1, [], "Fire\EMT", ["images\med_offroad.jpg"], []],
	[16, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat"]],
	[17, "C_Offroad_01_F", ["med"], "", 0, 4, 0, 0, -1, [], "Fire\EMT (Supervisor)", ["images\med_offroad.jpg"], []],
	[18, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[19, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Jungle", ["a3\soft_f_enoch\offroad_01\data\offroad_01_ext_eaf_co.paa", "a3\soft_f_enoch\offroad_01\data\offroad_01_ext_eaf_co.paa"], []],
	[20, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[21, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 71, [], "Night Rider", ["images\offroad_nightrider.jpg"], []],
	[22, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[23, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[24, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[25, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[26, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[27, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],
	[28, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 1500, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[29, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 1501, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa"], []],
	[30, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 1502, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa"], []],
	[31, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 1503, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa"], []],
	[32, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 1504, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa"], []],
	[33, "C_Offroad_01_F", ["civ"], "", 0, 0, 0, 0, 1505, [], "Salty", ["a3\map_data\gdt_dead_co.paa"], []],
	[34, "C_Offroad_01_F", ["cop"], "", 0, 0, 0, 3, -1, [], "Forest Ranger", ["\a3\Soft_F_Enoch\Offroad_01\Data\offroad_01_ext_Ranger_CO.paa","\a3\Soft_F_Enoch\Offroad_01\Data\offroad_01_ext_Ranger_CO.paa"], []],
	[35, "C_Offroad_01_F", ["cop"], "", 0, 0, 0, 3, -1, [], "Sherrif", ["images\sherrif\SherriffOffroad.jpg","images\sherrif\sherriffoffroad.jpg"], []],

// Offroad (Comms)
	[0, "C_Offroad_01_comms_F", ["cop"], "", 2, 0, 0, 0, -1, [], "Police", ["images\police_offroad.jpg"], []],
	[1, "C_Offroad_01_comms_F", ["med"], "", 0, 4, 0, 0, -1, [], "Fire\EMT (Supervisor)", ["images\med_offroad_supervisor.jpg"], []],
	[2, "C_Offroad_01_comms_F", ["med"], "", 0, 3, 0, 0, -1, [], "Fire\EMT", ["images\med_offroad.jpg"], []],
	[3, "C_Offroad_01_comms_F", ["cop"], "", 2, 0, 0, 3, -1, [], "Forest Ranger", ["a3\soft_f_enoch\offroad_01\data\offroad_01_ext_ranger_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_ranger_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_cover_ranger_co.paa"], []],
	[4, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Green", ["a3\soft_f_enoch\offroad_01\data\offroad_01_ext_grn_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_grn_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_cover_grn_co.paa"], []],
	[5, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Black", ["a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_cover_blk_co.paa"], []],
	[6, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Red", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_co.paa"], []],
	[7, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Yellow", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE01_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE01_CO.paa"], []],
	[8, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE02_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE02_CO.paa"], []],
	[9, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blue", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE03_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE03_CO.paa"], []],
	[10, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Dark Red", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE04_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE04_CO.paa"], []],
	[11, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blue / White", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE05_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE05_CO.paa"], []],
	[12, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Taxi", ["#(argb,8,8,3)color(0.6,0.3,0.01,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.6,0.3,0.01,1)"], []],
	[13, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 1, -1, [], "Donor Purple", ["#(argb,8,8,3)color(0.1,0,0.1,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.1,0,0.1,1)"], []],
	[14, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Donor Pink", ["#(argb,8,8,3)color(0.2,0,0.2,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.2,0,0.2,1)"], []],
	[15, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Donor Sky", ["#(argb,8,8,3)color(0,0.1,0.3,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0,0.1,0.3,1)"], []],
	[16, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Donor Red", ["#(argb,8,8,3)color(0.5,0,0,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.5,0,0,1)"], []],
	[17, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Donor Yellow", ["#(argb,8,8,3)color(0.3,0.3,0,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.3,0.3,0,1)"], []],
	[18, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Donor Lime", ["#(argb,8,8,3)color(0,0.5,0,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0,0.5,0,1)"], []],
	[19, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat", "", "\A3\data_f\chrome_enviro.rvmat"]],
	[20, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat", "", "\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[21, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Jungle", ["a3\soft_f_enoch\offroad_01\data\offroad_01_ext_eaf_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_eaf_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_cover_eaf_co.paa"], []],
	[22, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat", "images\rvmat\gold_enviro.rvmat"]],
	[23, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 71, [], "Night Rider", ["images\offroad_nightrider.jpg"], []],
	[24, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "images\vehicle_pink_camo_CO.paa"], []],
	[25, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "images\vehicle_purple_camo_CO.paa"], []],
	[26, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "images\vehicle_red_camo_CO.paa"], []],
	[27, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "images\vehicle_orange_camo_CO.paa"], []],
	[28, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "images\vehicle_green_camo_CO.paa"], []],
	[29, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "images\vehicle_blue_camo_CO.paa"], []],
	[30, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 1500, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat", "a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[31, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 1501, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa", "a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa"], []],
	[32, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 1502, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa", "a3\map_data\gdt_desert_co.paa"], []],
	[33, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 1503, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa", "a3\map_data\gdt_forest_pine_co.paa"], []],
	[34, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 1504, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa", "a3\map_data\gdt_seabed_co.paa"], []],
	[35, "C_Offroad_01_comms_F", ["civ"], "", 0, 0, 0, 0, 1505, [], "Salty", ["a3\map_data\gdt_dead_co.paa", "a3\map_data\gdt_dead_co.paa"], []],

// Offroad (Covered)
	// [0, "C_Offroad_01_covered_F", ["cop"], "", 2, 0, 0, 0, -1, [], "Police", "images\police_offroad.jpg"],
	// [1, "C_Offroad_01_covered_F", ["med"], "", 0, 4, 0, 0, -1, [], "Fire\EMT (Supervisor)", "images\med_offroad_supervisor.jpg"],
	// [2, "C_Offroad_01_covered_F", ["med"], "", 0, 3, 0, 0, -1, [], "Fire\EMT", "images\med_offroad.jpg"],
	// [3, "C_Offroad_01_covered_F", ["cop"], "", 2, 0, 0, 3, -1, [], "Forest Ranger", "a3\soft_f_enoch\offroad_01\data\offroad_01_ext_ranger_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_ranger_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_cover_ranger_co.paa"],
	[4, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Green", ["a3\soft_f_enoch\offroad_01\data\offroad_01_ext_grn_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_grn_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_cover_grn_co.paa"], []],
	[5, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Black", ["a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_cover_blk_co.paa"], []],
	[6, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Red", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_co.paa"], []],
	[7, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Yellow", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE01_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE01_CO.paa"], []],
	[8, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE02_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE02_CO.paa"], []],
	[9, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blue", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE03_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE03_CO.paa"], []],
	[10, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Dark Red", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE04_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE04_CO.paa"], []],
	[11, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blue / White", ["\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE05_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","\A3\soft_F\Offroad_01\Data\offroad_01_ext_BASE05_CO.paa"], []],
	[12, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Taxi", ["#(argb,8,8,3)color(0.6,0.3,0.01,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.6,0.3,0.01,1)"], []],
	[13, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 1, -1, [], "Donor Purple", ["#(argb,8,8,3)color(0.1,0,0.1,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.1,0,0.1,1)"], []],
	[14, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Donor Pink", ["#(argb,8,8,3)color(0.2,0,0.2,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.2,0,0.2,1)"], []],
	[15, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Donor Sky", ["#(argb,8,8,3)color(0,0.1,0.3,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0,0.1,0.3,1)"], []],
	[16, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Donor Red", ["#(argb,8,8,3)color(0.5,0,0,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.5,0,0,1)"], []],
	[17, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Donor Yellow", ["#(argb,8,8,3)color(0.3,0.3,0,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0.3,0.3,0,1)"], []],
	[18, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Donor Lime", ["#(argb,8,8,3)color(0,0.5,0,1)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0,0.5,0,1)"], []],
	[19, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat", "", "\A3\data_f\chrome_enviro.rvmat"]],
	[20, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat", "", "\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[21, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Jungle", ["a3\soft_f_enoch\offroad_01\data\offroad_01_ext_eaf_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_eaf_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_cover_eaf_co.paa"], []],
	[22, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat", "", "images\rvmat\gold_enviro.rvmat"]],
	[23, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 71, [], "Night Rider", ["images\offroad_nightrider.jpg","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_cover_blk_co.paa"], []],
	[24, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","images\vehicle_pink_camo_CO.paa"], []],
	[25, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","images\vehicle_purple_camo_CO.paa"], []],
	[26, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","images\vehicle_red_camo_CO.paa"], []],
	[27, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","images\vehicle_orange_camo_CO.paa"], []],
	[28, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","images\vehicle_green_camo_CO.paa"], []],
	[29, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","images\vehicle_blue_camo_CO.paa"], []],
	[30, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 1500, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat", "", "a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[31, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 1501, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa"], []],
	[32, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 1502, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\map_data\gdt_desert_co.paa"], []],
	[33, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 1503, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\map_data\gdt_forest_pine_co.paa"], []],
	[34, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 1504, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\map_data\gdt_seabed_co.paa"], []],
	[35, "C_Offroad_01_covered_F", ["civ"], "", 0, 0, 0, 0, 1505, [], "Salty", ["a3\map_data\gdt_dead_co.paa","a3\soft_f_enoch\offroad_01\data\offroad_01_ext_blk_co.paa","a3\map_data\gdt_dead_co.paa"], []],

// Offroad (Services)
	[0, "C_Offroad_01_repair_F", ["med"], "", 0, 2, 0, 0, -1, [], "Fire\EMT", ["images\med_offroad.jpg"], []],

// Offroad (50 cal)
	[0, "B_G_Offroad_01_armed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Rebel", ["\A3\soft_f_gamma\Offroad_01\Data\offroad_01_ext_ig01_co.paa"], []],
	[1, "B_G_Offroad_01_armed_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police", ["images\police_offroad.jpg"], []],
	[2, "B_G_Offroad_01_armed_F", ["reb"], "", 0, 0, 0, 0, 71, [], "Night Rider", ["images\offroad_nightrider.jpg"], []],

// SUV
	[0, "C_SUV_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Dark Red", ["\a3\soft_f_gamma\SUV_01\Data\suv_01_ext_co.paa"], []],
	[1, "C_SUV_01_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police", ["images\police_suv.jpg"], []],
	[2, "C_SUV_01_F", ["cop"], "", 4, 0, 0, 0, -1, [], "Police Supervisor", ["images\police_suv_super.jpg"], []],
	[3, "C_SUV_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Silver", ["\a3\soft_f_gamma\SUV_01\Data\suv_01_ext_03_co.paa"], []],
	[4, "C_SUV_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Orange", ["\a3\soft_f_gamma\SUV_01\Data\suv_01_ext_04_co.paa"], []],
	[5, "C_SUV_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Black", ["\a3\soft_f_gamma\SUV_01\Data\suv_01_ext_02_co.paa"], []],
	[6, "C_SUV_01_F", ["med"], "", 0, 2, 0, 0, -1, [], "Fire\EMT", ["images\med_suv_normal.jpg"], []],
	[7, "C_SUV_01_F", ["med"], "", 0, 4, 0, 0, -1, [], "Fire\EMT (Supervisor)", ["images\med_suv_supervisor.jpg"], []],
	[8, "C_SUV_01_F", ["civ"], "", 0, 0, 0, 0, 1560, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],

// Van (Ambulance)
	[0, "C_Van_02_medevac_F", ["med"], "", 0, 2, 0, 0, -1, [], "Fire\EMT", ["images\med_ambulance.jpg", "images\med_ambulance_wheel.jpg"], []],
	[1, "C_Van_02_medevac_F", ["med"], "", 0, 2, 0, 3, -1, [], "Altis", ["a3\soft_f_orange\van_02\data\van_body_civambulance_co.paa", "a3\soft_f_orange\van_02\data\van_wheel_red_co.paa"], []],
	[2, "C_Van_02_medevac_F", ["med"], "", 0, 2, 0, 4, -1, [], "IDAP", ["a3\soft_f_orange\van_02\data\van_body_idapambulance_co.paa", "a3\soft_f_orange\van_02\data\van_wheel_red_co.paa"], []],

// Hatchback (Sport)
	[0, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 7, -1, [], "Red", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_sport01_co.paa"], []],
	[1, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 4, -1, [], "Dark Blue", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_sport02_co.paa"], []],
	[2, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 1, -1, [], "Orange", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_sport03_co.paa"], []],
	[3, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 2, -1, [], "Black / White", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_sport04_co.paa"], []],
	[4, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 1, -1, [], "Tan", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_sport05_co.paa"], []],
	[5, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 3, -1, [], "Green", ["\a3\soft_f_gamma\Hatchback_01\data\hatchback_01_ext_sport06_co.paa"], []],
	[6, "C_Hatchback_01_sport_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police", ["images\police_hatchback.jpg"], []],
	[7, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _hasWolfPack, "Wolf Dew [P]", ["images\hatchback_prestige.jpg"], []],
	[8, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [], "Rust Bucket", ["images\rustbucket.jpg"], []],
	[9, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 3, -1, [], "Type R", ["images\asylumhondahigh.paa"], []],
	[10, "C_Hatchback_01_sport_F", ["cop"], "", 4, 0, 0, 0, -1, [], "Police Supervisor Hatchback", ["images\police_hatchback_super.jpg"], []],
	[11, "C_Hatchback_01_sport_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police Highway Patrol Hatchback", ["images\police_hatchback_hwypat.jpg"], []],
	[12, "C_Hatchback_01_sport_F", ["med"], "", 0, 4, 0, 0, -1, [], "Fire\EMT (Supervisor)", ["images\med_sport_supervisor.jpg"], []],
	[13, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 28, [], "Smoked Bandit", ["images\lc3_bandit.jpg"], []],
	[14, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 29, [], "General Lee", ["images\lc3_lee_flag.jpg"], []],
	[15, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 29, [], "General Light", ["images\lc3_lee_noflag.jpg"], []],
	[16, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 37, [], "Hoonigan RS", ["images\lc4_hoonigan.jpg"], []],
	[17, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 38, [], "Red Gull", ["images\lc4_redgull.jpg"], []],
	[18, "C_Hatchback_01_sport_F", ["med"], "", 0, 2, 0, 0, -1, [], "Fire\EMT", ["images\med_sport.jpg"], []],
	[19, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Fade - Premium", ["images\subscribe_hatch.jpg"], []],
	//[19, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Halloween - Premium", "images\halloween_hatch.jpg"],
	[20, "C_Hatchback_01_sport_F", ["cop"], "", 0, 0, 0, 0, 45, [], "Active Pursuit", ["images\lc5_activepur.jpg"], []],
	[21, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 70, [], "Spacebound", ["images\hatch_spacebound.jpg"], []],
	[22, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 1000, [], "Magma", ["images\discord_hatch_magma.jpg"], []],
	[23, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 1001, [], "Jokester", ["images\discord_hatch_jokester.jpg"], []],
	[24, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[25, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[26, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[27, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[28, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[29, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],
	[30, "C_Hatchback_01_sport_F", ["civ"], "", 0, 0, 0, 0, 1507, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[31, "C_Hatchback_01_sport_F", ["civ"], "", 0, 0, 0, 0, 1508, [], "Salty", ["a3\map_data\gdt_dead_co.paa"], []],
	[32, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 99, [], "Beam", ["images\craterewards\blasphemy\beam_hatchback.jpg"], []],
	// [33, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, _careerRacer, "Career Racer", "images\timetrialHatchback.jpg"], Idk why this doesn't work
	[34, "C_Hatchback_01_sport_F", ["cop"], "", 0, 0, 0, 0, 1569, [], "Corrupt", ["images\MAskins\Corrupt.jpg"], []],
	[35, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 123, [], "Sport V2 #1", ["images\craterewards\takeover\sportv2_1.jpg"], []],
	[36, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 124, [], "Sport V2 #2", ["images\craterewards\takeover\sportv2_2.jpg"], []],
	[37, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 125, [], "Sport V2 #3", ["images\craterewards\takeover\sportv2_3.jpg"], []],
	[38, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 127, [], "Dragon", ["images\craterewards\takeover\dragon_hatch.jpg"], []],
	[40, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 148, [], "Phonk", ["images\craterewards\vengeance\Phonk.jpg"], []],
	[41, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, 156, [], "Red electric", ["images\craterewards\futuristic\hatch_redelectric.jpg"], []],
	// [11, "C_Hatchback_01_sport_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police Highway Patrol Hatchback", ["images\police_hatchback_hwypat.jpg"], []],
	[42, "C_Hatchback_01_sport_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Sherrif hatchback", ["images\sherrif\sherriffhatch.jpg"], []],

	// ASY+
	// SPRING
	//[39, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Red Electric - Premium", "images\asyplus\hatch_redelectric.jpg"],
	// SUMMER
	//[39, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "BattlEye - Premium", "images\asyplus\hatch_be.jpg", "images\asyplus\hatch_be.rvmat"],
	// HALLOWEEN
	//[39, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Phonk - Premium", "images\asyplus\halloween\hatch_phonk.jpg"],
	// WINTER
	//[39, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Black Ice - Premium", "images\asyplus\winter\hatch_blackice.jpg"],
	//2024 Spring
	//[39, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Ostaly- Premium", ["images\asyplus\Ostaly.jpg"], []],
	[39, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Vice- Premium", ["images\asyplus\vice.jpg"], []],

// Truck
	[0, "C_Van_01_transport_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["\a3\soft_f_gamma\Van_01\Data\Van_01_ext_co.paa"], []],
	[1, "C_Van_01_transport_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Red", ["\a3\soft_f_gamma\Van_01\Data\van_01_ext_red_co.paa"], []],
	[2, "C_Van_01_transport_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Jungle", ["a3\soft_f_bootcamp\van_01\data\van_01_ext_ig_01_co.paa", "a3\soft_f_bootcamp\van_01\data\van_01_adds_ig_01_co.paa", "a3\soft_f_gamma\van_01\data\van_01_int_base_co.paa"], []],
	[3, "C_Van_01_transport_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_pink_camo_CO.paa"], []],
	[4, "C_Van_01_transport_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_purple_camo_CO.paa"], []],
	[5, "C_Van_01_transport_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_red_camo_CO.paa"], []],
	[6, "C_Van_01_transport_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_orange_camo_CO.paa"], []],
	[7, "C_Van_01_transport_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_green_camo_CO.paa"], []],
	[8, "C_Van_01_transport_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_blue_camo_CO.paa"], []],

// Ifrit
	[0, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Hex", ["\A3\soft_f\MRAP_02\data\mrap_02_ext_01_co.paa", "\A3\soft_f\MRAP_02\data\mrap_02_ext_02_co.paa"], []],
	[1, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 16, [], "Assimov", ["images\mrap_02_assimov_01.jpg", "images\mrap_02_assimov_02.jpg"], []],
	[2, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 17, [], "Wartorn", ["images\mrap_02_wartorn_01.jpg", "images\mrap_02_wartorn_02.jpg"], []],
	[3, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 18, [], "Pirate", ["images\mrap_02_pirate_01.jpg", "images\mrap_02_pirate_02.jpg"], []],
	[4, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 27, [], "Molten", ["images\lc3_molten.jpg", "#(argb,8,8,3)color(0.05,0.05,0.05,1)"], []],
	[5, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 20, [], "Green", ["#(rgb,8,8,3)color(0.05,1,0,0.22,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[6, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 21, [], "Orange", ["#(rgb,8,8,3)color(1,0.5,0.1,0.3)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[7, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 22, [], "Red", ["#(rgb,8,8,3)color(1,0.0,0.0,0.12,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[8, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 23, [], "Violet", ["#(rgb,8,8,3)color(0.5,0.35,0.9,0.1,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[9, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 24, [], "White", ["#(rgb,8,8,3)color(1,1,1,0.4,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[10, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 25, [], "Yellow", ["#(rgb,8,8,3)color(1,1,0,0.3,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[11, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 19, [], "Blue", ["#(rgb,8,8,3)color(0,0.3,1,0.2)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	// [12, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 20191, [], "Psychedelic", ["images\mrap_02_psych1.jpg", "images\mrap_02_psych2.jpg"], []],
	[13, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 39, [], "Hyper Beast", ["images\lc4_hypefront.jpg", "images\lc4_hypeback.jpg"], []],
	//[14, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Deep Sea - Premium", "images\subscribe_ifrit_1.jpg", "images\subscribe_ifrit_2.jpg"],
	[15, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 48, [], "Water Elemental", ["images\lc5_elefront.jpg", "images\lc5_eleback.jpg"], []],
	[16, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[17, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[18, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 5, -1, [], "Green Hex", ["a3\soft_f_exp\mrap_02\data\mrap_02_ext_01_ghex_co.paa", "a3\soft_f_exp\mrap_02\data\mrap_02_ext_02_ghex_co.paa", "a3\data_f_exp\vehicles\turret_ghex_co.paa"], []],
	[19, "O_MRAP_02_F", ["cop"], "", 2, 0, 0, 0, -1, [], "Police", ["images\apd_ifrit_body.jpg", "images\apd_ifrit_back.jpg"], []],
	[20, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 73, [], "Frontside Misty", ["images\ifrit_frontsidemisty.jpg", "images\ifrit_frontsidemisty2.jpg"], []],
	[21, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 79, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[22, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 80, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[23, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 81, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[24, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 89, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[25, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 90, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[26, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 91, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	//[27, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Rock'd - Premium", "images\Rockd1.jpg", "images\Rockd2.jpg"],
	//[27, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Blodfest - Premium", "images\ifrit_blodfest_1.jpg", "images\ifrit_blodfest_2.jpg"],
	[28, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _hasCarnage, "Carnage", ["images\domination\ifrit_carnage_1.jpg", "images\domination\ifrit_carnage_2.jpg"], ["", "images\rvmat\Red_Pearlecent.rvmat"]],
	[29, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _wonDomAndIsSub, "RAW", ["images\domination\ifrit_raw_1.jpg", "images\domination\ifrit_raw_2.jpg"], []],
	[30, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _wonLastDomination, "Battleye", ["images\domination\ifrit_battleye_1.jpg", "images\domination\ifrit_battleye_2.jpg"], []],
	[31, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _won3DomsAndIsSub, "Backwoods", ["images\domination\ifrit_backwood_1.jpg", "images\domination\ifrit_backwood_2.jpg"], []],
	[32, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 1509, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[33, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 1510, [], "Tarmac", ["a3\roads_f\roads_ae\data\surf_roadtarmac_main_road_ca.paa", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], []],
	[34, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 1511, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], []],
	[35, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 1512, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], []],
	[36, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 1513, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], []],
	[37, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 1514, [], "Salty", ["a3\map_data\gdt_dead_co.paa", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], []],
	[38, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 100, [], "ETA", ["images\craterewards\blasphemy\eta1_ifrit.jpg", "images\craterewards\blasphemy\eta2_ifrit.jpg"], []],
	[39, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 103, [], "Raven", ["images\craterewards\blasphemy\raven1_ifrit.jpg", "images\craterewards\blasphemy\raven2_ifrit.jpg"], []],
	[40, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 1570, [], "Hound", ["images\MASkins\Hound1.jpg", "images\MASkins\Hound2.jpg"], []],
	[41, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Asylum +" , ["images\asylumplusifrit.jpg", "images\asylumplusifritback.jpg"], []],
	[42, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 117, [], "Retro", ["images\craterewards\retribution\retroifrit_1.jpg", "images\craterewards\retribution\retroifrit_2.jpg"], []],
	[43, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 122, [], "Keyboard Warrior", ["images\craterewards\retribution\keyboardwarrior_1.jpg", "images\craterewards\retribution\keyboardwarrior_2.jpg"], []],
	[44, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 128, [], "Toxic", ["images\craterewards\takeover\toxic_ifrit_1.jpg", "images\craterewards\takeover\toxic_ifrit_2.jpg"], []],
	[45, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 129, [], "Black Ice", ["images\craterewards\takeover\blkice_ifrit_1.jpg", "images\craterewards\takeover\blkice_ifrit_2.jpg"], []],
	[46, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 131, [], "Off-White", ["images\craterewards\takeover\ow_ifrit_1.jpg", "images\craterewards\takeover\ow_ifrit_2.jpg"], []],
	[47, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Retrowave - Premium", ["images\asyplus\ifrit_retrowave_1.jpg", "images\asyplus\ifrit_retrowave_2.jpg"], []],
	[48, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Nuclear Meltdown - Premium", ["images\asyplus\ifrit_nuclearmeltdown_1.jpg", "images\asyplus\ifrit_nuclearmeltdown_2.jpg"], []],
	[50, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 147, [], "Muerte", ["images\craterewards\vengeance\Muerte_1.jpg", "images\craterewards\vengeance\Muerte_2.jpg"], []],
	[51, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 160, [], "Ifrit Cyber", ["images\craterewards\futuristic\CyberIfrit0.jpg", "images\craterewards\futuristic\CyberIfritWheels.jpg"], []],


	[52, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 165, [], "Dark Brandon", ["images\craterewards\deepstate\DarkBrandon1.jpg", "images\craterewards\deepstate\DarkBrandon2.jpg"], []],
	[53, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 166, [], "Make Asylum Great Again", ["images\craterewards\deepstate\TrumpIfrit1.jpg", "images\craterewards\deepstate\TrumpIfrit2.jpg"], []],
	[54, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, 167, [], "-100 Social Credit", ["images\craterewards\deepstate\ChinaIfrit1.jpg", "images\craterewards\deepstate\ChinaIfrit2.jpg"], []],

	// ASY+
	// SPRING
	//[49, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Water Colours - Premium", "images\asyplus\ifrit_watercolours_1.jpg", "images\asyplus\ifrit_watercolours_2.jpg"],
	// SUMMER
	//[49, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Thor - Premium", "images\asyplus\ifrit_thor_1.jpg", "images\asyplus\ifrit_thor_2.jpg", "images\asyplus\ifrit_thor.rvmat"],
	// HALLOWEEN
	//[49, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Vampire Slayer - Premium", "images\asyplus\halloween\ifrit_vampire_1.jpg", "images\asyplus\halloween\ifrit_vampire_2.jpg"],
	// WINTER
	//[49, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Jolly - Premium", "images\asyplus\winter\ifrit_jolly_1.jpg", "images\asyplus\winter\ifrit_jolly_2.jpg"],
	//24 Spring
	//[49, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Shattered - Premium", ["images\asyplus\Shattered_0.jpg", "images\asyplus\Shattered_1.jpg"], []],
	[49, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Jaws - Premium", ["images\asyplus\jaws0.jpg", "images\asyplus\jaws1.jpg"], []],

// Hunter
	[0, "B_MRAP_01_F", ["cop"], "", 2, 0, 0, 0, -1, [], "Police", ["images\police_hunter_base.jpg", "images\police_hunter_add.jpg"], []],
	[1, "B_MRAP_01_F", ["fed"], "", 0, 0, 0, 0, -1, [], "Black", ["#(argb,8,8,3)color(0.05,0.05,0.05,1)"], []],
	[2, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Skiptracer", ["images\civilian_hunter_base.jpg", "images\civilian_hunter_adds.jpg"], []],
	[3, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 26, [], "Prime", ["images\lc3_primefront.jpg", "images\lc3_primerear.jpg"], []],
	[4, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 20192, [], "Scum", ["images\hunter_scum1.jpg", "images\hunter_scum2.jpg"], []],
	[5, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[6, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[7, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Olive", ["a3\soft_f_exp\mrap_01\data\mrap_01_base_olive_co.paa", "a3\soft_f_exp\mrap_01\data\mrap_01_adds_olive_co.paa", "a3\data_f_exp\vehicles\turret_olive_co.paa"], []],
	[8, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 74, [], "Molten", ["images\hunter_molten.jpg", "images\hunter_molten2.jpg"], []],
	[9, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 1000, [], "Deep Dive", ["images\discord_hunter_1.jpg", "images\discord_hunter_2.jpg"], []],
	[10, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[11, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[12, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[13, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[14, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[15, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[16, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 1515, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[17, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 1516, [], "Tarmac", ["a3\roads_f\roads_ae\data\surf_roadtarmac_main_road_ca.paa", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], []],
	[18, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 1517, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa"], []],
	[19, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 1518, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa"], []],
	[20, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 1519, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], []],
	[21, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 1520, [], "Salty", ["a3\map_data\gdt_dead_co.paa", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], []],
	[22, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 1521, [], "Asphalt", ["a3\roads_f\roads_ae\data\surf_roadtarmac_highway_ca.paa"], []],
	[23, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 1522, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa"], []],
	[24, "B_MRAP_01_F", ["med"], "", 0, 3, 0, 0, -1, [], "Fire\EMT", ["images\med_hunter.jpg"], []],
	[26, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 0, 146, [], "Banana", ["images\craterewards\vengeance\Banana_1.jpg", "images\craterewards\vengeance\Banana_2.jpg"], []],
	[27, "B_MRAP_01_F", ["cop"], "", 0, 0, 0, 0, 159, [], "Futuristic sherrif", ["images\craterewards\futuristic\hunter0.jpg", "images\craterewards\futuristic\hunter1.jpg"], []],

	// ASY+
	// SPRING
	//[25, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 999, -1, _subscriber, "Dragon - Premium", "images\asyplus\hunter_dragon_1.jpg", "images\asyplus\hunter_dragon_2.jpg"],
	// SUMMER
	//[25, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 999, -1, _subscriber, "Tiki God - Premium", "images\asyplus\hunter_tikigod_1.jpg", "images\asyplus\hunter_tikigod_2.jpg"],
	// HALLOWEEN
	//[25, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 999, -1, _subscriber, "Demon Hunter - Premium", "images\asyplus\halloween\hunter_demon_1.jpg", "images\asyplus\halloween\hunter_demon_2.jpg"],
	// WINTER
	//[25, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 999, -1, _subscriber, "Actic - Premium", "images\asyplus\winter\hunter_actic_1.jpg", "images\asyplus\winter\hunter_actic_2.jpg"],
	// 24 Spring
	//[25, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 999, -1, _subscriber, "Trippy - Premium", ["images\asyplus\Trippy_0.jpg", "images\asyplus\Trippy_1.jpg"], []],
	[25, "B_MRAP_01_F", ["civ"], "", 0, 0, 0, 999, -1, _subscriber, "Beach - Premium", ["images\asyplus\beach.jpg", "images\asyplus\beach1.jpg"], []],

// Strider
	[0, "I_MRAP_03_F", ["cop"], "", 0, 0, 0, 0, -1, [], "SWAT", ["images\mrap_03_police_co.jpg"], []],
	[1, "I_MRAP_03_F", ["fed"], "", 0, 0, 0, 0, -1, [], "Black", ["#(argb,8,8,3)color(0.05,0.05,0.05,1)"], []],
	[2, "I_MRAP_03_F", ["med"], "", 0, 2, 0, 0, -1, [], "Fire\EMT", ["images\med_strider.jpg"], []],
	[3, "I_MRAP_03_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Default", ["a3\soft_f_beta\mrap_03\data\mrap_03_ext_indp_co.paa", "a3\data_f\vehicles\turret_indp_co.paa"], []],
	[4, "I_MRAP_03_F", ["reb"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat", "images\rvmat\gold_enviro.rvmat"]],
	[5, "I_MRAP_03_F", ["reb"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat", "\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[6, "I_MRAP_03_F", ["reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[7, "I_MRAP_03_F", ["reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[8, "I_MRAP_03_F", ["reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[9, "I_MRAP_03_F", ["reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[10, "I_MRAP_03_F", ["reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[11, "I_MRAP_03_F", ["reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],

// Gorgon
	[0, "I_APC_Wheeled_03_cannon_F", ["cop"], "", 0, 0, 0, 0, -1, [], "APD", ["#(argb,8,8,3)color(0,0,0,1)", "#(argb,8,8,3)color(0,0,0,1)", "#(argb,8,8,3)color(0,0,0,1)"], []],

// 	Truck Boxer
	[0, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["\a3\soft_f_gamma\Van_01\Data\Van_01_ext_co.paa"], []],
	[1, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Red", ["\a3\soft_f_gamma\Van_01\Data\van_01_ext_red_co.paa"], []],
	[2, "C_Van_01_box_F", ["civ"], "civ_special", 0, 0, 0, 0, -1, [], "RV", ["images\Van_01_ext_crank.jpg", "images\Van_01_adds_crank.jpg"], []],
	[3, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, 46, [], "Altis Ice Cream", ["images\lc5_aic_1.jpg", "images\lc5_aic_2.jpg"], []],
	[4, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_pink_camo_CO.paa"], []],
	[5, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_purple_camo_CO.paa"], []],
	[6, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_red_camo_CO.paa"], []],
	[7, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_orange_camo_CO.paa"], []],
	[8, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_green_camo_CO.paa"], []],
	[9, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_blue_camo_CO.paa"], []],
	[10, "C_Van_01_box_F", ["civ"], "", 0, 0, 0, 0, 144, [], "Bier", ["images\craterewards\vengeance\Bier_1.jpg", "images\craterewards\vengeance\Bier_2.jpg"], []],

// Fuel Truck
	[0, "C_Van_01_fuel_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Lil Pumper", ["\a3\soft_f_gamma\Van_01\Data\van_01_ext_black_co.paa", "images\fuel_boxtruck.jpg"], []],
	[1, "C_Van_01_fuel_F", ["civ"], "civ_special", 0, 0, 0, 0, -1, [], "Mobile Distillery", ["images\moonshinefront.jpg", "images\moonshineback.jpg"], []],

// Van (Cargo)
	[0, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Orange", ["\a3\soft_f_orange\van_02\data\van_body_CO.paa"], []],
	[1, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Deranged Candy Man", ["images\van_02_blood.jpg"], []],
	[2, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 4, -1, [], "A-Team", ["images\van_02_ateam.jpg"], []],
	[3, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 5, -1, [], "News Van", ["images\van_02_news.jpg"], []],
	[4, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Mystery Machine", ["images\van_02_mystery.jpg"], []],
	[5, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 8, -1, [], "Rebel Camo (Donor 8)", ["\a3\soft_f_orange\van_02\data\van_body_fia_02_co.paa","\a3\soft_f_orange\van_02\data\van_wheel_co.paa","\a3\soft_f_orange\van_02\data\van_glass_utility_ca.paa","\a3\soft_f_orange\van_02\data\van_body_fia_02_co.paa"], []],
	[6, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Rebel Camo (Donor 9)", ["\a3\soft_f_orange\van_02\data\van_body_fia_01_co.paa","\a3\soft_f_orange\van_02\data\van_wheel_co.paa","\a3\soft_f_orange\van_02\data\van_glass_utility_ca.paa","\a3\soft_f_orange\van_02\data\van_body_fia_01_co.paa"], []],
	[7, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[8, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[9, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[10, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[11, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[12, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[13, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[14, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],
	[15, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 1523, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[16, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 1524, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa"], []],
	[17, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 1525, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa"], []],
	[18, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 1526, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa"], []],
	[19, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 1527, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa"], []],
	[20, "C_Van_02_vehicle_F", ["civ"], "", 0, 0, 0, 0, 1528, [], "Salty", ["a3\map_data\gdt_dead_co.paa"], []],

// Van Transport
	[0, "C_Van_02_transport_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Paddy Wagon", ["images\van_02_police.jpg"], []],
	[1, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 6, -1, [], "Short Bus", ["images\van_02_school.jpg"], []],
	[2, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Rusted Van", ["images\van_02_rusty.jpg"], []],
	[3, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["\a3\soft_f_orange\van_02\data\van_body_white_CO.paa"], []],
	[4, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Rebel Camo", ["\a3\soft_f_orange\van_02\data\van_body_fia_03_co.paa","\a3\soft_f_orange\van_02\data\van_wheel_transport_co.paa","\a3\soft_f_orange\van_02\data\van_glass_transport_ca.paa","\a3\soft_f_orange\van_02\data\van_body_fia_03_co.paa"], []],
	[5, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[6, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[7, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[8, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[9, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[10, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[11, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[12, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],
	[13, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 1523, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[14, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 1525, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa"], []],
	[15, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 1526, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa"], []],
	[16, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 1527, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa"], []],
	[17, "C_Van_02_transport_F", ["civ"], "", 0, 0, 0, 0, 1528, [], "Salty", ["a3\map_data\gdt_dead_co.paa"], []],

// Zamak Transport
	[0, "I_Truck_02_transport_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Orange", ["\A3\Soft_F_Beta\Truck_02\Data\truck_02_kab_co.paa", "\A3\Soft_F_Beta\Truck_02\data\truck_02_kuz_co.paa"], []],
	[1, "I_Truck_02_transport_F", ["fed"], "", 0, 0, 0, 0, -1, [], "Black", ["#(argb,8,8,3)color(0.05,0.05,0.05,1)"], []],

// Tempest (Device)
	[0, "O_Truck_03_device_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Hex", ["a3\soft_f_epc\truck_03\data\truck_03_ext01_co.paa","a3\soft_f_epc\truck_03\data\truck_03_ext02_co.paa","a3\soft_f_epc\truck_03\data\truck_03_cargo_co.paa","a3\structures_f_epc\items\electronics\data\the_device_02_co.paa","a3\structures_f_epc\items\electronics\data\the_device_03_co.paa"], []],
	[1, "O_Truck_03_device_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat", "", "images\rvmat\gold_enviro.rvmat", "images\rvmat\gold_enviro.rvmat"]],
	[2, "O_Truck_03_device_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat", "", "\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat", "\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[3, "O_Truck_03_device_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_pink_camo_CO.paa", "images\vehicle_pink_camo_CO.paa" ,"images\vehicle_pink_camo_CO.paa"], []],
	[4, "O_Truck_03_device_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_purple_camo_CO.paa", "images\vehicle_purple_camo_CO.paa", "images\vehicle_purple_camo_CO.paa"], []],
	[5, "O_Truck_03_device_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_red_camo_CO.paa", "images\vehicle_red_camo_CO.paa", "images\vehicle_red_camo_CO.paa"], []],
	[6, "O_Truck_03_device_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_orange_camo_CO.paa", "images\vehicle_orange_camo_CO.paa", "images\vehicle_orange_camo_CO.paa"], []],
	[7, "O_Truck_03_device_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_green_camo_CO.paa", "images\vehicle_green_camo_CO.paa", "images\vehicle_green_camo_CO.paa"], []],
	[8, "O_Truck_03_device_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_blue_camo_CO.paa", "images\vehicle_blue_camo_CO.paa", "images\vehicle_blue_camo_CO.paa"], []],

// Tempest Fuel
	[0, "O_Truck_03_fuel_F", ["med"], "", 0, 2, 0, 0, -1, [], "Fire\EMT", ["images\med_tempest_cab.jpg", "images\med_tempest_bottom.jpg", "images\med_tempest_fuel.jpg"], []],

// Tempest Medical
	[0, "O_Truck_03_medical_F", ["med"], "", 0, 2, 0, 0, -1, [], "Fire\EMT", ["images\med_tempest_cab.jpg", "images\med_tempest_bottom.jpg", "images\med_tempest_rails.jpg", "images\med_tempest_medical.jpg"], []],

// Zamak Fuel
	[0, "C_Truck_02_fuel_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Pressure Pumper", ["#(argb,8,8,3)color(0.05,0.05,0.05,1)", "images\fuel_zamak.jpg"], []],

// Zamak Transport (Covered)
	[0, "I_Truck_02_covered_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Orange", ["\A3\Soft_F_Beta\Truck_02\Data\truck_02_kab_co.paa", "\A3\Soft_F_Beta\Truck_02\data\truck_02_kuz_co.paa"], []],
	[1, "I_Truck_02_covered_F", ["fed"], "", 0, 0, 0, 0, -1, [], "Black", ["#(argb,8,8,3)color(0.05,0.05,0.05,1)"], []],
	[2, "I_Truck_02_covered_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Hex", ["a3\soft_f_beta\truck_02\data\truck_02_kab_opfor_co.paa", "a3\soft_f_beta\truck_02\data\truck_02_kuz_opfor_co.paa", "a3\soft_f_beta\truck_02\data\truck_02_int_co.paa"], []],
	[3, "I_Truck_02_covered_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Independent", ["a3\soft_f_beta\truck_02\data\truck_02_kab_indp_co.paa", "a3\soft_f_beta\truck_02\data\truck_02_kuz_indp_co.paa", "a3\soft_f_beta\truck_02\data\truck_02_int_co.paa"], []],
	[4, "I_Truck_02_covered_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Jungle", ["a3\soft_f_enoch\truck_02\data\truck_02_kab_eaf_co.paa", "a3\soft_f_enoch\truck_02\data\truck_02_kuz_eaf_co.paa", "a3\soft_f_enoch\truck_02\data\truck_02_int_eaf_co.paa", "a3\soft_f_enoch\truck_02\data\truck_02_chassis_eaf_co.paa"], []],

// HEMTT Box
	[0, "B_Truck_01_box_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Default", ["a3\soft_f_beta\truck_01\data\truck_01_ext_01_co.paa", "a3\soft_f_beta\truck_01\data\truck_01_ext_02_co.paa", "a3\soft_f_gamma\truck_01\data\truck_01_ammo_co.paa"], []],
	[1, "B_Truck_01_box_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Olive", ["a3\soft_f_exp\truck_01\data\truck_01_ext_01_olive_co.paa", "a3\soft_f_exp\truck_01\data\truck_01_ext_02_olive_co.paa", "a3\soft_f_exp\truck_01\data\truck_01_ammo_olive_co.paa", "a3\structures_f\data\metal\containers\containers_02_set_co.paa"], []],
	[2, "B_Truck_01_box_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_pink_camo_CO.paa", "images\vehicle_pink_camo_CO.paa" ,"images\vehicle_pink_camo_CO.paa"], []],
	[3, "B_Truck_01_box_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_purple_camo_CO.paa", "images\vehicle_purple_camo_CO.paa", "images\vehicle_purple_camo_CO.paa"], []],
	[4, "B_Truck_01_box_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_red_camo_CO.paa", "images\vehicle_red_camo_CO.paa", "images\vehicle_red_camo_CO.paa"], []],
	[5, "B_Truck_01_box_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_orange_camo_CO.paa", "images\vehicle_orange_camo_CO.paa", "images\vehicle_orange_camo_CO.paa"], []],
	[6, "B_Truck_01_box_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_green_camo_CO.paa", "images\vehicle_green_camo_CO.paa", "images\vehicle_green_camo_CO.paa"], []],
	[7, "B_Truck_01_box_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "images\vehicle_blue_camo_CO.paa", "images\vehicle_blue_camo_CO.paa", "images\vehicle_blue_camo_CO.paa"], []],

// HEMTT Transport
	[0, "B_Truck_01_transport_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Default", ["a3\soft_f_beta\truck_01\data\truck_01_ext_01_co.paa","a3\soft_f_beta\truck_01\data\truck_01_ext_02_co.paa","a3\soft_f_beta\truck_01\data\truck_01_cargo_co.paa"], []],
	[1, "B_Truck_01_transport_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Olive", ["a3\soft_f_exp\truck_01\data\truck_01_ext_01_olive_co.paa", "a3\soft_f_exp\truck_01\data\truck_01_ext_02_olive_co.paa", "a3\soft_f_exp\truck_01\data\truck_01_cargo_olive_co.paa"], []],

// Qilin
	[0, "O_T_LSV_02_unarmed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Arid", ["\a3\soft_f_exp\lsv_02\data\csat_lsv_01_arid_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_02_arid_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_03_arid_co.paa"], []],
	[1, "O_T_LSV_02_unarmed_F", ["reb"], "", 0, 0, 0, 2, -1, [], "Green Hex", ["\a3\soft_f_exp\lsv_02\data\csat_lsv_01_ghex_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_02_ghex_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_03_ghex_co.paa"], []],
	[2, "O_T_LSV_02_unarmed_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Black", ["\a3\soft_f_exp\lsv_02\data\csat_lsv_01_black_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_02_black_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_03_black_co.paa"], []],
	//[3, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Altis Armour - Premium", "images\subscribe_qilin_1.jpg", "images\subscribe_qilin_2.jpg", "images\subscribe_qilin_3.jpg"],
	[4, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[5, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[6, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[7, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[8, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[9, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[10, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[11, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	//[12, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Pumpkin - Premium", "images\qilin_pumpkin.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"],
	[13, "O_T_LSV_02_unarmed_F", ["cop"], "", 0, 0, 0, 0, -1, [], "APD", ["\a3\soft_f_exp\lsv_02\data\csat_lsv_01_black_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_02_black_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_03_black_co.paa"], []],
	[14, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1529, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[15, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1530, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[16, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1531, [], "Tarmac", ["a3\roads_f\roads_ae\data\surf_roadtarmac_main_road_ca.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[17, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1532, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[18, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1533, [], "Salty", ["a3\map_data\gdt_dead_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[19, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1534, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[20, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1535, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[21, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Electric - Premium", ["images\asyplus\qilin_electric_1.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[22, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Scuba - Premium", ["images\asyplus\qilin_scuba_1.jpg", "images\asyplus\qilin_scuba_2.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[24, "O_T_LSV_02_unarmed_F", ["med"], "", 0, 3, 0, 0, -1, [], "Fire/EMT", ["images\afd_qilin.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[25, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 158, [], "Gold Tron", ["images\craterewards\futuristic\qilin_goldtron_1.jpg", "images\craterewards\futuristic\qilin_goldtron_2.jpg"], ["images\craterewards\futuristic\qilin_goldtron.rvmat"]],

	// ASY+
	// SPRING
	//[23, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Tiger - Premium", "images\asyplus\qilin_tiger_1.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"],
	// SUMMER
	//[23, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Golden Tron - Premium", "images\asyplus\qilin_goldtron_1.jpg","images\asyplus\qilin_goldtron_2.jpg","images\asyplus\qilin_goldtron.rvmat"],
	// HALLOWEEN
	//[23, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Sticky - Premium", "images\asyplus\halloween\qilin_sticky_1.jpg", "images\asyplus\halloween\qilin_sticky_2.jpg"],
	// WINTER
//[23, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "TENGOKU - Premium", ["images\asyplus\TENGOKU.jpg"], []],
	[23, "O_T_LSV_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Rapido - Premium", ["images\asyplus\rapido.jpg"], []],


// Prowler
	[0, "B_T_LSV_01_unarmed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Dazzle", ["\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_01_dazzle_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_02_olive_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_03_olive_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_Adds_olive_CO.paa"], []],
	[1, "B_T_LSV_01_unarmed_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Sand", ["\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_01_sand_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_02_sand_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_03_sand_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_Adds_sand_CO.paa"], []],
	[2, "B_T_LSV_01_unarmed_F", ["reb"], "", 0, 0, 0, 3, -1, [], "Black", ["\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_01_black_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_02_black_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_03_black_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_Adds_black_CO.paa"], []],
	[3, "B_T_LSV_01_unarmed_F", ["civ"], "", 0, 0, 0, 1, -1, [], "Olive", ["\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_01_olive_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_02_olive_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_03_olive_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_Adds_olive_CO.paa"], []],
	[4, "B_T_LSV_01_unarmed_F", ["cop"], "", 0, 0, 0, 0, -1, [], "APD Prowler", ["images\police_prowler.jpg", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_02_black_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_03_black_CO.paa", "\A3\Soft_F_Exp\LSV_01\Data\NATO_LSV_Adds_black_CO.paa"], []],
	[5, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[6, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[7, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[8, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[9, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[10, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[11, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1536, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[12, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1537, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[13, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1538, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[14, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1539, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[15, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1540, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[16, "B_T_LSV_01_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1541, [], "Salty", ["a3\map_data\gdt_dead_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],

// MB 4WD (LMG)
	[0, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 1, -1, [], "Orange", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_orange_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_orange_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_orange_co.paa"], []],
	[1, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 4, -1, [], "Red", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_red_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_red_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_red_co.paa"], []],
	[2, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 3, -1, [], "Blue", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_blue_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_blue_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_black_co.paa"], []],
	[3, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 2, -1, [], "Green", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_green_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_green_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_green_co.paa"], []],
	[4, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 1, -1, [], "Olive", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_olive_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_olive_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_olive_co.paa"], []],
	[5, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Brown", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_brown_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_brown_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_brown_co.paa"], []],
	[6, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 7, -1, [], "Black", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_black_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_black_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_black_co.paa"], []],
	[7, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 0, -1, [], "White", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_white_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_white_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_white_co.paa"], []],
	[8, "I_C_Offroad_02_LMG_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police", ["images\police_jeep.jpg", "images\police_jeep.jpg", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_brown_co.paa"], []],
	[9, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[10, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[11, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[12, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[13, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[14, "I_C_Offroad_02_LMG_F", ["reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[15, "I_C_Offroad_02_LMG_F", ["cop"], "", 2, 0, 0, 0, -1, [], "Police", ["images\police_jeep.jpg", "images\police_jeep.jpg", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_brown_co.paa"], []],


// Qilin (Minigun)
	[0, "O_LSV_02_armed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Arid", ["\a3\soft_f_exp\lsv_02\data\csat_lsv_01_arid_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_02_arid_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_03_arid_co.paa"], []],
	[1, "O_LSV_02_armed_F", ["reb"], "", 0, 0, 0, 2, -1, [], "Green Hex", ["\a3\soft_f_exp\lsv_02\data\csat_lsv_01_ghex_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_02_ghex_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_03_ghex_co.paa"], []],
	[2, "O_LSV_02_armed_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Black", ["\a3\soft_f_exp\lsv_02\data\csat_lsv_01_black_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_02_black_co.paa", "\a3\soft_f_exp\lsv_02\data\csat_lsv_03_black_co.paa"], []],
	//[3, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Altis Armour - Premium", "images\subscribe_qilin_1.jpg", "images\subscribe_qilin_2.jpg", "images\subscribe_qilin_3.jpg"],
	[4, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[5, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[6, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[7, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[8, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[9, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[10, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[11, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	//[12, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Pumpkin - Premium", "images\qilin_pumpkin.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"],
	[13, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1529, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no", "#(rgb,8,8,3)color(0.075,0.075,0.075,1),no"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[14, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1530, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[15, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1531, [], "Tarmac", ["a3\roads_f\roads_ae\data\surf_roadtarmac_main_road_ca.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[16, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1532, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[17, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1533, [], "Salty", ["a3\map_data\gdt_dead_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[18, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1534, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[19, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1535, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[20, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Electric - Premium", ["images\asyplus\qilin_electric_1.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[21, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Scuba - Premium", ["images\asyplus\qilin_scuba_1.jpg", "images\asyplus\qilin_scuba_2.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	// ASY+
	// SPRING
	//[22, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Tiger - Premium", "images\asyplus\qilin_tiger_1.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"],
	// SUMMER
	//[22, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Golden Tron - Premium", "images\asyplus\qilin_goldtron_1.jpg","images\asyplus\qilin_goldtron_2.jpg","images\asyplus\qilin_goldtron.rvmat"],
	// HALLOWEEN
	//[22, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Sticky - Premium", "images\asyplus\halloween\qilin_sticky_1.jpg", "images\asyplus\halloween\qilin_sticky_2.jpg"],
	// WINTER
	//[22, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber,"TENGOKU - Premium", ["images\asyplus\TENGOKU.jpg"], []],
	[22, "O_LSV_02_armed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Rapido - Premium", ["images\asyplus\rapido.jpg"], []],

// MB 4WD
	[0, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 1, -1, [], "Orange", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_orange_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_orange_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_orange_co.paa"], []],
	[1, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Red", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_red_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_red_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_red_co.paa"], []],
	[2, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Blue", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_blue_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_blue_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_black_co.paa"], []],
	[3, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Green", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_green_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_green_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_green_co.paa"], []],
	[4, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 1, -1, [], "Olive", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_olive_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_olive_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_olive_co.paa"], []],
	[5, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Brown", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_brown_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_brown_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_brown_co.paa"], []],
	[6, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Black", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_black_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_black_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_black_co.paa"], []],
	[7, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["\a3\soft_f_exp\offroad_02\data\offroad_02_ext_white_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_ext_white_co.paa", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_white_co.paa"], []],
	[8, "C_Offroad_02_unarmed_F", ["cop"], "", 2, 0, 0, 0, -1, [], "Police", ["images\police_jeep.jpg", "images\police_jeep.jpg", "\a3\soft_f_exp\offroad_02\data\offroad_02_int_brown_co.paa"], []],
	[9, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[10, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[11, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[12, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[13, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[14, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[15, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 1542, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[16, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 1543, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa"], []],
	[17, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 1544, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa"], []],
	[18, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 1545, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa"], []],
	[19, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 1546, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa"], []],
	[20, "C_Offroad_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 1547, [], "Salty", ["a3\map_data\gdt_dead_co.paa"], []],

// A-143 Buzzard
	[0, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Civilian Standard", ["images\jet_civ_01.jpg", "images\jet_civ_02.jpg"], []],
	[1, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "images\vehicle_pink_camo_CO.paa"], []],
	[2, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "images\vehicle_purple_camo_CO.paa"], []],
	[3, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "images\vehicle_red_camo_CO.paa"], []],
	[4, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "images\vehicle_orange_camo_CO.paa"], []],
	[5, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "images\vehicle_green_camo_CO.paa"], []],
	[6, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "images\vehicle_blue_camo_CO.paa"], []],
	[7, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 1561, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat", "a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[8, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 1562, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa", "a3\map_data\gdt_seabed_co.paa"], []],
	[9, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 1563, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa", "a3\map_data\gdt_desert_co.paa"], []],
	[10, "I_Plane_Fighter_03_CAS_F", ["civ"], "", 0, 0, 0, 0, 1564, [], "Salty", ["a3\map_data\gdt_dead_co.paa", "a3\map_data\gdt_dead_co.paa"], []],

// A-149 Gryphon
	[0, "I_Plane_Fighter_04_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["#(rgb,8,8,3)color(1,1,1,0.4,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[1, "I_Plane_Fighter_04_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat", "images\rvmat\gold_enviro.rvmat"]],
	[2, "I_Plane_Fighter_04_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat", "\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[3, "I_Plane_Fighter_04_F", ["civ"], "", 0, 0, 0, 0, 1565, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat", "a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[4, "I_Plane_Fighter_04_F", ["civ"], "", 0, 0, 0, 0, 1566, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa", "a3\map_data\gdt_seabed_co.paa"], []],
	[5, "I_Plane_Fighter_04_F", ["civ"], "", 0, 0, 0, 0, 1567, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa", "a3\map_data\gdt_desert_co.paa"], []],
	[6, "I_Plane_Fighter_04_F", ["civ"], "", 0, 0, 0, 0, 1568, [], "Salty", ["a3\map_data\gdt_dead_co.paa", "a3\map_data\gdt_dead_co.paa"], []],

// Caesar-BTT
	[0, "C_Plane_Civil_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Standard", ["A3\Air_F_Exp\Plane_Civil_01\Data\btt_ext_01_RedLine_co.paa", "A3\Air_F_Exp\Plane_Civil_01\Data\btt_ext_02_RedLine_co.paa"], []],
	[1, "C_Plane_Civil_01_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)", "#(argb,8,8,3)color(0,0.7,0.7,0.01)", "#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat", "\A3\data_f\chrome_enviro.rvmat", "\A3\data_f\chrome_enviro.rvmat"]],
	[2, "C_Plane_Civil_01_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat", "\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[3, "C_Plane_Civil_01_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat", "images\rvmat\gold_enviro.rvmat"]],

// Caesar-BTT Racing
	[0, "C_Plane_Civil_01_racing_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Standard", ["A3\Air_F_Exp\Plane_Civil_01\Data\btt_ext_01_RedLine_co.paa", "A3\Air_F_Exp\Plane_Civil_01\Data\btt_ext_02_RedLine_co.paa"], []],
	[1, "C_Plane_Civil_01_racing_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)", "#(argb,8,8,3)color(0,0.7,0.7,0.01)", "#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat", "\A3\data_f\chrome_enviro.rvmat", "\A3\data_f\chrome_enviro.rvmat"]],
	[2, "C_Plane_Civil_01_racing_F", ["civ"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat", "\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[3, "C_Plane_Civil_01_racing_F", ["civ"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat", "images\rvmat\gold_enviro.rvmat"]],

// M-900
	[0, "C_Heli_Light_01_civil_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Sheriff", ["images\heli_light_01_ext_police_co.jpg"], []],
	[1, "C_Heli_Light_01_civil_F", ["fed"], "", 0, 0, 0, 0, -1, [], "Black", ["images\heli_light_01_ext_police_co.jpg"], []],
	[2, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Civ Blue", ["\a3\air_f\Heli_Light_01\Data\heli_light_01_ext_blue_co.paa"], []],
	[3, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Civ Red", ["\a3\air_f\Heli_Light_01\Data\heli_light_01_ext_co.paa"], []],
	[4, "C_Heli_Light_01_civil_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Digi Green", ["\a3\air_f\Heli_Light_01\Data\heli_light_01_ext_indp_co.paa"], []],
	[5, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blueline", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_blueline_co.paa"], []],
	[6, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Elliptical", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_elliptical_co.paa"], []],
	[7, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Furious", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_furious_co.paa"], []],
	[8, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Jeans Blue", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_jeans_co.paa"], []],
	[9, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Speedy Redline", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_speedy_co.paa"], []],
	[10, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Sunset", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_sunset_co.paa"], []],
	[11, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Vrana", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_vrana_co.paa"], []],
	[12, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Waves Blue", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_wave_co.paa"], []],
	[13, "C_Heli_Light_01_civil_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Rebel Digital", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_digital_co.paa"], []],
	[14, "C_Heli_Light_01_civil_F", ["med"], "", 0, 2, 0, 0, -1, [], "Fire\EMT", ["images\med_heli_mh900.jpg"], []],
	[15, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat"]],
	[16, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Shadow", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_shadow_co.paa"], []],
	[17, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Graywatcher", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_graywatcher_co.paa"], []],
	[18, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Wasp", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_wasp_co.paa"], []],
	[19, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 5, -1, [], "News Chopper", ["images\heli_news.jpg"], []],
	[20, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Olive", ["A3\Air_F\Heli_Light_01\Data\Heli_Light_01_ext_Blufor_CO.paa"], []],
	[21, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Black", ["A3\Air_F\Heli_Light_01\Data\heli_light_01_ext_uni_mc.paa"], []],
	[22, "C_Heli_Light_01_civil_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Digital", ["A3\Air_F\Heli_Light_01\Data\Skins\heli_light_01_ext_digital_co.paa"], []],

// MH-9 Hummingbird
	[0, "B_Heli_Light_01_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Sheriff", ["images\heli_light_01_ext_police_co.jpg"], []],
	[1, "B_Heli_Light_01_F", ["fed"], "", 0, 0, 0, 0, -1, [], "Black", ["images\heli_light_01_ext_police_co.jpg"], []],
	[2, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Civ Blue", ["\a3\air_f\Heli_Light_01\Data\heli_light_01_ext_blue_co.paa"], []],
	[3, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Civ Red", ["\a3\air_f\Heli_Light_01\Data\heli_light_01_ext_co.paa"], []],
	[4, "B_Heli_Light_01_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Digi Green", ["\a3\air_f\Heli_Light_01\Data\heli_light_01_ext_indp_co.paa"], []],
	[5, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blueline", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_blueline_co.paa"], []],
	[6, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Elliptical", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_elliptical_co.paa"], []],
	[7, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Furious", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_furious_co.paa"], []],
	[8, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Jeans Blue", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_jeans_co.paa"], []],
	[9, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Speedy Redline", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_speedy_co.paa"], []],
	[10, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Sunset", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_sunset_co.paa"], []],
	[11, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Vrana", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_vrana_co.paa"], []],
	[12, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Waves Blue", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_wave_co.paa"], []],
	[13, "B_Heli_Light_01_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Rebel Digital", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_digital_co.paa"], []],
	[14, "B_Heli_Light_01_F", ["med"], "", 0, 2, 0, 0, -1, [], "Fire\EMT", ["images\med_heli_mh900.jpg"], []],
	[15, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat"]],
	[16, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Shadow", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_shadow_co.paa"], []],
	[17, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Graywatcher", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_graywatcher_co.paa"], []],
	[18, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Wasp", ["\a3\air_f\Heli_Light_01\Data\Skins\heli_light_01_ext_wasp_co.paa"], []],
	[19, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 5, -1, [], "News Chopper", ["images\heli_news.jpg"], []],
	[20, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[21, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[22, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Olive", ["A3\Air_F\Heli_Light_01\Data\Heli_Light_01_ext_Blufor_CO.paa"], []],
	[23, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Black", ["A3\Air_F\Heli_Light_01\Data\heli_light_01_ext_uni_mc.paa"], []],
	[24, "B_Heli_Light_01_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Digital", ["A3\Air_F\Heli_Light_01\Data\Skins\heli_light_01_ext_digital_co.paa"], []],
	[25, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[26, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[27, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[28, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[29, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[30, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],
	[31, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 1548, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[32, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 1549, [], "Bark", ["a3\plants_f\_bark\bark_PhoenixCanariensis_L2_co.paa"], []],
	[33, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 1550, [], "Salty", ["a3\map_data\gdt_dead_co.paa"], []],
	[34, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 1551, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa"], []],
	[35, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 1552, [], "Forest", ["a3\map_data\gdt_forest_pine_co.paa"], []],
	[36, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 1553, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa"], []],
	[37, "B_Heli_Light_01_F", ["civ", "reb"], "", 0, 0, 0, 0, 1554, [], "Tarmac", ["a3\roads_f\roads_ae\data\surf_roadtarmac_main_road_ca.paa"], []],

// WY-55 Hellcat
	[0, "I_Heli_light_03_unarmed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Rebel Green", ["\A3\air_f_epb\Heli_Light_03\data\heli_light_03_base_co.paa"], []],
	[1, "I_Heli_light_03_unarmed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Rebel Digital", ["\A3\air_f_epb\Heli_Light_03\data\heli_light_03_base_indp_co.paa"], []],
	[2, "I_Heli_light_03_unarmed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Blood Red", ["#(argb,8,8,3)color(0.8,0.05,0.05,0.03,no)"], []],
	[3, "I_Heli_light_03_unarmed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "White", ["#(rgb,8,8,3)color(1,1,1,0.22,adshq)"], []],
	[4, "I_Heli_light_03_unarmed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Sky Blue", ["#(argb,8,8,3)color(0,0.1,0.6,0.55,no)"], []],
	[5, "I_Heli_light_03_unarmed_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police", ["images\police_hellcat.jpg"], []],
	[6, "I_Heli_light_03_unarmed_F", ["med"], "", 0, 5, 0, 0, -1, [], "Fire\EMT", ["images\med_heli_hellcat.jpg"], []],
	[7, "I_Heli_light_03_unarmed_F", ["reb"], "", 0, 0, 0, 1, -1, [], "Jungle", ["a3\air_f_enoch\heli_light_03\data\heli_light_03_base_eaf_co.paa"], []],
	[8, "I_Heli_light_03_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[9, "I_Heli_light_03_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[10, "I_Heli_light_03_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[11, "I_Heli_light_03_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[12, "I_Heli_light_03_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[13, "I_Heli_light_03_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],

// WY-55 Hellcat Armed
	[0, "I_Heli_light_03_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Rebel Green", ["\A3\air_f_epb\Heli_Light_03\data\heli_light_03_base_co.paa"], []],
	[1, "I_Heli_light_03_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Rebel Digital", ["\A3\air_f_epb\Heli_Light_03\data\heli_light_03_base_indp_co.paa"], []],
	[2, "I_Heli_light_03_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Blood Red", ["#(argb,8,8,3)color(0.8,0.05,0.05,0.03,no)"], []],
	[3, "I_Heli_light_03_F", ["reb"], "", 0, 0, 0, 0, -1, [], "White", ["#(rgb,8,8,3)color(1,1,1,0.22,adshq)"], []],
	[4, "I_Heli_light_03_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Sky Blue", ["#(argb,8,8,3)color(0,0.1,0.6,0.55,no)"], []],
	[5, "I_Heli_light_03_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Police", ["images\police_hellcat.jpg"], []],
	[6, "I_Heli_light_03_F", ["med"], "", 0, 5, 0, 0, -1, [], "Fire\EMT", ["images\med_heli_hellcat.jpg"], []],
	[7, "I_Heli_light_03_F", ["reb"], "", 0, 0, 0, 1, -1, [], "Jungle", ["a3\air_f_enoch\heli_light_03\data\heli_light_03_base_eaf_co.paa"], []],
	[8, "I_Heli_light_03_F", ["civ", "reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[9, "I_Heli_light_03_F", ["civ", "reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[10, "I_Heli_light_03_F", ["civ", "reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[11, "I_Heli_light_03_F", ["civ", "reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[12, "I_Heli_light_03_F", ["civ", "reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[13, "I_Heli_light_03_F", ["civ", "reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],


// PO-30 Orca
	[0, "O_Heli_Light_02_unarmed_F", ["fed"], "", 0, 0, 0, 0, -1, [], "Black", ["\a3\air_f\Heli_Light_02\Data\heli_light_02_ext_co.paa"], []],
	[1, "O_Heli_Light_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White / Blue", ["\a3\air_f\Heli_Light_02\Data\heli_light_02_ext_civilian_co.paa"], []],
	[2, "O_Heli_Light_02_unarmed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Digi Green", ["\a3\air_f\Heli_Light_02\Data\heli_light_02_ext_indp_co.paa"], []],
	[3, "O_Heli_Light_02_unarmed_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Desert Digi", ["\a3\air_f\Heli_Light_02\Data\heli_light_02_ext_opfor_co.paa"], []],
	[4, "O_Heli_Light_02_unarmed_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Orca Orca", ["\a3\air_f_heli\heli_light_02\data\heli_light_02_ext_opfor_v2_co.paa"], []],
	[5, "O_Heli_Light_02_unarmed_F", ["reb"], "", 0, 0, 0, 0, 13, [], "Pirate", ["images\heli_light_02_ext_pirate.jpg"], []],
	[6, "O_Heli_Light_02_unarmed_F", ["cop"], "", 4, 0, 0, 0, -1, [], "APD Orca", ["images\heli_light_02_ext_police.jpg"], []],
	[7, "O_Heli_Light_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 30, [], "Coast Guard", ["images\lc3_orca_rescue.jpg"], []],
	[8, "O_Heli_Light_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 20193, [], "Brave", ["images\orca_brave.jpg"], []],
	[9, "O_Heli_Light_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 40, [], "Rediimov", ["images\lc4_orca_rediimov.jpg"], []],
	[10, "O_Heli_Light_02_unarmed_F", ["civ"], "", 0, 0, 0, 999, -1, _subscriber, "Retro - Premium", ["images\retroOrca.jpg"], []],
	[11, "O_Heli_Light_02_unarmed_F", ["civ"], "", 0, 0, 0, 0, 47, [], "Vandalized", ["images\lc5_vandal.jpg"], []],
	[12, "O_Heli_Light_02_unarmed_F", ["med"], "", 0, 4, 0, 0, -1, [], "AFD Orca", ["images\med_orca.jpg"], []],
	[13, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat"]],
	[14, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[15, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 72, [], "Toxic", ["images\orca_toxic.jpg"], []],
	[16, "O_Heli_Light_02_unarmed_F", ["med"], "", 0, 4, 0, 0, 30, [], "Coast Guard", ["images\lc3_orca_rescue.jpg"], []],
	[17, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[18, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[19, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[20, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[21, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[22, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],
	[23, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Neptune - Premium", ["images\orca_neptune.jpg"], []],
	[24, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1555, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[25, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1556, [], "Mossy", ["a3\map_data\gdt_seabed_co.paa"], []],
	[26, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1557, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa"], []],
	[27, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 102, [], "Frost", ["images\craterewards\blasphemy\frost_orca.jpg"], []],
	[28, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 101, [], "Worship", ["images\craterewards\blasphemy\worship_orca.jpg"], []],
	//[29, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Oscarred - Premium", "images\Oscarred.jpg"],
	[30, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 1571, [], "Oni", ["images\MASkins\Oni.jpg"], []],
	[31, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 116, [], "Molecule", ["images\craterewards\retribution\moleculeorca.jpg"], []],
	[32, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 126, [], "Graffiti", ["images\craterewards\takeover\graff_orca.jpg"], []],
	[33, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 130, [], "Hyper Beast", ["images\craterewards\takeover\hb_orca.jpg"], []],
	[34, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Off-White - Premium", ["images\asyplus\orca_off-white.jpg"], []],
	[36, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 151, [], "Murica'", ["images\craterewards\vengeance\Murica.jpg"], []],
	[37, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, 157, [], "Cyber", ["images\craterewards\futuristic\orca_cyber.jpg"], ["images\craterewards\futuristic\orca_cyber.rvmat"]],
	[38, "O_Heli_Light_02_unarmed_F", ["cop"], "", 4, 0, 0, 0, -1, [], "APD Sherrif Orca", ["images\sherrif\sherrifforca.jpg"], []],

	// ASY+
	// SPRING
	//[35, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "People Eater - Premium", "images\asyplus\orca_peopleeater.jpg"],
	// SUMMER
	//[35, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Cyber - Premium", "images\asyplus\orca_cyber.jpg","images\asyplus\orca_cyber.rvmat"],
	// HALLOWEEN
	//[35, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Hades - Premium", "images\asyplus\halloween\orca_hades.jpg"],
	// WINTER
	//[35, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "PurplePeopleEater - Premium", ["images\asyplus\PlusPeopleEater_Orca.jpg"], []],
	[35, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 999, -1, _subscriber, "Cyber - Premium", ["images\asyplus\cyberorca.jpg"], []],

// Mi-290 Taru
	[0, "O_Heli_Transport_04_F", ["reb"], "", 0, 0, 0, 0, -1, [], "Hex", ["a3\air_f_heli\heli_transport_04\data\heli_transport_04_base_01_co.paa", "a3\air_f_heli\heli_transport_04\data\heli_transport_04_base_02_co.paa"], []],
	[1, "O_Heli_Transport_04_F", ["reb"], "", 0, 0, 0, 999, -1, _subscriber, "Black - Premium", ["a3\air_f_heli\heli_transport_04\data\heli_transport_04_base_01_black_co.paa", "a3\air_f_heli\heli_transport_04\data\heli_transport_04_base_02_black_co.paa"], []],
	[2, "O_Heli_Transport_04_F", ["med"], "", 0, 4, 0, 0, -1, [], "Fire\EMT", ["images\med_heli_taruext1.jpg", "images\med_heli_taruext2.jpg"], []],

// Mi-290 Taru (Medical)
	[0, "O_Heli_Transport_04_medevac_F", ["med"], "", 0, 3, 0, 0, -1, [], "Fire\EMT", ["images\med_heli_taruext1.jpg", "images\med_heli_taruext2.jpg", "images\med_heli_taruext3.jpg", "images\med_heli_taruext4.jpg"], []],

// Mi-290 Taru (Bench)
	[0, "O_Heli_Transport_04_bench_F", ["med"], "", 0, 4, 0, 0, -1, [], "Fire\EMT", ["images\med_heli_taruext1.jpg", "images\med_heli_taruext2.jpg"], []],
	[1, "O_Heli_Transport_04_bench_F", ["cop"], "", 3, 0, 0, 0, -1, [], "APD", ["images\APD_Taru_A.jpg", "images\APD_Taru_B.jpg"], []],


// CH-49 Mohawk
	[0, "I_Heli_Transport_02_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Ion", ["\a3\air_f_beta\Heli_Transport_02\Data\Skins\heli_transport_02_1_ion_co.paa", "\a3\air_f_beta\Heli_Transport_02\Data\Skins\heli_transport_02_2_ion_co.paa", "\a3\air_f_beta\Heli_Transport_02\Data\Skins\heli_transport_02_3_ion_co.paa"], []],
	[1, "I_Heli_Transport_02_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Dahoman", ["\a3\air_f_beta\Heli_Transport_02\Data\Skins\heli_transport_02_1_dahoman_co.paa", "\a3\air_f_beta\Heli_Transport_02\Data\Skins\heli_transport_02_2_dahoman_co.paa", "\a3\air_f_beta\Heli_Transport_02\Data\Skins\heli_transport_02_3_dahoman_co.paa"], []],
	[2, "I_Heli_Transport_02_F", ["civ"], "", 0, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)", "#(argb,8,8,3)color(0,0.7,0.7,0.01)", "#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat", "\A3\data_f\chrome_enviro.rvmat", "\A3\data_f\chrome_enviro.rvmat"]],
	[3, "I_Heli_Transport_02_F", ["civ", "reb"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa", "images\vehicle_pink_camo_CO.paa", "images\vehicle_pink_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[4, "I_Heli_Transport_02_F", ["civ", "reb"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa", "images\vehicle_purple_camo_CO.paa", "images\vehicle_purple_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[5, "I_Heli_Transport_02_F", ["civ", "reb"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa", "images\vehicle_red_camo_CO.paa", "images\vehicle_red_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[6, "I_Heli_Transport_02_F", ["civ", "reb"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa", "images\vehicle_orange_camo_CO.paa", "images\vehicle_orange_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[7, "I_Heli_Transport_02_F", ["civ", "reb"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa", "images\vehicle_green_camo_CO.paa", "images\vehicle_green_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[8, "I_Heli_Transport_02_F", ["civ", "reb"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa", "images\vehicle_blue_camo_CO.paa", "images\vehicle_blue_camo_CO.paa", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],
	[9, "I_Heli_Transport_02_F", ["civ", "reb"], "", 0, 0, 0, 0, 1558, [], "Obsidian", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["a3\props_f_aow\civilian\gallery\data\base_sand.rvmat", "a3\props_f_aow\civilian\gallery\data\base_sand.rvmat", "a3\props_f_aow\civilian\gallery\data\base_sand.rvmat"]],
	[10, "I_Heli_Transport_02_F", ["civ", "reb"], "", 0, 0, 0, 0, 1559, [], "Desert Storm", ["a3\map_data\gdt_desert_co.paa", "a3\map_data\gdt_desert_co.paa", "a3\map_data\gdt_desert_co.paa"], []],

// CH-67 Huron (Unarmed)
	[0, "B_Heli_Transport_03_unarmed_F", ["cop"], "", 5, 0, 0, 0, -1, [], "Police", ["a3\air_f_heli\heli_transport_03\data\heli_transport_03_ext01_black_co.paa", "a3\air_f_heli\heli_transport_03\data\heli_transport_03_ext02_black_co.paa"], []],
	[1, "B_Heli_Transport_03_unarmed_F", ["cop"], "", 5, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)", "#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat", "\A3\data_f\chrome_enviro.rvmat"]],
	[2, "B_Heli_Transport_03_unarmed_F", ["cop"], "", 5, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat", "\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[3, "B_Heli_Transport_03_unarmed_F", ["cop"], "", 5, 0, 0, 10, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat", "images\rvmat\gold_enviro.rvmat"]],
	[4, "B_Heli_Transport_03_unarmed_F", ["civ","reb","cop"], "", 0, 0, 0, 0, -1, [], "White", ["#(rgb,8,8,3)color(1,1,1,0.22,adshq)","#(rgb,8,8,3)color(1,1,1,0.22,adshq)"], []],
	[5, "B_Heli_Transport_03_unarmed_F", ["civ","reb","cop"], "", 0, 0, 0, 0, -1, [], "Blood Red", ["#(argb,8,8,3)color(0.8,0.05,0.05,0.03,no)","#(argb,8,8,3)color(0.8,0.05,0.05,0.03,no)"], []],
	[6, "B_Heli_Transport_03_unarmed_F", ["civ","reb","cop"], "", 0, 0, 0, 0, -1, [], "Sky Blue", ["#(argb,8,8,3)color(0,0.1,0.6,0.55,no)", "#(argb,8,8,3)color(0,0.1,0.6,0.55,no)"], []],
	[8, "B_Heli_Transport_03_unarmed_F", ["cop"], "", 5, 0, 0, 0, -1, [], "Sherrif huron", ["images\sherrif\sherriffhuron0.jpg", "images\sherrif\sherriffhuron1.jpg"], []],

//Blackfoot

	[0, "B_Heli_Attack_01_F", ["cop"], "", 0, 0, 0, 0, -1, [], "Black", ["#(ai,64,64,1)Fresnel(0.3,3)"], []],

// Ghosthawk (unarmed)
	[0, "B_Heli_Transport_01_F", ["cop"], "", 6, 0, 0, 0, -1, [], "Police", ["\A3\Air_F_Beta\Heli_Transport_01\Data\Heli_Transport_01_ext01_CO.paa","\A3\Air_F_Beta\Heli_Transport_01\Data\Heli_Transport_01_ext02_CO.paa"], []],
	[1, "B_Heli_Transport_01_F", ["cop"], "", 6, 0, 0, 7, -1, [], "Chrome", ["#(argb,8,8,3)color(0,0.7,0.7,0.01)", "#(argb,8,8,3)color(0,0.7,0.7,0.01)"], ["\A3\data_f\chrome_enviro.rvmat", "\A3\data_f\chrome_enviro.rvmat"]],
	[2, "B_Heli_Transport_01_F", ["cop"], "", 6, 0, 0, 9, -1, [], "Iridescence", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat","\a3\characters_f_kart\civil\data\c_RacingHelmet_VisorEffectMetalic.rvmat"]],
	[3, "B_Heli_Transport_01_F", ["cop"], "", 6, 0, 0, 0, -1, [], "Gold", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], ["images\rvmat\gold_enviro.rvmat","images\rvmat\gold_enviro.rvmat"]],
	[4, "B_Heli_Transport_01_F", ["cop"], "", 6, 0, 0, 0, -1, [], "White", ["#(rgb,8,8,3)color(1,1,1,0.22,adshq)","#(rgb,8,8,3)color(1,1,1,0.22,adshq)"], []],
	[5, "B_Heli_Transport_01_F", ["cop"], "", 6, 0, 0, 0, -1, [], "Blood Red",  ["#(argb,8,8,3)color(0.8,0.05,0.05,0.03,no)","#(argb,8,8,3)color(0.8,0.05,0.05,0.03,no)"], []],
	[6, "B_Heli_Transport_01_F", ["cop"], "", 6, 0, 0, 0, -1, [], "Sky Blue",  ["#(argb,8,8,3)color(0,0.1,0.6,0.55,no)", "#(argb,8,8,3)color(0,0.1,0.6,0.55,no)"], []],

// Water Scooter
	[0, "C_Scooter_Transport_01_F", ["civ"], "", 0, 0, 0, 4, -1, [], "Black", ["\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_black_co.paa", "\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_vp_black_co.paa"], []],
	[1, "C_Scooter_Transport_01_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Lime", ["\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_lime_co.paa", "\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_vp_lime_co.paa"], []],
	[2, "C_Scooter_Transport_01_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Yellow", ["\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_yellow_co.paa", "\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_vp_yellow_co.paa"], []],
	[3, "C_Scooter_Transport_01_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Grey", ["\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_grey_co.paa", "\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_vp_grey_co.paa"], []],
	[4, "C_Scooter_Transport_01_F", ["civ"], "", 0, 0, 0, 1, -1, [], "Red", ["\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_red_co.paa", "\A3\Boat_F_Exp\Scooter_Transport_01\Data\Scooter_Transport_01_VP_CO.paa"], []],
	[5, "C_Scooter_Transport_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "White", ["\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_co.paa", "\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_vp_co.paa"], []],
	[6, "C_Scooter_Transport_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Blue", ["\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_blue_co.paa", "\a3\boat_f_exp\scooter_transport_01\data\scooter_transport_01_vp_blue_co.paa"], []],
	[7, "C_Scooter_Transport_01_F", ["cop"], "", 2, 0, 0, 0, -1, [], "APD", ["images\APDJetski.jpg", "images\APDJetski.jpg"], []],

// RHIB
	[0, "C_Boat_Transport_02_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Civilian", ["\a3\boat_f_exp\boat_transport_02\data\boat_transport_02_exterior_civilian_co.paa", "\a3\boat_f_exp\boat_transport_02\data\boat_transport_02_interior_2_civilian_co.paa"], []],
	[1, "C_Boat_Transport_02_F", ["civ"], "", 0, 0, 0, 3, -1, [], "Black", ["\a3\boat_f_exp\boat_transport_02\data\boat_transport_02_exterior_co.paa", "\a3\boat_f_exp\boat_transport_02\data\boat_transport_02_interior_2_co.paa"], []],
	[2, "C_Boat_Transport_02_F", ["med"], "", 0, 3, 0, 0, -1, [], "Fire\EMT", ["images\med_rhib.jpg", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],

// Motorboat (Rescue)
	[0, "C_Boat_Civil_01_rescue_F", ["med"], "", 0, 4, 0, 3, -1, [], "Fire\EMT", ["images\med_rescueboat.jpg"], []],
	[1, "C_Boat_Civil_01_rescue_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Civilian", ["a3\boat_f_gamma\boat_civil_01\data\boat_civil_01_ext_rescue_co.paa", "a3\boat_f_gamma\boat_civil_01\data\boat_civil_01_int_rescue_co.paa"], []],

// SDV
	[0, "O_SDV_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Default", ["a3\boat_f_beta\sdv_01\data\sdv_ext_opfor_co.paa"], []],
	[1, "O_SDV_01_F", ["civ"], "", 0, 0, 0, 6, -1, [], "Urban", ["a3\boat_f_beta\sdv_01\data\sdv_ext_indp_co.paa"], []],
	[2, "O_SDV_01_F", ["civ"], "", 0, 0, 0, 2, -1, [], "Grey", ["a3\boat_f_beta\sdv_01\data\sdv_ext_co.paa"], []],
	[3, "O_SDV_01_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[4, "O_SDV_01_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[5, "O_SDV_01_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[6, "O_SDV_01_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[7, "O_SDV_01_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[8, "O_SDV_01_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],
	[9, "O_SDV_01_F", ["cop"], "", 2, 0, 0, 0, -1, [], "APD", ["images\APD_SDV.jpg", "images\APD_SDV.jpg"], []],

// Offroad (Repair)
	[0, "I_G_Offroad_01_repair_F", ["civ"], "", 0, 4, 0, 10, -1, [], "Rebel Camo", ["\a3\soft_f_bootcamp\offroad_01\data\offroad_01_ext_ig_07_co.paa", "\a3\soft_f_bootcamp\offroad_01\data\offroad_01_ext_ig_07_co.paa"], []],

// Assault Boat
	[0, "B_Boat_Transport_01_F", ["cop"], "", 2, 0, 0, 0, -1, [], "Police", ["a3\boat_f\boat_transport_01\data\boat_transport_01_co.paa"], []],

// Motorboat (Police)
	[0, "C_Boat_Civil_01_police_F", ["cop"], "", 2, 0, 0, 0, -1, [], "Police", ["a3\boat_f_gamma\boat_civil_01\data\boat_civil_01_ext_police_co.paa", "a3\boat_f_gamma\boat_civil_01\data\boat_civil_01_int_police_co.paa"], []],

// Speedboat Minigun
	[0, "B_Boat_Armed_01_minigun_F", ["cop"], "", 5, 0, 0, 0, -1, [], "Police", ["#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)", "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"], []],

// Motorboat
	[0, "C_Boat_Civil_01_F", ["civ"], "", 0, 0, 0, 0, -1, [], "Default", ["a3\boat_f_gamma\boat_civil_01\data\boat_civil_01_ext_co.paa", "a3\boat_f_gamma\boat_civil_01\data\boat_civil_01_int_co.paa"], []],
	[1, "C_Boat_Civil_01_F", ["civ"], "", 0, 0, 0, 0, 500, [], "Pink Camo", ["images\vehicle_pink_camo_CO.paa"], []],
	[2, "C_Boat_Civil_01_F", ["civ"], "", 0, 0, 0, 0, 501, [], "Purple Camo", ["images\vehicle_purple_camo_CO.paa"], []],
	[3, "C_Boat_Civil_01_F", ["civ"], "", 0, 0, 0, 0, 502, [], "Red Camo", ["images\vehicle_red_camo_CO.paa"], []],
	[4, "C_Boat_Civil_01_F", ["civ"], "", 0, 0, 0, 0, 503, [], "Orange Camo", ["images\vehicle_orange_camo_CO.paa"], []],
	[5, "C_Boat_Civil_01_F", ["civ"], "", 0, 0, 0, 0, 504, [], "Green Camo", ["images\vehicle_green_camo_CO.paa"], []],
	[6, "C_Boat_Civil_01_F", ["civ"], "", 0, 0, 0, 0, 505, [], "Blue Camo", ["images\vehicle_blue_camo_CO.paa"], []],

// Gang Skins
	//[500, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 999, -1, [str (500 in _gangSkinArray )], "MyCoolGang - Gang Skin", "images\asyplus\ifrit_thor_1.jpg", "images\asyplus\ifrit_thor_2.jpg", "images\asyplus\ifrit_thor.rvmat"]
	//[500, "C_Hatchback_01_sport_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [str (500 in _gangSkinArray)], "Imperium - Gang Skin", ["images\gangskins\imperium_hatch.jpg"], []],
	[501, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [str (501 in _gangSkinArray)], "Crimson - Gang Skin", ["images\gangskins\crimson\crimson_orca.jpg"], []],
	[504, "O_Heli_Light_02_unarmed_F", ["civ", "reb"], "", 0, 0, 0, 0, -1, [str (504 in _gangSkinArray)], "BBNB - Gang Skin", ["images\gangskins\bbnb\bbnb_orca.jpg"], []],
	[505, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, -1, [str (505 in _gangSkinArray)], "MSK - Gang Skin", ["images\gangskins\msk\msk_ifrit1.jpg", "images\gangskins\msk\msk_ifrit2.jpg"], []],
	[506, "O_MRAP_02_F", ["reb"], "", 0, 0, 0, 0, -1, [str (506 in _gangSkinArray)], "Menace - Gang Skin", ["images\gangskins\menace\menaceifrit1.jpg", "images\gangskins\menace\menaceifrit2.jpg"], []]

	// Next gang skin ID 506 - keep the same as their clothing skin ID

];

switch (_mode) do {
	case "allClass": {
		_return = _textureArray select {(_x select 1) == _toFind};
	};

	case "specific": {
		private _idxToFind = param [2, -1, [0]];
		if (_idxToFind isEqualTo -1) exitWith {_return = [];};
		_return = [];
		{
			if ((_toFind == (_x select 1)) && {(_idxToFind isEqualTo (_x select 0))}) exitWith {_return = _x;};
		} forEach _textureArray;
	};

	case "colorname": {
		private _idxToFind = param [2, -1, [0]];
		if (_idxToFind isEqualTo -1) exitWith {_return = "";};
		_return = "";
		{
			if ((_toFind == (_x select 1)) && {(_idxToFind isEqualTo (_x select 0))}) exitWith {_return = (_x select 10);};
		} forEach _textureArray;
	};

	case "ownedTextures": {
		_return = [];
		_textureArray = ["allClass", _toFind] call life_fnc_vehicleTextures;
		private _copLevel = call life_copLevel;
		private _medicLevel = call life_medicLevel;
		private _adminLevel = call life_adminLevel;
		private _donorLevel = call life_donorLevel;

		{
			if ((life_veh_shop select 2) in (_x select 2) && !((life_veh_shop select 0) in ["civ_special"]) && ((_x select 3) isEqualTo "")) then {
				if ((_copLevel >= _x select 4) && (_medicLevel >= _x select 5) && (_adminLevel >= _x select 6) && ((_donorLevel >= _x select 7) || ((getPlayerUID player) in (_x select 9)))) then {
					if ((_x select 8) isEqualTo -1 || (_x select 8) in life_lootRewards) then {
						if ("false" in (_x select 9)) exitWith {};
						_return pushBack [_x select 0, _x select 10];
					};
				};
			};

			if (((life_veh_shop select 2) in (_x select 2)) && ((_x select 3) isEqualTo (life_veh_shop select 0))) then {
				_return pushBack [_x select 0, _x select 10];
			};

			// Undercover
			if (life_isDetective) then {
				if (("civ" in (_x select 2) || "reb" in (_x select 2)) && ((_donorLevel >= _x select 7) || ((getPlayerUID player) in (_x select 9)))) then {
					if ((_x select 8) isEqualTo -1 || (_x select 8) in life_lootRewards) then {
						if ("false" in (_x select 9)) exitWith {};
						_return pushBack [_x select 0, _x select 10];
					};
				};
			};
		} forEach _textureArray;
	};

	case "modTextures": {
		_return = [];
		_textureArray = ["allClass", _toFind] call life_fnc_vehicleTextures;
		private _shopFlag = param [2, "", [""]];
		private _copLevel = call life_copLevel;
		private _medicLevel = call life_medicLevel;
		private _adminLevel = call life_adminLevel;
		private _donorLevel = call life_donorLevel;

		{
			if ((_shopFlag in (_x select 2) || (_shopFlag isEqualTo "civ" && ("reb" in (_x select 2)))) && ((_x select 3) isEqualTo "")) then {
				if ((_copLevel >= _x select 4) && (_medicLevel >= _x select 5) && (_adminLevel >= _x select 6) && ((_donorLevel >= _x select 7) || ((getPlayerUID player) in (_x select 9)))) then {
					if ((_x select 8) isEqualTo -1 || (_x select 8) in life_lootRewards) then {
						if ("false" in (_x select 9)) exitWith {};
						_return pushBackUnique [_x select 0, _x select 10];
					};
				};
			};

			/*
			if ((_shopFlag in (_x select 2)) && ((_x select 3) isEqualTo "")) then {
				_return pushBackUnique [_x select 0, _x select 10];
			};
			*/

			// Undercover
			if (life_isDetective) then {
				if (("civ" in (_x select 2) || "reb" in (_x select 2)) && ((_donorLevel >= _x select 7) || ((getPlayerUID player) in (_x select 9)))) then {
					if ((_x select 8) isEqualTo -1 || (_x select 8) in life_lootRewards) then {
						if ("false" in (_x select 9)) exitWith {};
						_return pushBackUnique [_x select 0, _x select 10];
					};
				};
			};
		} forEach _textureArray;
	};

	case "checkGangSkin": {
		// returns true if is active gang sub
		_return = true;

		private _idxToFind = param [2, -1, [0]];
		if (_idxToFind isEqualTo -1) exitWith {};

		private _skinIndex = _textureArray findIf {(_x select 0) isEqualTo _idxToFind && (_x select 1) isEqualTo _toFind};
		if (_skinIndex isEqualTo -1) exitWith {};

		private _activeGangSkin = (_textureArray select _skinIndex) select 9;
		if ("false" in _activeGangSkin) then {_return = false;}
	};
};

_return;
