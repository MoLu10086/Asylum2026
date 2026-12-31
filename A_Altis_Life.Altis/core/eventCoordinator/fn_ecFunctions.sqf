#include "..\..\macro.h"
// File: fn_ecFunctions.sqf
// Author: WitZ
// Description: stuff

params [
	["_type", "", [""]],
	["_dataArray", [], []]
];

if (_type isEqualTo "") exitWith {};
if ((call life_eventCoordinatorLevel) < 1) exitWith {};
if (_type != "eventMode" && {!life_eventMode}) exitwith {};

//disableSerialization;
//private _display = findDisplay 14900;

switch (_type) do {
	case "eventMode": {
		if (life_eventMode) then {
			life_eventMode = false;

			player setVariable ["ga_aMode", false, true];
			player allowDamage true;

			["You turned off event mode!", "basic"] spawn life_fnc_handleMessage;
			[["-ECACTION-", player, (profileName), "disabled eventmode."], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

			[] spawn{
				uiSleep (60 * 2);
				if !(life_eventMode) then {
					player setVariable ["ga_aMode", false, true];
					[["-ECACTION-", player, profileName, "event coordinator godmode shutoff."], "TON_fnc_logIt", 2] spawn life_fnc_MP;
				};
			};

		} else {
			life_eventMode = true;

			player setVariable ["ga_aMode", true, true];
			player allowDamage false;

			asyv_hunger = 100;
			asyv_thirst = 100;

			private _asy_dmg = player;
			_asy_dmg setDamage 0;

			// [] spawn{
			// 	while {true} do {
			// 		if !(life_eventMode) exitWith {};
			// 		private _markers = [];
			// 		private _marker = "";
			// 		private _color = "";
			// 		waitUntil {uiSleep 0.2; visibleMap};

			// 		{
			// 			_marker = createMarkerLocal [format ["%1_marker_HAX", _x], getPosATL _x];
			// 			_marker setMarkerTypeLocal "Mil_dot";
			// 			_marker setMarkerTextLocal format ["[DEAD] - %1 - %2m", _x getVariable ["ga_name", "Unknown"], round (player distance _x)];
			// 			_marker setMarkerColorLocal "ColorGrey";
			// 			_markers pushBack [_marker, _x];
			// 		} forEach allDeadMen - [player];

			// 		{
			// 			_marker = createMarkerLocal [format ["%1_marker_HAX", _x], getPosATL _x];
			// 			_marker setMarkerTypeLocal "Mil_dot";
			// 			_marker setMarkerTextLocal format ["%1 - %2m", name _x, round (player distance _x)];
			// 			_markers pushBack [_marker, _x];
			// 			_color = switch (side _x) do {
			// 				case west: {"colorBLUFOR"};
			// 				case independent: {"ColorGreen"};
			// 				default {"colorCivilian"};
			// 			};
			// 			_marker setMarkerColorLocal _color;
			// 		} forEach playableUnits - [player];

			// 		while {visibleMap && life_eventMode} do {
			// 			{
			// 				_x params ["_marker", "_unit"];
			// 				if (!isNull _unit && !isNil "_unit") then {
			// 					_marker setMarkerPosLocal (getPosATL _unit);
			// 				};
			// 			} forEach _markers;
			// 			if !(visibleMap) exitWith {};
			// 			uiSleep 0.02;
			// 		};

			// 		{
			// 			deleteMarkerLocal (_x select 0);
			// 		} forEach _markers;
			// 		_markers = [];
			// 		if !(life_eventMode) exitWith {};
			// 	};
			// };

			["You turned on event mode!", "basic"] spawn life_fnc_handleMessage;
			[["-ECACTION-", player, (profileName), "enabled eventmode."], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};

		disableSerialization;
		private _display = findDisplay 14900;
		{ (_display displayCtrl _x) ctrlEnable life_eventMode; } forEach [14952,14954,14955,14956,14957,14958,14959,14968,14969,14970,14971,14973,14974,14964,14960,14961,14962];
	};

	case "invisible": {
		private _isInvis = player getVariable ["ga_invisOn", false];

		if !(_isInvis) then {
			player setVariable ["ga_invisOn", true, true];

			["You are now invisible.", "basic"] spawn life_fnc_handleMessage;
			[[player, true, 2],"TON_fnc_visible",2] spawn life_fnc_MP;
			[["-ECACTION-", player, (profileName), format ["went invisible."]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		} else {
			player setVariable ["ga_invisOn", false, true];

			["You are now visible.", "basic"] spawn life_fnc_handleMessage;
			[[player, false, 2],"TON_fnc_visible",2] spawn life_fnc_MP;
			[["-ECACTION-", player, (profileName), format ["removed invisibility."]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};
	};

	case "revive": {
		if ((lbCurSel 14950) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};
		private _unit = lbData [14950, lbCurSel 14950];
		_unit = missionNamespace getVariable _unit;

		if (isNil "_unit" || {isNull _unit}) exitWith {};

		[[player, false, true, false], "life_fnc_revived", _unit] spawn life_fnc_MP;

		// this is the only case where a civ could get bugged with the medic request button therefor we place this in the admin script and not in life_fnc_revived
		// if someone exploits they deserve to feel the pain of not being able to request
		_unit setVariable ["ga_suicideVestDeath", false, true];

		[["-ECACTION-", player, profileName, format ["admin revived %1.", name _unit]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};

	case "tptome": {
		if ((lbCurSel 14950) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};

		private _unit = missionNamespace getVariable (lbData [14950, lbCursel 14950]);
		if (isNil "_unit") exitWith {};
		if (isNull _unit || {_unit isEqualTo player}) exitWith {};

		(vehicle _unit) setPosATL (getPosATL player);

		if (_unit getVariable["ga_timeTrialActive", false]) then {
			_unit setVariable['ga_timeTrialActive', false, true];
		};

		if (_unit getVariable["ga_airTimeTrialActive", false]) then {
			_unit setVariable['ga_airTimeTrialActive', false, true];
		};

		[["-ECACTION-", player, profileName, format ["TPed %1 (%2) to self. Nearby players: %3.", name _unit, getPlayerUID _unit, (allPlayers select {_x distance player < 100}) apply {name _x}]], 'TON_fnc_logIt', 2, false, false] spawn life_fnc_MP;

	};

	case "tptothem": {
		if ((lbCurSel 14950) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};

		private _unit = missionNamespace getVariable (lbData [14950, lbCursel 14950]);
		if (isNil "_unit") exitWith {};
		if (isNull _unit || {_unit isEqualTo player}) exitWith {};

		player setPosATL (getPosATL vehicle _unit);

		[["-ECACTION-", player, profileName, format ["TPed to %1 (%2). Nearby players: %3.", name _unit, getPlayerUID _unit, (allPlayers select {_x distance player < 100}) apply {name _x}]], 'TON_fnc_logIt', 2, false, false] spawn life_fnc_MP;
	};

	case "restrain": {
		if ((lbCurSel 14950) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};

		private _unit = lbData [14950, lbCurSel 14950];
		_unit = missionNamespace getVariable _unit;

		if (isNil "_unit") exitwith {};
		if (isNull _unit) exitWith {};
		if !(isPlayer _unit) exitWith {};

		private _action = false;
		if (_unit isEqualTo player) then {
			_action = [
				"Are you sure you want to restrain yourself?",
				"Admin Restrain Self",
				"Yes",
				"No"
			] call BIS_fnc_guiMessage;
		};

		if (_action || !(_unit isEqualTo player)) then {

			if (_unit getVariable ["ga_adminRestrain", false]) exitWith {};

			[[], "life_fnc_closeMap", _unit, false] spawn life_fnc_MP;

			uisleep 0.1;

			_unit setVariable ["ga_adminRestrain", true, true];
			_unit setVariable ["ga_restrained", true, true];

			[[player], "life_fnc_unitRestrain", _unit, false] spawn life_fnc_MP;
			[format ["You have restrained %1", name _unit], "warning"] spawn life_fnc_handleMessage;

			[["-ECACTION-", player, (profileName), format ["Restrained %1", name _unit]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};
	};

	case "unrestrain": {
		if ((lbCurSel 14950) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};

		private _unit = lbData [14950,lbCurSel (14950)];
		_unit = missionNamespace getVariable _unit;

		if (isNull _unit || !((_unit getVariable ["ga_adminRestrain", false]) || (_unit getVariable ["ga_restrained", false]))) exitWith {};

		{
			_x params ["_var", "_value"];
			if (_unit getVariable [_var, true]) then {
				_unit setVariable [_var, _value, true];
			};
		} forEach [["ga_adminRestrain", false], ["ga_restrained", false], ["ga_escorting", false], ["ga_transporting", false]];

		detach _unit;

		[format ["You have un-restrained %1", name _unit], "warning"] spawn life_fnc_handleMessage;
		[["-ECACTION-", player, (profileName), format ["un-restrained %1", name _unit]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};

	case "setposinput": {
		_dataArray params [
			["_self", true, [true]]
		];

		private _asy_pos = parseSimpleArray (ctrlText 14970);

		if (_self) then {
		    player setPosATL _asy_pos;
		    [["-ECACTION-", player, profileName, format ["TPed to POS %1. Nearby players: %2.", _asy_pos, (allPlayers select {_x distance player < 100}) apply {name _x}]], 'TON_fnc_logIt', 2, false, false] spawn life_fnc_MP;
		} else {
		   if ((lbCurSel 14950) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};
		   private _unit = lbData [14950, lbCurSel 14950];
		   _unit = missionNamespace getVariable _unit;
		   _unit setPosATL _asy_pos;

		    [["-ECACTION-", player, profileName, format ["TPed %1 (%2) to POS %3. Nearby players: %4.", name _unit, getPlayerUID _unit, _asy_pos, (allPlayers select {_x distance _unit < 100}) apply {name _x}]], 'TON_fnc_logIt', 2, false, false] spawn life_fnc_MP;
		};
	};

	case "jail": {
		if ((lbCurSel 14950) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};
		private _unit = lbData [14950, lbCurSel 14950];
		_unit = missionNamespace getVariable _unit;

		if (isNil "_unit" || {isNull _unit} || {_unit isEqualTo player}) exitWith {};

		private _action = [
			format ["Are you sure you wish to use your Event Coordinator powers to jail %1?",[name _unit] call life_fnc_cleanName],
			format ["Deciding the fate of %1...", [name _unit] call life_fnc_cleanName],
			"JAIL HIM!",
			"Nevermind"
		] call BIS_fnc_guiMessage;

		if !(_action) exitWith {};

		[["admin_jailed", _unit], "TON_fnc_wantedAdd", 2] spawn life_fnc_MP;

		[[player, _unit, [true]], "TON_fnc_handlePrison", 2] spawn life_fnc_MP;

	};

	case "maptp": {
		[] spawn{
			while {dialog} do {
				closeDialog 0;
				uiSleep 0.05;
			};
		};

		if !("itemMap" in (assignedItems player)) then {
			player addItem "itemMap";
			player assignItem "itemMap";
		};

		openMap [true, false];
		onMapSingleClick "
			private '_action';
			[_pos select 0, _pos select 1, _pos select 2] spawn{
				_action = ['Are you sure you want to teleport to this location?','Teleport Warning','Yes','No'] call BIS_fnc_guiMessage;
				if (_action) then {
					_asy_pos = [_this select 0, _this select 1, _this select 2];
					(vehicle player) setPos [_asy_pos select 0, _asy_pos select 1, 0];
					onMapSingleClick '';
					openMap [false, false];

					_nearPlayersString = '( Near units: ';

					{
						if (_x distance vehicle player < 800) then {
							_nearPlayersString = format['%3 [%1 _ %2m] -', _x getVariable ['ga_name',name _x], _x distance vehicle player, _nearPlayersString];
						};
					} forEach playableUnits;

					_nearPlayersString = _nearPlayersString + ')';

					[['-ECACTION-', player, (profileName), format ['TPed to Map Pos: %1 - Near Players: %2.', _asy_pos, _nearPlayersString]], 'TON_fnc_logIt', 2, false, false] spawn life_fnc_MP;
				};
			};
			true";
		waitUntil {!visibleMap};
		onMapSingleClick "";
	};

	case "specA3": {
		if (ASY_Server != 2) exitWith {};

		["Initialize", [player]] call BIS_fnc_EGSpectator;
		systemChat "You are now spectating. Press F8 to stop spectating.";

		[["-ECACTION-", player, profileName, "entered Eden Specate."], "TON_fnc_logIt", 2] spawn life_fnc_MP;

		waituntil {!isNull (findDisplay 60492)};

		// Fix player list cutoff
		private _playerList = (findDisplay 60492) displayCtrl 43109;
		private _listPosition = ctrlPosition _playerList;
		_playerList ctrlSetPosition [
			_listPosition select 0,
			_listPosition select 1,
			_listPosition select 2,
			(_listPosition select 3) / 1.01
		];

		SPEC_EXIT = (findDisplay 60492) displayAddEventHandler ["KeyDown", {
			params ["_ctrl", "_code", "_shift", "_ctrlKey", "_alt"];

			if (_code isEqualTo 66) then {
				(findDisplay 60492) displayRemoveEventHandler ["KeyDown", SPEC_EXIT];
				["Terminate", [player]] call BIS_fnc_EGSpectator;
				systemChat "You have stopped spectating.";
			};

			false;
		}];

		if !(isNull (findDisplay 14900)) then {(findDisplay 14900) closeDisplay 0};
	};

	case "spawnvehicle": {
		_dataArray params [
			["_spawn", true, [true]]
		];

		disableSerialization;

		if (_spawn) then {
			private _vehicleData = parseSimpleArray (lbData [14972, lbCurSel 14972]); // ["vehicleClass", ["HMG", "ABC"]]
			private _vehicle = _vehicleData select 0;
			private _vehicleWeapons = _vehicleData select 1;
			if (isNil "_vehicle" || _vehicle isEqualTo "") exitWith {};

			if !(scriptAvailable(7)) then { ["Sending request to server to create vehicle...", "basic"] spawn life_fnc_handleMessage; };

			[1, player, _vehicle, position player, _vehicleWeapons] remoteExec ["TON_fnc_createAdminVeh", 2];

			private _extra = if (_vehicleWeapons isEqualTo []) then {""} else {format [" with weapons: %1", _vehicleWeapons joinString ", "]};
			[["-ECACTION-", player, profileName, format ["Spawned vehicle %1%2", _vehicle, _extra]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

		} else {
			if !(scriptAvailable(7)) then { ["Sending request to server to delete all event vehicles...", "basic"] spawn life_fnc_handleMessage; };

			[2, player] remoteExec ["TON_fnc_createAdminVeh", 2];
			[["-ECACTION-", player, profileName, format ["deleted all event vehicles."]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};
	};

};