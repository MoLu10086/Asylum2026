// File: fn_onPlayerKilled.sqf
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

if (life_phoneCallStatus isEqualTo 2) then {
	[["endPhoneCall", [life_phoneCallID, _unit]], "TON_fnc_handlePhoneCallSRV", 2] spawn life_fnc_MP;
	["phoneCallEnded"] call life_fnc_phoneCallClient;
};

life_respawned = false;
life_isDead = true;
life_inCombat = false;
life_isDowned = false;

if (player getVariable ["ga_downed", false]) then {player setVariable ["ga_downed", false, true]};
if (player getVariable ["ga_bombSquad", false]) then {player setVariable ["ga_bombSquad", false, true]};

private _unitName = profileName;
private _unitPlayerID = getPlayerUID _unit;
private _killerName = name _killer;
private _isWarKill = ((_killer getVariable ["gang_data", []] isNotEqualTo []) && {(_killer getVariable ["gang_data", [-1]] select 0) in life_gang_wars});
private _deadPlayerUniform = uniform _unit;

if (life_executioner isNotEqualTo []) then {
	private _killerName = life_executioner param [0, "Error: No Name"];
};

// Kill contract. The server holds the list and re-checks everything, so this only has to report the death.
if (!isNull _killer && {_killer isNotEqualTo _unit} && {playerSide isEqualTo civilian}) then {
	[["claim", [_unit, _killer]], "TON_fnc_bountyContractSRV", 2] spawn life_fnc_MP;
};

private _killerRemoteStats = [];
private _killerStatArr = [];
private _killerVehicle = typeOf _killer;

private _isHeadshotFnc = {
	params [["_unit", objNull, [objNull]]];
	([_unit getHitPointDamage "hitface", _unit getHitPointDamage "hitneck", _unit getHitPointDamage "hithead"] findIf {_x >= 0.95}) isNotEqualTo -1
};

if (_unit getVariable ["ga_blinded", false]) then {
	private _thread = [2] spawn life_fnc_blindfoldClient;
	waitUntil {scriptDone _thread};
};

private _holdingFlag = (life_dominatonCTF param [0, false]);
private _ctfFlag = (life_dominatonCTF param [1, objNull]);
if (_holdingFlag && !isNull _ctfFlag && (call life_fnc_isDominationActive)) then {
    ["captureFlagDrop", [SRV_dominationCTF]] spawn life_fnc_dominationMission;
};

if !(isNull objectParent player) then {
	private _vehicle = vehicle player;

	if (player isEqualTo (driver _vehicle)) then {
		[vehicle player, 900] call life_fnc_setVehicleIdle;
		if (_vehicle isKindOf "Helicopter") then {
			[[_vehicle],"TON_fnc_enableCoPilot", 2] spawn life_fnc_MP;
		};
	};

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
		life_gear = [[["SMG_05_F","","","optic_ACO_grn_smg",["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",30],[],""],[],["hgun_P07_F","muzzle_snds_L","","",["30Rnd_9x21_Mag",30],[],""],["U_Rangemaster",[]],["V_Rangemaster_belt",[["30Rnd_9x21_Mag",1,30],["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",1,30]]],[],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]],[[],0],[-1,-1]];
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
	case (playerSide isEqualTo west && ASY_Server isEqualTo 2 && (player getVariable ["ga_srtActive",false])): {"SRT Trooper "};
	case (playerSide isEqualTo west && player getVariable ["ga_showrank", true]): {[west, player] call life_fnc_getRankString};
	case (playerSide isEqualTo independent): {[independent, player] call life_fnc_getRankString};
	default {""};
};

