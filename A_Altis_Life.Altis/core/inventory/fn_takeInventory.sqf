#include "..\..\macro.h"
// File: fn_takeInventory.sqf
// Author: Tonic
// Modified by: Kurt

// Description: Takes item from the inventory.

if ([] call life_fnc_checkIntegrity) exitWith {};

private["_diff","_mods","_trunk","_itemClass"];
disableSerialization;

// Shop robbery vaults are exempt from the alive check -- they are map props, not vehicles, and the server owns when they open
if (isNull life_trunk_vehicle || {!(alive life_trunk_vehicle) && {(life_trunk_vehicle getVariable ["ga_shopVault", ""]) isEqualTo ""}}) exitWith {};
if (!alive player) exitwith {closeDialog 0;};

if ((lbCurSel 4502) == -1) exitWith {["You did not select anything.","basic"] spawn life_fnc_handleMessage;};

private _fnc_updatePhysicalTrunk = {
	params ["_trunkObj", "_items"];
	private _weight = _items call life_fnc_physicalInventoryWeight;
	_trunkObj setVariable ["ga_pinv", [_items, _weight], true];
};

// Get the handles
private _trunkItemSelected = getSelData(4502);
private _quantity = ctrlText 4505;

// A bunch of checks
if (_trunkItemSelected isEqualTo "") exitWith {["You didn't select anything.","basic"] spawn life_fnc_handleMessage;};
if !([_quantity] call life_fnc_isNumber) exitWith {["Invalid Number format.","basic"] spawn life_fnc_handleMessage;};
_quantity = parseNumber _quantity;
if (_quantity isEqualTo 0) exitWith {["You need to enter an amount to take!","basic"] spawn life_fnc_handleMessage;};
if (_quantity < 1) exitWith {["You can't enter anything below one!","basic"] spawn life_fnc_handleMessage;};

//Distance check
if (life_trunk_vehicle distance player > 10) exitWith {closeDialog 0; ["You are too far away!","basic"] spawn life_fnc_handleMessage;};

//Set the boolean for logging
life_inventoryInteraction = true;

