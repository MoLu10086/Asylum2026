// File: fn_clearVehicleAmmo.sqf
// Author: Tonic
// Description: Clears the vehicle of ammo types that we don't want.
// Use: (vehicle player) magazinesTurret [-1 or 0, etc];

params [
	["_vehicle", objNull, [objNull]]
];

if (isNull _vehicle) exitWith {};

private _magTurrets = switch (typeOf _vehicle) do {
	case ("B_Plane_Fighter_01_F"): {[
		["magazine_Fighter01_Gun20mm_AA_x450", -1],
		["Laserbatteries", -1],
		["240Rnd_CMFlare_Chaff_Magazine", -1],
		["PylonRack_Missile_AMRAAM_D_x1", -1],
		["PylonRack_Missile_AGM_02_x2", -1],
		["PylonMissile_Missile_BIM9X_x1", -1],
		["PylonMissile_Missile_AMRAAM_D_INT_x1", -1],
		["PylonMissile_Bomb_GBU12_x1", -1]
	]};

	case ("I_Plane_Fighter_04_F"): {[
		["magazine_Fighter04_Gun20mm_AA_x250", -1],
		["Laserbatteries", -1],
		["240Rnd_CMFlare_Chaff_Magazine", -1],
		["PylonMissile_Missile_BIM9X_x1", -1],
		["PylonRack_Missile_AGM_02_x1", -1],
		["PylonRack_Missile_AMRAAM_C_x1", -1]
	]};

	case ("I_Plane_Fighter_03_CAS_F"): {[
		["300Rnd_20mm_shells", -1],
		["2Rnd_LG_scalpel", -1],
		["2Rnd_AAA_missiles", -1],
		["2Rnd_GBU12_LGB_MI10", -1],
		["120Rnd_CMFlare_Chaff_Magazine", -1]
	]};

	case ("B_Boat_Armed_01_minigun_F"): {[
		["96Rnd_40mm_G_belt", 0]
	]};

	case ("O_Heli_Attack_02_black_F"): {[
		["250Rnd_30mm_APDS_shells", 0],
		["8Rnd_LG_scalpel", 0],
		["38Rnd_80mm_rockets", 0]
	]};

	case ("B_Heli_Transport_01_F"): {[
		["2000Rnd_65x39_Belt_Tracer_Red", 1],
		["2000Rnd_65x39_Belt_Tracer_Red", 2]
	]};

	case ("B_Heli_Transport_01_camo_F"): {[
		["2000Rnd_65x39_Belt_Tracer_Red", 1],
		["2000Rnd_65x39_Belt_Tracer_Red", 2]
	]};

	case ("B_Heli_Attack_01_F"): {[
		["1000Rnd_20mm_shells", 0],
		["4Rnd_AAA_missiles", 0],
		["24Rnd_PG_missiles", 0]
	]};

	case ("I_Plane_Fighter_03_CAS_F"): {[
		["250Rnd_30mm_APDS_shells", 0],
		["8Rnd_LG_scalpel", 0],
		["38Rnd_80mm_rockets", 0]
	]};

	case ("O_APC_Wheeled_02_rcws_v2_F"): {[
		["200Rnd_127x99_mag_Tracer_Green", 0],
		["96Rnd_40mm_G_belt", 0]
	]};

	case ("I_APC_Wheeled_03_cannon_F"): {[
		["140Rnd_30mm_MP_shells_Tracer_Yellow", 0],
		["60Rnd_30mm_APFSDS_shells_Tracer_Yellow", 0],
		["200Rnd_762x51_Belt_Yellow", 0],
		["2Rnd_GAT_missiles", 0]
	]};

	case ("I_Heli_light_03_F"): {[
		["5000Rnd_762x51_Yellow_Belt", -1],
		["5000Rnd_762x51_Belt", -1],
		["24Rnd_missiles", -1]
	]};

	case ("B_T_UAV_03_F"): {[
		["6Rnd_LG_scalpel", 0],
		["24Rnd_missiles", 0]
	]};
	default {[]};

	case ("B_Heli_Attack_01_F"): {[
		["1000Rnd_20mm_shells", 0],
		["4Rnd_AAA_missiles", 0],
		["24Rnd_PG_missiles", 0]
	]};
	default {[]};
};

{
	_x params ["_magName", "_turretPath"];
	_vehicle removeMagazinesTurret [_magName, [_turretPath]];
} forEach _magTurrets;

clearWeaponCargoGlobal _vehicle;
clearMagazineCargoGlobal _vehicle;
clearItemCargoGlobal _vehicle;
