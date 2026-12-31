// File: fn_spawnMenu.sqf
// Author: Tonic
// Description: Initializes the spawn point selection menu.

// Player count radius
private _radius = 500;

if ((life_is_arrested select 0) isEqualTo 1) exitWith {
	[] spawn life_fnc_respawned;
};

private _exit = false;
if ((playerSide isEqualTo civilian) && life_respawned) then {
	private _lucky = floor (random 8) isEqualTo 0;
	if (_lucky && isNil "life_suicide") exitWith {

		private _action = [
			"You were lucky and doctors saved your life, respawn at the nearest hospital?",
			"Resilient Respawn",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if (_action) exitWith {

			[player, true] spawn life_fnc_revived;
			_exit = true;
		};
	};
};

if (_exit) exitWith {};

if (life_respawned) then {
	[] spawn life_fnc_respawned;
};

if (!isNull (findDisplay 17000)) then {
    closeDialog 0;
};

disableSerialization;

"loadingScreen" cutRsc ["life_loadingScreen", "PLAIN", -1, true];

life_suicide = nil;
["life_spawn_selection"] call life_fnc_createDialog;
(findDisplay 38500) displaySetEventHandler ["keyDown", "_this call life_fnc_displayHandler"];

private _spCfg = [playerSide] call life_fnc_spawnPointCfg;

{
	private _markerName = (_spCfg select _forEachIndex) select 1;

	if !("phouse_" in ((_spCfg select _forEachIndex) select 0)) then {
		_markerName = _markerName + format [" [%1]", count (allplayers select { (_x distance2d (getMarkerPos ((_spCfg select _forEachIndex) select 0))) < _radius })];
	};
	lbAdd [38510, _markerName];
} forEach _spCfg;

[] spawn{
	private _display = findDisplay 38500;

	while {uiSleep 1; !(isNull _display)} do {
		private _disabledCount = count life_disabled_spawns;
		private _spawnableTurfCount = {(_x getVariable ["ga_turf_data", []] param [0, -1]) isEqualTo (life_gang_data param [0, -2]) && !(_x getVariable ["ga_turf_data", []] param [2, false])} count [panagia_flag, syrta_flag, rodo_flag];

		waitUntil {
			uiSleep 1;
			isNull _display ||
			!(_disabledCount isEqualTo (count life_disabled_spawns)) ||
			!(_spawnableTurfCount isEqualTo ({(_x getVariable ["ga_turf_data", []] param [0, -1]) isEqualTo (life_gang_data param [0, -2]) && !(_x getVariable ["ga_turf_data", []] param [2, false])} count [panagia_flag, syrta_flag, rodo_flag]))
		};

		if (isNull _display) exitWith {};
		private _spCfg = [playerSide] call life_fnc_spawnPointCfg;

		lbClear 38510;
		{
			lbAdd [38510, (_spCfg select _forEachIndex) select 1];
		} forEach _spCfg;
	};
};

private _sp = _spCfg param [0, []]; // First option is set by default

[(findDisplay 38500) displayCtrl 38502, 1, 0.1, getMarkerPos (_sp param [0, "domination_cap_1"])] call life_fnc_setMapPosition;
life_spawn_point = _sp;
