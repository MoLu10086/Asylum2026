// File: fn_ClupdateRequest.sqf
// Author: Tonic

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

//------------------------------------------------------------------------
// Hacked inventory verification
private _totalItemsActual = 0;
{
	_totalItemsActual = _totalItemsActual + (missionNameSpace getVariable _x);
} forEach life_invMonVars;

if (_totalItemsActual > (life_invMonitor - life_invRVar) || _totalItemsActual >= 130) exitWith {
	private _hackDetected = true;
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
//------------------------------------------------------------------------

private _packet = [player, profileName, playerSide, life_cash, life_atmcash];

_packet pushBack life_side_talents;
_packet pushBack life_side_exp;

if (((life_is_arrested select 0) isEqualTo 0) && (player distance (getMarkerPos "respawn_west") > 1000)) then {
	[false] call life_fnc_saveGear;
	if ((life_lastSynced_gear != str (life_gear)) && (life_clothing_store isEqualTo "")) then {
		[3] call life_fnc_ClupdatePartial;
	};
};

life_statUpdate set [0, true];

// Write the stats array as well. Nothing else did this at session end: the packet built below carries
// no A_stats, fn_clientDisconnect writes no stats at all, and the only other case 9 call is the 300
// second timer in fn_initStats. Quitting therefore discarded up to five minutes of array increments.
[9] call life_fnc_ClupdatePartial;

private _syncQuest = false;
if (!(life_LifetimeProgressQuests isEqualTo []) && !(life_lastSynced_LifetimeProgressQuests isEqualTo life_LifetimeProgressQuests)) then {_syncQuest = true};
if !(life_lastSynced_completedLifetimeQuests isEqualTo life_completedLifetimeQuests) then {_syncQuest = true};
if (_syncQuest) then {[20] call life_fnc_ClupdatePartial};

[1] call life_fnc_questSync;

switch (playerSide) do {
	case civilian: {
		profileNamespace setVariable ["ga_thirst", asyv_thirst];
		profileNamespace setVariable ["ga_hunger", asyv_hunger];
		profileNamespace setVariable ["ga_playerDir", getDir vehicle player];
		profileNamespace setVariable ["ga_playerDamage", getDammage player];

		//saves player pos if they're not on debug island, if they die or are on debug island when it's called last pos is wiped so they respawn
		if (alive player && ((player distance getMarkerPos ("respawn_civilian")) > 1500) && (player distance [0,0,0] > 1000)) then {
			private _noSyncZones = [["life_bank_door", 55], ["fed_reserve", 185], ["armory_marker", 220]];
			if (!(alive player) || (({(player distance (getMarkerPos (_x select 0))) <= (_x select 1)} count _noSyncZones) isEqualTo 0)) then {
				private _pos = getPosATL player;
				if (vehicle player isKindOf "Air") then {_pos set [2, 1];};
				private _randomSyncZone = [["arms_cartel", 200], ["drug_cartel", 200], ["oil_cartel", 200], ["wongs_cartel", 200], ["life_mentalHospital", 200]];
				{
					_x params ["_marker", "_distance"];
					if ((player distance (getMarkerPos _marker)) <= (_distance)) exitWith {
						_pos = [getMarkerPos _marker, 250, 300, 3, 0, 1, 0] call BIS_fnc_findSafePos;
						_pos set [2, 1];
					};
				} forEach _randomSyncZone;
                _pos = if (surfaceIsWater _pos) then {getPosASL player} else {_pos};
				life_ses_last_pos = _pos;
			};
		} else {
			life_ses_last_pos = [];
		};
		_packet pushBack life_ses_last_pos;
	};
};

if (life_lastUpdateRequest == format ["%1", _packet]) exitWith {};
life_lastUpdateRequest = format ["%1", _packet];

[_packet, "RDB_fnc_updateRequest", false, false] spawn life_fnc_MP;
