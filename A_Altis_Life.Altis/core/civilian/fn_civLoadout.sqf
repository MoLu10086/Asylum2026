// File: fn_civLoadout.sqf
// Author: Paratus
// Description: Default civ loadout.

removeAllWeapons player;
{player removeMagazine _x;} forEach (magazines player);
removeUniform player;
removeVest player;
removeBackpack player;
removeGoggles player;
removeHeadGear player;

{
	player unassignItem _x;
	player removeItem _x;
} forEach (assignedItems player);

private _uniforms = [
	"U_C_Poloshirt_blue","U_C_Poloshirt_burgundy","U_C_Poloshirt_stripped","U_C_Poloshirt_tricolour","U_C_Poloshirt_salmon","U_C_Poloshirt_redwhite","U_C_Poor_1","U_I_G_Story_Protagonist_F","U_I_G_resistanceLeader_F","U_NikosBody","U_OrestesBody","U_C_HunterBody_grn","U_OG_Guerilla3_1","U_OG_Guerilla3_2","U_IG_Guerilla2_1","U_IG_Guerilla2_2","U_IG_Guerilla2_3","U_I_C_Soldier_Bandit_1_F","U_I_C_Soldier_Bandit_2_F","U_I_C_Soldier_Bandit_3_F","U_I_C_Soldier_Bandit_4_F","U_I_C_Soldier_Bandit_5_F","U_C_Man_casual_1_F","U_C_Man_casual_2_F","U_C_Man_casual_3_F","U_C_Man_casual_4_F","U_C_Man_casual_5_F","U_C_Man_casual_6_F"
];

if (getPlayerUID player isEqualTo (SRV_governorData param [0, "GovUID"])) then {
	player forceAddUniform "U_NikosAgedBody";
} else {
	player forceAddUniform (selectRandom _uniforms);
};
player linkItem "ItemMap";
player linkItem "ItemWatch";
player linkItem "ItemCompass";

life_carryWeight = 0;
{ missionNamespace setVariable [_x, 0]; } forEach ([1] call life_fnc_virtItemCfg);

if (life_inv_debitcard isEqualTo 0) then { [true,"debitcard",1] call life_fnc_handleInv; };

// Money sink perks, backpack first so the lockpicks have room. PARKED - see fn_moneySinkCfg.
// if (["hasTier", 3] call life_fnc_moneySinkCfg) then {
// 	player addBackpack "B_Carryall_oli";
// };
//
// if (["hasTier", 1] call life_fnc_moneySinkCfg) then {
// 	[true,"lockpick",15] call life_fnc_handleInv;
// };
if (life_civSpawnNvgBino) then {
	player addWeapon "Integrated_NVG_F";
};
player addWeapon "Binocular";
player linkItem "ItemGPS";

// Infamy Ready To Roll Stuff
if (license_civ_rebel) then {
	if (37 in life_infamy_talents) then {
		[true,"defib",1] call life_fnc_handleInv;
		[true,"redgull",3] call life_fnc_handleInv;
		[true,"firstAidKit",2] call life_fnc_handleInv;
	};

	private _weapon = "";
	private _magazine = "30Rnd_9x21_Mag";
	private _asy_player = player;

	if (38 in life_infamy_talents && !(39 in life_infamy_talents)) then {
		_weapon = "hgun_Rook40_F";
		_asy_player addWeapon _weapon;
		_asy_player addHandgunItem _magazine;
	};
	if (39 in life_infamy_talents) then {
		_weapon = "hgun_PDW2000_F";
		_asy_player addWeapon _weapon;
		_asy_player addPrimaryWeaponItem _magazine;
	};

	if !(_weapon isEqualTo "") then {
		_asy_player addItemToUniform _magazine;
		_asy_player addItemToUniform _magazine;
	};
};

[true] call life_fnc_saveGear;
[uniform player, "setUniform", ""] call life_fnc_clothingTextures;