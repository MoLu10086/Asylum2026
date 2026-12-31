#include "..\..\macro.h"
// Author: Tonic
// Description: Sends specific information to the server to update on the player

if !(life_session_completed) exitWith {};

if ([] call life_fnc_checkIntegrity) exitWith {};

if (isFilePatchingEnabled) then {
    //[["-HACKLOG-", player, profileName, format ["has filepatching enabled. Game has been running for %1 seconds.", round diag_tickTime]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
    //report_me = format ["%1 has filepatching enabled. Game has been running for %2 seconds.", getPlayerUID player, round diag_tickTime];
    //publicVariableServer "report_me";

    [player, [1, round diag_tickTime]] remoteExec ["TON_fnc_wacClient", 2];
};

if (alive player) then {
    private _isNil = isNil "ASY_sgA";
    private _handle = missionNamespace getVariable ["ASY_sgA", scriptNull];
    private _isWrongType = !(_handle isEqualType scriptNull);
    private _mismatch = (str _handle) isNotEqualTo "life_fnc_menuCheck";

    if (_isNil || {_isWrongType || {_mismatch}}) then {
        //[["-HACKLOG-", player, profileName, format ["has killed SpyGlass and is now banned. Variable value: %1. See logs for thread contents. Amount of threads running: %2.", ASY_sgA, count diag_activeSQFScripts]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
        [["-HACKINFO-", player, profileName, format ["THREADSKILLED: %1.", diag_activeSQFScripts apply {["Filename: " + (_x select 1), "content: " + (_x select 0)]}]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

        [player, [2, str ASY_sgA, count diag_activeSQFScripts]] remoteExec ["TON_fnc_wacClient", 2];

        //report_me = format ["%1 has killed SpyGlass threads. Amount of threads running: %2.", getPlayerUID player, count diag_activeSQFScripts];
        //publicVariableServer "report_me";

        call {
            [] spawn{sleep 0.6; for '_i' from 0 to 99 do {(findDisplay _i) closeDisplay 0;};};
            [] spawn{sleep 0.5; _d = (findDisplay 0) createDisplay "RscDisplayMission"; (findDisplay 0) closeDisplay 0;};
        };
    };
};

params [
  ["_mode",0,[0]]
];

if (alive player && !isNil "life_sidechat") then {
    [life_sidechat] call life_fnc_manageSidechat;
};

if (playerSide isEqualTo west && _mode in [8,10]) exitWith {};
if (playerSide isEqualTo independent && _mode in [10]) exitWith {};
if (playerSide isEqualTo civilian && _mode in []) exitWith {};

// Can't sync gear while clothing shop open
if (!isNil "life_shop_cam" && {!isNull life_shop_cam} && {_mode in [3]}) exitWith {};

private _packet = [player, playerSide, getPlayerUID player, _mode];
private _array = [];
private _sideFlag = switch (playerSide) do {case west: {"cop"}; case civilian: {"civ"}; case independent: {"med"};};
private _exit = false;

private _hackDetected = false;
if (_mode isEqualTo 3) then {
  // Hacked inventory verification
  private _totalItemsActual = 0;
  {
    _totalItemsActual = _totalItemsActual + (missionNameSpace getVariable _x);
  } forEach life_invMonVars;

  if (_totalItemsActual > (life_invMonitor - life_invRVar) || _totalItemsActual >= 130) exitWith {
    _hackDetected = true;
    private _hackedItemArray = [];

    {
      if ((missionNameSpace getVariable _x) > 0) then {
        _hackedItemArray pushBack [_x, (missionNameSpace getVariable _x)];
      };
    } forEach life_invMonVars;

    [player, [3, (life_invMonitor - life_invRVar), _totalItemsActual, str _hackedItemArray]] remoteExec ["TON_fnc_wacClient", 2];

    //[[5, player, (life_invMonitor - life_invRVar), _totalItemsActual, _hackedItemArray], "TON_fnc_discordEmbed", 2] call life_fnc_MP;
    //[[5, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;
    [] spawn {uiSleep 2; ["MemHackCash",false,false] call compile PreProcessFileLineNumbers "\a3\functions_f\Misc\fn_endMission.sqf";};
  };
};

if (_hackDetected) exitWith {};

switch (_mode) do {
  case 0: {
    if (life_lastSyncedCash isEqualTo life_cash) exitWith {_exit = true};

    _packet pushBack life_cash;
    life_lastSyncedCash = life_cash;
  };

  case 1: {
    if (life_lastSyncedBank isEqualTo life_atmCash) exitWith {_exit = true};
    [] call life_fnc_checkPrestigeOverflow;

    _packet pushBack life_atmcash;
    [] call life_fnc_achievementScan;
    life_lastSyncedBank = life_atmCash;
  };

  case 2: {
    {
      if (_x select 1 == _sideFlag) then {
        _array pushBack [_x select 0,(missionNamespace getVariable (_x select 0))];
      };
    } forEach life_licenses;

    _packet pushBack _array;
  };

  case 3: {
    if !(life_clothing_store isEqualTo "") exitWith {_exit = true};
    if ((life_is_arrested select 0) isEqualTo 1) exitWith {_exit = true;};
    if (life_isDead || (player distance (getMarkerPos "respawn_west") < 1000)) exitWith {_exit = true};
    if (life_inEvent) exitWith {_exit = true};
    if (life_lastSynced_gear isEqualTo (str life_gear)) exitWith {_exit = true};
    if (life_activeSWAT || life_eviSpawn || life_activeEnhancedResponse) exitWith {_exit = true};
    if (life_isActiveFirefighter) exitWith {_exit = true};
    if (str player in ["cop_detective_1", "cop_detective_2", "cop_detective_3"]) exitWith {_exit = true; [17] call life_fnc_ClupdatePartial};

    life_lastSynced_gear = str life_gear;
    _packet pushBack life_gear;
  };

  case 4: {
    _packet pushBack life_side_talents;
    _packet pushBack life_side_exp;
  };

  case 5: {
    if ((life_is_arrested select 2) < 0) then {life_is_arrested set [2, 1]};
    _packet pushBack life_is_arrested;
  };

  case 6: {
    _packet pushBack life_cash;
    _packet pushBack life_atmcash;
    [] call life_fnc_checkPrestigeOverflow;
    [] call life_fnc_achievementScan;
  };

  case 7: {
    _packet pushBack life_achievements;
  };

  case 8: {
    _packet pushBack A_stats_crimes;
  };

  case 9: {
    _packet pushBack [A_stats_warKills,A_stats_warDeaths,A_stats_warRating,A_stats_copArrests,A_stats_civArrests,A_stats_warPoints,A_stats_apbEvades,A_stats_civKills,A_stats_civDeaths,A_stats_civRevives,A_stats_civExecutes,A_stats_civTime,A_stats_copLethals,A_stats_copDeaths,A_stats_copTime,A_stats_medTime,A_stats_medRevives];
  };

  case 10: {
    profileNamespace setVariable ["ga_thirst",asyv_thirst];
    profileNamespace setVariable ["ga_hunger",asyv_hunger];
    profileNamespace setVariable ["ga_playerDir",getDir vehicle player];
    profileNamespace setVariable ["ga_playerDamage",getDammage player];

    if (alive player && (player distance (getMarkerPos "Respawn_west") > 1000) && (player distance [0,0,0] > 1000)) then {
        private _noSyncZones = [["life_bank_door", 55], ["fed_reserve", 185], ["armory_marker", 220]];
        private _cartelSyncZones = [["arms_cartel", 200], ["drug_cartel", 200], ["oil_cartel", 200], ["wongs_cartel", 200]];

        if (_noSyncZones findIf {player distance (getMarkerPos (_x select 0)) < (_x select 1)} isEqualTo -1) then {
            private _pos = if (surfaceIsWater (getPosATL player)) then {getPosASL player} else {getPosATL player};
            if (vehicle player isKindOf "Air") then {_pos set [2, 1]};

            {
                _x params ["_marker", "_maxDistance"];
                if (player distance (getMarkerPos _marker) <= _maxDistance) exitWith {
                    _pos = [getMarkerPos _marker, 250, 300, 3, 0, 1, 0] call BIS_fnc_findSafePos;
                    _pos set [2, 1];
                };
            } forEach _cartelSyncZones;

            life_ses_last_pos = _pos;
        } else {
            _exit = true;
        };
    } else {
        life_ses_last_pos = [];
    };
    _packet pushBack life_ses_last_pos;
  };

  case 11: {
    //Sets civ player dead in db - All handled serverside
  };

  case 12: {
    //Sets cop player dead in db - All handled serverside
  };

  case 13: {
    //Sets medic player dead in db - All handled serverside
  };

  case 14: {
    _packet pushBack life_honor_exp;
    _packet pushBack life_honor_talents;
  };

  case 15: {
    _packet pushBack (player getVariable ["ga_prefix", ""]);
  };

  case 16: {
    if (isNil "life_prestige" || isNil "life_cop_talents") exitWith {_exit = true};
    _packet pushBack life_prestige;
    _packet pushBack life_cop_talents;
  };

  case 17: {
    if !(life_clothing_store isEqualTo "") exitWith {_exit = true};
    if !(str player in ["cop_detective_1", "cop_detective_2", "cop_detective_3"]) exitWith {_exit = true};
    life_lastSynced_gear = str life_gear;
    _packet pushBack life_gear;
  };

  case 18: {
    _packet pushBack life_bloodMoney;
  };

  case 19: {
    _packet pushBack ([3, ((player getVariable ["ga_title", ["", "#B6B6B6"]]) param [0, ""])] call life_fnc_titleCfg);
  };

  // Completed seasonal quest, seasonal quest progress
  case 20: {
    _packet pushBack (str life_completedLifetimeQuests);
    _packet pushBack (str life_LifetimeProgressQuests);
    life_lastSynced_LifetimeProgressQuests = +life_LifetimeProgressQuests; // Credit to Azeh
    life_lastSynced_completedLifetimeQuests = +life_completedLifetimeQuests;
  };

  // Gov related stuff
  case 21: {
    _packet pushBack life_govClientData;
  };

  // Rebel infamy
  case 22: {
    _packet pushBack life_infamy_exp;
    _packet pushBack life_infamy_talents;
  };

  // Medic prestige
  case 23: {
    //_packet pushBack life_medic_exp;
    //_packet pushBack life_medic_talents;
  };

  // New player status
  case 24: {
  };

  // 25 is money prestige, sent straight from fn_checkPrestigeOverflow rather than here.

  // Money sink tier
  case 26: {
    _packet pushBack life_moneySinkTier;
  };
};

if (_exit) exitWith {};

[_packet, "RDB_fnc_updatePartial", false, false] call life_fnc_MP;
