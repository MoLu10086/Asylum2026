// File: fn_setVehicleIdle.sqf
// Description: Starts or resets a vehicle's despawn timer, clamping pocket vehicles to a much shorter leash.
// Author: Jesse "tkcjesse"

params [
	["_vehicle", objNull, [objNull]],
	["_time" ,900, [0]]
];

if (isNull _vehicle) exitWith {};
if !(_vehicle isKindOf "Car" || _vehicle isKindOf "Ship" || _vehicle isKindOf "Air") exitWith {};

// Pocket vehicles are throwaway transport, so the clamp lives here rather than at each call site and every caller keeps working unchanged.
if (_vehicle getVariable ["ga_pocketVehicle", false]) then {
	_time = _time min 120;
};

if ((_vehicle inPolygon (SRV_dominationEvent select 4)) && (SRV_dominationEvent select 0)) exitWith {
private _deleteTime = if ([_vehicle] call life_fnc_inDomSafezone) then {60} else {120};
_vehicle setVariable ["ga_dom_objectCleanTime", serverTime + _deleteTime, 2];
};

if (((_vehicle distance (getMarkerPos "gangboat_label") <= 250) ||(_vehicle distance (getMarkerPos "gang_fortress_marker") <= 250)) && (((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2] == true) || ((life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2] == true))) exitWith {
[[_vehicle, _time min 220], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;
};

if (life_idleVehicleCache isEqualTo []) exitWith {
	life_idleVehicleCache pushBack [_vehicle, serverTime];
	[[_vehicle, _time], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;
};

private _exit = false;

{
	_x params ["_cachedVehicle", "_lastTimeReset"];
	if (_cachedVehicle isEqualTo _vehicle) exitWith {
		_exit = true;

		// Minimum time between despawn timer resets, so we are not firing at the server on every door.
		// 90s is nothing against a 15 minute leash but would swallow most of a pocket vehicle's two minutes, so those reset more readily.
		private _resetThreshold = if (_vehicle getVariable ["ga_pocketVehicle", false]) then {15} else {90};
		if ((serverTime - _lastTimeReset) >= _resetThreshold) then {
			[[_vehicle, _time], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;
			_x set [1, serverTime];
		};
	};
} forEach life_idleVehicleCache;

// Was found in the array, exit out
if (_exit) exitWith {};

life_idleVehicleCache pushBack [_vehicle, serverTime];
[[_vehicle, _time], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;

[] spawn{
	{
		_x params ["_cachedVehicle"];
		if (isNull _cachedVehicle) then {
			deleteVehicle _cachedVehicle;
			life_idleVehicleCache deleteAt _forEachIndex;
		};
		uiSleep 0.3;
	} forEach life_idleVehicleCache;
};
