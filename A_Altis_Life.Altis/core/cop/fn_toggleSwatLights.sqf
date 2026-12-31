#include "..\..\macro.h"
if (scriptAvailable(2.5)) exitWith {["Slow it down buddy!"] spawn life_fnc_handleMessage;};
// File: fn_toggleSwatLights.sqf
// Author: Mitch
// Description: Toggles SWAT lights for vehicles

params [
  ["_veh",objNull,[objNull]]
];

_veh = vehicle player;

// Exit checks
if (isNull _veh) exitWith {}; //Bad entry!
if !(call life_subscribed) exitWith {["You must be an active subscriber to use this feature!"] spawn life_fnc_handleMessage};
if !((driver _veh) isEqualTo player) exitWith {["You must be the driver to toggle SWAT Lights!"] spawn life_fnc_handleMessage};
if (_veh isEqualTo player) exitWith {["You must be in a vehicle to toggle SWAT Lights!"] spawn life_fnc_handleMessage};
if ((typeOf _veh) == "Steerable_Parachute_F") exitWith {};

// Get current state
private _SWATlightState = _veh getVariable ["ga_SWATLights", false];

// Toggle SWAT lights
if (_SWATlightState) then {
	_veh setVariable ["ga_SWATLights", false, true];
	if (_veh getVariable "ga_lights") then {
		// Stop
		_veh setVariable ["ga_lights", false, true];
		uiSleep 0.2;
		// Start
		[_veh] call life_fnc_sirenLights;
	};
} else {
	_veh setVariable ["ga_SWATLights", true, true];
	if (_veh getVariable "ga_lights") then {
		// Stop
		_veh setVariable ["ga_lights", false, true];
		uiSleep 0.2;
		// Start
		[_veh] call life_fnc_sirenLights;
	} else {
		// Start
		[_veh] call life_fnc_sirenLights;
	}
};
