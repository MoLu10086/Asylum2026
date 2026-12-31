#include "..\macro.h"
// File: core\init.sqf
// Description: Master client initialization file.

life_message_active = scriptNull;
life_firstSpawn = true;
life_session_completed = false;
life_lastDisplay = -2;

life_loadingScreenStatus = "Setting Up Client, Please Wait...";

private _timeStamp = diag_tickTime;
diag_log "------------------------------------------------------------------------------------------------------";
diag_log format ["--------------------------------- Starting %1 Life Client Init ----------------------------------", ASY_worldName];
diag_log "------------------------------------------------------------------------------------------------------";

waitUntil {!isNull player && player == player};
waitUntil {!(isNull (findDisplay 46))};

if !(call life_fnc_isDominationActive) then {
	[true] spawn life_fnc_loadingScreen;
	uiSleep 0.05;
	["initWelcomeUI"] spawn life_fnc_welcomeUI;
} else {
	[false] spawn life_fnc_loadingScreen;
};

uiSleep 1.5;
waitUntil {!isDedicated || time > 40};

// Setup initial client core functions
diag_log "::Life Client:: Initialization Variables";
[] call compile PreprocessFileLineNumbers "core\configuration.sqf";

if (ASY_Server isEqualTo 2) then {
	switch (ASY_worldName) do {
		case ("Vidda"): {[] call life_fnc_mapDataVidda};
	    case ("Chernarus Autumn"): {[] call life_fnc_mapDataChernarus};
	    case ("Sahrani"): {[] call life_fnc_mapDataSahrani};
        case ("Zargabad"): {[] call life_fnc_mapDataZargabad};
        case ("Utes"): {[] call life_fnc_mapDataUtes};
        case ("Malden"): {[] call life_fnc_mapDataMalden};
	    default {[] call life_fnc_mapDataAltis};
	};
} else {
	[] call life_fnc_mapData;
};

[] spawn life_fnc_dynamicMapSystem;

diag_log "::Life Client:: Variables initialized";
diag_log "::Life Client:: Eventhandlers completed";
diag_log "::Life Client:: Waiting for server functions to transfer..";
diag_log "::Life Client:: Received server functions.";

life_loadingScreenStatus = "Waiting For Server To Be Ready...";

diag_log "::Life Client:: Waiting for the server to be ready..";
waitUntil {!isNil "life_server_isReady"};
waitUntil {(life_server_isReady || !isNil "life_server_extDB_notLoaded")};

if (!isNil "life_server_extDB_notLoaded" && {!(life_server_extDB_notLoaded isEqualTo "")}) exitWith {
	diag_log "::Life Client:: Server did not load extDB3";
	life_loadingScreenStatus = "Server Side Extension EXTDB3 was not loaded into the engine. Contact an Asylum Developer";
};

waitUntil {(!isNil "SRV_VehiclesLoaded")};
waitUntil {SRV_VehiclesLoaded};

[] call life_fnc_dataQuery;
waitUntil {life_session_completed};

life_loadingScreenStatus = "Finishing Client Setup...";

[] spawn life_fnc_initStats;

// Set default client settings if lacking or not set...
if ((isNil {profileNamespace getVariable "AsylumClientSettings"}) || {(count (profileNamespace getVariable "AsylumClientSettings")) < count life_clientDefaultSettings}) then {
	life_scrollDisabled = false;
	life_hexMode = false;
	life_showTitle = true;
};

// if (!isnil {profileNamespace getVariable "ASYLUM_favApps"}) then {
// 	life_phone_buttons_fav = profileNamespace getVariable "ASYLUM_favApps";
// };

private _handle = scriptNull;
switch (playerSide) do {
	case west: {_handle = [] spawn life_fnc_initCop};
	case civilian: {_handle = [] spawn life_fnc_initCiv};
	case independent: {_handle = [] spawn life_fnc_initMedic};
};

waitUntil {scriptDone _handle};
[] call life_fnc_zoneCreator;

