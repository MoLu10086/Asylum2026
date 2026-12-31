// File: fn_onTakeItem.sqf
// Author: Tonic
// Description: Blocks the unit from taking something they should not have.

params [
	["_unit", objNull, [objNull]],
	["_container", objNull, [objNull]],
	["_item", "", [""]]
];

if (isNull _unit || _item isEqualTo "") exitWith {};

if (playerSide isEqualTo independent || life_passiveModeJIP && {isClass (configFile >> "CfgWeapons" >> _item)}) exitWith {
	private _type = getNumber (configFile >> "CfgWeapons" >> _item >> "type");
	switch (_type) do {
		case 1: {[6, _item] call life_fnc_forceDropItem};
		case 2: {[8, _item] call life_fnc_forceDropItem};
		case 4: {[7, _item] call life_fnc_forceDropItem};
	};

	if (life_passiveModeJIP) then {["You cannot pick up a gun while in passive mode! You can disable it on your phone (Y).", "basic"] spawn life_fnc_handleMessage;};
};

// check if in prison,
if ((life_is_arrested select 0) isEqualTo 1) then {
	removeBackpack player;
	removeVest player;
	removeUniform player;
	player forceAddUniform "U_C_Scientist";
	["You're not allowed to pick that up!", "basic"] spawn life_fnc_handleMessage;
};

// replacement for weapon check for prisoners
if (((life_is_arrested select 0) isEqualTo 1) && (!life_laser_inprogress) && {isClass (configFile >> "CfgWeapons" >> _item)}) then {

	removeAllWeapons player;
	["You're not allowed to pick that up!", "basic"] spawn life_fnc_handleMessage;

};

// No playing w/ dead bodies
if (_container isKindOf "CAManBase" && !(alive _container)) exitWith {[_item, false, false, false, false] call life_fnc_handleItem;};

// Prevent decroation taking
if ((local _container) && (netid _container == "0:0") && !(_container getVariable ["ga_questloot", false])) exitWith {["You can't pick up decorations... sorry.", "basic"] spawn life_fnc_handleMessage;};

[["-TOOKITEM-", player, profileName, format ["Took %1 from %2 | Owners: %3 :: %4. Position: %5", _item, typeOf _container, _container getVariable ["ga_vehOwners", ["No Owner"]], [getWeaponCargo _container, getItemCargo _container, getBackpackCargo _container, getMagazineCargo _container] select {_x isNotEqualTo [[], []]}, getPosATL player]], "TON_fnc_logIt", false] call life_fnc_MP;

// 1-vest, 2-backpack, 3-uniform, 4-headgear, 5-goggles, 6-primary, 7-secondary, 8-handgun

