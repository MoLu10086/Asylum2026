//  File: fn_initExchangeSRV.sqf
//  Author: Mr.Slick
//	Description: Initializes the Asylum Exchange

// Find listings that haven't sold in 7 days and refund them by inputing back into a players asylum exchange storage
private _returnQuery = ["SELECT ID, playerUID, playerName, itemClassname, vehiclePlateID, listingFee, sellingPricePer, Quantity, isVirtualItem, isPhysicalItem, isVehicle FROM exchange WHERE DATEDIFF(NOW(), createdDate) >= 7 AND isListingSold=0", 2, true] call RDB_fnc_asyncCall;
private _refundedListings = [];
private _tickTime = diag_tickTime;
private _uiSleepDelay = 10;

{
  _x params ["_exchangeID", "_playerUID", "_playerName", "_itemClassname", "_vehicleID", "_listingFee", "_sellingPrice", "_itemQuantity", "_isVirtual", "_isPhysical", "_isVehicle", "_expiresTimeArray", "_boughtTimeArray"];

  // Input failed listings into storages
  switch (true) do {
   case (_isVirtual isEqualTo 1): {
     [_playerUID, _playerUID, "giveVirtualItem", [_itemClassname, _itemQuantity, _sellingPrice, true]] call TON_fnc_exchangeSaleSRV;
   };
   case (_isPhysical isEqualTo 1): {
     [_playerUID, _playerUID, "givePhysicalItem", [_itemClassname, _itemQuantity, _sellingPrice, true]] call TON_fnc_exchangeSaleSRV;
   };
   case (_isVehicle isEqualTo 1): {
     private _updateQuery = format ["UPDATE vehicles SET isListedExchange=0 WHERE pid='%1' AND plate='%2'", _playerUID, _vehicleID];
     [_updateQuery, 1] call RDB_fnc_asyncCall;
   };
  };

  _refundedListings pushBack _exchangeID;

  // Refund listing fee
  /*
  if (_isVirtual isEqualTo 1) then {
    [_playerUID, _playerUID, "giveCash", ["refundListingFee", _itemClassname, 1, _listingFee, true]] call TON_fnc_exchangeSaleSRV;
  } else {
    [_playerUID, _playerUID, "giveCash", ["refundListingFee", _itemClassname, 1, _listingFee, false]] call TON_fnc_exchangeSaleSRV;
  };
  */

  // Set as sold to be deleted
  private _updateQuery = format ["UPDATE exchange SET isListingSold=1 WHERE ID='%1'", _exchangeID];
  [_updateQuery, 1] call RDB_fnc_asyncCall;

  format ["-EXCHANGELISTINGEXPIRED- Exchange Listing: ID: %1, Owner: (%2)(%3), Item: %4, Quantity: %5, Set Price: $%6, has been refunded back to the players exchange storage after 7 days of it not selling", _exchangeID, _playerUID, _playerName, _itemClassname, _itemQuantity, [_sellingPrice] call life_fnc_numberText] call A3Log;

} forEach _returnQuery;

uiSleep _uiSleepDelay;

// Delete listings that have been sold, storages that have been gathered, and storage that has expired.
["CALL deleteOldExchange", 1] spawn RDB_fnc_asyncCall;

diag_log "------------- Init Asylum Exchange  -------------";
diag_log format ["Time to complete: %1 (in seconds)", ((diag_tickTime - _tickTime) - _uiSleepDelay)];
diag_log format ["Total Listings Refunded: %1", count _refundedListings];
diag_log "------------------------------------------------";

SRV_exchangeIsReady = true;
publicVariable "SRV_exchangeIsReady";