if !(call life_fnc_isDominationActive) then {
	player setVariable ["ga_restrained", false, true];
	player setVariable ["ga_escorting", false, true];
	player setVariable ["ga_transporting", false, true];
};

diag_log "Past Settings Init";
[] execFSM "core\fsm\client.fsm";
diag_log "Executing client.fsm";
waitUntil {!(isNull (findDisplay 46))};
diag_log "Display 46 Found";
diag_log "::Life Client:: Setting up Eventhandlers";
[] call life_fnc_setupEVH;
diag_log "------------------------------------------------------------------------------------------------------";
diag_log format["---------------------------------- End of %1 Life Client Init :: Total Execution Time %2 seconds -------------------------------------", ASY_worldName, diag_tickTime - _timeStamp];
diag_log "------------------------------------------------------------------------------------------------------";

life_sidechat = true;

if (playerSide isEqualTo civilian || playerSide isEqualTo independent) then {
	[life_sidechat] call life_fnc_manageSidechat;
};

life_loadingScreenStatus = "Asylum Client Loaded";

[] call life_fnc_hudSetup;

life_activeSmoke = false;
[] spawn {
	while {true} do {
		life_activeSmoke = (player nearObjects ["SmokeShellVehicle", 7]) isNotEqualTo [];
		uiSleep 1;
	};
};

LIFE_ID_PlayerTags = addMissionEventHandler ["EachFrame", {call life_fnc_playerTags}];
[] call life_fnc_settingsInit;

player setVariable ["ga_steamid", getPlayerUID player, true];
player setVariable ["ga_name", profileName, true];
if (call life_fnc_isDominationActive) then {player setVariable ["ga_steamname", profileNameSteam, true];};
player switchCamera "EXTERNAL";

if ((call life_subscribed) && (playerSide isEqualTo civilian)) then {
	player setVariable ["ga_subscriber", true, true];

	if ((((profileNamespace getVariable ["ga_coloredHexesData", [[-1, ""], []]]) param [0, []]) param [1, ""]) isNotEqualTo "") then {
		player setVariable ["ga_coloredHexesData", (((profileNamespace getVariable ["ga_coloredHexesData", [[-1, ""], []]]) param [0, []]) param [1, ""]), -2];
	};
};

setPlayerRespawnTime life_respawn_timer;

life_fnc_moveIn = compileFinal "player moveInCargo (_this select 0);";

[] spawn life_fnc_survival;

if (playerSide isEqualTo independent) then {
life_paycheck = 1700;
};

if (playerSide isEqualTo West) then {
    private _paycheckValues = [100, 1500, 3200, 4000, 5500, 6000, 7500, 7500];
    private _copLevel = call life_copLevel;

    if (_copLevel >= 1 && _copLevel <= count _paycheckValues) then {
        life_paycheck = _paycheckValues select _copLevel;
    } else {
        life_paycheck = 100;
    };
};

// admins and above earn more than minimum wage
if (call(life_adminLevel) >= 3) then {
	life_paycheck = 7500;
};
__SETCONST__(life_paycheck,life_paycheck); //Make the paycheck static.

[
	{
		private _units = (player nearEntities [["CAManBase", "Car", "Air", "Ship"], 20]) select {
			// CAManBase should always be included
			if (_x isKindOf "CAManBase") then {
				true;
			// Vehicles should only be included if it contains a player
			} else {
				isPlayer _x;
			};
		};
		_units = _units - [vehicle player];
		life_tag_cache = life_tag_units;
		life_tag_units = _units;
	},
	[],
	1.3
] call life_fnc_addPerFrameHandler;