// Updating the trunk with taken items
if (life_is_virtual) then {

	// Get the index of the item
	private _index = [_trunkItemSelected,((life_trunk_vehicle getVariable "ga_vinv") select 0)] call life_fnc_index;

	// Load the virtual inventory
	private _data = life_trunk_vehicle getVariable ["ga_vinv",[[],0]];
	private _inv = _data select 0; //Trunk inventory
	private _currentWeight = _data select 1;

	// Error checks
	if (_index isEqualTo -1) exitWith {};

	// Get quantity of item withdrawn and error check
	private _value = (_inv select _index) select 1;
	if (_quantity > _value) exitWith {["You don't have enough to withdraw that amount.","basic"] spawn life_fnc_handleMessage;};

	// Get the remaining quantity
	_quantity = [_trunkItemSelected,_quantity,life_carryWeight,life_maxWeight] call life_fnc_calWeightDiff;
	if (_quantity isEqualTo 0) exitWith {["Your inventory is full.","basic"] spawn life_fnc_handleMessage;};

	// Get the weight of the items and see if it can fit
	private _weight = (["getItemWeight",_trunkItemSelected] call life_fnc_virtItemCfg) * _quantity;

	// Switch depending if a cop is seizing or not
	if (playerSide isEqualTo west && !(life_adminForce) && (life_trunk_vehicle isKindOf "House_F")) then {

		// Get illegal items
		private _illegalItems = ["getIllegalItems"] call life_fnc_virtItemCfg;
		private _illegalIndex = _illegalItems findIf {_trunkItemSelected in _x};

		// If it is illegal
		if !(_illegalIndex isEqualTo -1) then {
			private _nearestVehicles = nearestObjects [life_trunk_vehicle, ["Car","Air","Ship"], 30];
			private _nearestVehicle = _nearestVehicles param [_nearestVehicles findIf {_x getVariable ["ga_side", ""] isEqualTo "cop"}, objNull];

			if (isNull _nearestVehicle) exitWith {["There aren't any nearby Police vehicles to seize this house's illegal items into!", "basic"] spawn life_fnc_handleMessage;};
			if !(alive _nearestVehicle) exitWith {["You cannot seize items into a vehicle which has been destroyed!", "basic"] spawn life_fnc_handleMessage;};

			(_nearestVehicle getVariable ["ga_vinv", [[], 0]]) params ["_carItems", "_carWeight"];

			private _illegalReward = _value * ((_illegalItems select _illegalIndex) select 1);
			private _copCarItemIdx = _carItems findIf {_trunkItemSelected in _x};

			if !(_copCarItemIdx isEqualTo -1) then {
				private _oldValue = (_carItems select _copCarItemIdx) select 1;
				(_carItems select _copCarItemIdx) set [1, _oldValue + _value];
			} else {
				_carItems pushBack [_trunkItemSelected, _value];
			};

			_carWeight = _carWeight + (_value * (["getItemWeight", _trunkItemSelected] call life_fnc_virtItemCfg));
			_nearestVehicle setVariable ["ga_vinv", [_carItems, _carWeight], true];

			// Remove all of the item from the house
			_inv deleteAt _index;

			// Notification
			[[0, format ["Illegal items from a house were seized by %1%2 and $%3 worth of drugs / contraband were taken into police custody.", "APD Officer ", profileName, [_illegalReward] call life_fnc_numberText]],"life_fnc_broadcast",-2,false,false] spawn life_fnc_MP;
			titleText ["The illegal items were seized into the nearest police vehicle. The items can be placed into evidence from any Police HQ.","PLAIN DOWN"];

			// Set that variable back on thehouse
			private _newWeight = _currentWeight - (_value * (["getItemWeight", _trunkItemSelected] call life_fnc_virtItemCfg));
			if (_newWeight < 0) then {_newWeight = 0};

			// Update the virtual inventory of the house
			life_trunk_vehicle setVariable ["ga_vinv", [_inv, _newWeight], true];

			// Refresh the UI
			[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshInventory;
		} else {
			//Otherwise tell them to get their filthy hands off of it.
			[format["This is not an illegal item, no need to seize this!"], "basic"] spawn life_fnc_handleMessage;
		};
	} else {
		if ([true, _trunkItemSelected, _quantity] call life_fnc_handleInv) then {
			if (_quantity == _value) then {
				_inv set [_index,-1];
				_inv = _inv - [-1];
			} else {
				_inv set [_index,[_trunkItemSelected,(_value - _quantity)]];
			};
			private _newWeight = _currentWeight - _weight;
			if (_newWeight < 0) then {_newWeight = 0;};

			// Update the virtual inventory of the house
			life_trunk_vehicle setVariable ["ga_vinv", [_inv, _newWeight], true];

			// Refresh the UI
			[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshInventory;
		} else {
			["Your inventory is full.","basic"] spawn life_fnc_handleMessage;
		};
	};
} else {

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
	if (playerSide isEqualTo west && (life_trunk_vehicle isKindOf "House_F")) then {_quantity = 1;}; //Only need one iteration to wipe all the physical items selected for cop searches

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
			if (_item == (_x select 0)) exitWith {_index = _forEachIndex;};
		} forEach _array;
		if (_index isEqualTo -1) exitWith {_array};
		if (((_array select _index) select 1) > 1) then {
			_array set [_index,[_item,((_array select _index) select 1) - 1]];
		} else {
			_array set [_index,-1];
		};
		_array = _array - [-1];
		_array;
	};

	private _exit = false;
	// Iterate for the number of items they request
	for "_i" from 1 to _quantity do {
		if (_exit) exitWith {};
		switch (true) do {
			if (playerSide isEqualTo west && (life_trunk_vehicle isKindOf "House_F")) then {
				private _itemCount = 1;
				private _index = -1;
				{
					if !(_index isEqualTo -1) exitWith {};
					if (_trunkItemSelected isEqualTo (_x select 0)) exitWith {_index = _forEachIndex;_itemCount=(_x select 1);};
				} forEach _inv;
				if (_index isEqualTo -1) exitWith {};
				_inv set [_index,-1];
				_inv = _inv - [-1];
				[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
			} else {

				// Rifles
				case (_trunkItemSelected isKindOf ["Rifle", configFile >> "CfgWeapons"]): {
					if ((primaryWeapon player) isEqualTo "") then {
						_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
						[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
						player addWeapon _trunkItemSelected;
						if ("bipod" in ((primaryWeaponItems player) select 3)) then {player removePrimaryWeaponItem ((primaryWeaponItems player) select 3)};
					} else {
						if (player canAdd _trunkItemSelected) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};

				// Launchers
				case (_trunkItemSelected isKindOf ["Launcher", configFile >> "CfgWeapons"]): {
					if ((secondaryWeapon player) isEqualTo "") then {
						_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
						[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
						player addWeapon _trunkItemSelected;
					} else {
						if (player canAdd _trunkItemSelected) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};

				// Pistols
				case (_trunkItemSelected isKindOf ["Pistol", configFile >> "CfgWeapons"]): {

					if ((handgunWeapon player) isEqualTo "") then {
						_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
						[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
						player addWeapon _trunkItemSelected;
					} else {
						if (player canAdd _trunkItemSelected) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};

				// Headgear
				case (_itemClass isEqualTo "Headgear"): {
					if ((headgear player) isEqualTo "") then {
						private _isNVG = false;
						if ((!((hmd player) isEqualTo "")) &&  (_trunkItemSelected in _pilotHelms)) then {
							_isNVG = true;
							if (player canAdd _trunkItemSelected) then {
								_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
								[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
								player addItem _trunkItemSelected;
							} else {
								["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
								_exit = true;
							};
						};
						if (_isNVG) exitWith {};
						_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
						[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
						player addHeadgear _trunkItemSelected;
					} else {
						if (player canAdd _trunkItemSelected) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};

				// Glasses
				case (_itemClass isEqualTo "Glasses"): {
					if ((goggles player) isEqualTo "") then {
						_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
						[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
						player addGoggles _trunkItemSelected;
					} else {
						if (player canAdd _trunkItemSelected) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};

				// Vests
				case (_itemClass isEqualTo "Vest"): {
					if ((vest player) isEqualTo "") then {
						_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
						[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
						player addVest _trunkItemSelected;
					} else {
						if (player canAdd _trunkItemSelected) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};

				// Backpacks
				case (_itemClass isEqualTo "Backpack"): {
					if ((backpack player) isEqualTo "") then {
						_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
						[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
						player addBackpackGlobal _trunkItemSelected;
					} else {
						if (player canAdd _trunkItemSelected) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};

				// Uniforms
				case (_itemClass isEqualTo "Uniform"): {
					if ((uniform player) isEqualTo "") then {
						_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
						[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
						player addUniform _trunkItemSelected;
					} else {
						if (player canAdd _trunkItemSelected) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};

				// NVGs
				case (_itemClass isEqualTo "NVGoggles"): {
					if ((hmd player) isEqualTo "") then {
						private _isPilot = false;
						if ((headgear player) in _pilotHelms) then {
							_isPilot = true;
							if (player canAdd _trunkItemSelected) then {
								_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
								[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
								player addItem _trunkItemSelected;
							} else {
								["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
								_exit = true;
							};
						};
						if (_isPilot) exitWith {};
						_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
						[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
						player addWeapon _trunkItemSelected;
					} else {
						if (player canAdd _trunkItemSelected) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};
				default {

					// Check if it is a magazine and if the user is holstering a weapon with the same caliber and its unloaded -> load the gun
					private _magazineAdded = false;
					if !(primaryWeapon player isEqualTo "") then {

						// Check if the item is a magazine and can fit into the magazine slot of its respective weapon currently brandished by the player
						private _weaponMagazines = getArray(configFile >> "cfgWeapons" >> primaryWeapon player >> "Magazines");
						private _weaponItems = (primaryWeapon player) call BIS_fnc_compatibleItems;

						// If it matches the weapon magazine type and there is no magazine currently loaded
						if ((_trunkItemSelected in _weaponMagazines) && (count (primaryWeaponMagazine player) isEqualTo 0)) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addPrimaryWeaponItem _trunkItemSelected;
							_magazineAdded = true;
						} else {

							// If it is a weapon attachment that can be equipped on the gun
							private _canAttach = false;
							{
								if (_trunkItemSelected == _x) exitWith {
									_canAttach = true;
								};
							} forEach _weaponItems;
							if (_canAttach) then {

								// Which type?
								switch (true) do {

									// Optic
									case ((["optic_",_trunkItemSelected] call BIS_fnc_inString) && (((primaryWeaponItems player) select 2) isEqualTo "")): {
										_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
										[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
										player addPrimaryWeaponItem _trunkItemSelected;
										_magazineAdded = true;
									};

									// Laser or flashlight
									case ((["acc_",_trunkItemSelected] call BIS_fnc_inString) && (((primaryWeaponItems player) select 1) isEqualTo "")): {
										_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
										[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
										player addPrimaryWeaponItem _trunkItemSelected;
										_magazineAdded = true;
									};

									// Bipod
									/*
									case((["bipod_",_trunkItemSelected] call BIS_fnc_inString) && (((primaryWeaponItems player) select 3) isEqualTo "")): {
										_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
										[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
										player addPrimaryWeaponItem _trunkItemSelected;
										_magazineAdded = true;
									};
									*/
								};
							};
						};
					};
					if !(secondaryWeapon player isEqualTo "") then {

						// Check if the item is a magazine and can fit into the magazine slot of its respective weapon currently brandished by the player
						private _weaponMagazines = getArray(configFile >> "cfgWeapons" >> secondaryWeapon player >> "Magazines");
						private _weaponItems = (secondaryWeapon player) call BIS_fnc_compatibleItems;

						// If it matches the weapon magazine type and there is no magazine currently loaded
						if (((_trunkItemSelected in _weaponMagazines) && (count (secondaryWeaponMagazine player) isEqualTo 0))) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addSecondaryWeaponItem _trunkItemSelected;
							_magazineAdded = true;
						} else {

							// If it is a weapon attachment that can be equipped on the gun
							private _canAttach = false;
							{
								if (_trunkItemSelected == _x) exitWith {
									_canAttach = true;
								};
							} forEach _weaponItems;
							if (_canAttach) then {

								// Which type?
								switch (true) do {

									// Optic
									case ((["optic_",_trunkItemSelected] call BIS_fnc_inString) && (((secondaryWeaponItems player) select 2) isEqualTo "")): {
										_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
										[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
										player addSecondaryWeaponItem _trunkItemSelected;
										_magazineAdded = true;
									};

									// Laser or flashlight
									case ((["acc_",_trunkItemSelected] call BIS_fnc_inString) && (((secondaryWeaponItems player) select 1) isEqualTo "")): {
										_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
										[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
										player addSecondaryWeaponItem _trunkItemSelected;
										_magazineAdded = true;
									};

									// Bipod
									/*
									case((["bipod_",_trunkItemSelected] call BIS_fnc_inString) && (((secondaryWeaponItems player) select 3) isEqualTo "")): {
										_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
										[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
										player addSecondaryWeaponItem _trunkItemSelected;
										_magazineAdded = true;
									};
									*/
								};
							};
						};
					};
					if !(handgunWeapon player isEqualTo "") then {

						// Check if the item is a magazine and can fit into the magazine slot of its respective weapon currently brandished by the player
						private _weaponMagazines = getArray(configFile >> "cfgWeapons" >> handgunWeapon player >> "Magazines");
						private _weaponItems = (handgunWeapon player) call BIS_fnc_compatibleItems;

						// If it matches the weapon magazine type and there is no magazine currently loaded
						if (((_trunkItemSelected in _weaponMagazines) && (count (handgunMagazine player) isEqualTo 0))) then {
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addhandgunItem _trunkItemSelected;
							_magazineAdded = true;
						} else {

							// If it is a weapon attachment that can be equipped on the gun
							private _canAttach = false;
							{
								if (_trunkItemSelected == _x) exitWith {
									_canAttach = true;
								};
							} forEach _weaponItems;
							if (_canAttach) then {

								// Which type?
								switch (true) do {

									// Optic
									case ((["optic_",_trunkItemSelected] call BIS_fnc_inString) && (((handGunItems player) select 2) isEqualTo "")): {
										_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
										[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
										player addhandgunItem _trunkItemSelected;
										_magazineAdded = true;
									};

									// Laser or flashlight
									case ((["acc_",_trunkItemSelected] call BIS_fnc_inString) && (((handGunItems player) select 1) isEqualTo "")): {
										_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
										[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
										player addhandgunItem _trunkItemSelected;
										_magazineAdded = true;
									};

									// Bipod
									/*
									case((["bipod_",_trunkItemSelected] call BIS_fnc_inString) && (((handGunItems player) select 3) isEqualTo "")): {
										_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
										[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
										player addhandgunItem _trunkItemSelected;
										_magazineAdded = true;
									};
									*/
								};
							};
						};
					};
					if !(_magazineAdded) then {
						if (player canAdd _trunkItemSelected) then {
							if ("bipod" in _trunkItemSelected) exitWith {["You cannot use this item!", "basic"] spawn life_fnc_handleMessage};
							private _preInv = +_inv;
							_inv = [_trunkItemSelected,_inv] call _fnc_adjustArray;
							if (_preInv isEqualTo _inv) exitWith {_exit = true};
							[life_trunk_vehicle, _inv] call _fnc_updatePhysicalTrunk;
							player addItem _trunkItemSelected;
						} else {
							["You don't have enough space to hold that item!","basic"] spawn life_fnc_handleMessage;
							_exit = true;
						};
					};
				};
			};
		};
	};

	// Refresh the UI
	[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshInventory;
};
