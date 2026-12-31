// File: fn_inDomSafezone.sqf
// Author: Mr. Slick
// Desc: Returns true if player is in any safezone, false if not

params [
    ["_object", objNull, [objNull]]
];

if !(SRV_dominationEvent select 0) exitWith {false};

private _dominationSafezones = ["gangf_rebel_c_0","gangf_rebel_c_1"];

(({_object distance (getMarkerPos _x) <= (150)} count _dominationSafezones) isNotEqualTo 0)
