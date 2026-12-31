// File: fn_handleDowned.sqf
// Author: Paratus
// Description: Downed state for rubber bullets

params [
	["_source", objNull, [objNull]],
	["_shanked", false, [false]]
];

if ((call life_adminLevel) isEqualTo 0) then {(findDisplay 49) closeDisplay 1;};
if ((_source inPolygon (SRV_dominationEvent select 4)) && (SRV_dominationEvent select 0)) exitWith {};


private _vehSource = false;
private _asy_dmg = player;

private _sourceStatArr = [];
private _RemoteStats = [];

_asy_dmg setDamage 0;

if (isNull _source) exitWith {
	player allowDamage true;
	life_isDowned = false;
};

if !(!life_isDowned && alive player && isNull (findDisplay 7300)) exitWith {};
if (vehicle _source isKindOf "LandVehicle" && {driver (vehicle _source) isEqualTo _source}) then {
	_vehSource = true;
	[[0, format ["%1 has been run over by %2.",[profileName] call life_fnc_cleanName, [name _source] call life_fnc_cleanName]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
	if (alive _source && !(side _source isEqualTo west)) then {
		[["hit_and_run", _source], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP;
	};
} else {
	// Cop
	private _extra = switch (true) do {
		case ((side _source isEqualTo west) && (_source getVariable ["ga_showrank", true])): {
			[west, _source] call life_fnc_getRankString;
		};

		// Gang group tag
		case (side _source isEqualTo civilian): {
			(group _source) getVariable ["ga_grpTag",""];
		};

		case (typeOf _source in ["B_G_Offroad_01_armed_F","I_C_Offroad_02_LMG_F","O_LSV_02_armed_F"] && {!isNull gunner _source} && side _source isEqualTo civilian): {
			(group (gunner _source)) getVariable ["ga_grpTag",""];
		};

		default {""};
	};

	private _groupTag = switch (true) do {
		case (playerSide isEqualTo civilian && !((group player) getVariable ["ga_grpTag", ""] isEqualTo "")): {(group player) getVariable "ga_grpTag"};
		case (playerSide isEqualTo west && player getVariable ["ga_showrank", true]): {[west, player] call life_fnc_getRankString};
		case (playerSide isEqualTo independent): {[independent, player] call life_fnc_getRankString};
		default {""};
	};

	if ((side _source isEqualTo civilian) && (playerSide isEqualTo west)) then {
		_sourceStatArr pushBack ["civ_cops_downed", 1];
	};
 /* No for now
	if ((playerSide isEqualTo civilian) && (456 in life_completedLifetimeQuests) && ((round random 100) <= 5) && (life_inv_adrenalineShot >= 1)) then {
		[] spawn{
			uiSleep 5;
			[false, "adrenalineShot", 1] call life_fnc_handleInv;
			[] call life_fnc_adrenalineShotEffect;
		};
	};
*/
	if !(_shanked) then {
		if (isPlayer _source && !(_source isEqualTo player)) then {
			[[[0], format ["%1%2 was downed by %3%4.", _groupTag, profileName, _extra, name _source]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;

			_RemoteStats pushBack [16, 1, false, [], [profileName, false, true]];

			private _isAtWar = if (!(_source getVariable ["gang_data", []] isEqualTo []) && !(group _source isEqualTo group player) && {(_source getVariable ["gang_data", [-1]] select 0) in life_gang_wars});
			private _bounty = if (playerSide isEqualTo civilian) then {life_wantedAmount} else {0};

			// Log for downed player
			[["-DOWNED-", player, (profileName), format ["(%5) was downed by %1 (%2) (%6) with a %3, DIST: %4m. Shooter: %7, Target: %8, In War: %9, Bounty: %10", (name _source), (getPlayerUID _source), (getText (configFile >> "CfgWeapons" >> (currentWeapon (vehicle _source)) >> "DisplayName")), (floor(player distance _source)), (side player), (side _source), getPos _source, getPosATL player, _isAtWar, [_bounty] call life_fnc_numberText]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

			// Log for downing player
			[["-DOWNED-", _source, (name _source), format ["(%5) downed %1 (%2) (%6) with a %3, DIST: %4m. Shooter: %7, Target: %8, In War: %9", (profileName), (getPlayerUID player), (getText (configFile >> "CfgWeapons" >> (currentWeapon (vehicle _source)) >> "DisplayName")), (floor(player distance _source)), (side _source), (side player), getPos _source, getPosATL player, _isAtWar]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};
	} else {
		[["-SHANKED-", _source, (name _source), format ["(%1) shanked %2 (%3) (%4).", side _source, (profileName), (getPlayerUID player), playerSide]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};
};

if !(_sourceStatArr isEqualTo []) then {[["", -1, _sourceStatArr], "life_fnc_statArrUpdate", _source] spawn life_fnc_MP;};
if !(_RemoteStats isEqualTo []) then {[[0, 0, false, _RemoteStats], "life_fnc_updateRemoteStat", _source] spawn life_fnc_MP;};

if !(isNull (player getVariable ["ga_escortObj", objNull])) then {[] call life_fnc_stopEscorting;};
if (player getVariable ["ga_escorting",false]) then {
	private _escort = player getVariable ["ga_escortee", objNull];
	[[], "life_fnc_stopEscorting", _escort, false, false] spawn life_fnc_MP;
};

// Unlock controls when downed
if !(isNull objectParent player) then {
	private _vehicle = vehicle player;
	if (player isEqualTo (driver _vehicle)) then {
		if (_vehicle isKindOf "Helicopter") then {
			[[_vehicle],"TON_fnc_enableCoPilot", 2] spawn life_fnc_MP;
		};
	};
};

life_isDowned = true;
player setVariable ["ga_downed", true, true];
player setVariable ["ga_adrenaline", false, true];
player setUnconscious true;
disableUserInput true;

private _hndlBlur = ppEffectCreate ["DynamicBlur", 501];
_hndlBlur ppEffectEnable true;
_hndlBlur ppEffectAdjust [5];
_hndlBlur ppEffectCommit 0;

private _hndlBlack = ppEffectCreate ["colorCorrections", 1501];
_hndlBlack ppEffectEnable true;
_hndlBlack ppEffectAdjust [1.0, 1.0, 0.0, [0, 0, 0, 0.9], [1.0, 1.0, 1.0, 1.0],[1.0, 1.0, 1.0, 0.0]];
_hndlBlack ppEffectCommit 0;
private _effects = true;
private _eff1 = 5;
private _eff2 = 0.9;
private _time = 0;
private _dead = false;
private _downed = true;

while {_downed} do {
	if (alive player) then {
		if ((_vehSource && _time isEqualTo 5) || (_time isEqualTo 60 && !(_vehSource)) || player getVariable ["ga_adrenaline", false]) exitWith {
			_downed = false;
			player setVariable ["ga_adrenaline", false]
		};
	} else {
		_downed = false;
		_dead = true;
	};

	if (_dead) exitWith {};
	_time = _time + 1;
	uiSleep 1;
};

[_hndlBlur, _hndlBlack, _eff1, _eff2, _effects] spawn{
	params ["_hndlBlur", "_hndlBlack", "_eff1", "_eff2", "_effects"];
	while {_effects} do {
		_eff1 = _eff1 - 0.025;
		_eff2 = _eff2 - 0.0045;

		_hndlBlur ppEffectAdjust [_eff1];
		_hndlBlur ppEffectCommit 0;

		_hndlBlack ppEffectAdjust [1.0, 1.0, 0.0, [0, 0, 0, _eff2], [1.0, 1.0, 1.0, 1.0],[1.0, 1.0, 1.0, 0.0]];
		_hndlBlack ppEffectCommit 0;

		uiSleep 0.01;
		if (_eff2 <= 0) then {_effects = false;};
	};
	ppEffectDestroy _hndlBlur;
	ppEffectDestroy _hndlBlack;
};

player setUnconscious false;
disableUserInput false;
disableUserInput true;
disableUserInput false;

if (stance player isEqualTo "STAND") then {
	player playMoveNow "AidlPercMstpSnonWnonDnon_G01";
} else {
	player playMoveNow "AmovPpneMstpSnonWnonDnon";
};

life_isDowned = false;
player setVariable ["ga_downed", false, true];
