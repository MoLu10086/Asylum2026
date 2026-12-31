// File: fn_onPlayerKilledDomination.sqf
// Author: Tonic
// Description: When the player dies collect various information about that player and pull up the death dialog / camera functionality.

params [
	["_unit", objNull, [objNull]],
	["_killer", objNull, [objNull]]
];

life_primaryWeaponOnDeath = [primaryWeapon _unit, primaryWeaponItems _unit];

while {dialog} do {closeDialog 0};
if ((call life_adminLevel) isEqualTo 0) then {(findDisplay 49) closeDisplay 1;};

2 cutRsc ["ga_playerHUD", "PLAIN"];
disableSerialization;

if (life_clothing_store isEqualTo "" && !life_inEvent) then {
	if (life_activeSWAT || life_eviSpawn || life_activeEnhancedResponse) exitWith {life_deadcop_gear = [_unit] call life_fnc_fetchDeadGear;};
	life_dead_gear = [_unit] call life_fnc_fetchDeadGear;
};

// A fresh death earns a fresh Gear Up rebuy.
life_regeared = false;

life_respawned = false;
life_isDead = true;
life_inCombat = false;
life_isDowned = false;

if (player getVariable ["ga_downed", false]) then {player setVariable ["ga_downed", false, true]};

private _unitName = profileName;
private _unitPlayerID = getPlayerUID _unit;
private _killerName = name _killer;
private _isWarKill = ((_killer getVariable ["gang_data", []] isNotEqualTo []) && {(_killer getVariable ["gang_data", [-1]] select 0) in life_gang_wars});

private _killerRemoteStats = [];
private _killerStatArr = [];
private _killerVehicle = typeOf _killer;

private _isHeadshotFnc = {
	params [["_unit", objNull, [objNull]]];
	([_unit getHitPointDamage "hitface", _unit getHitPointDamage "hitneck", _unit getHitPointDamage "hithead"] findIf {_x >= 0.95}) isNotEqualTo -1
};

private _holdingFlag = (life_dominatonCTF param [0, false]);
private _ctfFlag = (life_dominatonCTF param [1, objNull]);
if (_holdingFlag && !isNull _ctfFlag && (call life_fnc_isDominationActive)) then {
    ["captureFlagDrop", [SRV_dominationCTF]] spawn life_fnc_dominationMission;
};

if !(isNull objectParent player) then {
	private _vehicle = vehicle player;

	life_dynamicMap_lastVehicle = _vehicle;
	[_vehicle] spawn life_fnc_dynamicMapVehicleFix;
};

private _containers = nearestObjects [getPosATL _unit, ["WeaponHolderSimulated"], 5];
{deleteVehicle _x;} forEach _containers;

private _partialMode = -1;

switch (playerSide) do {
	case civilian: {
		[_unit] spawn life_fnc_dropItems;
		life_gear = [[[],[],[],["U_C_Poloshirt_blue",[]],[],[],"","",[],["ItemMap","","","ItemCompass","ItemWatch",""]],[[],0],[-1,-1]];
		life_ses_last_pos = [];
		_partialMode = 11;
	};

	case west: {
		if (str player in ["cop_detective_1", "cop_detective_2", "cop_detective_3"]) exitWith {};
		life_gear = [[["SMG_05_F","","","optic_ACO_grn_smg",["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",30],[],""],[],["hgun_P07_F","muzzle_snds_L","","",["30Rnd_9x21_Mag",30],[],""],["U_BG_Guerrilla_6_1",[]],["V_Rangemaster_belt",[["30Rnd_9x21_Mag",1,30],["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",1,30]]],[],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]],[[],0],[-1,-1]];
		_partialMode = 12;
	};

	case independent: {
		life_gear = [[[],[],[],["U_Marshal",[]],[],["B_Messenger_Black_F",[]],"","G_Respirator_white_F",[],["ItemMap","ItemGPS","","","","Integrated_NVG_F"]],[[],0],[-1,-1]];
		_partialMode = 13;
	};
};

life_lastSynced_gear = format ["%1", life_gear];
if !(_partialMode isEqualTo -1) then {[_partialMode] call life_fnc_ClupdatePartial};

