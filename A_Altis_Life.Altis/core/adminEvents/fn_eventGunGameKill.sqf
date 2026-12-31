// File: fn_eventGunGameKill.sqf
// Author: Henry
// Description: Keeps track of kills and assigns guns

// Init
params [
	["_target", objNull, [objNull]],
	["_progress", false, [false]],
	["_deadBody", objNull, [objNull]]
];

// Error checks
if (isNull _target) exitWith {};
if !(playerSide isEqualTo civilian) exitWith {};
if !(life_inEvent) exitWith {};

// Add or remove kills
if (_progress) then {

	// Promote
	life_gunGameKills = (life_gunGameKills + 1) min 15;
} else {

	// Setback
	//life_gunGameKills = (life_gunGameKills - 1) max 0;

	// Blackout screen
	cutText ["", "BLACK FADED"];
	0 cutFadeOut 7.5;

	// Setup respawn
	life_isDead = false;
	life_corpse = _deadBody;
	if !(isNull life_corpse) then {
		private _containers = nearestObjects [life_corpse, ["WeaponHolderSimulated"], 5];
		{deleteVehicle _x} forEach _containers;
		hideBody life_corpse;
	};
	if !(playerSide isEqualTo west) then {
		life_cash = 0;
		life_ucashCacheC = ((life_cash / 2) + 5);
	};

	// Reset red names
	{_x setVariable ["ga_aggressive", nil];} forEach allPlayers;

	waitUntil {alive player};

	// Init spawns
	private _asy_pos = ((["getLocationByID", (SRV_adminEvent select 3)] call life_fnc_eventCfg) select 2);
	if (!isNil "_asy_pos") then {
		while {_asy_pos isEqualTo ((["getLocationByID", (SRV_adminEvent select 3)] call life_fnc_eventCfg) select 2)} do {
			_asy_pos = [((["getLocationByID", (SRV_adminEvent select 3)] call life_fnc_eventCfg) select 2), 1, 250, 1, 0, 0, 0, [], ((["getLocationByID", (SRV_adminEvent select 3)] call life_fnc_eventCfg) select 2)] call BIS_fnc_findSafePos;
		};
		uiSleep ((random 3) + 2);
		player setPos _asy_pos;
	};

	life_deathCamera cameraEffect ["TERMINATE","BACK"];
	camDestroy life_deathCamera;

	player switchMove "amovpercmstpsnonwnondnon";
};

// Default setUnitLoadout
private _defaultGear = [[],[],[],["U_B_Wetsuit",[]],["V_TacVest_oli",[]],["B_Carryall_cbr",[]],"H_HelmetB_light","",[],["ItemMap","","","ItemCompass","ItemWatch","Integrated_NVG_F"]];

