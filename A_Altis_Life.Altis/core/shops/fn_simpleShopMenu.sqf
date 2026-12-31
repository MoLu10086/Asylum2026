// File: fn_simpleShopMenu.sqf
// Author: Tonic

params [
  ["_type","",[""]]
];

private _unit = cursorObject;
if (isNull _unit) exitWith {};
if !(_unit isKindOf "CAManBase") exitWith {};

if !(isNull objectParent player) exitWith {["This action cannot be performed from within a vehicle.", "basic"] spawn life_fnc_handleMessage;};
if ((player distance _unit) > 10) exitWith {["You are too far away.", "basic"] spawn life_fnc_handleMessage;};
if (serverRestartLock) exitWith {["You cannot access this menu right now. Try again after the restart!", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_restrained",false]) exitWith {};
if (player getVariable ["ga_surrendered",false]) exitWith {};

disableSerialization;
["life_simple_shop"] call life_fnc_createDialog;

private _config = [_type] call life_fnc_weaponShopCfg;
if (_config isEqualType "") exitWith {closeDialog 0;};

_config params ["_shopTitle", "_itemArray"];
ctrlSetText [38401, _shopTitle];

private _itemList = ((findDisplay 38400) displayCtrl 38403);
private _buyBtn = ((findDisplay 38400) displayCtrl 38405);
lbClear _itemList;

private _itemInfo = "";
private _itemName = "";
private _index = 0;

{
  _x params ["_itemCfg", "_customName", "_price"];
	_itemInfo = [_itemCfg] call life_fnc_fetchCfgDetails;
  _itemName = if (isNil {_customName}) then {_itemInfo select 1} else {_customName};
	_index = _itemList lbAdd _itemName;
  _itemList lbSetData [_index, _itemInfo select 0];
  _itemList lbSetPicture [_index, _itemInfo select 2];
	_itemList lbSetValue [_index, _price];
} forEach _itemArray;

((findDisplay 38400) displayCtrl 38405) ctrlSetText "Buy";

_itemList ctrlSetEventHandler ["LBSelChanged", format ["[_this, '%1'] call life_fnc_simpleShopSelection", _type]];
_buyBtn ctrlSetEventHandler ["ButtonClick", format ["[((findDisplay 38400) displayCtrl 38403), lbCurSel 38403, '%1'] call life_fnc_simpleShopBuySell", _type]];
