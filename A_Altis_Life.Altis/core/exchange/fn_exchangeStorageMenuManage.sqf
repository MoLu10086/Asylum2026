#include "..\..\macro.h"
if (scriptAvailable(5)) exitWith {["You can only attempt to manage your listings in the Asylum Exchange Storage every couple seconds!", "basic"] spawn life_fnc_handleMessage;};
//  File: fn_exchangeStorageMenuManage.sqf
//  Author: Mr.Slick
//	Description: Either retrieves a listing or re-lists back on the exchange

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
  ["_selectedType", "", [""]],
  ["_control", controlNull]
];

if (isNull _control) exitWith {};
if (_selectedType isEqualTo "") exitWith {};
if !(ctrlEnabled _control) exitWith {};
if ((serverCycleLength - (serverTime - serverStartTime)) <= 180) exitWith {["You cannot use the exchange just before a server restart!", "basic"] spawn life_fnc_handleMessage;};

// Init
private _asy_display = findDisplay 876000;
private _menuTitle = _asy_display displayCtrl 876002;

private _mainFilterList = _asy_display displayCtrl 876003;

private _mainListGroup = _asy_display displayCtrl 876005;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;

private _rightListGroup = _asy_display displayCtrl 876007;
private _rightItemList = _rightListGroup controlsGroupCtrl 1000; // Textbox not a Listbox

private _retrieveButton = _mainListGroup controlsGroupCtrl 1001;
private _relistButton = _rightListGroup controlsGroupCtrl 1001;

private _itemPreview = _asy_display displayCtrl 876001;

private _mainFilterListSelect = lbCurSel _mainFilterList;
private _mainItemListSelect = lbCurSel _mainItemList;

if ((_control isEqualTo _retrieveButton) && (_mainItemListSelect isEqualTo -1)) exitWith { ["You need to select your listing to retrieve its items!", "basic"] spawn life_fnc_handleMessage; };
if ((_control isEqualTo _relistButton) && (_mainItemListSelect isEqualTo -1)) exitWith { ["You need to select a listing to re-list on the Asylum Exchange!", "basic"] spawn life_fnc_handleMessage; };

private _listingInfo = switch (_control) do {
  case _retrieveButton:{
    [_mainItemList lnbData [_mainItemListSelect, 0]]
  };
  case _relistButton:{
    [_mainItemList lnbData [_mainItemListSelect, 0]]
  };
  default { [] };
};