[["-INITPLAYER-", player, (profileName), format ["initialised as %1 at %2", side player, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;


// Domination shizzle loading
if (SRV_dominationEvent select 0) then {
	["initPolygon"] spawn life_fnc_initDominationEvent;
	["setupTrigger"] spawn life_fnc_initDominationEvent;

	private _hardPointFlag = domination_flags param [domination_flags findIf {(_x getVariable ["ga_domination_hardpoint", [false, -1, "Unknown", 0]]) param [0, false]}, objNull];
	if !(isNull _hardPointFlag) then {
		["hardpoint", [_hardPointFlag]] spawn life_fnc_dominationMission;
	};
};

["deleteGear"] spawn life_fnc_dominationEventGearCheck;

// Draws evidence lockup polygon
(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {
	params ["_control"];
	// Guarded -- the handler outlives missionNamespace on a restart, and drawPolygon errors every frame on an empty array.
	private _poly = missionNamespace getVariable ["life_eviFencePoly", []];
	if (count _poly < 3) exitWith {};
	_control drawPolygon [_poly, [0,0,1,1]];
}];


if (!isNull (findDisplay 17000)) then {
	closeDialog 0;
};

"loadingScreen" cutText ["", "PLAIN"];

private _clientSettings = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 23;
if !(_clientSettings) then {life_compassHudToggle = false;} else {[] spawn life_fnc_compassDisplay;};

[] spawn life_fnc_welcomeCredits;

// Restart market demand -- see core\config\fn_marketDemandCfg.sqf. Waits for the server's pick rather
// than assuming it landed, or a client connecting during server start reads the empty pair and says nothing.
[] spawn {
	private _timeout = time + 60;
	waitUntil {
		uiSleep 1;
		(time > _timeout) || {!(((["getItems"] call life_fnc_marketDemandCfg) param [0, ""]) isEqualTo "")}
	};

	(["getItems"] call life_fnc_marketDemandCfg) params [["_illegal", ""], ["_legal", ""]];
	if (_illegal isEqualTo "" || _legal isEqualTo "") exitWith {};

	/* The boosted sell price rather than the percentage - "$1,302" is what a player weighs a run against. Same list price the Market app and fn_mark1et quote; a shop that also sells the item caps its payout, see fn_virtualShopManage. */
	private _priceOf = {
		params ["_item"];
		private _price = (["getLowestPrice", _item] call life_fnc_virtItemCfg)
		               * (["getMultiplier", _item] call life_fnc_marketDemandCfg);
		[floor _price] call life_fnc_numberText
	};

	[0, format [
		"In demand this restart: %1 sells for $%2, %3 for $%4.",
		["getName", _illegal] call life_fnc_virtItemCfg,
		[_illegal] call _priceOf,
		["getName", _legal] call life_fnc_virtItemCfg,
		[_legal] call _priceOf
	]] call life_fnc_broadcast;
};

// // Init domination
// if (call life_fnc_isDominationActive) then {
// 	uiSleep 5;

// 	[] spawn life_fnc_dominationClient;

// 	private _hardPointFlag = domination_flags param [domination_flags findIf {(_x getVariable ["ga_domination_hardpoint", [false, -1, "Unknown", 0]]) param [0, false]}, objNull];
// 	if !(isNull _hardPointFlag) then {
// 		["hardpoint", [_hardPointFlag]] spawn life_fnc_dominationMission;
// 	};

// 	private _juggernautMan = allUnits param [allUnits findIf {(_x getVariable ["ga_dominationJug", false])}, objNull];
// 	if !(isNull _juggernautMan) then {
// 		["jugEffects", [_juggernautMan]] spawn life_fnc_dominationMission;
// 	};
// } else {
	//waitUntil {uiSleep 0.1; life_loadingScreenStatus isEqualTo "Asylum Client Loaded"};

	//waitUntil {uiSleep 0.1; life_loadingScreenStatus isEqualTo "Asylum Client Loaded"};
	//"life_welcomeUI" cutText ["", "PLAIN"];
	//cutText ["", "BLACK IN"];

	// Draws evidence lockup polygon
	// (findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {
	// 	params ["_control"];
	// 	_control drawPolygon [life_eviFencePoly, [0,0,1,1]];
	// }];

	// ["initPolygon"] spawn life_fnc_initDominationEvent;

	// if (!isNull (findDisplay 17000)) then {
	//     closeDialog 0;
	// };

	// "loadingScreen" cutText ["", "PLAIN"];

	// [] spawn life_fnc_welcomeCredits;
// };

