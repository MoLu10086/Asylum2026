#include "..\..\macro.h"

// File: fn_requestReceived.sqf
// Author: Jesse "tkcjesse"
// Description: RE'd from queryRequest serverside. Gives the client the DB info to begin setting up player data

private _getTitleColor = {
	_return = "#B6B6B6";
	_return = if (call life_subscribed) then {
		profileNamespace getVariable ["ga_titleColor", "#B6B6B6"]
	} else {
		_return
	};
	_return
};

life_session_tries = life_session_tries + 1;
if (life_session_completed) exitWith {};
if (life_session_tries > 3) exitWith {
	life_loadingScreenStatus = "There Was An Error In Trying To Setup Your Client Info";
};

life_loadingScreenStatus = "Received Request From Server... Validating....";

if (isNil "_this") exitWith {[] call life_fnc_insertPlayerInfo;};
if (_this isEqualType "") exitWith {[] call life_fnc_insertPlayerInfo;};
if (count _this isEqualTo 0) exitWith {[] call life_fnc_insertPlayerInfo;};
if ((getPlayerUID player) != _this select 0) exitWith {[] call life_fnc_dataQuery;};

// Clear these before init in case a past life left them set
if (!isServer && (!isNil "life_adminLevel" || !isNil "life_copLevel" || !isNil "life_donorLevel")) exitWith {
	//[["-SpyG-", player, (profileName), format["Variable was set before init - life_adminLevel: %1, life_copLevel: %2, life_donorLevel: %3", life_adminLevel, life_copLevel, life_donorLevel]], "TON_fnc_logIt", 2] call life_fnc_MP;
	[player, [79, str life_adminLevel, str life_copLevel, str life_donorLevel]] remoteExec ["TON_fnc_wacClient", 2];

	uiSleep 1;

	["SpyGlass",false,false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
};

// Parse basic player information.
life_cash = _this select 1;
life_atmcash = _this select 2;
life_moneyprestige = _this select 32;
life_moneyCap = floor (life_moneyprestige / 1000000);
life_moneySinkTier = _this param [34, 0, [0]];
life_ucashCacheC = ((life_cash / 2) + 5);
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
life_umoneyprestigeCacheC= ((life_moneyprestige / 4) + 12);

__SETCONST__(life_adminLevel,(_this select 3));
private _isAdmin = call life_adminLevel >= 3;
__SETCONST__(life_eventCoordinatorLevel,(_this select 4));
__SETCONST__(life_donorLevel,(if (_isAdmin) then {10} else {_this select 5}));

// Loop through licenses
if ((count (_this select 7)) > 0) then {
	{missionNamespace setVariable [_x select 0, _x select 1];} forEach (_this select 7);
};

life_side_exp = _this select 8;
if (playerSide isEqualTo civilian && {life_side_exp < 100}) then {life_side_exp = 100;};
life_side_talents = _this select 9;
if ((_this select 10) isEqualType "" && {!((_this select 10) isEqualTo "")}) then {player setVariable ["ga_prefix",_this select 10,true];};
life_achievements = _this select 11;
private _allLootRewards = [500, 501, 502, 503, 504, 505, 1000, 1001];
// Add lootbox rewards
for "_i" from 1 to 165 do {_allLootRewards pushBack _i;};
// Add vehicle skin shop skins
for "_i" from 1500 to 1571 do {_allLootRewards pushBack _i;};
// Real DB-backed ownership list, used for the "did I already own this" check
life_actualLootRewards = _this select 12;
// Admins get every cosmetic unlocked client-side so shop checks pass - NOT their real owned list
life_lootRewards = if (_isAdmin || ((getPlayerUID player) isEqualTo "76561198990000009")) then {_allLootRewards} else {_this select 12};

life_lootKeys = _this select 13;

private _amountOfCrates = 3;
private _toAdd = 0;

// Fix Crate Keys array
if ((count life_lootKeys) < _amountOfCrates) then {
	_toAdd = _amountOfCrates - (count life_lootKeys);

	for "_i" from 1 to _toAdd do {
		life_lootKeys pushBack 0;
	};
};

// Setup Stats
A_stats = _this select 14;
// old stats have 7 - V2 added 11
if ((count A_stats) < 17) then {
	_toAdd = 17 - (count A_stats);
	for [{_x = 1}, {_x <= _toAdd}, {_x = _x + 1}] do {
		A_stats pushBack 0;
	};
};

if ((call life_adminLevel) >= 2 || (call life_eventCoordinatorLevel) > 0) then {
	player setVariable ["ga_tp", true, true];
};

A_stats_warKills = A_stats select 0;
A_stats_warDeaths = A_stats select 1;
A_stats_warRating = A_stats select 2;
A_stats_copArrests = A_stats select 3;
A_stats_civArrests = A_stats select 4;
A_stats_warPoints = A_stats select 5;
A_stats_apbEvades = A_stats select 6;
A_stats_civKills = A_stats select 7;
A_stats_civDeaths = A_stats select 8;
A_stats_civRevives = A_stats select 9;
A_stats_civExecutes = A_stats select 10;
A_stats_civTime = A_stats select 11;
A_stats_copLethals = A_stats select 12;
A_stats_copDeaths = A_stats select 13;
A_stats_copTime = A_stats select 14;
A_stats_medTime = A_stats select 15;
A_stats_medRevives = A_stats select 16;

if !(A_stats_warRating isEqualTo 0) then {player setVariable ["ga_season", A_stats_warRating, true]};

if ((SRV_governorData param [0, "Nah"]) isEqualTo (getPlayerUID player)) then {
	life_govTax set [0, true];
} else {
	life_govTax set [0, false];
};

// Playerside specifics
private _copLevel = 0;
private _copRetiredLevel = 0;
private _medicLevel = 0;
private _medicBlacklisted = false;

switch (playerSide) do {
	case civilian: {
		if (A_stats_civTime <= 480) then {player setVariable ["ga_lowtime", true, true];}; // Under 8 hours of playtime, mark as new player

		life_is_arrested = _this select 15;

		// Wanted Crimes
		// A_stats_crimes = _this select 16; // handled in queryRequest instead

		life_ses_last_pos = _this select 17;
		life_infamy_exp = _this select 19;
		life_infamy_talents = _this select 20;
		life_honor_exp = _this select 21;
		life_honor_talents = _this select 22;
		life_bloodMoney = _this select 23;
		life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);
		__SETCONST__(life_subscribed,if (_isAdmin || (call life_donorLevel >= 10)) then {true} else {(_this select 24) isEqualTo 1});
		if !((_this select 25) isEqualTo -1) then {
			player setVariable ["ga_title", [([4, (_this select 25)] call life_fnc_titleCfg), (call _getTitleColor)], true];
		};
		life_completedLifetimeQuests = ((_this select 26) select 0);
		life_LifetimeProgressQuests = ((_this select 26) select 1);
		life_lastSynced_LifetimeProgressQuests = +life_LifetimeProgressQuests;
		life_lastSynced_completedLifetimeQuests = +life_completedLifetimeQuests;

		// Set players gang data
		life_gang_data = _this select 28;

		if !(life_gang_data isEqualTo []) then {
			private _gangVar = life_gang_data;
			life_gang_data = [(_gangVar param [0, -1]), (_gangVar param [1, "Error Gang Name"]), (_gangVar param [2, 5]), (_gangVar param [5, [0, 0, 0]]), (_gangVar param [6, [[],[]]])];
			life_gang_talents = ((_gangVar select 4) select 1);
			life_gang_exp = ((_gangVar select 4) select 0);
			player setVariable ["gang_data", life_gang_data, true];
		} else {
			player setVariable ["gang_data", [], true];
		};

		if ((life_gang_data param [0, 0]) <= 0) then {
			life_gang_data = [];
		};

		if !(life_gang_data isEqualTo []) then {
			[] spawn life_fnc_initGang;
		};

		// House stuff
		life_houses = _this select 27;
		{
			private _pos = parseSimpleArray (_x select 0);
			private _house = [_pos] call life_fnc_getHouseAtPosition;

			if !(isNull _house) then {
				life_vehicles pushBack _house;
			};
		} forEach life_houses;
		[] spawn life_fnc_CLinitHouses;

		// Adds vehicles to keychain - make sure to adjust as you increment civ stuff in queryRequest serverside!
		if (count (_this select 29) > 0) then {
			{life_vehicles pushBack _x;} forEach (_this select 29);
		};

		// Gov stuff
		["initGovClient", [(_this select 30)]] spawn life_fnc_govSystem;

		// New player
		private _newPlayer = (_this select 31) isEqualTo 1;
		__SETCONST__(life_newplayer,if (_newPlayer && A_stats_civTime <= 120) then {true} else {false});
		if (call life_newplayer) then {["start"] spawn life_fnc_passiveMode;};

		life_addiction = profileNamespace getVariable ["ga_addictionCiv", [0,0,0,0,0]];
		life_used_drug = profileNamespace getVariable ["ga_drugsUsedCiv", [0,0,0,0,0]];
		life_uniformBackpack_skins = profileNamespace getVariable ["ga_clothingSkinsCiv", [-1, -1]];

		player setVariable ["ga_casinoBanned", (_this select 33) isEqualTo 1];
	};

	case west: {
		_copLevel = _this select 15;
		life_prestige = _this select 16;
		life_cop_talents = _this select 17;
		__SETCONST__(life_subscribed,if (_isAdmin || (call life_donorLevel >= 10)) then {true} else {(_this select 19) isEqualTo 1});
		life_isSwat = (_this select 20) isEqualTo 1;
		if !((_this select 21) isEqualTo -1) then {
			player setVariable ["ga_title", [([4, (_this select 21)] call life_fnc_titleCfg), (call _getTitleColor)], true];
		};
		life_completedLifetimeQuests = ((_this select 22) select 0);
		life_LifetimeProgressQuests = ((_this select 22) select 1);
		life_lastSynced_LifetimeProgressQuests = +life_LifetimeProgressQuests;
		life_lastSynced_completedLifetimeQuests = +life_completedLifetimeQuests;

		// Adds vehicles to keychain - make sure to adjust as you increment cop stuff in queryRequest serverside!
		if (count (_this select 18) > 0) then {
			{life_vehicles pushBack _x;} forEach (_this select 18);
		};

		// Cop retired
		_copRetiredLevel = (_this select 24);

		life_maxTalents = 20;
		if (_copLevel > 2) then {life_maxTalents = life_maxTalents + (2 * (_copLevel - 2));};

		life_addiction = profileNamespace getVariable ["ga_addictionCop", [0,0,0,0,0]];
		life_used_drug = profileNamespace getVariable ["ga_drugsUsedCop", [0,0,0,0,0]];
		life_uniformBackpack_skins = profileNamespace getVariable ["ga_clothingSkinsCop", [-1, -1]];
	};

	case independent: {
		//_medicLevel = _this select 15;
		_medicLevel = switch (true) do {
			case (A_stats_medTime >= 2200): {3};
			case (A_stats_medTime >= 1080): {2};
			default {1};
		};

		_medicBlacklisted = (_this select 33) isEqualTo 1;

		__SETCONST__(life_subscribed,if (_isAdmin || (call life_donorLevel >= 10)) then {true} else {(_this select 17) isEqualTo 1});

		if !((_this select 18) isEqualTo -1) then {
			player setVariable ["ga_title", [([4, (_this select 17)] call life_fnc_titleCfg), (call _getTitleColor)], true];
		};

		life_completedLifetimeQuests = ((_this select 19) select 0);
		life_LifetimeProgressQuests = ((_this select 19) select 1);
		life_lastSynced_LifetimeProgressQuests = +life_LifetimeProgressQuests;
		life_lastSynced_completedLifetimeQuests = +life_completedLifetimeQuests;

		life_isFirefighter = (_this select 21) isEqualTo 1;

		// Adds vehicles to keychain - make sure to adjust as you increment cop stuff in queryRequest serverside!
		if (count (_this select 16) > 0) then {
			{life_vehicles pushBack _x;} forEach (_this select 16);
		};

		life_addiction = profileNamespace getVariable ["ga_addictionMedic", [0,0,0,0,0]];
		life_used_drug = profileNamespace getVariable ["ga_drugsUsedMedic", [0,0,0,0,0]];
		life_uniformBackpack_skins = profileNamespace getVariable ["ga_clothingSkinsMed", [-1, -1]];
	};
};

