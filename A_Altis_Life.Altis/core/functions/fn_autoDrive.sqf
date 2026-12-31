// File: fn_autoDrive.sqf
// Author: Henry
// Description: Toggles autodriving on or off.

// Init
private _vehicle = vehicle player;
private _speed = speed _vehicle;

// Exit checks
if (isNull objectParent player) exitWith {};
if !((driver _vehicle) isEqualTo player) exitWith {};
if (isNull _vehicle || !(_vehicle isKindOf "Car" || _vehicle isKindOf "Air" || _vehicle isKindOf "Ship")) exitWith {};
if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {};
if !(local _vehicle) exitWith {["This vehicle is not yours.", "basic"] spawn life_fnc_handleMessage;};

// Auto drive
_vehicle setCruiseControl [_speed, true];
[format ["Cruise Control set to %1 km/h. Brake to disable.", round _speed], "basic"] spawn life_fnc_handleMessage;
