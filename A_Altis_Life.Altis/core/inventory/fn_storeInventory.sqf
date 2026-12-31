#include "..\..\macro.h"
// File: fn_storeInventory.sqf
// Author: Tonic, Modified by: Kurt
// Description: Stores the item in the inventory.

disableSerialization;

if ((lbCurSel 4503) isEqualTo -1) exitWith {["You did not select anything.", "basic"] spawn life_fnc_handleMessage;};

private _playerItemSelected = getSelData(4503); //Item Selected
private _quantity = ctrlText 4506; //Amount entered
if (_playerItemSelected isEqualTo "") exitWith {["You did not select anything.", "basic"] spawn life_fnc_handleMessage;};

// Can't stash the free event loadout gear in a vehicle/house
if ((player getVariable ["ga_eventSpawn", false]) && {_playerItemSelected in (player getVariable ["ga_eventLoadoutGear", []])}) exitWith {["You cannot store your event loadout gear.", "basic"] spawn life_fnc_handleMessage;};

if !([_quantity] call life_fnc_isNumber) exitWith {["Invalid Number format","basic"] spawn life_fnc_handleMessage;};
private _itemWeight = getNumber (missionConfigFile >> "CfgWeights" >> _playerItemSelected >> "weight");
_quantity = parseNumber _quantity;
if (_quantity isEqualTo 0) exitWith {["You need to enter an amount to store!","basic"] spawn life_fnc_handleMessage;};
if (_quantity < 1) exitWith {["You can't enter anything below one!","basic"] spawn life_fnc_handleMessage;};
if (!life_is_virtual && _itemWeight isEqualTo 0) exitWith {["This item cannot be stored.", "basic"] spawn life_fnc_handleMessage};

// Special item checks
if (_playerItemSelected isEqualTo "debitcard") exitWith {["This cannot be stored!", "basic"] spawn life_fnc_handleMessage;};
if ((_playerItemSelected in ["goldbar"]) && life_trunk_vehicle isKindOf "Air") exitWith {["This is too heavy for safe air transport!", "basic"] spawn life_fnc_handleMessage;};
if ((_playerItemSelected in ["uraniumu", "uraniump"]) && !(life_trunk_vehicle isKindOf "House_F") && !((typeOf life_trunk_vehicle) in ["B_Truck_01_box_F", "C_Van_01_box_F"])) exitWith {["This needs a HEMTT Box or Box Truck to safely transport!", "basic"] spawn life_fnc_handleMessage;};
if ((_playerItemSelected in ["goldbar", "bank_money"]) && life_trunk_vehicle isKindOf "House_F") exitWith {["You can't fit this in your house!","basic"] spawn life_fnc_handleMessage;};
if (life_trunk_vehicle getVariable ["ga_questloot", false]) exitWith {["This crate is only intended for you to take your items!", "basic"] spawn life_fnc_handleMessage;};
// Shop robbery vaults are emptied when the gate re-locks, so nothing may go into one
if ((life_trunk_vehicle getVariable ["ga_shopVault", ""]) isNotEqualTo "") exitWith {["You can only take from this vault.", "basic"] spawn life_fnc_handleMessage;};
if ((_playerItemSelected in ["jewelHope", "jewelRolex", "jewelAP", "jewelDiamonds", "jewelGoldBag", "jewelExoJewels", "jewelRing", "jewelBling", "jewelBag"]) && life_trunk_vehicle isKindOf "House_F") exitWith {["The African Warlord's henchmen will not allow you to store this!!"] spawn life_fnc_handleMessage;};
if ((_playerItemSelected in ["jewelHope", "jewelRolex", "jewelAP", "jewelDiamonds", "jewelGoldBag", "jewelExoJewels", "jewelRing", "jewelBling", "jewelBag"]) && life_trunk_vehicle isKindOf "Air") exitWith {["This is too heavy for safe air transport!", "basic"] spawn life_fnc_handleMessage;};
if ((_playerItemSelected in ["pixied", "ppixied"]) && life_trunk_vehicle isKindOf "House_F") exitWith {["Ivan and Hugo won't let you put this Pixie Dust in your house"] spawn life_fnc_handleMessage;};
if ((_playerItemSelected in ["muzzle_snds_M","muzzle_snds_acp","muzzle_snds_H","muzzle_snds_570","muzzle_snds_H_MG","muzzle_snds_H_SW"])) exitWith {["Suppressors cannot be stored in houses", "basic"] spawn life_fnc_handleMessage;};

