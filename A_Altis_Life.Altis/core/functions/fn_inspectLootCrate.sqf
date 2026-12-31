// File: fn_inspectLootCrate.sqf
// Author: Paratus
// Description: Displays information for selected loot crate

params [
    ["_type",0,[0]]
];

if (_type isEqualTo 0) exitWith {};

if (!isNull (findDisplay 22200)) exitWith {}; //Already at the menu, block for abuse?

life_crate = _type;
["lootcrate_menu"] call life_fnc_createDialog;

disableSerialization;
waitUntil {!isNull (findDisplay 22200)};

private _display = findDisplay 22200;
private _countLabel = _display displayCtrl 22201;
private _commonItems = _display displayCtrl 22202; // #1eff00
private _rareItems = _display displayCtrl 22204; // #0070dd
private _limitedItems = _display displayCtrl 22206; // #a335ee
private _buyButton = _display displayCtrl 22212;
private _openButton = _display displayCtrl 22214;

_countLabel ctrlSetText format ["POSSIBLE CONTENTS OF LOOT CRATE (you have %1 keys)", life_lootKeys select (_type - 1)];
_openButton ctrlEnable ((life_lootKeys select (_type - 1)) > 0);

private _items = [_type] call life_fnc_lootCrateItems;

private _itemST = "";
{ _itemST = _itemST + (_x select 1) + "<br/>" } forEach (_items select 0);
_commonItems ctrlSetStructuredText parseText format ["<t size='0.8' color='#1eff00'>%1</t>", _itemST];
_itemST = "";
{ _itemST = _itemST + (_x select 1) + "<br/>" } forEach (_items select 1);
_rareItems ctrlSetStructuredText parseText format ["<t size='0.8' color='#0070dd'>%1</t>", _itemST];
_itemST = "";
{ _itemST = _itemST + (_x select 1) + "<br/>" } forEach (_items select 2);
_limitedItems ctrlSetStructuredText parseText format ["<t size='0.8' color='#a335ee'>%1</t>", _itemST];
