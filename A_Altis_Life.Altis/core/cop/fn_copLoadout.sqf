// File: fn_copLoadout.sqf
// Author: Tonic
// Description: Loads the cops out with the default gear.

private _handle = [] spawn life_fnc_stripDownPlayer;
waitUntil {scriptDone _handle};

if (life_isDetective) exitWith {
	[] call life_fnc_detectiveGear;
};

// Load player with default cop gear.

player forceAddUniform "U_Rangemaster";
if (life_inv_debitcard isEqualTo 0) then { [true,"debitcard",1] call life_fnc_handleInv; };
player addVest "V_tacVest_blk_police";
player addWeapon "Integrated_NVG_F"; player linkItem "ItemGPS";
player addHeadgear "H_Cap_police";
player linkItem "ItemMap";
player linkItem "ItemCompass";
player addWeapon "Binocular";
player linkItem "ItemGPS";

[] call life_fnc_giveMedkits;

player addMagazines ["30Rnd_9x21_Mag", 3];
player addMagazines ["SmokeShell", 2];
player addWeapon "hgun_P07_F";
player addHandgunItem "muzzle_snds_L";

switch (true) do {
	case (42 in life_cop_talents && (call life_copLevel) >= 5): {
		[player, "arifle_MXM_Black_F", 6, "30Rnd_65x39_caseless_black_mag"] call BIS_fnc_addWeapon;
		player addMagazines ["30Rnd_65x39_caseless_black_mag", 2];
	};
	case (41 in life_cop_talents && (call life_copLevel) >= 4): {
		[player, "arifle_MX_Black_F", 6, "30Rnd_65x39_caseless_black_mag"] call BIS_fnc_addWeapon;
		player addMagazines ["30Rnd_65x39_caseless_black_mag", 2];
	};
	case ((call life_copLevel) >= 2): {
		[player, "arifle_SPAR_01_blk_F", 6, "30Rnd_556x45_Stanag"] call BIS_fnc_addWeapon;
		player addMagazines ["30Rnd_556x45_Stanag", 2];
	};
	default {
		[player, "SMG_05_F", 7, "30Rnd_9x21_Mag_SMG_02_Tracer_Yellow"] call BIS_fnc_addWeapon;
	};
};



player addPrimaryWeaponItem "optic_ACO_grn_smg";
private _uniformTextureIndex = if (call life_copLevel isEqualTo 1) then {63} else {call life_copLevel};
[uniform player, "setIdx", _uniformTextureIndex] call life_fnc_clothingTextures;
life_uniformBackpack_skins = [_uniformTextureIndex, -1];

[false] call life_fnc_saveGear;