switch (_selectedType) do {

  // Retrieve players stored item
  case "retrieveListing": {

    closeDialog 0;

    _listingInfo = parseSimpleArray (_listingInfo select 0);
    _listingInfo params ["_storageID", "_purchaserUID", "_boughtFromUID", "_itemClassname", "_itemQuantity", "_sellingPrice", "_isVirtual", "_isPhysical", "_expiresTimeSeconds", "_boughtTimeSeconds"];

    life_lagRandomID = round (random(800));

    private _listingItemData = [];
    switch (true) do {
      case (_isVirtual isEqualTo 1): { _listingItemData = [_itemClassname, (["getName", _itemClassname] call life_fnc_virtItemCfg), (["getIcon", _itemClassname] call life_fnc_virtItemCfg)]; };
      default { _listingItemData = [_itemClassname] call life_fnc_fetchCfgDetails };
    };
    _listingItemData params ["_resourceString", "_resourceDisplayName", "_resourceImage"];

    private _dialogQuestion = [
      format ["Do you want to retrieve your %1, from your Asylum Exchange Storage?", _resourceDisplayName],
      format ["Asylum Exchange Storage: %1", _resourceDisplayName],
      "Yes",
      "No"
    ] call BIS_fnc_guiMessage;
    if !(_dialogQuestion) exitWith {};

    switch (true) do {

      // Give virtual item
      case (_isVirtual isEqualTo 1): {

        // Init
        private _totalWeightLeftToCarry = [_itemClassname, _itemQuantity, life_carryWeight, life_maxWeight] call life_fnc_calWeightDiff;
        if (_totalWeightLeftToCarry <= 0) exitWith {[format ["You don't have enough space to retrieve %1 from your Asylum Exchange Storage!", _resourceDisplayName], "basic"] spawn life_fnc_handleMessage;};

        if ((serverCycleLength - (serverTime - serverStartTime)) <= 180) exitWith {
          ["You cannot use the exchange just before a server restart!", "basic"] spawn life_fnc_handleMessage;
        };

        if !(_totalWeightLeftToCarry isEqualTo _itemQuantity) then {
        	if ([true, _itemClassname, _totalWeightLeftToCarry] call life_fnc_handleInv) then {
	            private _updatedQuantity = (_itemQuantity - _totalWeightLeftToCarry);
	        	[format ["You have retrieved %1 from your Asylum Exchange Storage. There is %2 %3(s) left.", _totalWeightLeftToCarry, _updatedQuantity, _resourceDisplayName], "basic"] spawn life_fnc_handleMessage;
	            [[6, [1, getPlayerUID player, player, _storageID, [_itemClassname, _updatedQuantity]]], "TON_fnc_exchangeSystemSRV", 2] call life_fnc_MP;
				[["-EXCHANGESTORAGERETRIEVE-", player, (profileName), format ["ID: %3, Retrieved item from Exchange Storage: Virtual Item: %1, Quantity Taken: %2",  _resourceDisplayName, _totalWeightLeftToCarry, _storageID]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
        	};
        } else {
        	if ([true, _itemClassname, _itemQuantity] call life_fnc_handleInv) then {
        		[format ["You have retrieved all %1 %2(s) from your Asylum Exchange Storage!", _itemQuantity, _resourceDisplayName], "basic"] spawn life_fnc_handleMessage;
            	[[6, [1, getPlayerUID player, player, _storageID, [_itemClassname, 0]]], "TON_fnc_exchangeSystemSRV", 2] call life_fnc_MP;
				[["-EXCHANGESTORAGERETRIEVE-", player, (profileName), format ["ID: %3, Retrieved item from Exchange Storage: Virtual Item: %1, Quantity Taken: %2", _resourceDisplayName, _itemQuantity, _storageID]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
        	};
        };
      };

      // Give physical item(s)
      case (_isPhysical isEqualTo 1): {

		private "_vehicle";

  		if !(isNull objectParent player) then {
  			_vehicle = objectParent player;
  		} else {
  			private _nearVehicles = nearestObjects [player, ["Car", "Air", "Ship"], 35];
  			_vehicle = _nearVehicles param [_nearVehicles findIf {((_x getVariable ["ga_vehOwners", [[]]] select 0) select 0) isEqualTo getPlayerUID player && alive _x}, objNull]
  		};

  		if (isNil "_vehicle" || {isNull _vehicle}) exitWith {["There isn't a vehicle near the NPC to store physical items from your Asylum Exchange Storage!", "basic"] spawn life_fnc_handleMessage};

		  private _vehicleDisplayName = [configFile >> "CfgVehicles" >> (typeOf _vehicle)] call BIS_fnc_displayName;

  		_vehicle setVariable ["ga_activeTrunk", player, true];

  		private _vehPhysicalInventory = +(([getItemCargo _vehicle] call life_fnc_formatContainer) + ([getWeaponCargo _vehicle] call life_fnc_formatContainer) + ([getMagazineCargo _vehicle] call life_fnc_formatContainer) + ([getBackpackCargo _vehicle] call life_fnc_formatContainer));
  		private _toExit = false;

		// Ask how much they want to take
		["asy_exchange_input"] call life_fnc_createDialog;
		((findDisplay 781000) displayCtrl 781001) ctrlSetText (format ["Enter the amount of %1 you want to retrieve", _resourceDisplayName]);

		waitUntil { !(isNull (findDisplay 781000)) };
		waitUntil { (isNull (findDisplay 781000) || life_exchangeInput) };

		if !(life_exchangeInput) exitWith {_vehicle setVariable ["ga_activeTrunk", nil, true];};
		life_exchangeInput = false;

		private _amountToTakeString = ctrlText 781002;
		private _lowerAmountToTakeString = toLower _amountToTakeString;
		if (("=" in _lowerAmountToTakeString) || (";" in _lowerAmountToTakeString) || ("setvariable" in _lowerAmountToTakeString) || ("getvariable" in _lowerAmountToTakeString)) then {
			[["-HACKLOG-", player, profileName, "entered a suspicious value into the exchange storage retrieve amount input."], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		};
		private _isValidAmountToTake = (_amountToTakeString != "") && {(_amountToTakeString splitString "-0123456789.") isEqualTo []};
		private _amountToTake = if (_isValidAmountToTake) then {parseNumber _amountToTakeString} else {-1};

		private _updatedQuantity = (_itemQuantity - _amountToTake);
		private _updatedQuantity = selectMax [0, _updatedQuantity];

		if (_amountToTake isEqualTo -1) exitWith {[format ["You've entered %1, which isn't a real number!", _amountToTakeString], "basic"] spawn life_fnc_handleMessage; closeDialog 0; _vehicle setVariable ["ga_activeTrunk", nil, true];};
		if (_amountToTake > _itemQuantity) exitWith {[format ["You don't have that much to take out! You requested %1 while there was only %2!", _amountToTake, _itemQuantity], "basic"] spawn life_fnc_handleMessage; closeDialog 0; _vehicle setVariable ["ga_activeTrunk", nil, true];};
		if (_amountToTake < 1) exitWith { [format ["You can't take less than what is currently available! You requested less than 1 while there was only %1!", _itemQuantity]] spawn life_fnc_handleMessage; closeDialog 0; _vehicle setVariable ["ga_activeTrunk", nil, true];};
		if !(_vehicle canAdd [_itemClassname, _amountToTake]) exitWith { [format ["Your %1 can't hold %2 %3! Take some physical items out before trying to put more in!", _vehicleDisplayName, _itemQuantity, _resourceDisplayName]] spawn life_fnc_handleMessage; closeDialog 0; _vehicle setVariable ["ga_activeTrunk", nil, true];};

        if ((serverCycleLength - (serverTime - serverStartTime)) <= 180) exitWith {
            ["You cannot use the exchange just before a server restart!", "basic"] spawn life_fnc_handleMessage;
        };

		// Add our new physical items to trunk
		private _findIDX = _vehPhysicalInventory findIf {(_x param [0, ""]) isEqualTo _itemClassname};
		if (_findIDX isNotEqualTo -1) then {
			_vehPhysicalInventory set [_findIDX, [_itemClassname, ((_vehPhysicalInventory param [_findIDX, []]) param [1, 0]) + _amountToTake]];
		} else {
			_vehPhysicalInventory pushBack [_itemClassname, _amountToTake];
		};

		// Add back our physical items back to the vehicle
		clearMagazineCargoGlobal _vehicle;
		clearBackpackCargoGlobal _vehicle;
		clearItemCargoGlobal _vehicle;
		clearWeaponCargoGlobal _vehicle;
		{
			if (isClass (configFile >> "CfgVehicles" >> _x select 0)) then {
				private _config = configFile >> "CfgVehicles" >> _x select 0;
				private _type = getText(_config >> "vehicleClass");
				if (_type == "Backpacks") then {
					_vehicle addBackpackCargoGlobal _x;
				} else {
					_vehicle addItemCargoGlobal _x;
				};
			} else {
				_vehicle addItemCargoGlobal _x;
			};

		} forEach _vehPhysicalInventory;

		[format ["%1 %2(s) has been inserted into your %4's trunk. There is still %3 left in your Asylum Exchange Storage.", _amountToTake, _resourceDisplayName, _updatedQuantity, _vehicleDisplayName], "basic"] spawn life_fnc_handleMessage;
		[[6, [1, getPlayerUID player, player, _storageID, [_itemClassname, _updatedQuantity]]], "TON_fnc_exchangeSystemSRV", 2] call life_fnc_MP;
		[["-EXCHANGESTORAGERETRIEVE-", player, (profileName), format ["ID: %1, Retrieved item from Exchange Storage: Physical Item: %2, Quantity Taken: %3", _storageID, _resourceDisplayName, 1]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
      };
    };

    closeDialog 0;
	[true] call life_fnc_saveGear; // Sync gear
  };

  // Relist failed listing
  case "relistListing": {
    closeDialog 0;

    _listingInfo = parseSimpleArray (_listingInfo select 0);
    _listingInfo params ["_storageID", "_purchaserUID", "_boughtFromUID", "_itemClassname", "_itemQuantity", "_sellingPrice", "_isVirtual", "_isPhysical", "_expiresTimeSeconds", "_boughtTimeSeconds"];

    if !(_purchaserUID isEqualTo (getPlayerUID player)) exitWith {};

    life_lagRandomID = round (random(800));

    private _listingItemData = [];
    switch (true) do {
      case (_isVirtual isEqualTo 1): { _listingItemData = [_itemClassname, (["getName", _itemClassname] call life_fnc_virtItemCfg), (["getIcon", _itemClassname] call life_fnc_virtItemCfg)]; };
      default { _listingItemData = [_itemClassname] call life_fnc_fetchCfgDetails };
    };
    _listingItemData params ["_resourceString", "_resourceDisplayName", "_resourceImage"];

	private _listingFee = ((_sellingPrice * _itemQuantity) * 0.05);

    private _dialogQuestion = [
    	format ["Do you want to re-list %1 %2 at a set price of 1 x $%4. With a listing fee of $%3, from your Asylum Exchange Storage?", _itemQuantity, _resourceDisplayName, [_listingFee] call life_fnc_numberText, [_sellingPrice] call life_fnc_numberText],
      	format ["Asylum Exchange Re-List: %1", _resourceDisplayName],
      	"Yes",
      	"No"
    ] call BIS_fnc_guiMessage;
    if !(_dialogQuestion) exitWith {};

    if ((serverCycleLength - (serverTime - serverStartTime)) <= 180) exitWith {
        ["You cannot use the exchange just before a server restart!", "basic"] spawn life_fnc_handleMessage;
    };

    // Lagswitch Check
    private _randID = life_lagRandomID;
    life_didServerRespond = false;
    private _maxDelayTime = time + 5;
    [[player], "TON_fnc_lagCheck", 2] spawn life_fnc_MP;
    waitUntil {time > _maxDelayTime || life_didServerRespond};
    if (time > _maxDelayTime) exitWith { ["Exchange failed, try again.", "basic"] spawn life_fnc_handleMessage; };
    if !(_randID isEqualTo life_lagRandomID) exitWith {["Please wait for the exchange...","basic"] spawn life_fnc_handleMessage;};

    if (life_atmcash < _listingFee) exitWith {[format ["You do not have $%1 in your bank account, to afford the listing fee for this item!", [_listingFee] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;};

    life_atmcash = life_atmcash - _listingFee;
    life_uatmcashCacheC = ((life_atmcash / 2) + 8);
    [1] call life_fnc_ClUpdatePartial;

	[["-EXCHANGESTORAGERELIST-", player, (profileName), format ["ID: %5, Relisted an item from Exchange Storage: Item: %1, Quantity Inputed: %2, Set Price: $%3, Listing Fee: $%4",  _resourceDisplayName, _itemQuantity, [_sellingPrice] call life_fnc_numberText, [_listingFee] call life_fnc_numberText, _storageID]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

    // Re-list item - Disable from storage and input back into exchange
    switch (true) do {
      case (_isVirtual isEqualTo 1): {
    	[[1, [1, player, getPlayerUID player, _itemClassname, _sellingPrice, _itemQuantity, _listingFee]], "TON_fnc_exchangeSystemSRV", 2] spawn life_fnc_MP;
        [[6, [1, getPlayerUID player, player, _storageID, [_itemClassname, 0]]], "TON_fnc_exchangeSystemSRV", 2] spawn life_fnc_MP;
      };
      case (_isPhysical isEqualTo 1): {
   		[[3, [1, player, getPlayerUID player, _itemClassname, _sellingPrice, _itemQuantity, _listingFee]], "TON_fnc_exchangeSystemSRV", 2] spawn life_fnc_MP;
        [[6, [1, getPlayerUID player, player, _storageID, [_itemClassname, 0]]], "TON_fnc_exchangeSystemSRV", 2] spawn life_fnc_MP;
      };
    };

    // Remove re-listing from their storage
    [format ["You have re-listed %1 %2 back on the Asylum Exchange. For $%3 x 1 and also paid fee of $%4!", _itemQuantity, _resourceDisplayName, [_sellingPrice] call life_fnc_numberText, [_listingFee] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
  };
};
