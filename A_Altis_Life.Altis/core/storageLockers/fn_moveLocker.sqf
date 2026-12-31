#include "..\..\macro.h"
// File: fn_moveLocker.sqf
// Author: WitZ
// Description: Small storage lockers for players.

params [
	"_isVirtual",
	"_isUp"
];

disableSerialization;

private _lbSelected = lbCurSel 4502;
//If nothing is selected
if (_lbSelected isEqualTo -1) exitWith {};

//Get the handles
private _playerItemSelected = getSelData(4502); //Item Selected

//Safety exit if no classname associated with the selection
if (_playerItemSelected isEqualTo "") exitWith {};

//Distance check
if (player distance life_storageLockerNPC > 6) exitWith {["You are too far away!", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
if (serverRestartLock) exitWith {["You cannot open your storage locker right now. Try again after the restart!", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};

//Getting trunk inventory
private _trunkDetails = if (_isVirtual) then {
	life_storageLockerData select 0
} else {
	life_storageLockerData select 1
};
private _trunkInv = _trunkDetails select 0;
private _trunkWeight = _trunkDetails select 1;

//Check if it is at the top or bottom of the list
private _trunkLength = count _trunkInv;
if (((_lbSelected isEqualTo 0) && _isUp) || ((_lbSelected isEqualTo (_trunkLength - 1)) && !(_isUp))) exitWith {};

//Assemble new array to set to the house
private _arrayItemSelected = _trunkInv select _lbSelected;
private _newTrunkInventory = [];

_newTrunkInventory = if (_isUp) then {
	//Accumulate the beginning of the array
	private _newInv = _trunkInv select [0,_lbSelected - 1];
	//Append the item that we wanted to swap
	_newInv append [(_trunkInv select _lbSelected)];
	//Append the item that got swapped
	_newInv append [(_trunkInv select (_lbSelected - 1))];
	//Append the rest of the array
	_newInv append (_trunkInv select [_lbSelected + 1,(_trunkLength - (_lbSelected + 1))]);
	_newInv;
} else {
	//Accumulate the beginning of the array
	private _newInv = _trunkInv select [0,_lbSelected];
	//Append the item that we wanted to swap
	_newInv append [(_trunkInv select _lbSelected + 1)];
	//Append the item that got swapped
	_newInv append [(_trunkInv select (_lbSelected))];
	//Append the rest of the array
	_newInv append (_trunkInv select [_lbSelected + 2,(_trunkLength - (_lbSelected + 1))]);
	_newInv;
};

//Safety check
if (count _newTrunkInventory isEqualTo 0) exitWith{};

//Save the new arrays to the house
if (_isVirtual) then {
	life_storageLockerData set [0, [_newTrunkInventory,_trunkWeight]];
	[life_is_virtual] call life_fnc_refreshLocker;
} else {
	life_storageLockerData set [1, [_newTrunkInventory,_trunkWeight]];
	[life_is_virtual] call life_fnc_refreshLocker;
};

//Finally, set the selected cursor based on whether youy moved it up or down
if (_isUp) then {
	lbSetCurSel [4502, _lbSelected - 1];
} else {
	lbSetCurSel [4502, _lbSelected + 1];
};