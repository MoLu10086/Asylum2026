#include "..\..\macro.h"
// File: fn_dropTrunkInventory.sqf
// Author: Tonic
// Modified by: Kurt

// Description: Drops item from the trunk inventory.

private ["_diff","_mods","_trunk","_itemClass"];
disableSerialization;

if (isNull life_trunk_vehicle || !alive life_trunk_vehicle) exitWith {};
if (!alive player) exitwith {closeDialog 0;};
if (life_is_virtual) exitWith {closeDialog 0;};

if ((lbCurSel 4502) isEqualTo -1) exitWith {["You did not select anything.","basic"] spawn life_fnc_handleMessage;};

private _fnc_updatePhysicalTrunk = {
	params ["_trunkObj", "_items"];
	private _weight = _items call life_fnc_physicalInventoryWeight;
	_trunkObj setVariable ["ga_pinv", [_items, _weight], true];
};

// Get the handles
private _trunkItemSelected = getSelData(4502);
private _quantity = ctrlText 4505;

//A bunch of checks
if (_trunkItemSelected isEqualTo "") exitWith {["You didn't select anything.","basic"] spawn life_fnc_handleMessage;};
if (!([_quantity] call life_fnc_isNumber)) exitWith {["Invalid Number format.","basic"] spawn life_fnc_handleMessage;};
_quantity = parseNumber(_quantity);
if ((_quantity isEqualTo 0) && (playerSide isEqualTo civilian)) exitWith {["You need to enter an amount to take!","basic"] spawn life_fnc_handleMessage;};
if ((_quantity < 1) && (playerSide isEqualTo civilian)) exitWith {["You can't enter anything below one!","basic"] spawn life_fnc_handleMessage;};

//Distance check
private _vehPos = getPos life_trunk_vehicle;
private _playerPos = getPos player;
if (_vehPos distance _playerPos > 10) exitWith {closeDialog 0; ["You are too far away!","basic"] spawn life_fnc_handleMessage;};

//Set the boolean for logging
life_inventoryInteraction = true;

// Load the physical inventory
private _data = life_trunk_vehicle getVariable ["ga_pinv",[[],0]];
private _inv = _data select 0;
private _currentWeight = _data select 1;

// Get the weight of the item
private _weight = getNumber (missionConfigFile >> "CfgWeights" >> (_trunkItemSelected)  >> "weight");

// Getting the type of item
_itemClass = ([_trunkItemSelected] call BIS_fnc_itemType) select 1;

// Getting the max value of items listed in the trunk
private _maxValue = lbValue[4502,(lbCurSel 4502)];

//Pilot helmet array (for NVG taking)
private _pilotHelms = ["H_PilotHelmetFighter_B","H_PilotHelmetFighter_O","H_PilotHelmetFighter_I"];

//Capping the loop
if (_quantity > _maxValue) then {_quantity = _maxValue};

//Function to adjust the inventory array
private _fnc_adjustArray = {
	params ["_item","_array"];
	private _index = -1;
	{
		if !(_index isEqualTo -1) exitWith {};
		if (_item isEqualTo (_x select 0)) exitWith {_index = _forEachIndex;};
	} forEach _array;
	if (_index isEqualTo -1) exitWith {};
	if (((_array select _index) select 1) > 1) then {
		_array set [_index,[_item,((_array select _index) select 1) - 1]];
	} else {
		_array set [_index,-1];
	};
	_array = _array - [-1];
	_array;
};

// Drop the item on the ground
private _fnc_dropItem = {
	params [
	    ["_classname","",[""]],
	    ["_count",0,[0]],
	    ["_playertarget",objNull,[objNull]],
	    ["_player",objNull,[objNull]],
	    ["_holder",objNull,[objNull]]
	];

	if !(isNull _holder) then {
	    //Check to make sure the distance between the player and the nearest ground weapon holder on the ground is less than 5 meters.
	    private _distance = _player distance2D _holder;
	    if (_distance > 5) then {
	         _holder = createVehicle ["groundWeaponHolder",getPosATL _player,[], 0, "can_collide"] ;
	         // serv_weaponholder_cleanup pushBack [_holder,(serverTime + (900))];
	    };
	} else {
	    //-- code for creating a new ground holder
	    _holder = createVehicle ["groundWeaponHolder",getPosATL _player,[], 0, "can_collide"] ;
	    // serv_weaponholder_cleanup pushBack [_holder,(serverTime + (900))];
	};

	// Get the item class for different adds
	private _itemClass = ([_classname] call BIS_fnc_itemType) select 1;

	// Switch for different amounts
	switch _itemClass do {
	    case "Backpack": {
	        _holder addBackpackCargoGlobal[_classname, _count];
	    };
	    default {
	        if ((_itemClass isKindOf ["Rifle", configFile >> "CfgWeapons"]) || (_itemClass isKindOf ["Launcher", configFile >> "CfgWeapons"]) || (_itemClass isKindOf ["Pistol", configFile >> "CfgWeapons"])) then {
	            _holder addWeaponCargoGlobal [_classname, _count];
	        } else {
	            _holder addItemCargoGlobal[_classname, _count];
	        };
	    };
	};

	// Save the gear on the player
	[[true],"life_fnc_saveGear",_player,false] spawn life_fnc_MP;

	[[_holder, 300], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;
};

// Get the nearest ground weapon holder
private _holder = nearestObject [player, "groundWeaponHolder"]; // This will return objNull if non-exsistent

// Iterate for the number of items they request
for "_i" from 1 to _quantity do {
	switch (true) do {
		// Rifles
		case(_trunkItemSelected isKindOf ["Rifle", configFile >> "CfgWeapons"]): {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};

		// Launchers
		case(_trunkItemSelected isKindOf ["Launcher", configFile >> "CfgWeapons"]): {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};

		// Pistols
		case(_trunkItemSelected isKindOf ["Pistol", configFile >> "CfgWeapons"]): {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};

		// Headgear
		case(_itemClass isEqualTo "Headgear"): {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};

		// Glasses
		case(_itemClass isEqualTo "Glasses"): {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};

		// Vests
		case(_itemClass isEqualTo "Vest"): {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};

		// Backpacks
		case(_itemClass isEqualTo "Backpack"): {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};

		// Uniforms
		case(_itemClass isEqualTo "Uniform"): {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};

		// NVGs
		case(_itemClass isEqualTo "NVGoggles"): {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};
		default {
			_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
			[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
		};
	};
};

// Call the serverside script to drop to the ground
[_trunkItemSelected,_quantity,life_trunk_vehicle,player,_holder] call _fnc_dropItem;

// Refresh the UI
[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshInventory;
