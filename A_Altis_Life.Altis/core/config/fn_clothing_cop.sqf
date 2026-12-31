// File: fn_clothing_cop.sqf
// Author: Tonic
// Description: Master config file for Cop clothing store.

params [
	["_filter", 0, [0]]
];

private _ret = [];
if ((call life_copLevel) isEqualTo 0) then {_ret = "You are not a Police Officer";};

private _isSRT = (playerSide isEqualTo west && (call life_fnc_isDominationActive));
private _titleName = if (_isSRT) then {format ["%1 SRT Armory", ASY_worldName]} else {format ["%1 Police Department Shop", ASY_worldName]};

// Shop Title Name
ctrlSetText [3103, _titleName];

// Array Format:
// IDX 0 - STRING - Classname
// IDX 1 - STRING - Custom Display Name (Use nil for configFile name to be used)
// IDX 2 - SCALAR - Base Price of item
// IDX 3 - STRING - Path to custom texture (Leave empty for no custom texture)

// New uniforms
private _uniform = switch (call life_copLevel) do {
	case 1: {"images\police_uniform_cadet.jpg"};
	case 2: {"images\police_uniform_constable.jpg"};
	case 3: {"images\police_uniform_corporal.jpg"};
	case 4: {"images\police_uniform_sergeant.jpg"};
	case 5: {"images\police_uniform_lt.jpg"};
	case 6: {"images\police_uniform_captain.jpg"};
	case 7: {"images\police_uniform_captain.jpg"};
	default {""};
};

// Classic uniforms
private _rangeMaster = switch (call life_copLevel) do {
	case 1: {"images\police_rangemaster_cadet.jpg"};
	case 2: {"images\police_rangemaster_constable.jpg"};
	case 3: {"images\police_rangemaster_corporal.jpg"};
	case 4: {"images\police_rangemaster_sergeant.jpg"};
	case 5: {"images\police_rangemaster_lieutenant.jpg"};
	case 6: {"images\police_rangemaster_captain.jpg"};
	case 7: {"images\police_rangemaster_captain.jpg"};
	default {""};
};
private _BDU = switch (call life_copLevel) do {
	case 4: {"images\police_combatu_sgt.jpg"};
	case 5: {"images\police_combatu_lt.jpg"};
	case 6: {"images\police_combatu_captain.jpg"};
	case 7: {"images\police_combatu_captain.jpg"};
};

private _granits = switch (call life_copLevel) do {
	case 4: {"images\granitsgt.jpg"};
	case 5: {"images\granitlt.jpg"};
	case 6: {"images\granitcpt.jpg"};
	default {""};
};


