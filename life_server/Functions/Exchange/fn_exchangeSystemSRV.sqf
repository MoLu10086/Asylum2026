//  File: fn_exchangeSystemSRV.sqf
//  Author: Mr.Slick
//	Description: Handles everything regarding creating/purchasing/fetching on the Asylum Exchange

params [
    ["_listingType", -1, [0]],
    "_listingData"
];

if (_listingType isEqualTo -1 || remoteExecutedOwner isEqualTo 0 || _listingData isEqualTo []) exitWith {};

switch (_listingType) do {

  // Manage Virtual Item Listing
  case 1: {
    _listingData params ["_creatingOrSold"];

    switch (_creatingOrSold) do {

      // Create Virtual Item listing
      case 1: {
        _listingData params ["_creatingOrSold", "_playerObject", "_playerUID", "_virtualItem", "_inputedAskingPrice", "_inputedQuantity", "_listingFee"];

        if ([_playerObject, _playerUID] call TON_fnc_checkPlayer) exitWith {};

        private _insertQuery = format ["INSERT INTO exchange (itemClassname, sellingPricePer, isVirtualItem, playerUID, playerName, Quantity, listingFee) VALUES ('%1', '%2', '1', '%3', '%4', '%5', '%6')", str _virtualItem, _inputedAskingPrice, str _playerUID, str (name _playerObject), _inputedQuantity, _listingFee];
        [_insertQuery, 1] call RDB_fnc_asyncCall;
      };

      // Sold virtual item listing
      case 2: {
        _listingData params ["_creatingOrSold", "_exchangeID", "_playerObject", "_itemClassname", "_listingPricePerEachItem", "_purchasedAmount"];

        private _purchasedUID = getPlayerUID _playerObject;

        uiSleep round(random(3));
        uiSleep round(random(6));
        uiSleep round(random(3));

        // Grab the offer
        private _returnQuery = (([format ["SELECT ID, playerUID, playerName, Quantity, itemClassname, sellingPricePer FROM exchange WHERE itemClassname='%1' AND sellingPricePer='%2' AND isVirtualItem=1 AND ID='%3' AND isListingSold=0", str _itemClassname, _listingPricePerEachItem, _exchangeID], 2, true] call RDB_fnc_asyncCall) select 0);

        if (isNil "_returnQuery") exitWith {
          [format ["UPDATE exchange SET isListingSold=1 WHERE ID=%1", _exchangeID], 1] call RDB_fnc_asyncCall;
          [_purchasedUID, _purchasedUID, "giveCash", ["failedPurchaseComp", _itemClassname, _purchasedAmount, (_listingPricePerEachItem * _purchasedAmount), true]] call TON_fnc_exchangeSaleSRV;
        };

        _returnQuery params ["_listingExchageID", "_sellerUID", "_sellerName", "_sellingQuantity", "_sellingItemClassname", "_sellingPrice"];

        if (_sellingQuantity < _purchasedAmount || _sellingQuantity < 1) exitWith {
          [format ["UPDATE exchange SET isListingSold=1 WHERE ID=%1", _listingExchageID], 1] call RDB_fnc_asyncCall;
          [_purchasedUID, _purchasedUID, "giveCash", ["failedPurchaseComp", _itemClassname, 1, (_listingPricePerEachItem * _purchasedAmount), true]] call TON_fnc_exchangeSaleSRV;
        };

        // Grab revenue generated from listing
        private _totalCashAmountSold = (_sellingPrice * _purchasedAmount);
        private _updatedQuantity = (_sellingQuantity - _purchasedAmount);

        if (_updatedQuantity < 1) then {
          [format ["UPDATE exchange SET isListingSold='1' WHERE ID='%1'", _listingExchageID], 1] call RDB_fnc_asyncCall;
        };

        // Update quantity sold to DB
        [format ["UPDATE exchange SET Quantity='%1' WHERE ID='%2'", _updatedQuantity, _exchangeID], 1] call RDB_fnc_asyncCall;

        // Give money to seller
        [_purchasedUID, _sellerUID, "giveCash", ["purchasedListing", _sellingItemClassname, _purchasedAmount, _totalCashAmountSold, true]] call TON_fnc_exchangeSaleSRV;

        // Give virutal items to purchaser
        [_purchasedUID, _sellerUID, "giveVirtualItem", [_sellingItemClassname, _purchasedAmount, _totalCashAmountSold, false]] call TON_fnc_exchangeSaleSRV;

        // log
        ["-EXCHANGELISTINGSOLD-", _playerObject, name _playerObject, format ["Exchange Listing: ID: %1, Seller: (%2)(%3), Buyer: (%4)(%5), Virtual Item: %6, Quantity Sold: %7, Total Price Sold: $%8", _listingExchageID, _sellerName, _sellerUID, (_playerObject getVariable ["ga_name", name _playerObject]), _purchasedUID, _itemClassname, _purchasedAmount, [_totalCashAmountSold] call life_fnc_numberText]] spawn TON_fnc_logIt;
      };
    };
  };

  // Manage Vehicle Listing
  case 2: {
    _listingData params ["_creatingOrSold"];

    switch (_creatingOrSold) do {

      // Create Vehicle listing
      case 1: {
        _listingData params ["_creatingOrSold", "_playerObject", "_playerUID", "_vehicleClassname", "_inputedAskingPrice", "_vehiclePlateID", "_vehicleObject", "_listingFee"];

        if ([_playerObject, _playerUID] call TON_fnc_checkPlayer) exitWith {};

        private _insertQuery = format ["INSERT INTO exchange (itemClassname, Quantity, sellingPricePer, isVehicle, playerUID, playerName, vehiclePlateID, listingFee) VALUES ('%1', '1', '%2', '1', '%3', '%4', '%5', '%6')", str _vehicleClassname, _inputedAskingPrice, str _playerUID, str (name _playerObject), str _vehiclePlateID, _listingFee];
        [_insertQuery, 1] call RDB_fnc_asyncCall;

        private _updateQuery = format ["UPDATE vehicles SET isListedExchange='1' WHERE plate='%1'", _vehiclePlateID];
        [_updateQuery, 1] call RDB_fnc_asyncCall;

        [_vehicleObject, false, _playerObject, _playerUID, _vehiclePlateID, true] call TON_fnc_vehicleStore;
      };

      // Vehicle sold
      case 2: {
        _listingData params ["_creatingOrSold", "_exchangeID", "_playerObject", "_itemClassname", "_listingPricePerEachItem"];

        private _purchasedUID = getPlayerUID _playerObject;

        uiSleep round(random(3));
        uiSleep round(random(6));
        uiSleep round(random(3));

        // Grab the offer
        private _returnQuery = (([format ["SELECT ID, playerUID, playerName, Quantity, itemClassname, sellingPricePer, vehiclePlateID FROM exchange WHERE itemClassname='%1' AND sellingPricePer='%2' AND isVehicle=1 AND ID='%3' AND isListingSold=0 ", str _itemClassname, _listingPricePerEachItem, _exchangeID], 2, true] call RDB_fnc_asyncCall) select 0);

        if (isNil "_returnQuery") exitWith {
          [format ["UPDATE exchange SET isListingSold='1' WHERE ID='%1'", _exchangeID], 1] call RDB_fnc_asyncCall;
          [_purchasedUID, _purchasedUID, "giveCash", ["failedPurchaseComp", _itemClassname, 1, _listingPricePerEachItem, false]] call TON_fnc_exchangeSaleSRV;
        };

        _returnQuery params ["_listingExchageID", "_sellerUID", "_sellerName", "_sellingQuantity", "_sellingItemClassname", "_sellingPrice", "_vehiclePlateID"];

        // Grab revenue generated from listing
        private _totalCashAmountSold = (_sellingPrice * 1);
        private _isVehicleStillActiveCheck = [format ["SELECT classname FROM vehicles WHERE pid='%1' AND plate='%2' AND isListedExchange='1'", _sellerUID, _vehiclePlateID], 2, true] call RDB_fnc_asyncCall;

        if (_sellingQuantity < 1 || _isVehicleStillActiveCheck isEqualTo []) exitWith {
          [format ["UPDATE exchange SET isListingSold=1 WHERE ID='%1'", _listingExchageID], 1] call RDB_fnc_asyncCall;
          [_purchasedUID, _purchasedUID, "giveCash", ["failedPurchaseComp", _itemClassname, 1, _listingPricePerEachItem, false]] call TON_fnc_exchangeSaleSRV;
        };

        // Give money to seller
        [_purchasedUID, _sellerUID, "giveCash", ["purchasedListing", _sellingItemClassname, 1, _totalCashAmountSold, false]] call TON_fnc_exchangeSaleSRV;

        // Give vehicle to purchaser
        [_purchasedUID, _sellerUID, "giveVehicle", [_sellingItemClassname, _totalCashAmountSold, _vehiclePlateID, false]] call TON_fnc_exchangeSaleSRV;

        // Disable listing to be removed
        [format ["UPDATE exchange SET isListingSold=1 WHERE ID=%1", _listingExchageID], 1] call RDB_fnc_asyncCall;

        // log
        ["-EXCHANGELISTINGSOLD-", _playerObject, name _playerObject, format ["Exchange Listing: ID: %1, Seller: (%2)(%3), Buyer: (%4)(%5), Vehicle Item: %6, Quantity Sold: %7, Total Price Sold: $%8", _listingExchageID, _sellerName, _sellerUID, (_playerObject getVariable ["ga_name", name _playerObject]), _purchasedUID, _itemClassname, _sellingQuantity, [_totalCashAmountSold] call life_fnc_numberText]] spawn TON_fnc_logIt;
      };
    };
  };

  // Manage Phsyical Item Listing
  case 3: {
    _listingData params ["_creatingOrSold"];

    switch (_creatingOrSold) do {

      // Create Phys item listing
      case 1: {
        _listingData params ["_creatingOrSold", "_playerObject", "_playerUID", "_physicaltemClassname", "_inputedAskingPrice", "_inputedAmount", "_listingFee"];

        if ([_playerObject, _playerUID] call TON_fnc_checkPlayer) exitWith {};

        private _insertQuery = format ["INSERT INTO exchange (itemClassname, sellingPricePer, isPhysicalItem, playerUID, playerName, Quantity, listingFee) VALUES ('%1', '%2', '1', '%3', '%4', '%6', '%5')", str _physicaltemClassname, _inputedAskingPrice, str _playerUID, str (name _playerObject), _listingFee, _inputedAmount];
        [_insertQuery, 1] call RDB_fnc_asyncCall;
      };

      // Phys item sold
      case 2: {
        _listingData params ["_creatingOrSold", "_exchangeID", "_playerObject", "_itemClassname", "_listingPricePerEachItem", "_purchasedAmount"];

        private _purchasedUID = getPlayerUID _playerObject;

        uiSleep round(random(3));
        uiSleep round(random(6));
        uiSleep round(random(3));

        // Grab the offer
        private _returnQuery = (([format ["SELECT ID, playerUID, playerName, Quantity, itemClassname, sellingPricePer FROM exchange WHERE itemClassname='%1' AND sellingPricePer='%2' AND isPhysicalItem=1 AND ID='%3' AND isListingSold=0 ", str _itemClassname, _listingPricePerEachItem, _exchangeID], 2, true] call RDB_fnc_asyncCall) select 0);

        if (isNil "_returnQuery") exitWith {
          [format ["UPDATE exchange SET isListingSold='1' WHERE ID='%1'", _exchangeID], 1] call RDB_fnc_asyncCall;
          [_purchasedUID, _purchasedUID, "giveCash", ["failedPurchaseComp", _itemClassname, 1, (_purchasedAmount * _listingPricePerEachItem), false]] call TON_fnc_exchangeSaleSRV;
        };

        _returnQuery params ["_listingExchageID", "_sellerUID", "_sellerName", "_sellingQuantity", "_sellingItemClassname", "_sellingPrice"];

        if (_sellingQuantity < 1) exitWith {
          [format ["UPDATE exchange SET isListingSold=1 WHERE ID=%1", _listingExchageID], 1] call RDB_fnc_asyncCall;
          [_purchasedUID, _purchasedUID, "giveCash", ["failedPurchaseComp", _itemClassname, 1, (_purchasedAmount * _listingPricePerEachItem), false]] call TON_fnc_exchangeSaleSRV;
        };

        // Grab revenue generated from listing
        private _totalCashAmountSold = (_sellingPrice * _purchasedAmount);
        private _updatedQuantity = (_sellingQuantity - _purchasedAmount);

        if (_updatedQuantity < 1) then {
          [format ["UPDATE exchange SET isListingSold='1' WHERE ID='%1'", _listingExchageID], 1] call RDB_fnc_asyncCall;
        } else {
          [format ["UPDATE exchange SET Quantity='%1' WHERE ID='%2'", _updatedQuantity, _exchangeID], 1] call RDB_fnc_asyncCall;
        };

        // Give money to seller
        [_sellerUID, _sellerUID, "giveCash", ["purchasedListing", _sellingItemClassname, _purchasedAmount, _totalCashAmountSold, false]] call TON_fnc_exchangeSaleSRV;

        // Give physical item to purchaser
        [_purchasedUID, _sellerUID, "givePhysicalItem", [_sellingItemClassname, _purchasedAmount, _totalCashAmountSold, false]] call TON_fnc_exchangeSaleSRV;

        // log
        ["-EXCHANGELISTINGSOLD-", _playerObject, name _playerObject, format ["Exchange Listing: ID: %1, Seller: (%2)(%3), Buyer: (%4)(%5), Physical Item: %6, Quantity Sold: %7, Total Price Sold: $%8", _listingExchageID, _sellerName, _sellerUID, (_playerObject getVariable ["ga_name", name _playerObject]), _purchasedUID, _itemClassname, _purchasedAmount, [_totalCashAmountSold] call life_fnc_numberText]] spawn TON_fnc_logIt;
      };
    };
  };


  // Retracted listing
  case 4: {
    _listingData params ["_exchangeID", "_playerObject", "_playerUID", "_itemClassname"];

    if ([_playerObject, _playerUID] call TON_fnc_checkPlayer) exitWith {};

    // Grab listings from excchange DB
    private _returnQuery = (([format ["SELECT ID, playerUID, playerName, itemClassname, vehiclePlateID, sellingPricePer, Quantity, isVirtualItem, isPhysicalItem, isVehicle FROM exchange WHERE ID='%1' AND playerUID='%2' AND itemClassname='%3' AND isListingSold='0'", _exchangeID, str _playerUID, str _itemClassname], 2, true] call RDB_fnc_asyncCall) select 0);

    // Delete listing
    [format ["UPDATE exchange SET isListingSold='1' WHERE ID='%1' AND playerUID='%2'", _exchangeID, str _playerUID], 1] call RDB_fnc_asyncCall;

    if (isNil "_returnQuery") exitWith {
      ["Your listing has been successfully retracted, but since it was already sold you won't receive comp!", "exchange"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
    };

    _returnQuery params ["_exchangeID", "_playerUID", "_playerName", "_itemClassname", "_vehicleID", "_sellingPrice", "_itemQuantity", "_isVirtual", "_isPhysical", "_isVehicle"];

    // If the listing doesn't have enough stock, prevent from going on further and trying to comp
    if (_itemQuantity < 1) exitWith {
      ["Your listing has been successfully retracted, but since it had no stock you won't receive comp!", "exchange"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
    };

    // Put the retracted listing items into their asylum exchange storage
    switch (true) do {

      case (_isVirtual isEqualTo 1): {
        [_playerUID, _playerUID, "giveVirtualItem", [_itemClassname, _itemQuantity, _sellingPrice, true]] call TON_fnc_exchangeSaleSRV;
        [format ["Your listing of %1 %2(s) has been successfully retracted from the Asylum Exchange. You will receive your virtual items back via Asylum Exchange Storage!", _itemQuantity, ["getName", _itemClassname] call life_fnc_virtItemCfg], "exchange"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
      };

      case (_isPhysical isEqualTo 1): {
        [_playerUID, _playerUID, "givePhysicalItem", [_itemClassname, _itemQuantity, _sellingPrice, true]] call TON_fnc_exchangeSaleSRV;
        [format ["Your listing of a %1 %2(s) has been successfully retracted from the Asylum Exchange. You will receive your physical items back via Asylum Exchange Storage!", _itemQuantity, ([_itemClassname] call life_fnc_fetchCfgDetails select 1)], "exchange"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
      };

      case (_isVehicle isEqualTo 1): {
        private _updateQuery = format ["UPDATE vehicles SET isListedExchange=0 WHERE pid='%1' AND plate='%2'", _playerUID, _vehicleID];
        [_updateQuery, 1] call RDB_fnc_asyncCall;
        [format ["Your listing of a %1 has been successfully retracted from the Asylum Exchange. It has just been delivered back into your garage!", [configFile >> "CfgVehicles" >> _itemClassname] call BIS_fnc_displayName], "exchange"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
      };
    };
  };

  // Return listing data for the exchange menu on clientside
  case 5: {

    _listingData params ["_listingType", "_playerUID", "_playerObject"];

    if (_listingType isEqualTo -1 || _playerUID isEqualTo "" || isNull _playerObject) exitWith {};

    if ([_playerObject, _playerUID] call TON_fnc_checkPlayer) exitWith {};

    switch (_listingType) do {

      // Gather player owned, all listings etc
      case 0: {

        // Player owned listings
        private _queryResult = [format ["SELECT ID, playerUID, playerName, itemClassname, vehiclePlateID, sellingPricePer, Quantity, isVirtualItem, isPhysicalItem, isVehicle, TIMESTAMPDIFF(SECOND, createdDate, CURRENT_TIMESTAMP()) AS 'createdTimeAgo', TIMESTAMPDIFF(SECOND, CURRENT_TIMESTAMP(), TIMESTAMPADD(DAY, 7, createdDate)) AS 'expiringTimeIn' FROM exchange WHERE isListingSold='0' AND playerUID='%1'", str _playerUID], 2, true] call RDB_fnc_asyncCall;
        private _playerOwnedListings = _queryResult;

        // Search for the 5 cheapest listings of each item type
        private _exchangeAllListings = [];
        {
            private _queryResult = [_x, 2, true] call RDB_fnc_asyncCall;
            if !(isNil "_queryResult") then {
                _exchangeAllListings append _queryResult;
            };
        } forEach [
            format ["SELECT ID, playerUID, playerName, itemClassname, vehiclePlateID, sellingPricePer, Quantity, isVirtualItem, isPhysicalItem, isVehicle, TIMESTAMPDIFF(SECOND, createdDate, CURRENT_TIMESTAMP()) AS 'createdTimeAgo', TIMESTAMPDIFF(SECOND, CURRENT_TIMESTAMP(), TIMESTAMPADD(DAY, 7, createdDate)) AS 'expiringTimeIn' FROM exchange WHERE isListingSold='0' AND isVehicle='1' AND NOT playerUID='%1' ORDER BY sellingPricePer ASC LIMIT 7", str _playerUID],
            format ["SELECT ID, playerUID, playerName, itemClassname, vehiclePlateID, sellingPricePer, Quantity, isVirtualItem, isPhysicalItem, isVehicle, TIMESTAMPDIFF(SECOND, createdDate, CURRENT_TIMESTAMP()) AS 'createdTimeAgo', TIMESTAMPDIFF(SECOND, CURRENT_TIMESTAMP(), TIMESTAMPADD(DAY, 7, createdDate)) AS 'expiringTimeIn' FROM exchange WHERE isListingSold='0' AND isPhysicalItem='1' AND NOT playerUID='%1' ORDER BY sellingPricePer ASC LIMIT 7", str _playerUID],
            format ["SELECT ID, playerUID, playerName, itemClassname, vehiclePlateID, sellingPricePer, Quantity, isVirtualItem, isPhysicalItem, isVehicle, TIMESTAMPDIFF(SECOND, createdDate, CURRENT_TIMESTAMP()) AS 'createdTimeAgo', TIMESTAMPDIFF(SECOND, CURRENT_TIMESTAMP(), TIMESTAMPADD(DAY, 7, createdDate)) AS 'expiringTimeIn' FROM exchange WHERE isListingSold='0' AND isVirtualItem='1' AND NOT playerUID='%1' ORDER BY sellingPricePer ASC LIMIT 7", str _playerUID]
        ];

        ["life_exchangePlayerOwnedListings", _playerOwnedListings] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
        ["life_exchangeAllListings", _exchangeAllListings] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
        ["life_exchangeRequested", true] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
      };

      // Search for specific item
      case 1: {
        _listingData params ["_listingType", "_playerUID", "_playerObject", "_searchingItemClassname"];

        private _queryResult = [format ["SELECT ID, playerUID, playerName, itemClassname, vehiclePlateID, sellingPricePer, Quantity, isVirtualItem, isPhysicalItem, isVehicle, TIMESTAMPDIFF(SECOND, createdDate, CURRENT_TIMESTAMP()) AS 'createdTimeAgo', TIMESTAMPDIFF(SECOND, CURRENT_TIMESTAMP(), TIMESTAMPADD(DAY, 7, createdDate)) AS 'expiringTimeIn' FROM exchange WHERE itemClassname='%1' AND isListingSold='0' AND NOT playerUID='%2' ORDER BY sellingPricePer ASC LIMIT 12", str _searchingItemClassname, str _playerUID], 2, true] call RDB_fnc_asyncCall;
        private _life_exchangeSpecificedListings = _queryResult;

        ["life_exchangeSpecificedListing", _life_exchangeSpecificedListings] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
        ["life_exchangeRequested", true] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
      };
    };
  };

  // Manage player's asylum exchange storage
  case 6: {

    _listingData params ["_storageRequestType", "_playerUID", "_playerObject"];

    if ([_playerObject, _playerUID] call TON_fnc_checkPlayer) exitWith {};

    switch (_storageRequestType) do {

      // Return storage
      case 0: {

        // Purchased listings
        private _queryResult = [format ["SELECT ID, purchaserUID, soldFromUID, itemClassname, Quantity, sellingPricePer, isVirtualItem, isPhysicalItem, TIMESTAMPDIFF(SECOND, createdDate, CURRENT_TIMESTAMP()) AS 'createdTimeAgo', TIMESTAMPDIFF(SECOND, CURRENT_TIMESTAMP(), TIMESTAMPADD(DAY, 3, createdDate)) AS 'expiringTimeIn' FROM exchange_storage WHERE purchaserUID='%1' AND NOT soldFromUID='%1' AND isStorageActive='1'", str _playerUID], 2, true] call RDB_fnc_asyncCall;
        _life_exchangeStorage = _queryResult;

        // Failed/Retracted Listings
        private _queryResult = [format ["SELECT ID, purchaserUID, soldFromUID, itemClassname, Quantity, sellingPricePer, isVirtualItem, isPhysicalItem, TIMESTAMPDIFF(SECOND, createdDate, CURRENT_TIMESTAMP()) AS 'createdTimeAgo', TIMESTAMPDIFF(SECOND, CURRENT_TIMESTAMP(), TIMESTAMPADD(DAY, 3, createdDate)) AS 'expiringTimeIn' FROM exchange_storage WHERE purchaserUID='%1' AND soldFromUID='%1' AND isStorageActive='1'", str _playerUID], 2, true] call RDB_fnc_asyncCall;
        _life_exchangeFailedListings = _queryResult;

        ["life_exchangeFailedListings", _life_exchangeFailedListings] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
        ["life_exchangeStorage", _life_exchangeStorage] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
        ["life_exchangeStorageRequested", true] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
      };

      // Update storage
      case 1: {
        _listingData params ["_storageRequestType", "_playerUID", "_playerObject", "_storageID", "_isVirtualItem"];

        if (_isVirtualItem isEqualType []) then {
          _isVirtualItem params ["_itemClassname", "_updateQuantity"];
          if (_updateQuantity > 0) then {
            private _updateQuery = format ["UPDATE exchange_storage SET Quantity='%3' WHERE ID='%1' AND purchaserUID='%2'", _storageID, str _playerUID, _updateQuantity];
            [_updateQuery, 1] call RDB_fnc_asyncCall;
          } else {
            private _updateQuery = format ["UPDATE exchange_storage SET isStorageActive='0' WHERE ID='%1' AND purchaserUID='%2'", _storageID, str _playerUID];
            [_updateQuery, 1] call RDB_fnc_asyncCall;
          };
        } else {
          private _updateQuery = format ["UPDATE exchange_storage SET isStorageActive='0' WHERE ID='%1' AND purchaserUID='%2'", _storageID, str _playerUID];
          [_updateQuery, 1] call RDB_fnc_asyncCall;
        };
      };
    };
  };

  // Grab count of players listings or amount of listings for storage
  case 7: {
    _listingData params ["_exchangeOrStorage", "_playerUID", "_playerObject"];

    switch (_exchangeOrStorage) do {

      // Exchage listing count
      case 0: {

        if ([_playerObject, _playerUID] call TON_fnc_checkPlayer) exitWith {};

        private _queryResult = [format ["SELECT isVirtualItem, isPhysicalItem, isVehicle FROM exchange WHERE isListingSold='0' AND playerUID='%1'", str _playerUID], 2, true] call RDB_fnc_asyncCall;
        private _listingsCount = [0, 0, 0];

        {
          _x params ["_isVirtualItem", "_isPhysicalItem", "_isVehicle"];
          switch (true) do {
            case (_isVirtualItem isEqualTo 1): {_listingsCount set [0, ((_listingsCount select 0) + 1)]};
            case (_isPhysicalItem isEqualTo 1): {_listingsCount set [1, ((_listingsCount select 1) + 1)]};
            case (_isVehicle isEqualTo 1): {_listingsCount set [2, ((_listingsCount select 2) + 1)]};
          };
        } forEach _queryResult;

        ["life_exchangeMaxListings", _listingsCount] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
        ["life_exchangeRequested", true] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
      };

      // Storage listing count
      case 1: {

        // Exchage listing count
        if ([_playerObject, _playerUID] call TON_fnc_checkPlayer) exitWith {};

        private _queryResult = [format ["SELECT isVirtualItem, isPhysicalItem FROM exchange_storage WHERE isStorageActive='1' AND purchaserUID='%1'", str _playerUID], 2, true] call RDB_fnc_asyncCall;
        private _listingsStorageCount = [0, 0];

        {
          _x params ["_isVirtualItem", "_isPhysicalItem"];
          switch (true) do {
            case (_isVirtualItem isEqualTo 1): {_listingsStorageCount set [0, ((_listingsStorageCount select 1) + 1)]};
            case (_isPhysicalItem isEqualTo 1): {_listingsStorageCount set [1, ((_listingsStorageCount select 2) + 1)]};
          };
        } forEach _queryResult;

        ["life_exchangeStorageMaxListings", _listingsStorageCount] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
        ["life_exchangeStorageRequested", true] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
      };
    };
  };
};