if (life_trunk_vehicle distance player > 10) exitWith {closeDialog 0; ["You are too far away!", "basic"] spawn life_fnc_handleMessage;};

// Get the weight of the item
private _itemWeight = 0;
private _data = [[], 0];

// Set the boolean for logging
life_inventoryInteraction = true;

// Updating trunk with stored items
if (life_is_virtual) then {

	// Get the total weight of the item
	_itemWeight = ["getItemWeight", _playerItemSelected] call life_fnc_virtItemCfg;

	// Load the virtual inventory
	_data = life_trunk_vehicle getVariable ["ga_vinv", [[], 0]];
	private _inv = _data select 0; // Trunk inventory
	private _currentWeight = _data select 1;
	private _maxWeight = life_trunk_vehicle getVariable ["ga_vcap", 100];
	private _remainingWeight = _maxWeight - _currentWeight;

	// House too full
	private _houseOrVehicle = if (life_trunk_vehicle isKindOf "House_F") then {"house"} else {"vehicle"};
	if ((_currentWeight + _itemWeight) > _maxWeight) exitWith {[format ["The %1 is full and cannot hold more.", _houseOrVehicle]] spawn life_fnc_handleMessage;};

	private _amountToStore = floor (selectMin [_remainingWeight / _itemWeight, _quantity]);

	// Uranium limit check
	private _canStoreUranium = true;
	private _hasLeadContainer = life_trunk_vehicle getVariable ["ga_houseleadcontainer", false];

	if ((_playerItemSelected in ["uraniump", "uraniumu"]) && {life_trunk_vehicle isKindOf "House_F" && !(_hasLeadContainer)}) then {
		private _index = [_playerItemSelected, _inv] call life_fnc_index;

		if !(_index isEqualTo -1) then {
			private _uraniumCount = (_inv select _index) select 1;
			private _remainingUraniumSpace = 50 - _uraniumCount;
			_amountToStore = selectMin [_remainingUraniumSpace, _amountToStore];

			if (_amountToStore <= 0) then {
				["Your home cannot hold that much uranium. Consider buying a lead container to hold more than 50 uranium!", "basic"] spawn life_fnc_handleMessage;
			};
		};
	};

	if (_amountToStore <= 0) exitWith {};

	private _weightOfItemsBeingStored = _itemWeight * _amountToStore;

	// Error in removing item from player
	if (!([false, _playerItemSelected, _amountToStore] call life_fnc_handleInv) && !(life_adminForce)) exitWith {["Couldn't remove the items from your inventory to put in the vehicle.", "basic"] spawn life_fnc_handleMessage;};

	private _index = [_playerItemSelected, _inv] call life_fnc_index;

	if (_index isEqualTo -1) then {
		_inv pushBack [_playerItemSelected, _amountToStore];
	} else {
		private _trunkItemAmount = _inv select _index select 1;
		_inv set [_index, [_playerItemSelected, _trunkItemAmount + _amountToStore]];
	};

	// Update the virtual inventory of the house
	life_trunk_vehicle setVariable ["ga_vinv", [_inv, _currentWeight + _weightOfItemsBeingStored], true];

	// Refresh the UI
	if !(life_adminForce) then {
		[life_trunk_vehicle, life_is_virtual] call life_fnc_refreshInventory;
	} else {
		[life_trunk_vehicle, true] call life_fnc_refreshAdminInventory;
	};

	// Save the gear on the player
	[true] call life_fnc_saveGear;
} else {
	// Get the weight of the item
	_itemWeight = getNumber (missionConfigFile >> "CfgWeights" >> (_playerItemSelected) >> "weight");

	// Load the physical inventory
	_data = life_trunk_vehicle getVariable ["ga_pinv", [[], 0]];
	private _inv = _data select 0; //Trunk inventory
	private _maxWeight = (life_trunk_vehicle getVariable ["ga_phys_cap", 100]);
	private _currentWeight = _data select 1;

	// Initialize some variables
	private _combinedWeight = _itemWeight;
	private _tempItem = "";
	private _index = -1;
	private _maxValue = lbValue [4503, lbCurSel 4503];
	if (_quantity > _maxValue) then {_quantity = _maxValue};

	// Adjust arrays for weapon items
	private _fnc_adjustArray = {
		params ["_item", "_array"];
		if !(_item isEqualTo "") then {
			private _index = -1;
			{
				if !(_index isEqualTo -1) exitWith {};
				if (_item isEqualTo (_x select 0)) exitWith {
					_index = _forEachIndex;
				};
			} forEach _array;
			if (_index isEqualTo -1) then {
				_array pushBack [_item, 1];
			} else {
				_array set [_index, [_item, ((_array select _index) select 1) + 1]];
			};
		};
		_array;
	};

	// Loop through each time a player stores an item
	if !(life_adminForce) then {
		for "_i" from 1 to _quantity do {
			switch (true) do {
				// Check if it is the primary weapon
				case (_playerItemSelected isEqualTo (primaryWeapon player) && !(_playerItemSelected in (items player))): {
					// Check for any primary weapon items
					{
						if !(_x isEqualTo "") then {
							_combinedWeight = _combinedWeight + getNumber (missionConfigFile >> "CfgWeights" >> (_x) >> "weight");
						};
					} forEach (primaryWeaponItems player);

					// Check for any primary weapon mags
					{
						if !(_x isEqualTo "") then {
							_combinedWeight = _combinedWeight + getNumber (missionConfigFile >> "CfgWeights" >> (_x) >> "weight");
						};
					} forEach (primaryWeaponMagazine player);

					// Weight check
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					{
						if !("bipod" in _x) then {
							_inv = [_x, _inv] call _fnc_adjustArray;
						};
					} forEach (primaryWeaponItems player);

					{
						_inv = [_x, _inv] call _fnc_adjustArray;
					} forEach (primaryWeaponMagazine player);

					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					player removeWeaponGlobal _playerItemSelected;
				};

				// Check if it is a primary weapon attachment
				case ((_playerItemSelected in (primaryWeaponItems player)) || (_playerItemSelected in (primaryWeaponMagazine player))): {
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					player removePrimaryWeaponItem _playerItemSelected;
				};

				// Check if it is the secondary weapon
				case (_playerItemSelected isEqualTo (secondaryWeapon player)): {
					{
						if !(_x isEqualTo "") then {
							_combinedWeight = _combinedWeight + getNumber (missionConfigFile >> "CfgWeights" >> (_x) >> "weight");
						};
					} forEach (secondaryWeaponItems player);

					{
						if !(_x isEqualTo "") then {
							_combinedWeight = _combinedWeight + getNumber (missionConfigFile >> "CfgWeights" >> (_x) >> "weight");
						};
					} forEach (secondaryWeaponMagazine player);
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					
					{
						_inv = [_x, _inv] call _fnc_adjustArray;
					} forEach (secondaryWeaponItems player);

					{
						_inv = [_x, _inv] call _fnc_adjustArray;
					} forEach (secondaryWeaponMagazine player);
		        	_inv = [_playerItemSelected,_inv] call _fnc_adjustArray;
					player removeWeaponGlobal _playerItemSelected;
				};

				// Check if it is a secondary weapon attachment
				case ((_playerItemSelected in (secondaryWeaponItems player)) || (_playerItemSelected in (secondaryWeaponMagazine player))): {
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					player removeSecondaryWeaponItem _playerItemSelected;
				};

				// Check if it is the handgun
				case (_playerItemSelected isEqualTo (handgunWeapon player)): {
					{
						if !(_x isEqualTo "") then {
							_combinedWeight = _combinedWeight + getNumber (missionConfigFile >> "CfgWeights" >> (_x) >> "weight");
						};
					} forEach (handgunItems player);
					{
						if !(_x isEqualTo "") then {
							_combinedWeight = _combinedWeight + getNumber (missionConfigFile >> "CfgWeights" >> (_x) >> "weight");
						};
					} forEach (handgunMagazine player);
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					{
						_inv = [_x, _inv] call _fnc_adjustArray;
					} forEach (handgunItems player);
					{
						_inv = [_x, _inv] call _fnc_adjustArray;
					} forEach (handgunMagazine player);
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					player removeWeaponGlobal _playerItemSelected;
				};

				// Check if it is a handgun attachment
				case ((_playerItemSelected in (handgunItems player)) || (_playerItemSelected in (handgunMagazine player))): {
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					player removeHandgunItem _playerItemSelected;
				};

				// Check if it is a helmet
				case (_playerItemSelected isEqualTo (headgear player)): {
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					removeHeadgear player;
				};
				
				// Check if it is a pair of goggles
				case (_playerItemSelected isEqualTo (goggles player)): {
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					removeGoggles player;
				};

				// Check if it is an assigned item
				case (_playerItemSelected in (assignedItems player)): {
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					if (_playerItemSelected in ["Binocular", "Rangefinder"]) then {
						player removeWeapon _playerItemSelected;
					} else {
						player unassignItem _playerItemSelected;
						player removeItem _playerItemSelected;
					};
				};
				
				// Check if it is a uniform
				case (_playerItemSelected isEqualTo (uniform player)): {
					private _uniformItems = uniformItems player;
					if (count _uniformItems > 0) then {
						{
							_combinedWeight = _combinedWeight + getNumber (missionConfigFile >> "CfgWeights" >> (_x) >> "weight");
						} forEach _uniformItems;
					};
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					if (count _uniformItems > 0) then {
						{
							_inv = [_x, _inv] call _fnc_adjustArray;
						} forEach _uniformItems;
					};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					removeUniform player;
				};

				// Check if it is a vest
				case (_playerItemSelected isEqualTo (vest player)): {
					private _vestItems = vestItems player;
					if (count _vestItems > 0) then {
						{
							_combinedWeight = _combinedWeight + getNumber (missionConfigFile >> "CfgWeights" >> (_x) >> "weight");
						} forEach _vestItems;
					};
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					if (count _vestItems > 0) then {
						{
							_inv = [_x, _inv] call _fnc_adjustArray;
						} forEach _vestItems;
					};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					removeVest player;
				};

				// Check if it is a backpack
				case (_playerItemSelected isEqualTo (backpack player)): {
					private _backpackItems = backpackItems player;			
					if (count _backpackItems > 0) then {
						{
							_combinedWeight = _combinedWeight + getNumber (missionConfigFile >> "CfgWeights" >> (_x) >> "weight");
						} forEach _backpackItems;
					};
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.","basic"] spawn life_fnc_handleMessage;};
					if (count _backpackItems > 0) then {
						{
							_inv = [_x, _inv] call _fnc_adjustArray;
						} forEach _backpackItems;
					};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					removeBackpackGlobal player;
				};

				default {
					if !(_playerItemSelected in (itemsWithMagazines player)) exitWith {};
					if ((_currentWeight + _combinedWeight) > _maxWeight) exitWith {["The vehicle is either full or cannot hold that much.", "basic"] spawn life_fnc_handleMessage;};
					_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
					player removeItem _playerItemSelected;
				};
			};
		};
	} else {
		if ((call life_adminLevel) <= 2) exitWith {closeDialog 0;};
		for "_i" from 1 to _quantity do {
			_inv = [_playerItemSelected, _inv] call _fnc_adjustArray;
		};
	};

	// Calculate the total final weight here
	private _finalWeight = _inv call life_fnc_physicalInventoryWeight;

	life_trunk_vehicle setVariable ["ga_pinv", [_inv,_finalWeight], true];

	// Refresh the UI
	if !(life_adminForce) then {
		[life_trunk_vehicle, life_is_virtual] call life_fnc_refreshInventory;
	} else {
		[life_trunk_vehicle, false] call life_fnc_refreshAdminInventory;
	};

	// Save the gear on the player
	[true] call life_fnc_saveGear;
};
