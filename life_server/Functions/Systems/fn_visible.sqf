/*
	File: fn_visible.sqf
	Author: Alan

	Description:
	To hide an admin
*/

params [
	["_unit",objNull,[objNull]],
	["_vis",false,[false]],
	["_adminLvl",0,[0]]
];

if (isNull _unit) exitWith {};

if ([_unit, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if ([_unit] call TON_fnc_isAdmin) exitWith {};

if (_adminLvl < 1) exitWith {};

if (_vis) then {
	_unit hideObjectGlobal true;
	_unit allowDamage false;
} else {
	_unit hideObjectGlobal false;
	_unit allowDamage true;
};