// Switch mode
private _nextGun = switch (life_gunGameKills) do {

	// Rpk
	case 0: {
		_defaultGear set [0, ["arifle_RPK12_F","","","",["75rnd_762x39_AK12_Mag_F",150],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["75rnd_762x39_AK12_Mag_F",2,150]]]];
		_defaultGear;
	};

	// Mk200
	case 1: {
		_defaultGear set [0, ["LMG_Mk200_F","","","optic_Arco",["200Rnd_65x39_cased_Box",200],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["200Rnd_65x39_cased_Box",2,200]]]];
		_defaultGear;
	};

	// LIM-85
	case 2: {
		_defaultGear set [0, ["LMG_03_F","","","optic_Arco",["200Rnd_556x45_Box_F",200],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["200Rnd_556x45_Box_F",2,200]]]];
		_defaultGear;
	};

	// Mk18
	case 3: {
		_defaultGear set [0, ["srifle_EBR_F","","","optic_Arco",["20Rnd_762x51_Mag",20],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["20Rnd_762x51_Mag",10,20]]]];
		_defaultGear;
	};

	// MXM
	case 4: {
		_defaultGear set [0, ["arifle_MSBS65_Mark_F","","","optic_Arco",["30Rnd_65x39_caseless_msbs_mag",30],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["30Rnd_65x39_caseless_msbs_mag",10,30]]]];
		_defaultGear;
	};

	// MX
	case 5: {
		_defaultGear set [0, ["arifle_MX_Black_F","","","optic_Arco",["30Rnd_65x39_caseless_mag",30],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["30Rnd_65x39_caseless_mag",10,30]]]];
		_defaultGear;
	};

	// MXC
	case 6: {
		_defaultGear set [0, ["arifle_MXC_Black_F","","","optic_Arco",["30Rnd_65x39_caseless_mag",30],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["30Rnd_65x39_caseless_mag",10,30]]]];
		_defaultGear;
	};

	// Katiba
	case 7: {
		_defaultGear set [0, ["arifle_Katiba_F","","","optic_Arco",["30Rnd_65x39_caseless_green",30],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["30Rnd_65x39_caseless_green",10,30]]]];
		_defaultGear;
	};

	// P90 ADR-97
	case 8: {
		_defaultGear set [0, ["SMG_03C_TR_khaki","","","",["50Rnd_570x28_SMG_03",50],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["50Rnd_570x28_SMG_03",10,50]]]];
		_defaultGear;
	};

	// Mk14 Hunter
	case 9: {
		_defaultGear set [0, ["srifle_DMR_06_hunter_F","","","optic_Arco",["10Rnd_Mk14_762x51_Mag",10],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["10Rnd_Mk14_762x51_Mag",10,10]]]];
		_defaultGear;
	};

	// Rahim
	case 10: {
		_defaultGear set [0, ["srifle_DMR_01_F","","","optic_Arco",["10Rnd_762x54_Mag",10],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["10Rnd_762x54_Mag",10,10]]]];
		_defaultGear;
	};

	// PDW2000
	case 11: {
		_defaultGear set [0, ["hgun_PDW2000_F","","","",["30Rnd_9x21_Mag",30],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["30Rnd_9x21_Mag",10,30]]]];
		_defaultGear;
	};

	// SDAR
	case 12: {
		_defaultGear set [0, ["arifle_sdar_F","","","",["20Rnd_556x45_UW_mag",20],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["20Rnd_556x45_UW_mag",10,20]]]];
		_defaultGear;
	};

	// Rook
	case 13: {
		_defaultGear set [2, ["hgun_Rook40_F","","","",["30Rnd_9x21_Mag",20],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["30Rnd_9x21_Mag",10,20]]]];
		_defaultGear;
	};

	// Zubr
	case 14: {
		_defaultGear set [2, ["hgun_Pistol_heavy_02_F","","","",["6Rnd_45ACP_Cylinder",6],[],""]];
		_defaultGear set [5, ["B_AssaultPack_khk",[["6Rnd_45ACP_Cylinder",10,6]]]];
		_defaultGear;
	};

	default {_defaultGear;};
};

// Check for winning kill
if (life_gunGameKills <= 14) then {

	// Assign next gun
	if !(SRV_adminEvent select 0) exitWith {};
	player setUnitLoadout _nextGun;
	if (sunOrMoon < 0.5) then {player action ["nvGoggles", player];};

	// Weapon notification
	if (_progress) then {
		[["Player Killed", 0.25, 0.25], [format ["Advanced to the next tier! %1/15", life_gunGameKills], 0.25, 0.25], [format ["%1", getText (configFile >> "CfgWeapons" >> currentWeapon player >> "DisplayName")], 0.25, 0.25, 7]] spawn BIS_fnc_EXP_camp_SITREP;
	} else {
		//[["You Were Killed", 0.25, 0.5], [format ["Demoted to previous tier! %1/15", life_gunGameKills], 0.25, 0.25], [format ["%1", getText (configFile >> "CfgWeapons" >> currentWeapon player >> "DisplayName")], 0.25, 0.25, 7]] spawn BIS_fnc_EXP_camp_SITREP;
	};

} else {

	if !(SRV_adminEvent select 0) exitWith {};

	// Broadcast winner
	[[2, player], "TON_fnc_eventGunGameSRV", 2] spawn life_fnc_MP;
};
