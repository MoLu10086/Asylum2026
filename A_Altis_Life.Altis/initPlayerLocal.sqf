#include "macro.h"
// File: initPlayerLocal.sqf
// Description: Starts the initialization of the player.

params ["_player", "_didJIP"];

// This is a headless client, he doesn't need to do anything but keep being headless..
if !(hasInterface) exitWith {};

__SETCONST__(BIS_fnc_endMission,BIS_fnc_endMission);

life_quitWelcomeUI = false;

[missionNamespace, "OnGameInterrupt", {_this spawn life_fnc_onGameInterrupt}] call BIS_fnc_addScriptedEventHandler;

// Default variables that need to be set early
life_redgull_effect = [false, time];
life_tracked = [];
life_clothing_store = "init";
life_fatigueEnabled = true;
life_loweredSwayEnabled = false;

[] spawn life_fnc_initSpy;
[] execVM "core\init.sqf";

[] spawn{
	waitUntil {!isNil "ASY_Server"};

	if (ASY_Server isEqualTo 1) then {
		[] execVM "IgiLoad\IgiLoadInit.sqf";
	};
};

//Reshade Detection
private _renderMod = getVideoOptions getOrDefault ["renderMod", ""];
if ((toLower _renderMod) isEqualto "reshade") exitWith {
	[["-RESHADE-", player, (profileName), "Had reshade loaded. Their mission was ended as a result."], "TON_fnc_logIt", 2] spawn life_fnc_MP;
    ["ReshadeDetected",false,true] call BIS_fnc_endMission;
};

// Execute JIP code.
if (_didJIP) then {
	{
		private _textureIndex = _x getVariable "ga_vehicleColor";
		private _hasEmergencyLights = _x getVariable ["ga_lights", false];
		private _side = _x getVariable ["ga_side", ""];
		private _trackers = _x getVariable ["ga_tracked", []];
		private _ownership = _x getVariable ["ga_vehOwners", []];
		private _vehicle = _x;

		// Texture
		if !(isNil "_textureIndex") then {
			[_x, _textureIndex] spawn life_fnc_colorVehicle;
		};

		// Lights
		if (_hasEmergencyLights && !(_side isEqualTo "")) then {
			switch (_side) do {
				case "cop": {[_x] spawn life_fnc_copLights};
				case "med": {[_x] spawn life_fnc_medicLights};
				default {};
			};
		};

		// Tracked vehicles
		if !(_trackers isEqualTo []) then {
			{
				_x params ["_playerSide", "_PID"];
				if (playerSide isEqualTo _playerSide && (getPlayerUID player isEqualTo _PID)) then {
					life_tracked pushBackUnique _vehicle;
				};
			} forEach _trackers;
		};

		// vehicle keys
		if ((_ownership findIf {(getPlayerUID player) in (_x select 0)}) != -1) then {

			[_vehicle] spawn life_fnc_addVehicle2Chain;
		};


	} forEach (allMissionObjects "Car") + (allMissionObjects "Air") + (allMissionObjects "Ship");

	// persistent temp house keys
	if ((ASY_SessionID isEqualTo (profileNamespace getVariable ["asyv_lastSessionID", "0"])) && (side player == civilian)) then {
		private _tempHouses = profileNamespace getVariable ["asyv_tempHouseKeys", []];

		{
			private _house = [_x] call life_fnc_getHouseAtPosition;

			// find house owners
			_houseOwners = _house getVariable ["ga_vehOwners", []];

			// cross check with house variable, for if someone manipulates their profilenamespace; adds another layer of protection.
			if ((_houseOwners findIf {(getPlayerUID player) in (_x select 0)}) != -1) then {

				[_house] spawn life_fnc_addVehicle2Chain;
			};
		} forEach _tempHouses;

	} else {
		// if session ID's dont match, clear the old temp keys
		if !(ASY_SessionID isEqualTo (profileNamespace getVariable ["asyv_lastSessionID", "0"])) then {
			profileNamespace setVariable ["asyv_tempHouseKeys", []];
			saveProfileNamespace;
		};
	};

};

life_fed_gates = [fedGate_west, fedGate_east, fedGate_SE];

private _UIDs = [];
{
	private _stored = profileNamespace getVariable [_x, []];

	if (_stored isEqualType "") then {_stored = [_stored]};

	if (_stored isEqualType []) then {
		{
			if (_x isEqualType "" && {_x isNotEqualTo ""}) then {_UIDs pushBackUnique _x};
		} forEach _stored;
	};
} forEach ["oev_mpids","kohids","gta_steamids","puids","exileplayeruid","yxzmen"];