// Get groupname for logging purposes
private _groupName = (randomized_life_group_list find life_my_gang) param [0, ""];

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
	case (_killer isEqualTo _unit): {
		[[0, format ["%1%2 has taken their own life.", _groupTag, profileName]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
	};
	case (life_killedByElectricChair): {
		[[0, format ["%1 was executed by electric chair", profileName]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
	};
	case (life_executioner isNotEqualTo []): {
		[[0, format ["%1%2 was %3 by %4.", _groupTag, profileName, (selectRandom ["eradicated", "annihilated", "obliterated", "assassinated", "terminated"]), (life_executioner param [0, "Killer"])]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
		life_executioner = [];
	};
	default {[[0, format ["%1 was killed.", profileName]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;}
};

// Death logging
switch (true) do {
	// Player killed themself
	case (_killer isEqualTo _unit): {
		[["-KILLED-", _unit, _unitName, "took their own life."], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};

	// Player killed by another player
	case ((_killer isKindOf "CAManBase" && !(_killer isEqualTo _unit)) || (_killer isKindOf "LandVehicle" && {!(isNull gunner _killer)})): {
		private _killerWeapon = currentWeapon _killer;
		private _weaponDisplayName = getText (configFile >> "CfgWeapons" >> _killerWeapon >> "displayName");
		private _magCapacity = getNumber (configfile >> "CfgMagazines" >> currentMagazine _killer >> "count");
		if (_killer isKindOf "LandVehicle") then {_killer = gunner (vehicle _killer)};
		private _isAtWar = (!(_killer getVariable ["gang_data", []] isEqualTo []) && {(_killer getVariable ["gang_data", [-1]] select 0) in life_gang_wars});
		//private _killerAggresive = _killer getVariable ["ga_aggressive", -300] > (time - 300);
		private _hpKiller = ceil (round((1 - (damage _killer)) * 100));

		// Log for killer
		if (_killer getVariable ["ga_aMode", false]) then {
			[["-ADMINACTION-", _killer, name _killer, format ["(%1) killed %2 - %3 (%4) with admin-mode activated using a %5, Ammo: %9/%10, Distance: %6m. Killer: %7, Dead: %8", side _killer, profileName, _unitPlayerID, playerSide, _weaponDisplayName, floor (_unit distance _killer), getpos _killer, getPos _unit, _killer ammo _killerWeapon, _magCapacity]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		} else {
			private _bounty = if (playerSide isEqualTo civilian) then {life_wantedAmount} else {0};
			[["-KILLED-", _killer, name _killer, format ["(%5) killed %1 (%2) (%6) with a %3, Ammo: %9/%10, DIST: %4m. Killer: %7, Dead: %8, In War: %11, Group: (%12), Headshot: %13, Killer Health: %14, Bounty: %15", _unitName, _unitPlayerID, _weaponDisplayName, floor (_unit distance _killer), side _killer, playerSide, getpos _killer, getPos _unit, _killer ammo _killerWeapon, _magCapacity, _isAtWar, _groupName, [_unit] call _isHeadshotFnc, _hpKiller, [_bounty] call life_fnc_numberText]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
			[[_unit], "life_fnc_wasAggressive", _killer] spawn life_fnc_MP;
		};

		if (_unit distance2D (getMarkerPos "gang_fortress_marker") <= 500 && (gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2, false]) then {
			if !((getPlayerUID player) in SRV_diedInGangFort) then {
				SRV_diedInGangFort pushBackUnique (getPlayerUID player);
				publicVariable "SRV_diedInGangFort";
			};
		};

		if (playerSide isEqualTo civilian) then {
			A_stats_civDeaths = A_stats_civDeaths + 1;
			["civ_deaths", 1] call life_fnc_statArrUpdate;
		};

		if (playerSide isEqualTo west) then {
			A_stats_copDeaths = A_stats_copDeaths + 1;
			["cop_deaths", 1] call life_fnc_statArrUpdate;
		};

		if (playerSide isEqualTo independent) then {
			["medic_deaths", 1] call life_fnc_statArrUpdate;
		};
	};

	// Error death
	default {
		[["-KILLED-", _unit, _unitName, format ["was killed. Dead: %1", getPos _unit]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};
};

//SRT
if (!(SRV_dominationEvent select 0) && (_killer getVariable ["ga_SRTActive", false]) && (side _unit isNotEqualTo west)) then {

		_killerRemoteStats pushBack [0, 0, false, [
			[11, 1], // dom kill
			[5, 5] // War rating +5
		]];
};

// Domination
if ((SRV_dominationEvent select 0) && (_killer inPolygon life_polygonDomination) && (_unit inPolygon life_polygonDomination)) then {

	private _isKillerCiv = side _killer isEqualTo civilian;
	private _notInOurGang = ((_killer getVariable ["gang_data", [-1]] param [0, -1]) isNotEqualTo (life_gang_data param [0, 0]));
	private _isOfficers = ((side _killer isEqualTo west) && (playerSide isEqualTo west));

	life_dominationGulagData = +[life_dead_gear, getPosATL _unit, false];

	if (_unit isNotEqualTo _killer && _notInOurGang && !_isOfficers && ((_killer inPolygon life_polygonDomination) && (_unit inPolygon life_polygonDomination))) then {

		// Bonuses
		private _hotZoneBonus = ((_unit inArea "domination_hotzone") && (_killer inArea "domination_hotzone"));
		private _hardPointBonus = ((_unit inArea "domination_hardpointMarker") && (_killer inArea "domination_hardpointMarker"));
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

private _getShouldGiveKillRewards = {
	params ["_killerUID"];

	if (_killerUID isEqualTo "") exitWith {false};

	private _killCache = (profileNamespace getVariable ["ga_asy_killCache", [ASY_instance_id, []]]) select 1;
	private _killCacheMap = createHashMapFromArray _killCache;
	private _nextRewardingKillTime = _killCacheMap getOrDefault [_killerUID, -1000];

	time > _nextRewardingKillTime;
};

private _updateKillRewardsCache = {
	params ["_killerUID"];

	private _killCache = (profileNamespace getVariable ["ga_asy_killCache", [ASY_instance_id, []]]) select 1;
	private _killCacheMap = createHashMapFromArray _killCache;
	private _secondsBetweenKills = 300;
	private _alreadyKilled = _killerUID in _killCacheMap;

	if (_alreadyKilled) then {
		private _nextRewardingKillTime = _killCacheMap getOrDefault [_killerUID, -1000];

		if (time > _nextRewardingKillTime) then {
			_killCacheMap set [_killerUID, time + _secondsBetweenKills];
		};
	} else {
		_killCacheMap set [_killerUID, time + _secondsBetweenKills];
	};

	profileNameSpace setVariable ["ga_asy_killCache", [ASY_instance_id, _killCacheMap toArray false]];
};

private _killerUID = getPlayerUID _killer;
private _shouldGiveKillRewards = [_killerUID] call _getShouldGiveKillRewards;

// Killed by cop stuff...
if ((side _killer isEqualTo west) && !(playerSide isEqualTo west)) then {
	if (!isNull _killer && {_killer != _unit}) then {
		_killerRemoteStats pushBack [3, 1];
	};
};

// Make the killer wanted
if (!isNull _killer && {!(_killer isEqualTo _unit) && alive _killer && (side _killer isEqualTo civilian) && !(_killer in (units group player))} && !life_inEvent && !(call life_fnc_isDominationActive)) then {
	if (vehicle _killer isKindOf "LandVehicle" && driver (vehicle _killer) isEqualTo _killer) then {
		[["hit_and_run", _killer],"TON_fnc_wantedAdd",false,false] spawn life_fnc_MP;
	} else {

		// Kill on civ
		_killerRemoteStats pushBack [1, 1];

		private _isWarKill = (!(call life_fnc_isDominationActive) && ((_killer getVariable ["gang_data", []] isNotEqualTo []) && {(_killer getVariable ["gang_data", [-1]] select 0) in life_gang_wars}));
		private _isHeadshot = [_unit] call _isHeadshotFnc;
		if (_isHeadshot) then {
			_killerRemoteStats pushBack [15, 1, false, [], [profileName, (playerSide isEqualTo west), _isWarKill, _isHeadshot]];
		};

		// Killed cop stat
		if (playerSide isEqualTo west) then {
			if (getPos _killer inPolygon life_jewelryEmporiumPoly) then {
				_killerStatArr pushBack ["copskilledjewelry", 1];
			};
			if (life_activeSWAT) then {
				_killerStatArr pushBack ["civ_cops_swatkilled", 1];
			};

			private _killedByArmedVehicle = _killerVehicle in ["B_G_Offroad_01_armed_F", "I_C_Offroad_02_LMG_F", "O_LSV_02_armed_F"];

			if (_shouldGiveKillRewards) then {
				private _infamyReward = 25;
				[_unit, _killer, _infamyReward, true] remoteExec ["TON_fnc_rewardInfamy", 2];
				[_killerUID] call _updateKillRewardsCache;
			};

			_killerRemoteStats pushBack [14, 0, _killedByArmedVehicle];
		};

		private _adminLevel = call life_adminLevel;
		if (_adminLevel isEqualTo 4) then {
			[["kill", "developer", 1], "life_fnc_handleQuest", _killer] spawn life_fnc_MP;
		};

		if (_adminLevel isEqualTo 3) then {
			[["kill", "admin", 1], "life_fnc_handleQuest", _killer] spawn life_fnc_MP;
		};

		// Killed by armed vehicle
		if (_killerVehicle in ["B_G_Offroad_01_armed_F", "I_C_Offroad_02_LMG_F", "O_LSV_02_armed_F"]) then {
			private _vehKillStat = switch (true) do {
				case (_killerVehicle isEqualTo "I_C_Offroad_02_LMG_F"): {"killsbyarmedjeep"};
				case (_killerVehicle isEqualTo "O_LSV_02_armed_F"): {"killsbyarmedquil"};
				case (_killerVehicle isEqualTo "B_G_Offroad_01_armed_F"): {"killsbyarmedoffroad"};
				default {""};
			};
			_killerStatArr pushBack [_vehKillStat, 1];
		};

		private _nearestRdmMarker = [life_warningMarkers, _unit] call BIS_fnc_nearestPosition;

		private _rdmMarkerRadius = switch (true) do {
			case ("drugrunner" in _nearestRdmMarker) : {50}; // drug runner
			case ("Dealer" in _nearestRdmMarker || "turf_drug" in _nearestRdmMarker || "wong_" in _nearestRdmMarker) : {6}; // drug dealer
			default {300}; // default
		};

		private _isWithinRdmArea = (_unit distance2D (getMarkerPos _nearestRdmMarker)) < _rdmMarkerRadius;
		private _isWarKill = (!(_killer getVariable ["gang_data", []] isEqualTo []) && {(_killer getVariable ["gang_data", [-1]] select 0) in life_gang_wars});
		private _isInRestrictedAreas = ((((getPosATL _killer) inPolygon life_drugPenPoly) && ((getPosATL _unit) inPolygon life_drugPenPoly)) || (((getPosATL _killer) inPolygon life_warzonePoly) && ((getPosATL _unit) inPolygon life_warzonePoly)));
		private _notInDominationZone = (!(getPos _unit inPolygon life_polygonDomination) && !(getPos _killer inPolygon life_polygonDomination));
		private _notGangMember = if ((_killer getVariable ["gang_data", []] isEqualTo []) || (life_gang_data isEqualTo [])) then {true} else {!((_killer getVariable ["gang_data", [-1]] select 0) isEqualTo (life_gang_data select 0))};
		private _isCivs = ((playerSide isEqualTo civilian) && (side _killer isEqualTo civilian));
		private _inActiveFortress = ((([["gang_fortress_marker"], 400, _killer] call life_fnc_inZone) && ([["gang_fortress_marker"], 400, _unit] call life_fnc_inZone)) && ((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2, false]));
		private _isBountyKill = if (!(((_killer getVariable ["ga_myBounties", []]) findIf {(getPlayerUID player) in _x}) isEqualTo -1) && side _killer isEqualTo civilian) then {true} else {false};
		// Quest Stuff
		[[_killer, _unit, playerSide, life_gang_data, (_killer getVariable ["gang_data", []]), _isWarKill, _isBountyKill, call life_copLevel, life_activeSWAT, _isHeadshot, (getPosATL _killer), (_killer distance2D _unit), _killerVehicle, (typeOf vehicle player), uniform _killer, _deadPlayerUniform ], "life_fnc_questPlayerKilled", _killer] spawn life_fnc_MP;

		// Reward infamy within illegal areas
		if (_shouldGiveKillRewards && {_isWithinRdmArea || _isInRestrictedAreas}) then {
			private _infamyReward = 25;
			[_unit, _killer, _infamyReward, true] remoteExec ["TON_fnc_rewardInfamy", 2];
			[_killerUID] call _updateKillRewardsCache;
		};

		// War kills
		if (_isCivs && _notInDominationZone && (_isWarKill || ((_isInRestrictedAreas || _inActiveFortress) && _notGangMember))) then {
			[["gang_homicide", _killer],"TON_fnc_wantedAdd",false,false] spawn life_fnc_MP;

			if (_shouldGiveKillRewards) then {
				private _killerNearCartel = !({(_killer distance getPos _x) <= 300} count [arms_flag, drug_flag, oil_flag, wongs_flag] isEqualTo 0);
				private _killedNearCartel = !({(_unit distance getPos _x) <= 300} count [arms_flag, drug_flag, oil_flag, wongs_flag] isEqualTo 0);
				private _distanceBonus = ((_killer distance2D _unit) >= 500);
				private _heightBonus = ((getPosATL (vehicle _unit) select 2) >= 100);
				private _killstreakBonus = ((_killer getVariable ["ga_warKillstreak", 0]) >= 3);

				private _killerLoadoutPrice = (["rebel", getUnitLoadout _killer] call life_fnc_getLoadoutPrice);
				private _unitLoadoutPrice = (["rebel", getUnitLoadout _unit] call life_fnc_getLoadoutPrice);
				private _pointDiff = [_unitLoadoutPrice, _killerLoadoutPrice] call life_fnc_calculateWarRating;

				private _initialPoints = if (_distanceBonus || _heightBonus || _killstreakBonus) then {10} else {0};
				private _pointsToKiller = if (_killerNearCartel || _killedNearCartel) then {round (_initialPoints + _pointDiff + 3)} else {round (_initialPoints + _pointDiff)};

				// private _killerNearHotzone = (_killer distance getMarkerPos "hotzone" <= 300);
				// private _killedNearHotzone = (_killed distance getMarkerPos "hotzone" <= 300);

				// if (((_killerNearHotzone) && (_killedNearHotzone) && (SRV_HotzoneActive)) || ((SRV_dominationEvent select 0) && (_killer inPolygon life_polygonDomination))) then {
				// 	[[16, _pointsToKiller, (_killerNearCartel || _killedNearCartel || _distanceBonus || _heightBonus || _killstreakBonus)], "life_fnc_updateRemoteStat", _killer] spawn life_fnc_MP;
				// };

				[[8, _pointsToKiller], "life_fnc_updateRemoteStat", _killer] spawn life_fnc_MP;
				[4, 1] call life_fnc_updateRemoteStat; // War death for killed
				[5, ceil (-_pointDiff)] call life_fnc_updateRemoteStat; // War rating for killed
				[_killerUID] call _updateKillRewardsCache;

				switch (true) do {
					case (_distanceBonus): {[[1, format ["You killed %1 from a whopping distance of %2 meters! You have received a blood money and war rating bonus for this war kill.", name _unit, (_killer distance2D _unit)]], "life_fnc_broadcast", _killer] spawn life_fnc_MP;};
					case (_heightBonus): {[[1, format ["You killed %1 who was %2 meters above in the sky! You have received a blood money and war rating bonus for this war kill.", name _unit, (getPosATL _unit select 2)]], "life_fnc_broadcast", _killer] spawn life_fnc_MP;};
					case (_killstreakBonus): {[[1, format ["You killed %1 while having a war killstreak of %2 kills! You have received a blood money and war rating bonus for this war kill.", name _unit, ((_killer getVariable ["ga_warKillstreak", 0]) + 1)]], "life_fnc_broadcast", _killer] spawn life_fnc_MP;};
				};
			};
		} else {
			if (_unit getVariable ["ga_civRestrained", false]) then {
				[["execution", _killer],"TON_fnc_wantedAdd",false,false] spawn life_fnc_MP;
			} else {
				[["manslaughter", _killer],"TON_fnc_wantedAdd",false,false] spawn life_fnc_MP;
			};
		};
	};
};


if (!isNull _killer && !(_killer isEqualTo _unit) && alive _killer) then {
	private _isHeadshot = [_unit] call _isHeadshotFnc;
	_killerRemoteStats pushBack [16, 1, false, [], [profileName, _isHeadshot]];
};

// Send saved stats out
if !(_killerRemoteStats isEqualTo []) then {[[0, 0, false, _killerRemoteStats], "life_fnc_updateRemoteStat", _killer] spawn life_fnc_MP;};
if !(_killerStatArr isEqualTo []) then {[["", -1, _killerStatArr], "life_fnc_statArrUpdate", _killer] spawn life_fnc_MP;};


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
	_spawnPoints deleteAt 6;

	private _nearSPIdx = _spawnPoints findIf {_unit distance (getMarkerPos _x) <= 100};

	if !(_nearSPIdx isEqualTo -1) then {
		(_spawnPoints select _nearSPIdx) spawn{
			life_disabled_spawns pushBackUnique _this;
			uiSleep 120;
			life_disabled_spawns = life_disabled_spawns - [_this];
		};
	};
};

if (playerSide isEqualTo civilian) then {
	private _spawnPoints = ([civilian] call life_fnc_spawnPointCfg) select {(_x select 0) find "phouse_" > -1};
	private _nearSPIdx = _spawnPoints findIf {_unit distance2D (getMarkerPos (_x select 0)) <= 50};

	if !(_nearSPIdx isEqualTo -1) then {
		private _housePos = (_spawnPoints select _nearSPIdx) select 0;
		(_housePos) spawn {
			life_disabled_spawns pushBackUnique _this;
			uiSleep 120;
			life_disabled_spawns = life_disabled_spawns - [_this];
		};
	};
};

if (SRV_duelArenaData select 0 && (getPlayerUID _unit) in [(SRV_duelArenaData select 2), (SRV_duelArenaData select 3)]) exitWith {
	private _positionPlayerOne = selectRandom [0, 1];
	private _positionPlayerTwo = if (_positionPlayerOne == 0) then {1} else {0};

	private _positions = [[13843.4,18568.7,0],[13836.5,18614.5,0]];

	if ((getPlayerUID _killer) in [(SRV_duelArenaData select 2), (SRV_duelArenaData select 3)]) then {
		private _score = SRV_duelArenaData select 5;

		if ((getPlayerUID _killer) == (SRV_duelArenaData select 2)) then {
			SRV_duelArenaData set [5, [(_score select 0) + 1, (_score select 1)]];
		} else {
			SRV_duelArenaData set [5, [(_score select 0), (_score select 1) + 1]];
		};
		publicVariable "SRV_duelArenaData";

		_score = SRV_duelArenaData select 5;

		if (_score select 0 >= 2 || _score select 1 >= 2) then {
			["endArena", [_positions select _positionPlayerOne, true, [player, _unit]]] remoteExec ["life_fnc_duelArenaSystem", _unit];
			["endArena", [_positions select _positionPlayerTwo, false, [objNull, objNull]]] remoteExec ["life_fnc_duelArenaSystem", _killer];
		} else {
			["nextRound", [_positions select _positionPlayerOne, true, [player, _unit]]] remoteExec ["life_fnc_duelArenaSystem", _unit];
			["nextRound", [_positions select _positionPlayerTwo, false, [objNull, objNull]]] remoteExec ["life_fnc_duelArenaSystem", _killer];
		};
	} else {
		["endArenaInterferance", [_positions select _positionPlayerOne, true, [player, _unit]]] remoteExec ["life_fnc_duelArenaSystem", _unit];
		["endArenaInterferance", [_positions select _positionPlayerTwo, false, [objNull, objNull]]] remoteExec ["life_fnc_duelArenaSystem", _killer];
	};
};

// Event Handling
if (SRV_adminEvent select 0 && playerSide isEqualTo civilian && life_inEvent && ((SRV_adminEvent select 2) isEqualTo 1)) exitWith {

	if (_unit != _killer && ((side _killer) isEqualTo civilian)) then {
		[[_killer, true], "life_fnc_eventGungameKill", _killer] spawn life_fnc_MP;
	};

	[_unit] call life_fnc_deathCamera;
	uiSleep 2;
	[player, false, _unit] spawn life_fnc_eventGungameKill;
	[life_sidechat] call life_fnc_manageSidechat;
};
if (SRV_adminEvent select 2 isEqualTo 2 && life_inEvent) exitWith {
	[_unit] call life_fnc_deathCamera;
	life_inEvent = false;
	life_respawned = true;
	[] call life_fnc_doRespawn;
	[life_sidechat] call life_fnc_manageSidechat;
};

if (life_isActiveFirefighter) then {
	deleteVehicle life_hoseObject;
	deleteVehicle life_axeObject;
	life_axeObject = objNull;
	life_hoseObject = objNull;
	life_isActiveFirefighter = false;
	life_firehoseGallons = 0;
	life_firehoseProgress = 0;
};

_unit spawn{
	waitUntil {!dialog};
	uiSleep 0.25; // Necessary because closeDialog is dumb
	createDialog "DeathScreen";
	(findDisplay 7300) displaySetEventHandler ["KeyDown", "(_this select 1) isEqualTo 1"]; // Block the ESC menu

	[] spawn life_fnc_deathScreen;

	disableSerialization;
	private _timer = (findDisplay 7300) displayCtrl 7301;
	private _respawnBtn = (findDisplay 7300) displayCtrl 7302;
	private _requestBtn = (findDisplay 7300) displayCtrl 7303;
	private _allowBtn = (findDisplay 7300) displayCtrl 7306;

	_respawnBtn ctrlEnable false;
	ctrlSetFocus _allowBtn;

	private _maxTime = time + (life_respawn_timer * 60);
	if ((SRV_dominationEvent select 0) && (_this inPolygon life_polygonDomination)) then {_maxTime = time + 15;};

	if (player getVariable ["ga_suicideVestDeath", false]) then {
		_requestBtn ctrlEnable false;
		_allowBtn ctrlEnable false;
	};

	waitUntil {
		_timer ctrlSetStructuredText parseText format ["<t align='center'>Respawn Available in: %1</t>", [_maxTime - time, "MM:SS"] call BIS_fnc_secondsToString];
		round (_maxTime - time) <= 0 || isNull _this
	};

	if (player getVariable ["ga_suicideVestDeath", false]) then {
		if (!isNull _this && !(life_respawned)) exitWith {
			life_respawned = true;
			player setVariable ["ga_suicideVestDeath", false, true];
			[] call life_fnc_doRespawn;
		};
	};

	_respawnBtn ctrlEnable true;
	_timer ctrlSetStructuredText parseText "<t align='center'>You can now respawn</t>";

	private _medic = "";
	private _medicName = "";
	private _maxTime = time + (life_death_timer * 60);
	private _timerStopTime = -1;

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

			//if (player getVariable ["ga_medRequest", false]) then {
			//	_respawnBtn ctrlEnable false;
			//} else {
			//	_respawnBtn ctrlEnable true;
			//};
		};

		if !(isNull(_this getVariable["ga_reviving", objNull])) then {
			if (_timerStopTime == -1) then {
				_timerStopTime = time;
			};
			_timer ctrlSetStructuredText parseText format ["<t align='center'>You are currently being revived</t>", _medic];
		} else {
			if (_timerStopTime != -1) then {
				_maxTime = _maxTime + (time - _timerStopTime);
				_timerStopTime = -1;
			};
			_timer ctrlSetStructuredText parseText format ["<t align='center'>%2You will bleed to death in: %1</t>", [_maxTime - time, "MM:SS"] call BIS_fnc_secondsToString, _medic];
		};

		((round (_maxTime - time) <= 0) && isNull(_this getVariable["ga_reviving", objNull])) || isNull _this || life_respawned
	};

	// The corpse can be deleted by the engine corpse manager before bleed-out ends, so still run the normal respawn.
	if !(life_respawned) then {
		life_respawned = true;
		[] call life_fnc_doRespawn;
	};
};

[_unit] call life_fnc_deathCamera;

asyv_hunger = 100;
asyv_thirst = 100;
life_carryWeight = 0;
if (player getVariable ["ga_warKillstreak", 0] >= 1) then {player setVariable ["ga_warKillstreak", 0, true]};
if (player getVariable ["ga_domKillstreak", 0] >= 1) then {player setVariable ["ga_domKillstreak", 0, true]};
if (player getVariable ["ga_killstreak", 0] >= 1) then {player setVariable ["ga_killstreak", 0, true]};

if !(isNil "life_actions") then {
	{_unit removeAction _x;} forEach life_actions;
	life_actions = [];
};

if !(playerSide isEqualTo civilian) then {
	[0] call life_fnc_ClupdatePartial;
};

// [life_sidechat] call life_fnc_manageSidechat;
