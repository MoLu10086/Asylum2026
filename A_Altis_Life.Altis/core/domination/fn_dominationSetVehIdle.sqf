// File: fn_dominationSetVehIdle.sqf
// Author: Mr. Slick

params [
	["_vehicle", objNull, [objNull]]
];

if (isNull _vehicle) exitWith {};
if !(_vehicle isKindOf "Car" || _vehicle isKindOf "Ship" || _vehicle isKindOf "Air") exitWith {};

private _deleteTime = if ([_vehicle] call life_fnc_inDomSafezone) then {60} else {120};

_vehicle setVariable ["ga_dom_objectCleanTime", serverTime + _deleteTime, 2];
