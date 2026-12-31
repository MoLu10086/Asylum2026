// File: fn_bankLighthouseToggle.sqf
// Author: Pizza Man
// Description: Server toggles lighthouse lights

params [
	["_doShutDown", false],
	["_object", objNull, [objNull]]
];
if (isNull _object) exitWith {};

// Init Lights
private _lights = ["Cabin_illumination_hitpoint", "Light_1_hitpoint", "Light_2_hitpoint", "Light_3_hitpoint"];

// Toggle lighthouse lights
private _toggle = if (_doShutDown) then {1} else {0};

{ _object setHit [_x, _toggle]; } forEach _lights;