switch (_filter) do {
	// Uniforms
	case 0: {
		if (_isSRT) exitWith {
			_ret pushBack ["U_B_CombatUniform_mcam_worn", "SRT Uniform", 0, "images\domination\dom_srt_combatu.jpg"];

			_ret pushBack ["U_B_CombatUniform_SRT", nil, 0];
			_ret pushBack ["U_B_CombatUniform_SRT_tshirt", nil, 0];
			_ret pushBack ["U_O_R_Gorka_01_SRT", nil, 5000];

			if ((call life_copLevel) >= 2 && ([8, 9, 49, 82, 83, 84, 92, 93, 94, 120, 121] findIf {_x in life_lootRewards} isNotEqualTo -1)) then {
				_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Police)", 5000, "images\c_coveralls_police.jpg"];
				_ret pushBack ["U_O_PilotCoveralls_SRT", nil, 5000];
			};
		};

		if ((call life_copLevel) >= 1) then {
			_ret pushBack ["U_Rangemaster", "Police Uniform Classic", 100, _rangeMaster];
			_ret pushBack ["U_B_GEN_Soldier_F", "Police Gendarmerie (Blue)", 250, "images\cop_gendarmerie_blue.jpg"];
		};

		if ((call life_copLevel) >= 2) then {
			_ret pushBack ["U_BG_Guerrilla_6_1", "Police Uniform", 100, _uniform];
			_ret pushBack ["U_B_Wetsuit", nil, 250];
		};

		if ((call life_copLevel) >= 3 && call life_donorLevel >= 7) then {
			_ret pushBack ["U_B_Protagonist_VR", "VR Suit (Police)", 2000, "#(argb,8,8,3)color(1,1,1,0.05)"];
		};

		if ((call life_copLevel) >= 4) then {
			_ret pushBack ["U_O_R_Gorka_01_brown_F", "APD Higher-Up GranitB Suit", 100, _granits];
			};


		if ((call life_copLevel) >= 2 && ([8, 9, 49, 82, 83, 84, 92, 93, 94, 120, 121, 149] findIf {_x in life_lootRewards} isNotEqualTo -1)) then {
			_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Police)", 5000, "images\c_coveralls_police.jpg"];
			if (life_isDetective) then {
				_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Undercover)", 5000, "a3\Characters_f\Common\Data\pilot_suit_iran_co.paa"];
				if (49 in life_lootRewards) then {
					_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Dark Camo)", 5000, "images\lc5_coveralls.jpg"];
				};
				if (82 in life_lootRewards) then {
					_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Pink Camo)", 5000, "images\covs_pink_camo.jpg"];
				};
				if (83 in life_lootRewards) then {
					_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Purple Camo)", 5000, "images\covs_purple_camo.jpg"];
				};
				if (84 in life_lootRewards) then {
					_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Red Camo)", 5000, "images\covs_red_camo.jpg"];
				};
				if (92 in life_lootRewards) then {
					_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Orange Camo)", 5000, "images\covs_orange_camo.jpg"];
				};
				if (93 in life_lootRewards) then {
					_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Green Camo)", 5000, "images\covs_green_camo.jpg"];
				};
				if (94 in life_lootRewards) then {
					_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Blue Camo)", 5000, "images\covs_blue_camo.jpg"];
				};
				if (120 in life_lootRewards) then {
					_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Worship)", 5000, "images\craterewards\retribution\worshipcsats.jpg"];
				};
				if (121 in life_lootRewards) then {
					_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Toxic)", 5000, "images\craterewards\retribution\toxiccsats.jpg"];
				};
				if (149 in life_lootRewards) then {
					_ret pushBack ["U_O_R_Gorka_01_brown_F","Granit - God of War",5000,"images\craterewards\vengeance\God_of_War.jpg"];
				};
			};
		};

		if ((call life_copLevel) >= 3 && call life_subscribed && life_isDetective) then {
			_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Asylum+)", 5000, "images\asylumpluscsats.jpg"];
			_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Quarantine)", 5000, "images\asyplus\csat_quarantine.jpg"];
			_ret pushBack ["U_O_PilotCoveralls", "Pilot Coveralls (Ode to Mitch)", 5000, "images\asyplus\farmer_mitch.jpg"];
		};

		if ((call life_copLevel) >= 2) then {
			_ret pushBack ["U_C_CBRN_Suit_01_Blue_F", "Police Radiation Suit", 300, "a3\characters_f_enoch\uniforms\data\cbrn_suit_01_co.paa"];
		};
		if ((call life_copLevel) >= 4) then {
			_ret pushBack ["U_B_CombatUniform_mcam_worn", "Police BDU", 100, _BDU];
			_ret pushBack ["U_O_Wetsuit", nil, 250];
			_ret pushBack ["U_O_R_Gorka_01_brown_F", "Granit B (Sgt)", 5000, "images\granitsgt.jpg"];

		};
		if ((call life_copLevel) >= 5) then {
			_ret pushBack ["U_B_CombatUniform_mcam_worn", "SWAT Uniform", 250, "images\c_combat_police_co.jpg"];
			_ret pushBack ["U_I_Wetsuit", nil, 250];
			_ret pushBack ["U_O_R_Gorka_01_brown_F", "Granit B (LT)", 5000, "images\granitlt.jpg"];
		};

		if ((call life_copLevel) >= 6) then {
		_ret pushBack ["U_O_R_Gorka_01_brown_F", "Granit B (CPT)", 5000, "images\granitcpt.jpg"];

		};

		if (36 in life_lootRewards) then {
			_ret pushBack ["U_B_Wetsuit", "Dark Water Wetsuit", 250, "images\lc4_dark_1.jpg"];
		};
		if (call life_donorLevel >= 3) then {
			_ret pushBack ["U_B_GEN_Soldier_F", "Police Gendarmerie (Grey)", 250, "images\cop_gendarmerie_grey.jpg"];
			_ret pushBack ["U_B_GEN_Soldier_F", "Police Gendarmerie (Tan)", 250, "images\cop_gendarmerie_tan.jpg"];
			_ret pushBack ["U_I_E_ParadeUniform_01_LDF_F", "Police Parade Uniform", 250];
			_ret pushBack ["U_I_E_ParadeUniform_01_LDF_decorated_F", "Police Parade Uniform Decorated", 250];
		};
	};

	// Hats
	case 1: {
		if (_isSRT) exitWith {
			_ret pushBack ["H_CrewHelmetHeli_B", nil, 0];
			_ret pushBack ["H_CrewHelmetHeli_SRT", nil, 0];
			_ret pushBack ["H_HelmetB_light_SRT", nil, 0];
		};

		if ((call life_copLevel) >= 1) then {
			_ret pushBack ["H_Cap_police", nil, 25];
			_ret pushBack ["H_MilCap_gen_F", nil, 25];
		};
		if (call life_donorLevel >= 2) then {
			_ret pushBack ["H_Beret_blk", "Stylish Beret", 50];
		};
		if (call life_donorLevel >= 3) then {
			_ret pushBack ["H_Beret_EAF_01_F", "Fancy Beret", 50];
		};
		if (call life_donorLevel >= 4) then {
			_ret pushBack ["H_Beret_02", "Executive Beret", 50];
			_ret pushBack ["H_Beret_Csat_01_F", "Red Beret", 50];
		};
		if (call life_donorLevel >= 5) then {
			_ret pushBack ["H_HelmetB_light_wdl",nil,1500];
		};
		if (call life_donorLevel >= 7) then {
			_ret pushBack ["H_Beret_Colonel", "Master Beret", 50];
		};
		if (call life_donorLevel >= 8) then {
			_ret pushBack ["H_Beret_gen_F", "Exclusive Beret", 50];
		};
		if ((call life_copLevel) >= 2 && (6 in life_lootRewards || 7 in life_lootRewards)) then {
			_ret pushBack ["H_HelmetB_light_black", nil, 1000];
		};
	};

	// Glasses
	case 2: {

		if (_isSRT) exitWith {
			_ret pushBack ["G_Balaclava_blk", nil, 0];
			_ret pushBack ["G_Balaclava_SRT", nil, 0];
		};

		if ((call life_copLevel) >= 1) then {
			_ret = [
			["G_Aviator",nil,10],
			["G_Tactical_Black","Tactical Shades",10],
			["G_Tactical_Clear","Tactical Glasses",10],
			["G_Combat",nil,10],
			["G_Combat_Goggles_tna_F",nil,10],
			["G_Lowprofile",nil,10],
			["G_Shades_Black",nil,10],
			["G_Shades_Blue",nil,10],
			["G_Spectacles",nil,10],
			["G_Spectacles_Tinted",nil,10],
			["G_Sport_Blackred",nil,10],
			["G_Sport_Checkered",nil,10],
			["G_Sport_Blackyellow",nil,10],
			["G_Sport_BlackWhite",nil,10],
			["G_Sport_Greenblack",nil,10],
			["G_Sport_Red",nil,10],
			["G_Squares",nil,10],
			["G_Squares_Tinted",nil,10],
			["G_Lady_Blue",nil,10],
			["G_Lady_Red",nil,10],
			["G_Lady_Mirror",nil,10],
			["G_Lady_Dark",nil,10]

		];
	};

	if (call life_donorLevel >= 5) then {
		_ret pushBack ["G_EyeProtectors_F","Safety Goggles",10];
		_ret pushBack ["G_EyeProtectors_Earpiece_F","Safety Goggles (Nerd)",10];
		};
	if (call life_donorLevel >= 7) then {
		_ret pushBack ["G_Goggles_VR",nil,10];
		};
	};

	// Vest
	case 3: {

		if (_isSRT) exitWith {
			_ret pushBack ["V_TacVest_blk_POLICE", nil, 0];
			_ret pushBack ["V_TacVest_SRT", nil, 0];
			_ret pushBack ["V_PlateCarrier1_blk", nil, 0];
			_ret pushBack ["V_PlateCarrier1_SRT", nil, 0];
		};

		if ((call life_copLevel) >= 1) then {
			_ret pushBack ["V_Rangemaster_belt",nil, 150];
			_ret pushBack ["V_BandollierB_khk", nil, 250];
			_ret pushBack ["V_BandollierB_cbr", nil, 250];
			_ret pushBack ["V_BandollierB_rgr", nil, 250];
			_ret pushBack ["V_BandollierB_blk", nil, 250];
			_ret pushBack ["V_BandollierB_oli", nil, 250];
			_ret pushBack ["V_SmershVest_01_F", nil, 350];
			_ret pushBack ["V_SmershVest_01_radio_F",nil,350];
		};
		if ((call life_copLevel) >= 2) then {
			_ret pushBack ["V_RebreatherB", nil, 500];
		};
		if ((call life_copLevel) >= 2 && call life_donorLevel >= 4) then {
			_ret pushBack ["V_RebreatherIR", nil, 500];
		};
		if (call life_donorLevel >= 10) then {
			_ret pushBack ["V_LegStrapBag_black_F", nil, 350];
		};
		if (((call life_copLevel)) >= 1) then {
			_ret pushBack ["V_TacVest_blk_POLICE", nil, 500];
		};
		 if (((call life_copLevel)) >= 1 && (call life_donorLevel >= 5)) then {
      		_ret pushBack ["V_TacVest_gen_F", nil, 500];
		};
		if (((call life_copLevel)) >= 2) then {
			_ret pushBack ["V_Safety_yellow_F", nil, 250];
			_ret pushBack ["V_Safety_blue_F", nil, 250];
		};
		if (((call life_copLevel)) >= 4) then {
			_ret pushBack ["V_PlateCarrier1_blk", nil, 1000];
		};
	};

	// Backpacks
	case 4: {

		if (_isSRT) exitWith {
			_ret pushBack ["B_AssaultPack_blk", "SRT Backpack", 0, "images\domination\dom_srt_assaultpack.jpg"];
			_ret pushBack ["B_AssaultPack_SRT", nil, 0];
		};

		if (((call life_copLevel)) >= 4) then {
			_ret pushBack ["B_UAV_01_backpack_F", nil, 2500];
		};

	};

	case 5: {
		_ret = [];
		for "_i" from 0 to 4 do {
			_ret append ([_i] call life_fnc_clothing_cop);
		};
	};
};

if (life_isDetective && (_filter isNotEqualTo 5) && !_isSRT) then {
	{
		_ret append ([_filter] call _x);
	} forEach [life_fnc_clothing_civ, life_fnc_clothing_reb, life_fnc_clothing_kart, life_fnc_clothing_dive];
};

_ret;
