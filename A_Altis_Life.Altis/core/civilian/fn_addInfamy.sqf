// File: fn_addInfamy.sqf
// Author: WitZ
// Description: Gives infamy to rebels.

params [
  ["_value" , 0, [0]],
  ["_showText" , false, [false]]
];

if (call life_fnc_isDominationActive) exitWith {};
if (!license_civ_rebel) exitWith {};
if (_value <= 0) exitWith {};

private _amount = floor (_value);

life_infamy_exp = life_infamy_exp + _amount;

[22] call life_fnc_ClupdatePartial;

if (_showText) then {
	systemChat format ["You've earned %1 infamy.", _amount];
};