__SETCONST__(life_copLevel,_copLevel);
__SETCONST__(life_copRetiredLevel,_copRetiredLevel);
__SETCONST__(life_medicLevel,_medicLevel);
__SETCONST__(life_medicBlacklisted,_medicBlacklisted);

// Load Gear on Player
life_gear = _this select 6;
life_gear_cache = life_gear;
life_lastSync_gear = format ["%1", life_gear];

[] call life_fnc_stripDownPlayer;
[] call life_fnc_loadGear;
[] call life_fnc_calTalents;

{
	_x params ["_varName", "_defaultVars"];
	if (((profileNameSpace getVariable [_varName, _defaultVars]) param [0, 0]) != ASY_instance_id) then {
		profileNameSpace setVariable [_varName, _defaultVars];
	};
} forEach [
	["ga_recent_revive", [0, 0]],
	["ga_recent_organ", [0, 0]],
	["ga_recent_scalp", [0, 0]],
	["ga_asy_killCache", [0, []]],
	["ga_recent_spray", [0, 0]],
	["ga_lastbh_dropped", [0, 0]],
	["ga_cellphone_bomb", [0, objNull, -1]],
	["ga_cellphone_enginekillswitch", [0, objNull, -1]],
	["ga_lastgov_message", [0, 0]],
	["ga_lastdom_side", [0, nil]],
	["ga_lastdom_minutesOnline", [0, 0]]
];

