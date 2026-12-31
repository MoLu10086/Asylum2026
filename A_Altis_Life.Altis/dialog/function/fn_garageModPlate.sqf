// File: fn_garageModPlate.sqf
//	Author: Jesse "tkcjesse"
//	Description: Costs and stores a custom plate. Shared by the mod menu's KeyUp handler and the web UI, so the $2,500 rule lives in exactly one place.
params [["_plate", "", [""]]];

disableSerialization;
private _asy_display = findDisplay 100210;
if (isNull _asy_display) exitWith {};

private _costText = _asy_display displayCtrl 100162;
private _saveButton = _asy_display displayCtrl 100160;

if ([_plate] call life_fnc_checkPlate) then {life_modShopCosts set [10, 2500]; _saveButton ctrlEnable true;} else {life_modShopCosts set [10, 0]; _saveButton ctrlEnable false;};
if (_plate isEqualTo "") then {life_modShopCosts set [10, 0]; _saveButton ctrlEnable true;};
life_modShopChanges set [10, _plate];

private _total = 0;
{_total = _total + _x} forEach life_modShopCosts;
_costText ctrlSetText format ["$%1", [_total] call life_fnc_numberText];
