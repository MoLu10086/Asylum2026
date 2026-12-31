// File: fn_pickupObject.sqf
// Author: Paratus
// Description: Removes a placed object from the world.

private _item = cursorObject;
if (isNull _item) exitWith {};

private _index = [typeOf _item, life_placeable] call life_fnc_index;
if (_index isEqualTo -1) exitWith {["This item cannot be picked up.", "basic"] spawn life_fnc_handleMessage};
if (!(_item getVariable ['ga_placedItem', false])) exitWith {["This item was not placed by a player and cannot be picked up.", "basic"] spawn life_fnc_handleMessage};
  
(life_placeable select _index) params [
  "_itemCfgName", "_className", "_itemLongName", "_rotation", "_distance", "_damagable"
];

if !([true, _itemCfgName, 1] call life_fnc_handleInv) exitWith {[format ["You don't have room in your inventory for a %1.", _itemLongName], "basic"] spawn life_fnc_handleMessage};

[format ["You picked up a %1.", _itemLongName], "basic"] spawn life_fnc_handleMessage;

deleteVehicle _item;