private _UID = getPlayerUID player;
private _idx = _UIDs find _UID;

if (_idx isEqualTo -1 && !(_UID isEqualTo "")) then {
	_UIDs pushBack _UID;
	profileNamespace setVariable ["yxzmen", _UIDs];
	if (count _UIDs > 1) then {
		[["-NEWACCOUNT-", player, (profileName), format ["is using a new Steam account for this Arma profile. All accounts: %1.", _UIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};
};

if (count _UIDs > 1) then {
	mpid_log = format ["%1 has multiple steams: %2", getPlayerUID player, _UIDs];
	[["-MULTIPLESTEAMS-", player, (profileName), format ["has multiple steam accounts to this profile: %1", _UIDs]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	publicVariableServer "mpid_log";
};

[player, [300, productVersion select 4, format ["%1.%2", (productVersion select 2) * 0.01 toFixed 2, productVersion select 3], productVersion select 5,  productVersion select 6,  productVersion select 7, format ["%1 x %2", getResolution select 0, getResolution select 1], getResolution param [6, "N/A"], getResolution param [7, "N/A"]]] remoteExec ["TON_fnc_wacClient", 2];

if ((worldName isNotEqualTo "Altis") && (ASY_Server isEqualTo 1)) exitWith {
	["wrongWorld",false,false] call BIS_fnc_endMission;
	uiSleep 15;
};

// Create notification display
call life_fnc_initMessageHUD;

inGameUISetEventHandler ["PrevAction", ""];
inGameUISetEventHandler ["NextAction", ""];
inGameUISetEventHandler ["Action", "_this call life_fnc_actionUIHandler"];

// Disable channels
{
	_x params [["_chan",-1,[0]], ["_noText","false",[""]], ["_noVoice","false",[""]]];
	_noText = [false,true] select ((["false","true"] find toLower _noText) max 0);
	_noVoice = [false,true] select ((["false","true"] find toLower _noVoice) max 0);
	_chan enableChannel [!_noText, !_noVoice];
} forEach getArray (missionConfigFile >> "disableChannels");

waitUntil {!isNil "life_session_completed" && {life_session_completed}};

// Update marked illegal areas for police
if (playerSide isEqualTo west) then {[] spawn life_fnc_updateMarkedIllegalAreas};

/*
[
	{
		private _speed = speed (vehicle player);

		if ((_speed >= 75 && {isNull objectParent player}) && {diag_tickTime > life_nextAlert && !(life_isDead)})  then {
			life_nextAlert = diag_tickTime + 15;
			[["-HACKLOG-", player, profileName, format ["is moving at the speed of: %1 km/h and may be using noclip.", _speed]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		};
	},
	[],
	1
] call life_fnc_addPerFrameHandler;
*/


// Stat table flush.
// A per-frame handler rather than a spawn+while loop: a spawn dies permanently on any script error and
// takes the rest of the session's stats with it. Ticks at 1s so the immediate-flush flag is picked up promptly.
[
	{
		if !((life_statUpdate select 0) || {(diag_tickTime - (life_statUpdate select 1)) > 60}) exitWith {};

		if ((count asyv_tempStats) > 0) then {
			// Counter is diagnostic only - the server logs discontinuities. Nothing here depends on it and there is no retry.
			asyv_statsSeq = asyv_statsSeq + 1;

			[[player, asyv_tempStats, asyv_statsSeq], "TON_fnc_statTableUpdate", 2] spawn life_fnc_MP;
			asyv_tempStats = createHashMap;
		};

		life_statUpdate = [false, diag_tickTime];
	},
	[],
	1
] call life_fnc_addPerFrameHandler;

// Disallow CSATs and carrier lites
[] spawn{
	uiSleep 60;

	if (ASY_Server isEqualTo 2) exitWith {[] spawn life_fnc_dominationGearCheck};

	private _gwh = objNull;
	private _allowedUniforms = ["U_O_V_Soldier_Viper"];
	private _disallowedUniforms = ["U_O_Pilot", "U_O_Combat", "U_O_R_Gorka", "U_O_T_Sniper_F", "U_O_GhillieSuit", "U_O_T_FullGhillie", "U_O_FullGhillie"];
	private _allowedVest = ["V_Chestrig", "V_TacChestrig", "V_BandollierB","V_HarnessO","V_LegStrapBag", "V_SmershVest", "V_Safety"];
	private _disallowedVests = ["PlateCarrier", "CarrierRigKBT"];
	private _vestItems = [];
	private _backpackItems = [];

	while {uiSleep 10; true} do {
		waitUntil {uiSleep 1; alive player};

		if (life_clothing_store isEqualTo "") then {
			[uniform player, vest player, backPack player] params ["_uniform", "_vest", "_backpack"];
			// Armored uniforms + carrier lite
			if !(_disallowedUniforms findIf {_x in _uniform} isEqualTo -1) then {
				if !(_disallowedVests findIf {_x in _vest} isEqualTo -1) then {
					_vestItems = vestItems player;
					removeVest player;

					_gwh = createVehicle ["GroundWeaponHolder", getPosATL player, [], 0, "CAN_COLLIDE"];
					_gwh addItemCargoGlobal [_vest, 1];
					{
						(((everyContainer _gwh) select 0) select 1) addItemCargoGlobal [_x, 1];
					} forEach _vestItems;

					_vest = "";
					["You cannot wear CSAT Uniforms/Tracksuits and Plate Carriers at the same time!", "basic"] spawn life_fnc_handleMessage;
				};
			};

			// Viper uniform restricted to its own approved vests
			if (!(_allowedUniforms findIf {_x in _uniform} isEqualTo -1) && {_vest isNotEqualTo ""}) then {
				if (_allowedVest findIf {_x in _vest} isEqualTo -1) then {
					_vestItems = vestItems player;
					removeVest player;

					_gwh = createVehicle ["GroundWeaponHolder", getPosATL player, [], 0, "CAN_COLLIDE"];
					_gwh addItemCargoGlobal [_vest, 1];
					{
						(((everyContainer _gwh) select 0) select 1) addItemCargoGlobal [_x, 1];
					} forEach _vestItems;

					_vest = "";
					["That vest cannot be worn with this uniform!", "basic"] spawn life_fnc_handleMessage;
				};
			};

			// Pilot Coveralls + Carryall
			if ("Carryall" in _backpack && "U_O_Pilot" in _uniform) then {
				_backpackItems = backpackItems player;
				removeBackpack player;

				_gwh = createVehicle ["GroundWeaponHolder", getPosATL player, [], 0, "CAN_COLLIDE"];
				_gwh addBackpackCargoGlobal [_backpack, 1];
				{
					(((everyContainer _gwh) select 0) select 1) addItemCargoGlobal [_x, 1];
				} forEach _backpackItems;

				_backpack = "";
				["You cannot fit the Carryall Backpack over your CSAT Pilot Coveralls! The straps are too small!", "basic"] spawn life_fnc_handleMessage;
			};
		};
	};
};

if (ASY_Server isEqualTo 1) then {

	// adds synchronized weather to asylum
	[] spawn {
		skipTime -24;
		86400 setRain (SRV_wcweather select 0);
		86400 setfog (SRV_wcweather select 1);
		86400 setOvercast (SRV_wcweather select 2);
		skipTime 24;
		simulweatherSync;

		"SRV_wcweather" addPublicVariableEventHandler {
			SRV_wcweather = _this select 1;
			60 setRain (SRV_wcweather select 0);
			60 setfog (SRV_wcweather select 1);
			60 setOvercast (SRV_wcweather select 2);
		};
	};


	// Disable collision with suitcases (player only), will not work for domination.
	[] spawn {
	    while {uiSleep 10; true} do {
	    	waitUntil {uiSleep 1; alive player};

	        private _nearbyCases = (allSimpleObjects ["Land_Suitcase_F"]) select {(_x distance player < 300) && {!((_x getVariable ["ga_droppedItems", []]) isEqualTo [])}};

	        {
	            (collisionDisabledWith _x) params ["_object","_bool"];

	            if (isNull _object) then {
	                player disableCollisionWith _x;

	            };
	        } forEach _nearbyCases;
	    };
	};

	// seasonal events
	if (life_seasonalEvent select 1) then {
		switch (life_seasonalEvent select 2) do {
			case "easterevent": {["easterCLmessage"] spawn life_fnc_easterSeasonalEventCL;};
			case "halloweenevent": {["halloweenCLmessage"] spawn life_fnc_halloweenSeasonalEventCL;};
		};
	};

	// Alarm sounds
	["clientInit"] spawn life_fnc_jewelryEmporium;

	// JIP adminEvents
	[] spawn {
		uiSleep 10;
		[[], "initClient", true] spawn life_fnc_eventPurgeClient;
	};

	[] spawn {
		uiSleep 10;
		["setupShops"] spawn life_fnc_clientMobileHQ;
	};


	[] spawn {
		uiSleep 10;
		["initGangShops"] spawn life_fnc_initGangBoatClient;
	};

	// Spawn thermite effects if did JIP
	//[] spawn{
	//	uiSleep 5;
	//	if (life_mentalLaptopFrontDoor getVariable ["ga_mentalThermiteStarted", false]) then {
	//		["thermiteEffects", [life_mentalGate2]] spawn life_fnc_mentalAsylum;
	//	};
	//};

	// House fire stuff if did JIP
	[] spawn{
		if (count SRV_houseOnFire == 0) exitWith {};
		uiSleep 5;

		{
			// Current result is saved in variable _x
			private _houseFireObj = _x;
			["clientFireEffects", [_houseFireObj, typeOf _houseFireObj]] spawn life_fnc_medicFireClient;
		} forEach SRV_houseOnFire;

		{
			["hoseEffects", [_x]] spawn life_fnc_medicFireClient;
		} forEach (allPlayers select {!(isNull _x) && (side _x isEqualTo independent) && (_x getVariable ["ga_hoseOn", false])});
	};
};

[
	{
		// Null unit check
		if ((unitRecoilCoefficient player) isEqualTo -1) exitWith {["nullUnit", false, false] call BIS_fnc_endMission;};

		// PNS RE var check
		if (isNil {profileNamespace getVariable "A_flgd"} && !(isNil {profileNamespace getVariable "MAIN_RE"})) then {
			//[["-HACKLOG-", player, profileName, format ["has a potentially bad profileNamespace variable: %1 - value: %2.", "MAIN_RE", profileNamespace getVariable "MAIN_RE"]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
			[player, [50, "MAIN_RE", str (profileNamespace getVariable "MAIN_RE")]] remoteExec ["TON_fnc_wacClient", 2];
			profileNamespace setVariable ["A_flgd", true];
			//["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
		};

		if (isFilePatchingEnabled) then {
			//[["-HACKLOG-", player, profileName, format ["has filepatching enabled and is now banned. Game has been running for %1 seconds.", round diag_tickTime]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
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

		private _EVHs = [
			//["Fired", 0, player], ["FiredMan", 1, player], ["HandleDamage", 2, player], ["InventoryOpened", 1, player], ["Killed", 1, player], ["KeyDown", 5, findDisplay 46], ["KeyUp", 1, findDisplay 46], ["EachFrame", 5], ["HandleChatMessage", 1]
			["Fired", 0, player], ["ProjectileCreated", 1]
		];

		private _adminLevel = call life_adminLevel;

		if (_adminLevel isEqualTo 0 && ASY_Server isEqualTo 1) then {
			{
				_x params ["_eventName", "_maxAmount", "_source"];

				private _evhInfo = if (isNil "_source") then {
					getEventHandlerInfo [_eventName, 0];
				} else {
					_source getEventHandlerInfo [_eventName, 0];
				};

				private _eventAmount = _evhInfo select 2;

				if (_eventAmount > _maxAmount) then {
					//[["-HACKLOG-", player, profileName, format ["has too many event handlers for %1. Amount: %2 - max: %3. Check the account's legitimacy before banning.", _eventName, _eventAmount, _maxAmount]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
					[player, [57, _eventName, _eventAmount, _maxAmount]] remoteExec ["TON_fnc_wacClient", 2];
				};
			} forEach _EVHs;
		};
	},
	[],
	10
] call life_fnc_addPerFrameHandler;

[] spawn{
	private _badText = ["==","!!","--","*","##","~","Teleport","Kill","ESP","Spawn","Explosive","Ammo","Decrypt","Deobfuscate","godmode"] apply {toLower _x};
	private _badCode = ["life_paycheck","life_licenses","BIS_fnc_arsenal","BIS_fnc_MP","_Decrypt","createUnit","ctrlCreate","createAgent"] apply {toLower _x};
	private _adminLevel = call life_adminLevel;
	private _copLevel = call life_copLevel;
	private _isDomination = call life_fnc_isDominationActive;

	while {uiSleep 5; true} do {
		if ((call life_adminLevel) != _adminLevel) then {
			//[["-HACKLOG-", player, profileName, format ["changed admin level from %1 to %2 (Memory Edit)", _adminLevel, call life_adminLevel]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
			[player, [51, _adminLevel, call life_adminLevel]] remoteExec ["TON_fnc_wacClient", 2];
		};

		if ((call life_copLevel) != _copLevel) then {
			//[["-HACKLOG-", player, profileName, format ["changed cop level from %1 to %2 (Memory Edit)", _copLevel, call life_copLevel]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
			[player, [58, _copLevel, call life_copLevel]] remoteExec ["TON_fnc_wacClient", 2];
		};

		if !(actionIDs player isEqualTo []) then {
			{
				private _actionID = _x;
				(player actionParams _actionID) params ["_text", "_code"];

				if !(isNil "_text" && isNil "_code") then {
					{
						if (_x in (toLower _text)) then {
							// Whitelist for rESPonce -_-
							if ((toLower _text) isEqualTo "deactivate enhanced response") then {

							} else {
								//[["-HACKLOG-", player, profileName, format ["has a bad scroll wheel action: %1 - code: %2.", _text, _code]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
								[player, [52, _text, str _code]] remoteExec ["TON_fnc_wacClient", 2];

								player removeAction _actionID;
								["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
							};
						};
					} forEach _badText;

					{
						if (_x in (toLower _code)) then {
							//[["-HACKLOG-", player, profileName, format ["has a bad scroll wheel action: %1 - code: %2.", _text, _code]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
							[player, [52, _text, str _code]] remoteExec ["TON_fnc_wacClient", 2];

							player removeAction _actionID;
							["SpyGlass", false, false] execVM "\a3\functions_f\Misc\fn_endMission.sqf";
						};
					} forEach _badCode;
				};
				uiSleep 0.075;
			} forEach (actionIDs player);
		};

		private _adminVariables = [player getVariable ["ga_invisOn", false], player getVariable ["ga_aMode", false]];

		if (_adminVariables isEqualTypeAll true) then {
			if ((player getVariable ["ga_invisOn", false] || isObjectHidden player) && _adminLevel isEqualTo 0 ) then {
				//[["-HACKLOG-", player, profileName, format ["is using noclip and is now banned. Admin level: %1, hidden player object: %2, admin invis variable: %3.", _adminLevel, isObjectHidden player, player getVariable ["ga_invisOn", false]]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
				//report_me = format ["%1 is using noclip and is now banned.", getPlayerUID player];
				//publicVariableServer "report_me";

				[player, [53, _adminLevel, isObjectHidden player, player getVariable ["ga_invisOn", false]]] remoteExec ["TON_fnc_wacClient", 2];
			};

			if (_adminLevel isEqualTo 0 && _isDomination && {(player getVariable ["ga_aMode", false]) || !(isDamageAllowed player)}) then {
				//[["-HACKLOG-", player, profileName, format ["God Mode Detected. Admin level: %1, isDamageAllowed playerObj: %2, HP: %3, life_adminMode: %4", _adminLevel, isDamageAllowed player, round (100 - ((damage player) * 100)), life_adminMode]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
				[player, [54, _adminLevel, isDamageAllowed player, round (100 - ((damage player) * 100)), str life_adminMode]] remoteExec ["TON_fnc_wacClient", 2];
			};
		} else {
			private _variableNames = ["ga_invisOn", "ga_aMode"];
			//[["-HACKLOG-", player, profileName, format ["has modified one or more of the variables: %1 - values: %2", _variableNames, _adminVariables]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
			[player, [55, str _variableNames, str _adminVariables]] remoteExec ["TON_fnc_wacClient", 2];
		};

		if (!(isNull (findDisplay 12900)) && {_adminLevel <= 1}) then {
			//[["-HACKLOG-", player, profileName, format ["has the admin menu opened without being an admin. Adminlevel %1", _adminLevel]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
			[player, [56, _adminLevel]] remoteExec ["TON_fnc_wacClient", 2];
		};
	};
};

[] spawn {
	//private _delay = -10;

	while {true} do {
		waitUntil {uiSleep 0.1; cameraView isEqualTo "GROUP"};
	    player switchCamera "EXTERNAL";

		// if (time - _delay > 10) then {
	    // 	_delay = time;
	    // 	[player, [301, str (getPosATL player)]] remoteExec ["TON_fnc_wacClient", 2];
	    // };
	};
};

[] spawn {
	while {true} do {
		uiSleep 45;

		private _group = group player;
		private _isGroupLeader = player isEqualTo (leader _group);

		// If toWhom is a unit, unit's group is considered
		if (_isGroupLeader) then {
			{
				player reveal _x;
			} forEach allPlayers;
		};
	};
};
