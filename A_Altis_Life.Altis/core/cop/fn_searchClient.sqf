// File: fn_searchClient.sqf
// Author: Tonic
// Description: Searches the player and he returns information back to the player.

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
  ["_cop",objNull,[objNull]]
];

if (isNull _cop) exitWith {};

private _inv = [];
private _clothes = [];
private _robber = false;
private _runner = false;
private _seizableMoney = 0;
private _val = 0;
private _licenses = "";
private _illegalExempt = if (SRV_governorData param [3, false]) then {life_governorLegalisableItems} else {[]};

// Illegal items
{
  _x params ["_item"];
	private _val = missionNamespace getVariable format ["life_inv_%1", _item];
	if ((_val > 0) && !(_item in _illegalExempt)) then {
		_inv pushBack [_item, _val];
	};
} forEach (["getIllegalItems"] call life_fnc_virtItemCfg);

// Licenses
if (license_civ_bounty) then {missionNamespace setVariable ["license_civ_gun",true]};
{
  _x params ["_license","_side"];
	_val = missionNamespace getVariable [_license, false];
	if (!isNil "_val") then {
		if (_val && _side isEqualTo "civ") then {
			_licenses = _licenses + (["varToStr", _license] call life_fnc_licenseCfg) + "<br/>";
		};
	};
} forEach life_licenses;

// Clothing
{
	private _item = _x;
	if (_item in ["V_HarnessOGL_brn","U_B_CombatUniform_mcam_worn","U_I_CombatUniform_shortsleeve","U_BG_Guerrilla_6_1","U_Rangemaster","V_TacVest_gen_F","V_HarnessOGL_ghex_F","V_HarnessOGL_gry"]) then {
		private _clothingExists = _clothes findIf {(_x select 0) isEqualTo _item};

		if (_clothingExists isEqualTo -1) then {
			_clothes pushBack [_item,1];
		} else {
			_clothes set [_clothingExists, [_item,((_clothes select _clothingExists) select 1) + 1]];
		};
	};
} forEach ([uniform player,vest player] + (items player));

private _illegalActivity = "";

// Drug trace
if (time - (player getVariable ["ga_drugtrace", -1000]) < 400) then {
	if (life_cash > 0) then {_seizableMoney = life_cash};
	life_cash = 0;
	life_ucashCacheC = ((life_cash / 2) + 5);
	[0] call life_fnc_CLupdatePartial;
	[[getPlayerUID player, "ga_drugtrace", -1000], "TON_fnc_varPersist", 2] spawn life_fnc_MP;
	_illegalActivity = "drugRunner";
};

// Bank trace
if (time - (player getVariable ["ga_banktrace", -1000]) < 400) then {
	if (life_cash > 0) then {_seizableMoney = life_cash};
	life_cash = 0;
	life_ucashCacheC = ((life_cash / 2) + 5);
	[0] call life_fnc_CLupdatePartial;
	[[getPlayerUID player, "ga_banktrace", -1000], "TON_fnc_varPersist", 2] spawn life_fnc_MP;
	_illegalActivity = "bankRobber";
};

// Chop trace
if (time - (player getVariable ["ga_choptrace", -1000]) < 200) then {
	if (life_cash > 0) then {_seizableMoney = life_cash};
	life_cash = 0;
	life_ucashCacheC = ((life_cash / 2) + 5);
	[0] call life_fnc_CLupdatePartial;
	[[getPlayerUID player, "ga_choptrace", -1000], "TON_fnc_varPersist", 2] spawn life_fnc_MP;
	_illegalActivity = "vehicleChop";
};

life_lastPersistVar = ["", time];

// Recently robbed gas station
if !(life_use_atm) then {
	if (life_cash > 0) then {_seizableMoney = life_cash};
	life_cash = 0;
	life_ucashCacheC = ((life_cash / 2) + 5);
	[0] call life_fnc_CLupdatePartial;
	_illegalActivity = "gasStationRobber";
};

private _newPlayer = if (A_stats_civTime < 1440) then {"(NEW PLAYER)"} else {""};

life_gang_data params [
	"",
	["_myGangName", "", [""]],
	""
];

[[player, _inv, _clothes, _illegalActivity, _licenses, _seizableMoney, life_alcohol_level, life_drug_level, _newPlayer, _myGangName], "life_fnc_copSearch", _cop] spawn life_fnc_MP;
