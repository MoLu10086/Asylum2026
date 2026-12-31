// File: fn_getDomCTF.sqf
// Author: Mr. Slick
// Desc: Returns CTF start and ending flag objs

if (isNull SRV_dominationCTF) exitWith {[objNull, objNull]};

(SRV_dominationCTF getVariable ["ga_domination_captureFlag", [false, objNull, "", ""]]) params [
  ["_isActive", false, [false]],
  ["_ownerObj", objNull, [objNull]],
  ["_startFlagName", "", [""]],
  ["_endFlagName", "", [""]]
];

if !(_isActive) exitWith {[objNull, objNull]};

private _startFlag = domination_flags param [["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] find _startFlagName, objNull];
private _endFlag = domination_flags param [["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] find _endFlagName, objNull];

[_startFlag, _endFlag]
