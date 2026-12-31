#include "..\..\macro.h"
if (scriptAvailable(2)) exitWith {["Wait a couple of seconds before attempting to use the swap function again."] spawn life_fnc_handleMessage};
// File: fn_swapLocker.sqf
// Author: WitZ
// Description: Small storage lockers for players.

disableSerialization;

private _trunkSel = lbData [4502, lbCurSel 4502];
private _playerSel = lbData [4503, lbCursel 4503];
private _trunkNum = parseNumber (ctrlText 4505);
private _playerNum = parseNumber (ctrlText 4506);

if (serverRestartLock) exitWith {["You cannot open your storage locker right now. Try again after the restart!", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
if (lbCurSel 4502 isEqualTo -1 || lbCurSel 4503 isEqualTo -1 || _trunkSel isEqualTo "" || _playerSel isEqualTo "") exitWIth {["You need to select an item from both inventories.", "basic"] spawn life_fnc_handleMessage;};
if (_trunkNum <= 0 || _playerNum <= 0) exitWith {["You need to select a number above 0 for both inventories.", "basic"] spawn life_fnc_handleMessage;};
if (_trunkSel isEqualTo _playerSel) exitWith {["It seems you've selected the same item... What would that accomplish?", "basic"] spawn life_fnc_handleMessage;};

if (_playerSel in ["goldbar", "uraniumu", "uraniump", "bank_money", "crank", "crankp", "pixied", "ppixied", "muzzle_snds_M", "muzzle_snds_acp", "muzzle_snds_L", "muzzle_snds_H", "muzzle_snds_570", "muzzle_snds_H_MG", "muzzle_snds_H_SW"]) exitWith {["This cannot be stored in a storage locker!", "basic"] spawn life_fnc_handleMessage;};
if (player distance life_storageLockerNPC > 6) exitWith {closeDialog 0; ["You are too far away!", "basic"] spawn life_fnc_handleMessage;};

private _max = life_storageLockerData select 2;
private _used = (life_storageLockerData select 0) select 1;

private _itemSelWeight = _playerNum * (["getItemWeight", _playerSel] call life_fnc_virtItemCfg);
private _trunkSelWeight = _trunkNum * (["getItemWeight", _trunkSel] call life_fnc_virtItemCfg);

private _trunkWeightCheck = (_used + _itemSelWeight - _trunkSelWeight) > _max;
private _playerWeightCheck = (life_carryWeight - _itemSelWeight + _trunkSelWeight) > life_maxWeight;

if (_trunkWeightCheck && _playerWeightCheck) exitWith {["Neither you nor the vehicle can swap the number of items you've selected!", "basic"] spawn life_fnc_handleMessage;};
if (_trunkWeightCheck && !(_playerWeightCheck)) exitWith {["The vehicle's trunk won't be able to hold the amount of items you are trying to swap!", "basic"] spawn life_fnc_handleMessage;};
if (_playerWeightCheck && !(_trunkWeightCheck)) exitWith {["Your inventory won't be able to hold the amount of items you are trying to swap for.", "basic"] spawn life_fnc_handleMessage;};

(life_storageLockerData select 0) params ["_items", "_trunkWeight"];

private _oldVirt = +(life_storageLockerData select 0);
private _oldPhys = +(life_storageLockerData select 1);

private _index = _items findIf {_x select 0 == _trunkSel};
if (_index isEqualTo -1) exitWith {};

private _value = (_items select _index) select 1;

if (_trunkNum > _value) exitWith {["The vehicle doesn't have that many of that item.", "basic"] spawn life_fnc_handleMessage;};
if !([false, _playerSel, _playerNum] call life_fnc_handleInv) exitWith {["You don't have that many of that item.", "basic"] spawn life_fnc_handleMessage;};

[true, _trunkSel, _trunkNum] call life_fnc_handleInv;

if (_trunkNum isEqualTo _value) then {
  _items deleteAt _index;
} else {
  (_items select _index) set [1, _value - _trunkNum];
};

private _index = _items findIf {_x select 0 == _playerSel};

if (_index isEqualTo -1) then {
  _items pushBack [_playerSel, _playerNum];
} else {
  private _oldValue = (_items select _index) select 1;
  (_items select _index) set [1, _oldValue + _playerNum];
};

life_storageLockerData set [0, [_items, _trunkWeight + (_itemSelWeight - _trunkSelWeight)]];

[true] call life_fnc_refreshLocker;

// Log swap
private _getPlayerInv = {
    private _array = [];
    private _val = 0;
    {
        _val = missionNamespace getVariable format ["life_inv_%1", _x];
        if ((_val) > 0) then {_array pushBack [_x, _val];};
    } forEach ([2] call life_fnc_virtItemCfg);
    _array;
};

private _newVirt = life_storageLockerData select 0;
private _newPhys = life_storageLockerData select 1;

[["-STORAGELOCKER-", player, (profileName), format ["Swapped storage of storage locker. Virtual change: %1, Physical change: %2, Player Virtual Inventory: %3, Player Physical Inventory: %4, POS: %5",
   	[_oldVirt, _newVirt] call life_fnc_inventoryDifference, [_oldPhys, _newPhys] call life_fnc_inventoryDifference, [] call _getPlayerInv, getUnitLoadout player, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