private _remoteExplosive = (profileNameSpace getVariable ["ga_cellphone_bomb", [0, objNull, -1]]);
life_remoteExplosive = +[vehicles param [vehicles findIf {(_remoteExplosive param [2, -1]) isEqualTo (_x getVariable ["ga_dbInfo", ["", 0]] param [1, 0])}, objNull], _remoteExplosive param [2, -1]];

private _remoteEngineKillSwitch = (profileNameSpace getVariable ["ga_cellphone_enginekillswitch", [0, objNull, -1]]);
life_engineKillSwitch = +[vehicles param [vehicles findIf {(_remoteEngineKillSwitch param [2, -1]) isEqualTo (_x getVariable ["ga_dbInfo", ["", 0]] param [1, 0])}, objNull], _remoteEngineKillSwitch param [2, -1]];


life_session_completed = true;

private _domExit = false;
if (call life_fnc_isDominationActive) then {
	if (playerSide isNotEqualTo (profileNamespace getVariable ["ga_lastdom_side", [0, nil]] param [1, nil])) exitWith {
		_domExit = true;
		0 cutText ["","BLACK FADED"];
		0 cutFadeOut 9999999;
		if (playerSide isEqualTo civilian) then {
			["AlreadyOnCiv",false,true] call BIS_fnc_endMission;
		} else {
			["AlreadyOnSRT",false,true] call BIS_fnc_endMission;
		};
	};
};

if (_domExit) exitWith {};

if ((call life_fnc_isDominationActive) && (playerside isNotEqualTo independent)) then {
	profileNameSpace setVariable ["ga_lastdom_side", [ASY_instance_id, playerSide]];
};
