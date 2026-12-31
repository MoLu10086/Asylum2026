// File: fn_clothingTextures
// ---------------------------- LAST USED ClothinTextureID: 86 ------
params [
	["_classname", "", [""]],
	["_mode", "", [""]],
	"_toFind"
];
if (_classname isEqualTo "") exitWith {};

private _imgPath = "images\";
private _copLevel = (call life_copLevel);
private _medicLevel = (call life_medicLevel);
private _donorLevel = (call life_donorLevel);
private _adminLevel = (call life_adminLevel);
private _desert6Uniform = if (32 in life_achievements) then {[]} else {[getPlayerUID player]};
private _subscriber = if (call life_subscribed) then {[getPlayerUID player]} else {[]};
private _gangData = if (isNil "life_gang_data") then {[]} else {life_gang_data};
private _gangSkinArray = _gangData param [4, [[],[]]] select 0;

// IF YOU ADD CLOTHING SKINS ADJUST THE TOP COMMENT WITH WHAT ID YOU LAST USED PLEASE
// IDX 0 - SCALAR - Unique Texture ID
// IDX 1 - STRING - Uniform Classname
// IDX 2 - ARRAY of Playersides - Playersides that can use it
// IDX 3 - SCALAR - CopLevel
// IDX 4 - SCALAR - MedicLevel
// IDX 5 - SCALAR - AdminLevel
// IDX 6 - SCALAR - DonatorLevel
// IDX 7 - SCALAR - LootCrateID (-1 default)
// IDX 8 - ARRAY of UIDS - Specific PIDS that can access
// IDX 9 - STRING - Name of Texture (Displayed in Shops maybe? Etc)
// IDX 10 - STRING - Textures 1
// IDX 11 - STRING - Textures 2 (only if present)
// IDX 12 - STRING - Textures 3 (only if present)
private _textureArray = [
	// Cop Uniforms
	[1, "U_BG_Guerrilla_6_1", [civilian,west], 0, 0, 0, 0, -1, [], "Police Uniform (Cadet)", _imgPath + "police_uniform_cadet.jpg"],
	[63, "U_Rangemaster", [civilian,west], 0, 0, 0, 0, -1, [], "Police Uniform (Cadet)", _imgPath + "police_rangemaster_cadet.jpg"],
	[64, "U_BG_Guerrilla_6_1", [west], 2, 0, 0, 0, -1, [], "Police Uniform (Constable)", _imgPath + "police_uniform_constable.jpg"],
	[2, "U_Rangemaster", [west], 2, 0, 0, 0, -1, [], "Police Uniform (Constable)", _imgPath + "police_rangemaster_constable.jpg"],
	[65, "U_BG_Guerrilla_6_1", [west], 3, 0, 0, 0, -1, [], "Police Uniform (Corporal)", _imgPath + "police_uniform_corporal.jpg"],
	[3, "U_Rangemaster", [west], 3, 0, 0, 0, -1, [], "Police Uniform (Corporal)", _imgPath + "police_rangemaster_corporal.jpg"],
	[66, "U_BG_Guerrilla_6_1", [west], 4, 0, 0, 0, -1, [], "Police Uniform (Sergeant)", _imgPath + "police_uniform_sergeant.jpg"],
	[4, "U_Rangemaster", [west], 4, 0, 0, 0, -1, [], "Police Uniform (Sergeant)", _imgPath + "police_rangemaster_sergeant.jpg"],
	[67, "U_BG_Guerrilla_6_1", [west], 5, 0, 0, 0, -1, [], "Police Uniform (Lieutenant)", _imgPath + "police_uniform_lt.jpg"],
	[5, "U_Rangemaster", [west], 5, 0, 0, 0, -1, [], "Police Uniform (Lieutenant)", _imgPath + "police_rangemaster_lieutenant.jpg"],
	[68, "U_BG_Guerrilla_6_1", [west], 6, 0, 0, 0, -1, [], "Police Uniform (Captain)", _imgPath + "police_uniform_captain.jpg"],
	[6, "U_Rangemaster", [west], 6, 0, 0, 0, -1, [], "Police Uniform (Captain)", _imgPath + "police_rangemaster_captain.jpg"],
	[7, "U_B_CombatUniform_mcam_worn", [west], 4, 0, 0, 0, -1, [], "Police BDU (Sergeant)", _imgPath + "police_combatu_sgt.jpg"],
	[8, "U_B_CombatUniform_mcam_worn", [west], 5, 0, 0, 0, -1, [], "Police BDU (Lieutenant)", _imgPath + "police_combatu_lt.jpg"],
	[9, "U_B_CombatUniform_mcam_worn", [west], 6, 0, 0, 0, -1, [], "Police BDU (Captain)", _imgPath + "police_combatu_captain.jpg"],
	[10, "U_B_CombatUniform_mcam_worn", [west], 0, 0, 0, 0, -1, [], "SWAT Uniform", _imgPath + "c_combat_police_co.jpg"],
	[11, "U_O_PilotCoveralls", [west], 2, 0, 0, 0, 8, [], "Pilot Coveralls (Police)", _imgPath + "c_coveralls_police.jpg"], // loot crate ID 8 or 9 in v1, cop rank shown
	[12, "U_O_PilotCoveralls", [west], 2, 0, 0, 0, 9, [], "Pilot Coveralls (Police)", _imgPath + "c_coveralls_police.jpg"], // has loot crate id 9 due to the OR statement in cop clothing.
	[13, "U_B_Protagonist_VR", [west], 1, 0, 0, 7, -1, [], "VR Suit (Police)", "#(argb,8,8,3)color(1,1,1,0.05)"], // uses RGB values
	[14, "U_B_CombatUniform_mcam_worn", [west], 0, 0, 0, 0, -1, [], "SRT Uniform", _imgPath + "domination\dom_srt_combatu.jpg"], // SRT
	[15, "B_AssaultPack_blk", [west], 0, 0, 0, 0, -1, [], "SRT Assault Pack", _imgPath + "domination\dom_srt_assaultpack.jpg"], // SRT

	// Civilian Clothes
	//[14, "U_C_Poloshirt_salmon", [civilian,west], 0, 0, 0, 0, 1, [], "Troll Face Shirt", _imgPath + "c_poloshirt_troll.jpg"],
	//[15, "U_C_Poloshirt_redwhite", [civilian,west], 0, 0, 0, 0, 2, [], "Sorry Shirt", _imgPath + "c_poloshirt_officer.jpg"],
	//[16, "U_C_Poloshirt_salmon", [civilian,west], 0, 0, 0, 0, 3, [], "Bieber Feaver Shirt", _imgPath + "c_poloshirt_bieber.jpg"],
	//[17, "U_C_Poloshirt_redwhite", [civilian,west], 0, 0, 0, 0, 4, [], "Unicorn Shirt", _imgPath + "c_poloshirt_unicorn.jpg"],
	//[18, "U_C_Poloshirt_salmon", [civilian,west], 0, 0, 0, 0, 10, [], "Taylor Swift Shirt", _imgPath + "c_poloshirt_swift.jpg"],
	//[19, "U_C_Man_casual_5_F", [civilian,west], 0, 0, 0, 0, 11, [], "F* the Police Shirt", _imgPath + "c_summer_police.jpg"],
	//[20, "U_C_Man_casual_4_F", [civilian,west], 0, 0, 0, 0, 12, [], "Sad Pepe Shirt", _imgPath + "c_summer_pepe.jpg"],
	[21, "U_C_Poloshirt_salmon", [civilian,west], 0, 0, 0, 1, -1, [], "Donor Hawaiian", _imgPath + "c_poloshirt_flowers.jpg"],
	[22, "U_C_Poloshirt_blue", [civilian,west], 0, 0, 0, 3, -1, [], "Nice Job Man", _imgPath + "c_nice_job_man.jpg"],
	[23, "U_C_Poloshirt_salmon", [civilian,west], 0, 0, 3, 0, -1, [], "ADMIN Shirt", _imgPath + "c_poloshirt_admin.jpg"],
	[24, "U_I_Protagonist_VR", [civilian,west], 0, 0, 0, 0, -1, [], "White VR Suit", "#(argb,8,8,3)color(1,1,1,1)"], // uses RGB values
	[25, "U_C_Poloshirt_burgundy", [civilian,west], 0, 0, 0, 0, -1, [], "Poloshirt Twitch", _imgPath + "c_poloshirt_twitch.jpg"],
	[26, "U_Marshal", [civilian,west], 0, 0, 0, 0, -1, [], "Yellow Plaid", _imgPath + "marshal_yellow_plaid.jpg"],
	[27, "U_C_Poloshirt_redwhite", [civilian,west], 0, 0, 0, 0, -1, [], "Hawaiian Shirt", _imgPath + "c_poloshirt_flowers.jpg"],
	[28, "U_C_Scientist", [civilian], 0, 0, 0, 0, -1, [], "Prisoner Outfit", _imgPath + "prisoner_uniform.jpg"],
	[29, "U_O_OfficerUniform_ocamo", [civilian,west], 0, 0, 0, 0, -1, _desert6Uniform, "", _imgPath + "o_officer_desert.jpg"], // achievement uniform

	// Medic Uniforms
	//[30, "U_I_CombatUniform_shortsleeve", [independent], 0, 0, 0, 0, -1, [], "Medic Uniform", _imgPath + "medic_uniform.jpg"],
	[31, "B_Carryall_khk", [civilian,west], 0, 0, 0, 0, 5, [], "Hiker's Backpack", _imgPath + "b_carryall_hiker.jpg"],
	[32, "U_O_PilotCoveralls", [west], 2, 0, 0, 0, 9, [], "Undercover no texture", "a3\Characters_f\Common\Data\pilot_suit_iran_co.paa"], //used on hide cop rank
	[33, "B_AssaultPack_blk", [civilian,west], 0, 0, 0, 0, 31, [], "Blue Assault Pack", _imgPath + "b_assaultpack_blue.jpg"],
	[34, "B_AssaultPack_khk", [civilian,west], 0, 0, 0, 0, 32, [], "Green Assault Pack", _imgPath + "b_assaultpack_green.jpg"],
	[35, "B_AssaultPack_sgg", [civilian,west], 0, 0, 0, 0, 33, [], "Orange Assault Pack", _imgPath + "b_assaultpack_orange.jpg"],
	[36, "B_AssaultPack_wdl_F", [civilian,west], 0, 0, 0, 0, 34, [], "Red Assault Pack", _imgPath + "b_assaultpack_red.jpg"],
	[37, "B_AssaultPack_rgr", [civilian,west], 0, 0, 0, 0, 35, [], "Purple Assault Pack", _imgPath + "b_assaultpack_purple.jpg"],
	[38, "B_TacticalPack_blk", [civilian,west], 0, 0, 0, 0, -1, [], "Asydidas Backpack", _imgPath + "b_tacticalpack_blk_asydidas.jpg"],
	//[39, "B_Kitbag_mcamo", [civilian,west], 0, 0, 0, 0, -1, [], "Bape Backpack", _imgPath + "b_kitbag_mcamo_bape.jpg"],
	[40, "U_B_CombatUniform_mcam", [civilian,west], 0, 0, 0, 0, -1, [], "Asydidas Uniform", _imgPath + "u_b_combatUniform_mcam_asydidas.jpg"],
	//[41, "U_B_CombatUniform_mcam", [civilian,west], 0, 0, 0, 0, -1, [], "Bape Uniform", _imgPath + "u_b_combatuniform_mcam_bape.jpg"],

	[42, "U_Marshal", [independent], 0, 0, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_polo1.jpg"],
	[43, "U_Marshal", [independent], 0, 2, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_polo2.jpg"],
	[44, "U_Marshal", [independent], 0, 3, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_polo3.jpg"],
	[45, "U_Marshal", [independent], 0, 4, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_polo4.jpg"],
	[46, "U_Marshal", [independent], 0, 5, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_polo5.jpg"],
	[47, "U_Marshal", [independent], 0, 6, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_polo6.jpg"],
	[48, "U_C_Paramedic_01_F", [independent], 0, 0, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_paramedic_uniform.jpg"],
	[48, "U_B_HeliPilotCoveralls", [independent], 0, 0, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_pilot_uniform.jpg"],
	[48, "U_B_Wetsuit", [independent], 0, 0, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_dive_uniform.jpg"],
	[48, "U_C_ConstructionCoverall_Red_F", [independent], 0, 0, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_coverall.jpg"],
	[48, "U_B_CombatUniform_mcam", [independent], 0, 0, 0, 0, -1, [], "AFD Uniform", _imgPath + "med_combat_uniform.jpg"],
	[49, "U_O_PilotCoveralls", [west], 2, 0, 0, 0, 49, [], "Pilot Coveralls (Police)", _imgPath + "c_coveralls_police.jpg"],
	[50, "U_O_PilotCoveralls", [west], 2, 0, 0, 0, 49, [], "Undercover no texture", "a3\Characters_f\Common\Data\pilot_suit_iran_co.paa"],
	[51, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, 49, [], "Pilot Coveralls (Dark Camo)", _imgPath + "lc5_coveralls.jpg"],
	//[52, "U_O_PilotCoveralls", [west], 2, 0, 0, 0, 49, [], "Lootcrate 5 Coveralls", _imgPath + "lc5_coveralls.jpg"], See above
	//[53, "B_Carryall_khk", [civilian,west], 0, 0, 0, 4, 0, [], "Black Carryall Backpack", "A3\weapons_f\ammoboxes\bags\data\backpack_tortila_blk_co.paa"],
	[54, "U_B_GEN_Soldier_F", [west], 1, 0, 0, 0, -1, [], "Police Gendarmerie (Blue)", _imgPath + "cop_gendarmerie_blue.jpg", _imgPath + "cop_gendarmerie_pants.jpg"],
	[55, "U_B_GEN_Soldier_F", [west], 1, 0, 0, 3, -1, [], "Police Gendarmerie (Grey)", _imgPath + "cop_gendarmerie_grey.jpg", _imgPath + "cop_gendarmerie_pants.jpg"],
	[56, "U_B_GEN_Soldier_F", [west], 1, 0, 0, 3, -1, [], "Police Gendarmerie (Tan)", _imgPath + "cop_gendarmerie_tan.jpg", _imgPath + "cop_gendarmerie_pants_tan.jpg"],
	[57, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, 82, [], "Pink Camo Coveralls", _imgPath + "covs_pink_camo.jpg"],
	[58, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, 83, [], "Purple Camo Coveralls", _imgPath + "covs_purple_camo.jpg"],
	[59, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, 84, [], "Red Camo Coveralls", _imgPath + "covs_red_camo.jpg"],
	[60, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, 92, [], "Orange Camo Coveralls", _imgPath + "covs_orange_camo.jpg"],
	[61, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, 93, [], "Green Camo Coveralls", _imgPath + "covs_green_camo.jpg"],
	[62, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, 94, [], "Blue Camo Coveralls", _imgPath + "covs_blue_camo.jpg"],
	[69, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, 120, [], "Pilot Coveralls (Worship)", _imgPath + "craterewards\retribution\worshipcsats.jpg"],
	[70, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, 121, [], "Pilot Coveralls (Toxic)", _imgPath + "craterewards\retribution\toxiccsats.jpg"],
	[71, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, -1, _subscriber, "Pilot Coveralls (Asylum+)", _imgPath + "asylumpluscsats.jpg"],
	[72, "B_Messenger_Black_F", [civilian, west], 0, 0, 0, 0, 120, [], "Messenger Bag (Worship)", _imgPath + "craterewards\retribution\worshipback.jpg"],
	[73, "B_Messenger_Black_F", [civilian, west], 0, 0, 0, 0, 121, [], "Messenger Bag (Toxic)", _imgPath + "craterewards\retribution\toxicback.jpg"],
	[74, "B_Messenger_Black_F", [civilian, west], 0, 0, 0, 0, -1, _subscriber, "Messenger Bag (Asylum+)", _imgPath + "asylumplusbag.jpg"],
	[75, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 132, [], "Granit Asydidas (Tan/Black)", _imgPath + "craterewards\uniform1\granit_asydidas_tan.jpg"],
	[76, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 133, [], "Granit Asydidas (Camo/Tan)", _imgPath + "craterewards\uniform1\granit_asydidas_camo.jpg"],
	[77, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 134, [], "Granit Asydidas (White/Camo)", _imgPath + "craterewards\uniform1\granit_asydidas_white.jpg"],
	[78, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 135, [], "Granit (Graffiti)", _imgPath + "craterewards\uniform1\granit_graffiti.jpg"],
	[79, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 136, [], "Granit Asydidas (Green/Black)", _imgPath + "craterewards\uniform1\granit_asydidas_green.jpg"],
	[80, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 137, [], "Granit Asydidas (Orange/Black)", _imgPath + "craterewards\uniform1\granit_asydidas_orange.jpg"],
	[81, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 138, [], "Granit (Electric)", _imgPath + "craterewards\uniform1\granit_electric.jpg"],
	[82, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 139, [], "Granit (Toxic)", _imgPath + "craterewards\uniform1\granit_toxic.jpg"],
	[83, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 140, [], "Granit (Off-White)", _imgPath + "craterewards\uniform1\granit_off-white.jpg"],
	[84, "U_C_man_sport_1_F", [civilian], 0, 0, 0, 0, -1, [], "Sports Clothes (Asydidas)", _imgPath + "sportsclothes_adidas.jpg"],
	[85, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, -1, _subscriber, "Pilot Coveralls (Quarantine)", _imgPath + "asyplus\csat_quarantine.jpg"],
	[86, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, -1, _subscriber, "Pilot Coveralls (Ode to Mitch)", _imgPath + "asyplus\farmer_mitch.jpg"],
	// ID 87 used for rotating ASY+ skins
	//[87, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, -1, _subscriber, "Granit (Skeleton)", _imgPath + "asyplus\halloween\granit_skeleton.jpg"],
	//[87, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, -1, _subscriber, "Granit (Santa)", _imgPath + "asyplus\winter\granit_santa.jpg"],
	[87, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, -1, _subscriber, "Granit (Shattered)", _imgPath + "asyplus\Shattered.jpg"],
	[88, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, 149, [], "Granit (God of War)", _imgPath + "craterewards\vengeance\God_of_War.jpg"],

	[89, "U_O_R_Gorka_01_brown_F", [west], 4, 0, 0, 3, -1, [], "Police Granit B (Sgt)", _imgPath + "granitsgt.jpg"],
	[90, "U_O_R_Gorka_01_brown_F", [west], 5, 0, 0, 3, -1, [], "Police Granit B (Lt+)", _imgPath + "granitlt.jpg"],
	[91, "U_O_R_Gorka_01_brown_F", [west], 6, 0, 0, 3, -1, [], "Police Granit B (Cpt)", _imgPath + "granitcpt.jpg"],


	[89, "U_O_R_Gorka_01_brown_F", [west], 4, 0, 0, 3, -1, [], "Police Granit B (Sgt)", _imgPath + "granitsgt.jpg"],
	[90, "U_O_R_Gorka_01_brown_F", [west], 5, 0, 0, 3, -1, [], "Police Granit B (Lt+)", _imgPath + "granitlt.jpg"],
	[91, "U_O_R_Gorka_01_brown_F", [west], 6, 0, 0, 3, -1, [], "Police Granit B (Cpt)", _imgPath + "granitcpt.jpg"],

	// Gang skins >=500
	//[500, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, -1, [str (500 in _gangSkinArray)], "Granit (Q19)", _imgPath + "gangskins\gang_Q19_granit.jpg"],
	[501, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, -1, [str (501 in _gangSkinArray)], "Granit (Crimson)", _imgPath + "gangskins\crimson\crimson_granitb.jpg"],
	[502, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, -1, [str (502 in _gangSkinArray)], "Granit (Fulcrum)", _imgPath + "gangskins\fulcrum\fulcrum_granitb.jpg"],
	//[503, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, -1, [str (503 in _gangSkinArray)], "Granit (Zenith)", _imgPath + "gangskins\gang_Zenith_granit.jpg"]
	[504, "U_O_R_Gorka_01_brown_F", [civilian, west], 0, 0, 0, 0, -1, [str (504 in _gangSkinArray)], "Granit (BBNB)", _imgPath + "gangskins\bbnb\bbnb_granitb.jpg"],
	[505, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, -1, [str (505 in _gangSkinArray)], "Pilot Coveralls (MSK)", _imgPath + "gangskins\msk\msk_csat.jpg"],
	[506, "U_O_PilotCoveralls", [civilian, west], 0, 0, 0, 0, -1, [str (506 in _gangSkinArray)], "Pilot Coveralls (Menace)", _imgPath + "gangskins\\menace\Menace-covs.jpg"]

	// Next gang skin ID 507 - keep the same as their vehicle skin ID
];

private "_return";
switch (_mode) do {
	case "getID": {
		_return = -1;
		{
			if ((_x select 1) == _classname && (toLower(_toFind) == toLower(_x select 10))) exitWith {_return = (_x select 0)};
		} forEach _textureArray;
	};

	case "getRowByID": {
		_return = _textureArray param [_textureArray findIf {(_x select 0) isEqualTo _toFind}, []];
	};

	case "setUniform": {
		private _itemType = getNumber (configFile >> "CfgWeapons" >> uniform player >> "ItemInfo" >> "type");
		if !(_itemType isEqualTo 801) exitWith {};

		if ((life_uniformBackpack_skins select 0) != -1 && {uniform player == (_textureArray select (_textureArray findIf {(_x select 0) isEqualTo (life_uniformBackpack_skins select 0)}) select 1)}) exitWith {[uniform player, "setIdx", life_uniformBackpack_skins select 0] call life_fnc_clothingTextures; _return = true};

		/*
		private _exit = false;
		private _found = false;
		{
			if ((_x select 1) == _classname && ((getPlayerUID player) in (_x select 8))) exitWith {
				player setObjectTextureGlobal [0, (_x select 10)];
				life_uniformBackpack_skins set [0, (_x select 0)];
				true;
			};
			if ((_x select 1) == _classname && {playerSide in (_x select 2)} && {_copLevel >= (_x select 3)} && {_medicLevel >= (_x select 4)} && {_adminLevel >= (_x select 5)} && {_donorLevel >= (_x select 6)}) then {
				if (playerSide isEqualTo west && {!(_copLevel isEqualTo (_x select 3))}) exitWith {};
				if (playerSide isEqualTo independent && {!(_medicLevel isEqualTo (_x select 4))}) exitWith {};
				if (((_x select 7) isEqualTo -1) || ((_x select 7) in life_lootRewards)) exitWith {
					player setObjectTextureGlobal [0, (_x select 10)];
					life_uniformBackpack_skins set [0, (_x select 0)];
					_exit = true;
					_found = true;
				};
				if (_exit) exitWith {};
			};
			if (_exit) exitWith {_return = true;};
		} forEach _textureArray;
		if !(_found) then {life_uniformBackpack_skins set [0,-1];};
		*/
		_return = true;
	};

	case "setBackpack": {
		if ((life_uniformBackpack_skins select 1) != -1 && {backpack player == (_textureArray select (_textureArray findIf {(_x select 0) isEqualTo (life_uniformBackpack_skins select 1)}) select 1)}) exitWith {[backpack player, "setIdx", life_uniformBackpack_skins select 1] call life_fnc_clothingTextures; _return = true};

		/*
		private _exit = false;
		private _found = false;
		{
			if ((_x select 1) == _classname && ((getPlayerUID player) in (_x select 8))) exitWith {
				(unitBackpack player) setObjectTextureGlobal [0, (_x select 10)];
				life_uniformBackpack_skins set [1, (_x select 0)];
				true;
			};
			if ((_x select 1) == _classname && {playerSide in (_x select 2)} && {_copLevel >= (_x select 3)} && {_medicLevel >= (_x select 4)} && {_adminLevel >= (_x select 5)} && {_donorLevel >= (_x select 6)}) then {
				if (((_x select 7) isEqualTo -1) || ((_x select 7) in life_lootRewards)) exitWith {
					(unitBackpack player) setObjectTextureGlobal [0, (_x select 10)];
					life_uniformBackpack_skins set [1, (_x select 0)];
					_exit = true;
					_found = true;
				};
				if (_exit) exitWith {};
			};
			if (_exit) exitWith {_return = true;};
		} forEach _textureArray;
		if !(_found) then {life_uniformBackpack_skins set [1,-1];};
		*/
		_return = true;
	};

	case "setIdx": {
		private _isPack = getNumber(configFile >> "CfgVehicles" >> _classname >> "isBackpack");
		private _itemType = getNumber(configFile >> "CfgWeapons" >> _classname >> "ItemInfo" >> "type");
		private _skinID = if (isNil "_toFind") then {-1} else {_toFind};

		private _textureArray = _textureArray param [_textureArray findIf {(_x select 1) == _classname && (_toFind isEqualTo (_x select 0))}, []];
		if (_textureArray isEqualTo []) exitWith {_return = true};

		if (_itemType isEqualTo 801) then {
			player setObjectTextureGlobal [0, _textureArray select 10];

			if !(_textureArray param [11, ""] isEqualTo "") then {
				player setObjectTextureGlobal [1, _textureArray select 11];
			};
		};

		if (_isPack isEqualTo 1) then {(unitBackpack player) setObjectTextureGlobal [0, _textureArray select 10];};
		_return = true;
	};

	case "checkGangSkin": {
		// returns true if is active gang sub
		_return = true;

		private _skinIndex = _textureArray findIf {(_x select 0) isEqualTo _toFind};
		if (_skinIndex isEqualTo -1) exitWith {};

		private _activeGangSkin = (_textureArray select _skinIndex) select 8;
		if ("false" in _activeGangSkin) then {_return = false;}
	};
};

_return;
