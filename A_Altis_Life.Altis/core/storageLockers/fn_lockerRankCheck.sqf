// File: fn_lockerRankCheck.sqf
// Description: Checks classnames against the gear the player's police rank has access to.
// Returns the first classname they are not of rank for, "" when everything passes.
params [
	["_items", [], [[]]]
];

if !(playerSide isEqualTo west) exitWith {""};
if (_items isEqualTo []) exitWith {""};
if ((call life_copLevel) isEqualTo 0) exitWith {""};

private _allowed = [];
private _fnc_collect = {
	{
		_allowed pushBackUnique (toLower (_x select 0));
	} forEach _this;
};

{
	private _cfg = [_x] call life_fnc_weaponShopCfg;
	if (_cfg isEqualType []) then {(_cfg param [1, []]) call _fnc_collect;};
} forEach ["police_weapons", "police_equipment"];

private _addons = ["police_weapons"] call life_fnc_weaponAddons;
if (_addons isEqualType []) then {_addons call _fnc_collect;};

// Filter 5 returns every clothing filter, plus the civilian sets detectives get
private _clothing = [5] call life_fnc_clothing_cop;
if (_clothing isEqualType []) then {_clothing call _fnc_collect;};

// Standard issue from fn_copLoadout.sqf that no police shop sells
_allowed pushBackUnique (toLower "30Rnd_9x21_Mag_SMG_02_Tracer_Yellow");

// Standard issue from fn_detectiveGear.sqf that no police shop sells
if (life_isDetective) then {
	{
		_allowed pushBackUnique (toLower _x);
	} forEach [
		"U_B_CombatUniform_vest_mcam_wdl_f", "U_I_CombatUniform", "U_B_CTRG_Soldier_2_Arid_F", "U_B_CTRG_Soldier_Arid_F",
		"U_B_CTRG_Soldier_urb_2_F", "U_I_E_Uniform_01_sweater_F",
		"B_AssaultPack_blk", "B_AssaultPack_rgr", "B_AssaultPack_dgtl",
		"V_TacVest_camo", "V_TacVest_oli", "V_TacVest_khk", "V_TacVest_blk",
		"H_Watchcap_blk", "G_Bandanna_aviator",
		"arifle_SPAR_01_khk_F", "arifle_SPAR_01_snd_F", "arifle_TRG21_F", "arifle_TRG20_F", "arifle_Mk20_plain_F",
		"arifle_Mk20C_plain_F", "arifle_MX_F", "arifle_MXM_F",
		"30Rnd_556x45_Stanag_Sand", "30Rnd_65x39_caseless_mag",
		"optic_MRCO", "optic_Arco_lush_F"
	];
};

private _blocked = "";
{
	if !(_x isEqualTo "" || {(toLower _x) in _allowed}) exitWith {_blocked = _x;};
} forEach _items;

_blocked