switch (_item) do {
	// Exploit checks
	case "U_B_HeliPilotCoveralls": {if !(difficultyEnabledRTD) then {[3, _item] call life_fnc_forceDropItem;};};
	case "H_PilotHelmetHeli_O": {if !((vehicle player) isKindOf "Air") then {[4, _item] call life_fnc_forceDropItem;};};
	// Medic only
	case "V_PlateCarrierGL_blk": {if (call life_medicLevel < 6) then {[1, _item] call life_fnc_forceDropItem;};};
	// Crate unlocks
	case "U_O_CombatUniform_ocamo": {if (!(8 in life_lootRewards) && !(playerSide isEqualTo west)) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_O_PilotCoveralls": {if ([9, 49, 82, 83, 84, 92, 93, 94, 120 , 121] findIf {_x in life_lootRewards} isEqualTo -1 && !(playerSide isEqualTo west)) then {[3, _item] call life_fnc_forceDropItem;};};
	case "H_HelmetB_light": {if (!(6 in life_lootRewards)) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_HelmetB_light_snakeskin": {if (!(7 in life_lootRewards)) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_HelmetB_light_black": {if (!(6 in life_lootRewards) && !(7 in life_lootRewards)) then {[4, _item] call life_fnc_forceDropItem;};};
	// Donor1
	case "U_C_ArtTShirt_01_v6_F": {if (call life_donorLevel < 1) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_ArtTShirt_01_v1_F": {if (call life_donorLevel < 1) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_ArtTShirt_01_v3_F": {if (call life_donorLevel < 1) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_NikosAgedBody": {if !((getPlayerUID player) isEqualTo (SRV_governorData param [0, "GovUID"])) then {[3, _item] call life_fnc_forceDropItem;};};
	// Donor2
	case "H_Beret_blk": {if (call life_donorLevel < 2) then {[4, _item] call life_fnc_forceDropItem;};};
	case "U_C_ArtTShirt_01_v5_F": {if (call life_donorLevel < 2) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_ArtTShirt_01_v2_F": {if (call life_donorLevel < 2) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_ArtTShirt_01_v4_F": {if (call life_donorLevel < 2) then {[3, _item] call life_fnc_forceDropItem;};};
	// Donor3
	case "hgun_P07_blk_F": {if (call life_donorLevel < 3) then {[8, _item] call life_fnc_forceDropItem;};};
	case "SMG_03C_TR_camo": {if (call life_donorLevel < 3) then {[6, _item] call life_fnc_forceDropItem;};};
	case "SMG_03_TR_camo": {if (call life_donorLevel < 3) then {[6, _item] call life_fnc_forceDropItem;};};
	case "B_CivilianBackpack_01_Everyday_IDAP_F": {if (call life_donorLevel < 3) then {[2, _item] call life_fnc_forceDropItem;};};
	case "B_CivilianBackpack_01_Sport_Red_F": {if (call life_donorLevel < 3) then {[2, _item] call life_fnc_forceDropItem;};};
	case "U_I_E_ParadeUniform_01_LDF_F": {if (call life_donorLevel < 3) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_I_E_ParadeUniform_01_LDF_decorated_F": {if (call life_donorLevel < 3) then {[3, _item] call life_fnc_forceDropItem;};};
	case "H_ParadeDressCap_01_LDF_F": {if (call life_donorLevel < 3) then {[4, _item] call life_fnc_forceDropItem;};};
	// Donor4
	case "U_O_Wetsuit": {if (call life_donorLevel < 4) then {[3, _item] call life_fnc_forceDropItem;};};
	case "H_Beret_02": {if (call life_donorLevel < 4) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_Beret_Csat_01_F": {if (call life_donorLevel < 4) then {[4, _item] call life_fnc_forceDropItem;};};
	case "SMG_03C_TR_hex": {if (call life_donorLevel < 4) then {[6, _item] call life_fnc_forceDropItem;};};
	case "SMG_03_TR_hex": {if (call life_donorLevel < 4) then {[6, _item] call life_fnc_forceDropItem;};};
	case "B_CivilianBackpack_01_Everyday_Astra_F": {if (call life_donorLevel < 4) then {[2, _item] call life_fnc_forceDropItem;};};
	case "B_CivilianBackpack_01_Sport_Blue_F": {if (call life_donorLevel < 4) then {[2, _item] call life_fnc_forceDropItem;};};
	case "U_O_ParadeUniform_01_CSAT_F": {if (call life_donorLevel < 4) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_O_ParadeUniform_01_CSAT_decorated_F": {if (call life_donorLevel < 4) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_FormalSuit_01_blue_F": {if (call life_donorLevel < 4) then {[3, _item] call life_fnc_forceDropItem;};};
	case "H_ParadeDressCap_01_CSAT_F": {if (call life_donorLevel < 4) then {[4, _item] call life_fnc_forceDropItem;};};
	// Donor5
	case "B_CivilianBackpack_01_Everyday_Vrana_F": {if (call life_donorLevel < 5) then {[2, _item] call life_fnc_forceDropItem;};};
	case "B_CivilianBackpack_01_Sport_Green_F": {if (call life_donorLevel < 5) then {[2, _item] call life_fnc_forceDropItem;};};
	case "U_B_ParadeUniform_01_US_F": {if (call life_donorLevel < 5) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_B_ParadeUniform_01_US_decorated_F": {if (call life_donorLevel < 5) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_FormalSuit_01_khaki_F": {if (call life_donorLevel < 5) then {[3, _item] call life_fnc_forceDropItem;};};
	case "H_ParadeDressCap_01_US_F": {if (call life_donorLevel < 5) then {[4, _item] call life_fnc_forceDropItem;};};
	//case "U_O_Protagonist_VR": {if (call life_donorLevel < 5) then {[3, _item] call life_fnc_forceDropItem;};};
	case "H_EarProtectors_orange_F": {if (call life_donorLevel < 5) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_EarProtectors_red_F": {if (call life_donorLevel < 5) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_EarProtectors_white_F": {if (call life_donorLevel < 5) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_EarProtectors_yellow_F": {if (call life_donorLevel < 5) then {[4, _item] call life_fnc_forceDropItem;};};
	case "G_EyeProtectors_F": {if (call life_donorLevel < 5) then {[5, _item] call life_fnc_forceDropItem;};};
	case "G_EyeProtectors_Earpiece_F": {if (call life_donorLevel < 5) then {[5, _item] call life_fnc_forceDropItem;};};
	case "LMG_Mk200_black_F": {if (call life_donorLevel < 5) then {[6, _item] call life_fnc_forceDropItem;};};
	case "SMG_03C_TR_black": {if ((call life_donorLevel < 5 && playerSide isEqualTo civilian) || (call life_copLevel <= 2 && playerSide isEqualTo west)) then {[6, _item] call life_fnc_forceDropItem;};};
	case "SMG_03_TR_black": {if ((call life_donorLevel < 5 && playerSide isEqualTo civilian) || (call life_copLevel <= 2 && playerSide isEqualTo west)) then {[6, _item] call life_fnc_forceDropItem;};};
	case "H_HelmetB_light_wdl": {if (call life_donorLevel < 5) then {[4, _item] call life_fnc_forceDropItem;};};
	// Donor6
	case "H_Hat_Safari_olive_F": {if (call life_donorLevel < 6) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_Hat_Safari_sand_F": {if (call life_donorLevel < 6) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_construction_earprot_yellow_F": {if (call life_donorLevel < 6) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_construction_earprot_orange_F": {if (call life_donorLevel < 6) then {[4, _item] call life_fnc_forceDropItem;};};
	case "H_construction_earprot_black_F": {if (call life_donorLevel < 6) then {[4, _item] call life_fnc_forceDropItem;};};
	case "B_CivilianBackpack_01_Everyday_Black_F": {if (call life_donorLevel < 6) then {[2, _item] call life_fnc_forceDropItem;};};
	case "U_I_ParadeUniform_01_AAF_F": {if (call life_donorLevel < 6) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_I_ParadeUniform_01_AAF_decorated_F": {if (call life_donorLevel < 6) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_FormalSuit_01_gray_F": {if (call life_donorLevel < 6) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_FormalSuit_01_tshirt_gray_F": {if (call life_donorLevel < 6) then {[3, _item] call life_fnc_forceDropItem;};};
	case "H_ParadeDressCap_01_AAF_F": {if (call life_donorLevel < 6) then {[4, _item] call life_fnc_forceDropItem;};};
	// Donor7
	case "H_Beret_Colonel": {if (call life_donorLevel < 7) then {[4, _item] call life_fnc_forceDropItem;};};
	case "G_Goggles_VR": {if (call life_donorLevel < 7) then {[5, _item] call life_fnc_forceDropItem;};};
	case "U_B_Protagonist_VR": {if (call life_donorLevel < 7) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_O_Protagonist_VR": {if (call life_donorLevel < 7) then {[3, _item] call life_fnc_forceDropItem;};};
	//case "U_I_Protagonist_VR": {if (call life_donorLevel < 7) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_FormalSuit_01_black_F": {if (call life_donorLevel < 7) then {[3, _item] call life_fnc_forceDropItem;};};
	case "U_C_FormalSuit_01_tshirt_black_F": {if (call life_donorLevel < 7) then {[3, _item] call life_fnc_forceDropItem;};};
	// Donor8
	// Donor9
	// Donor10
	case "hgun_P07_khk_F": {if (call life_donorLevel < 10) then {[8, _item] call life_fnc_forceDropItem;};};
	// Subscriber
	case "srifle_DMR_03_F": {if ((call life_copLevel isEqualTo 0) && !(call life_subscribed)) then {[6, _item] call life_fnc_forceDropItem;};};
	case "arifle_MX_Black_F": {if ((call life_copLevel isEqualTo 0) && !(call life_subscribed)) then {[6, _item] call life_fnc_forceDropItem;};};

	//Prestige Suppressors
};

["deleteGear","You just picked up a domination item!"] spawn life_fnc_dominationEventGearCheck;
["triggerAction"] spawn life_fnc_initDominationEvent;


// UAV backpack checks
if (("UAV" in _item) && !(playerSide in [west, independent])) then {[2, _item] call life_fnc_forceDropItem;};

//Bipod
if (("bipod" in _item) && !(playerSide in [west])) then {[9, _item] call life_fnc_forceDropItem;};

// Get item type...
private _isPack = getNumber (configFile >> "CfgVehicles" >> _item >> "isBackpack");
private _itemType = getNumber (configFile >> "CfgWeapons" >> _item >> "ItemInfo" >> "type");

// Backpack dupe prevention
if (_isPack isEqualTo 1) exitWith {
	[] spawn{
		life_action_in_use = true;
		uiSleep 1.5;

		{
			if (isPlayer _x && _x != player && (backpack player != "") && ((backpackContainer _x) == (backpackContainer player))) exitWith {
				uiSleep 0.5;
				removeBackpack player;
				["The item you just picked up appears to have been duped. We've removed it and logged it. If you feel you have gotten this in error please make a compensation ticket on our forums with evidence.", "basic"] spawn life_fnc_handleMessage;
				[["-GEAREXPLOIT-", player, profileName, format["-- CAUGHT EXPLOITING (backpacks) -- Exploited with (%1) %2, tried to dupe backpacks", getPlayerUID _x, name _x]], "TON_fnc_logIt", false] call life_fnc_MP;
			};
		} forEach (player nearEntities ["Man",15]);

		if !(backpack player isEqualTo "") then {
			[backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
		};

		[false] call life_fnc_saveGear;
		[3] call life_fnc_ClupdatePartial;

		life_action_in_use = false;
	};
};

// Vest dupe prevention
if (_itemType isEqualTo 701) exitWith {
	[] spawn{
		life_action_in_use = true;
		uiSleep 1.5;

		{
			if (isPlayer _x && _x != player && (vest player != "") && ((vestContainer _x) == (vestContainer player))) exitWith {
				uiSleep 0.5;
				removeVest player;
				["The item you just picked up appears to have been duped. We've removed it and logged it. If you feel you have gotten this in error please make a compensation ticket on our forums with evidence.", "basic"] spawn life_fnc_handleMessage;
				[["-GEAREXPLOIT-", player, profileName, format["-- CAUGHT EXPLOITING (vests) -- Exploited with (%1) %2, tried to dupe vests", getPlayerUID _x, name _x]],"TON_fnc_logIt",false] call life_fnc_MP;
			};
		} forEach (player nearEntities ["Man",15]);

		[false] call life_fnc_saveGear;
		[3] call life_fnc_ClupdatePartial;

		life_action_in_use = false;
	};
};

// Uniform dupe prevention
if (_itemType isEqualTo 801) exitWith {
	[] spawn{
		life_action_in_use = true;
		uiSleep 1.5;

		{
			if (isPlayer _x && _x != player && (uniform player != "") && ((uniformContainer _x) == (uniformContainer player))) exitWith {
				uiSleep 0.5;
				removeUniform player;
				["The item you just picked up appears to have been duped. We've removed it and logged it. If you feel you have gotten this in error please make a compensation ticket on our forums with evidence.", "basic"] spawn life_fnc_handleMessage;
				[["-GEAREXPLOIT-", player, profileName, format["-- CAUGHT EXPLOITING (uniforms) -- Exploited with (%1) %2, tried to dupe uniforms", getPlayerUID _x, name _x]],"TON_fnc_logIt",false] call life_fnc_MP;
			};
		} forEach (player nearEntities ["Man",15]);

		if !(uniform player isEqualTo "") then {
			[uniform player, "setUniform", ""] call life_fnc_clothingTextures;
		};

		[false] call life_fnc_saveGear;
		[3] call life_fnc_ClupdatePartial;

		life_action_in_use = false;
	};
};


[false] call life_fnc_saveGear;

[] spawn{
	uiSleep 5;
	[3] call life_fnc_ClupdatePartial;
};