// Display death in chat
private _extra = switch (true) do {

	// Cop Lethal
	case ((side _killer isEqualTo west) && (_killer getVariable ["ga_showrank",true])): {
		[west, _killer] call life_fnc_getRankString;
	};

	// Gang group tag
	case (side _killer isEqualTo civilian): {
		(group _killer) getVariable ["ga_grpTag",""];
	};

	case (_killerVehicle in ["B_G_Offroad_01_armed_F","I_C_Offroad_02_LMG_F","O_LSV_02_armed_F"] && {!isNull gunner _killer}): {
		(group (gunner _killer)) getVariable ["ga_grpTag",""];
	};

	default {""};
};

private _groupTag = switch (true) do {
	case (playerSide isEqualTo civilian && !((group player) getVariable ["ga_grpTag", ""] isEqualTo "")): {(group player) getVariable "ga_grpTag"};
	case (playerSide isEqualTo west && ASY_Server isEqualTo 2 && (call life_fnc_isDominationActive)): {"SRT Trooper "};
	case (playerSide isEqualTo west && player getVariable ["ga_showrank", true]): {[west, player] call life_fnc_getRankString};
	case (playerSide isEqualTo independent): {[independent, player] call life_fnc_getRankString};
	default {""};
};

switch (true) do {
	case (_killerVehicle in ["B_G_Offroad_01_armed_F","I_C_Offroad_02_LMG_F","O_LSV_02_armed_F"] && {!isNull gunner _killer}): {
		[[0, format ["%1%2 was killed by %3%4.", _groupTag, profileName, _extra, name (gunner _killer)]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
	};
	case !(_killer isEqualTo _unit || !(isPlayer _killer)): {
		if (_isWarKill) then {
			[[0, format ["%1%2 was killed by enemy gang member %3%4.", _groupTag, _unitName, _extra, _killerName]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
		} else {
			[[0, format ["%1%2 was killed by %3%4.", _groupTag, _unitName, _extra, _killerName]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
		};
	};
	case (_killer isEqualTo _unit && !isNil "life_suicide"): {
		[[0, format ["%1%2 has taken their own life.", _groupTag, profileName]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
	};
	default {[[0, format ["%1 was killed.", profileName]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;}
};

// Death logging
switch (true) do {
	// Player killed themself
	case (_killer isEqualTo _unit && !isNil "life_suicide"): {
		[["-KILLED-", _unit, _unitName, "took their own life."], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};

	// Player killed by another player
	case ((_killer isKindOf "CAManBase" && !(_killer isEqualTo _unit)) || (_killer isKindOf "LandVehicle" && {!(isNull gunner _killer)})): {
		private _killerWeapon = currentWeapon _killer;
		private _weaponDisplayName = getText (configFile >> "CfgWeapons" >> _killerWeapon >> "displayName");
		private _magCapacity = getNumber (configfile >> "CfgMagazines" >> currentMagazine _killer >> "count");
		if (_killer isKindOf "LandVehicle") then {_killer = gunner (vehicle _killer)};
		private _isAtWar = if (!(_killer getVariable ["gang_data", []] isEqualTo []) && {(_killer getVariable ["gang_data", [-1]] select 0) in life_gang_wars});
		private _hpKiller = ceil (round((1 - (damage _killer)) * 100));

		// Log for killer
		if (_killer getVariable ["ga_aMode", false]) then {
			[["-ADMINACTION-", _killer, name _killer, format ["(%1) killed %2 - %3 (%4) with admin-mode activated using a %5, Ammo: %9/%10, Distance: %6m. Killer: %7, Dead: %8", side _killer, profileName, _unitPlayerID, playerSide, _weaponDisplayName, floor (_unit distance _killer), getPosATL _killer, getPos _unit, _killer ammo _killerWeapon, _magCapacity]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		} else {
			//[["-KILLED-", _killer, name _killer, format ["(%5) killed %1 (%2) (%6) with a %3, Ammo: %9/%10, DIST: %4m. Killer: %7, Dead: %8, In War: %11                                               ", _unitName, _unitPlayerID, _weaponDisplayName, floor (_unit distance _killer), side _killer, playerSide, getPosATL _killer, getPosATL _unit, _killer ammo _killerWeapon, _magCapacity, _isAtWar]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
			[["-KILLED-", _killer, name _killer, format ["(%5) killed %1 (%2) (%6) with a %3, Ammo: %9/%10, DIST: %4m. Killer: %7, Dead: %8, In War: %11, Group: (%12), Headshot: %13, Killer Health: %14", _unitName, _unitPlayerID, _weaponDisplayName, floor (_unit distance _killer), side _killer, playerSide, getPosATL _killer, getPosATL _unit, _killer ammo _killerWeapon, _magCapacity, _isAtWar, _groupName, [_unit] call _isHeadshotFnc, _hpKiller]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};
	};

	// Error death
	default {
		[["-KILLED-", _unit, _unitName, format ["was killed. Dead: %1", getPos _unit]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};
};


// Domination
if ((call life_fnc_isDominationActive) || ((playerSide isEqualTo west) && player getVariable ["ga_srtActive",false])) then {

	// Lost gulag
	if (life_dominationGulagData param [2, false]) exitWith {
		if (getPlayerUID _killer in SRV_dominationGulagPlayers) then {
			[["wonGulag", []], "life_fnc_dominationGulag", _killer] spawn life_fnc_MP;
			["lostGulag", []] spawn life_fnc_dominationGulag;
		};
	};

	private _isKillerCiv = side _killer isEqualTo civilian;
	private _notInOurGang = ((_killer getVariable ["gang_data", [-1]] param [0, -1]) isNotEqualTo (life_gang_data param [0, 0]));
	private _isOfficers = ((side _killer isEqualTo west) && (playerSide isEqualTo west));

	life_dominationGulagData = +[life_dead_gear, getPosATL _unit, false];

	if (_unit isNotEqualTo _killer && _notInOurGang && !_isOfficers && ((getPos _killer inPolygon life_dominationPoly) && (getPos _unit inPolygon life_dominationPoly))) then {

		// Bonuses
		private _hotZoneBonus = ((_unit inArea "domination_hotzone") && (_killer inArea "domination_hotzone"));
		private _hardPointBonus = ((_unit inArea "domination_hardpoint") && (_killer inArea "domination_hardpoint"));
		private _distanceBonus = ((_killer distance2D _unit) >= 200);
		private _heightBonus = ((getPosATL (vehicle _unit) param [2, 0]) >= 100);
		private _isHVTbonus = (_killer getVariable ["ga_domination_HVT", [false, false, -1, "", objNull]] param [0, false]);
		private _killstreakBonus = ((_killer getVariable ["ga_domKillstreak", 0]) >= 3);
		private _rippedArmor = (!(isNull objectParent player) && ((typeOf vehicle player) in ["O_MRAP_02_F", "B_MRAP_01_F", "I_MRAP_03_F"]));
		private _bonusType = if !(_isKillerCiv) then {"money"} else {"blood money"};
		private _isHeadshot = [_unit] call _isHeadshotFnc;

		life_lastKiller = getPlayerUID _killer;

		private _bonusType = switch (true) do {
			case (_distanceBonus): {"distance"};
			case (_hotZoneBonus): {"hotzone"};
			case (_heightBonus): {"height"};
			case (_isHVTbonus): {"hvt"};
			case (_hardPointBonus): {"hardpoint"};
			default {""};
		};

		_killerRemoteStats pushBack [0, 0, false, [
			[11, 1, (_distanceBonus || _hotZoneBonus || _heightBonus || _isHVTbonus || _hardPointBonus), [], [_bonusType, (_killer distance2D _unit), profileName, _rippedArmor, getPlayerUID _killer, _isHeadshot, (side _unit isEqualTo west), objectParent _unit, (_unit getVariable ["ga_domPing", 0] >= 100), _isHVTbonus]], // dom kill
			[5, 5] // War rating +5
		]];

		[0, 0, false, [
			[10, 1], // dom death
			[5, -5] // -5 war rating
		]] call life_fnc_updateRemoteStat; // dom death and loss war rating

		// HVT mission
		if (_isKillerCiv && (_unit getVariable ["ga_domination_HVT", [false, false, -1, "", objNull]] param [0, false])) then {
			[["killedHVT", [_killer, _unit]], "life_fnc_dominationMission", _killer] spawn life_fnc_MP;
		};
	};
};

removeAllWeapons player;
private _clear = nearestObjects [_unit, ["WeaponHolderSimulated"], 3];
{deleteVehicle _x} forEach _clear;

"RadialBlur" ppEffectEnable false;
disableUserInput false;

if !(_unit getVariable ["ga_name", ""] isEqualTo profileName) then {_unit setVariable ["ga_name", profileName, true]};
if !(_unit getVariable ["ga_group", grpNull] isEqualTo (group player)) then {_unit setVariable ["ga_group", group player, true]};
_unit setVariable ["ga_revivable", false, true];

{
	if !(isNil {_unit getVariable [_x, nil]}) then {_unit setVariable [_x, nil, true];};
} forEach ["ga_restrained","ga_escorting","ga_transporting","ga_can_revive","ga_disarmed"];

if !(isNull life_escort) then {[] call life_fnc_stopEscorting;};

if (playerSide isEqualTo west) then {
	private _spawnPoints = ([playerSide] call life_fnc_spawnPointCfg) apply {_x select 0};
	_spawnPoints deleteAt 0;

	private _nearSPIdx = _spawnPoints findIf {_unit distance (getMarkerPos _x) <= 100};

	if !(_nearSPIdx isEqualTo -1) then {
		(_spawnPoints select _nearSPIdx) spawn{
			life_disabled_spawns pushBackUnique _this;
			uiSleep 120;
			life_disabled_spawns = life_disabled_spawns - [_this];
		};
	};
};

// Send saved stats out
if !(_killerRemoteStats isEqualTo []) then {[[0, 0, false, _killerRemoteStats], "life_fnc_updateRemoteStat", _killer] spawn life_fnc_MP;};
if !(_killerStatArr isEqualTo []) then {[["", -1, _killerStatArr], "life_fnc_statArrUpdate", _killer] spawn life_fnc_MP;};

// Create a thread for something?
_unit spawn{
	waitUntil {!dialog};
	uiSleep 0.25; // Necessary because closeDialog is dumb
	createDialog "DeathScreen";
	(findDisplay 7300) displaySetEventHandler ["KeyDown", "(_this select 1) isEqualTo 1"]; // Block the ESC menu

	[] spawn life_fnc_deathScreen;

	disableSerialization;
	private _timer = (findDisplay 7300) displayCtrl 7301;
	private _respawnBtn = (findDisplay 7300) displayCtrl 7302;
	private _maxTime = time + (life_respawn_timer * 60);
	if ((SRV_dominationEvent select 0) && (_this inPolygon life_polygonDomination)) then {_maxTime = time + 15;};

	_respawnBtn ctrlEnable false;

	waitUntil {
		_timer ctrlSetStructuredText parseText format ["<t align='center'>Respawn Available in: %1</t>", [_maxTime - time, "MM:SS"] call BIS_fnc_secondsToString];
		round (_maxTime - time) <= 0 || isNull _this
	};

	_respawnBtn ctrlEnable true;
	_timer ctrlSetStructuredText parseText "<t align='center'>You can now respawn</t>";

	private _medic = "";
	private _medicName = "";
	private _maxTime = time + (life_death_timer * 60);

	waitUntil {
		if !(isNull life_medic_enroute) then {
			_medicName = if (side life_medic_enroute isEqualTo west) then {format ["APD Medic %1", name life_medic_enroute]} else {format ["AFD Medic %1", name life_medic_enroute]};
			_medic = format ["%1 is en-route!<br/>", _medicName];

			if ((!isNull life_medic_enroute) && !(alive life_medic_enroute)) then {
				[format ["%1 was killed enroute, you may respawn or request a new medic!", _medicName], "basic"] spawn life_fnc_handleMessage;
				player setVariable ["ga_medRequest", false];
				life_medic_enroute = objNull;
				_medic = "";
			};

			if (player getVariable ["ga_medRequest", false]) then {
				_respawnBtn ctrlEnable false;
			} else {
				_respawnBtn ctrlEnable true;
			};
		};

		_timer ctrlSetStructuredText parseText format ["<t align='center'>%2You will bleed to death in: %1</t>", [_maxTime - time, "MM:SS"] call BIS_fnc_secondsToString, _medic];
		(round (_maxTime - time) <= 0) || isNull _this || life_respawned
	};

	// The corpse can be deleted by the engine corpse manager before bleed-out ends; still run the normal respawn so the player is not left without a spawn menu.
	if !(life_respawned) then {
		life_respawned = true;
		[] call life_fnc_doRespawn;
	};
};

[_unit] call life_fnc_deathCamera;

asyv_hunger = 100;
asyv_thirst = 100;
life_carryWeight = 0;
if (player getVariable ["ga_domKillstreak", 0] >= 1) then {player setVariable ["ga_domKillstreak", 0, true]};

if !(isNil "life_actions") then {
	{_unit removeAction _x;} forEach life_actions;
	life_actions = [];
};

if !(playerSide isEqualTo civilian) then {
	[0] call life_fnc_ClupdatePartial;
};

// [life_sidechat] call life_fnc_manageSidechat;
