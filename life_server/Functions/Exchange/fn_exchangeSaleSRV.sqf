//  File: fn_exchangeSaleSRV.sqf
//  Author: Mr.Slick
//	Description: Gives various items and informs players after they have sold/purchased/comp from the Asylum Exchange System

params [
    ["_purchaserUID", "", [""]],
    ["_sellerUID", "", [""]],
    ["_caseType", "", [""]],
    "_listingData"
];

if (_purchaserUID isEqualTo "" || _sellerUID isEqualTo "" || _caseType isEqualTo "") exitWith {};

private _informPlayerFnc = {
  params ["_findPlayerUID", "_caseType", "_itemClassname", "_amountSold", "_soldPrice"];

  private _player = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _findPlayerUID}, objNull];

  if (isNull _player) exitWith {};

  _itemClassname = switch (_caseType) do {
      case (2): {format ["%1(s)", ["getName", (_itemClassname select 0)] call life_fnc_virtItemCfg]};
      case (5): {format ["%1", ([_itemClassname] call life_fnc_fetchCfgDetails select 1)]};
      default {format ["a %1", ([_itemClassname] call life_fnc_fetchCfgDetails select 1)]};
  };

  private _message = switch (_caseType) do {
    // Bought vehicle
    case 1: { format ["You have purchased a listing of %1 for $%2. It has been delivered directly into your garage!", _itemClassname, [_soldPrice] call life_fnc_numberText] };

    // Bought Virtual Items
    case 2: { format ["You have purchased a listing of %3 %1 for $%2. Retrieve your virtual item(s) from your nearest Asylum Exchange Storage!", _itemClassname, [_soldPrice] call life_fnc_numberText, _amountSold] };

    // Cash via sold listing
    case 3: { format ["Your listing of %1 has sold with an amount of %2. Generating you a revenue of $%3 on the Asylum Exchange. Type !comp or check at your nearest ATM to retrieve this cash from your mailbox!", _itemClassname, _amountSold, [_soldPrice] call life_fnc_numberText] };

    // Cash via failed to purchase listing
    case 4: { format ["The listing for %1 %2 you just tried to purchase has FAILED, due to it already being retracted/sold. Type !comp or check at your nearest ATM to retrieve the $%3 from your mailbox!", _amountSold, _itemClassname, [_soldPrice] call life_fnc_numberText] };

    // Bought physical items
    case 5: { format ["You have purchased a listing of %3 %1(s) for $%2. Retrieve your physical item(s) from your nearest Asylum Exchange Storage!", _itemClassname, [_soldPrice] call life_fnc_numberText, _amountSold] };
 };

  [_message, "exchange"] remoteExec ["life_fnc_handleMessage", _player];
};

switch (_caseType) do {

  case "giveCash": {

    _listingData params ["_saleType", "_itemClassname", "_amountSold", "_soldPrice", "_isVirtual"];

    _itemClassname = if (_isVirtual) then {[_itemClassname]} else {_itemClassname};

    switch (_saleType) do {

      case "failedPurchaseComp": {
        [_sellerUID, 4, _itemClassname, _amountSold, _soldPrice] call _informPlayerFnc;
        private _insertQuery = format ["INSERT INTO mailbox (pid, classname, value, type, qty, active, fromPid, fromName) VALUES('%1','%2','%3','3','1','1','%4','Exchange - Listing Purchase Failed')", _purchaserUID, [_itemClassname, _amountSold], _soldPrice, _purchaserUID];
        [_insertQuery, 1] call RDB_fnc_asyncCall;
      };

      case "purchasedListing": {
        [_sellerUID, 3, _itemClassname, _amountSold, _soldPrice] call _informPlayerFnc;
        private _insertQuery = format ["INSERT INTO mailbox (pid, classname, value, type, qty, active, fromPid, fromName) VALUES('%1','%2','%3','3','1','1','%4','Exchange - Listing Sale')", _sellerUID, [_itemClassname, _amountSold], _soldPrice, _purchaserUID];
        [_insertQuery, 1] call RDB_fnc_asyncCall;
      };

      case "refundListingFee": {
        private _insertQuery = format ["INSERT INTO mailbox (pid, classname, value, type, qty, active, fromPid, fromName) VALUES('%1','%2','%3','3','1','1','%4','Exchange - Listing Fee Refund')", _purchaserUID, [_itemClassname, _amountSold], _soldPrice, _purchaserUID];
        [_insertQuery, 1] call RDB_fnc_asyncCall;
      };
    };
  };

  case "giveVirtualItem": {

    _listingData params ["_itemClassname", "_quantitySold", "_soldPricePer", "_isRetracting"];

    // Inform purchaser if they are online
    if !(_isRetracting) then {
      [_purchaserUID, 2, [_itemClassname], _quantitySold, _soldPricePer] call _informPlayerFnc;
    };

    // Insert item into storage
    private _insertQuery = format ["INSERT INTO exchange_storage (purchaserUID, soldFromUID, itemClassname, Quantity, isVirtualItem, sellingPricePer) VALUES ('%1', '%2', '%3', '%4', '1', '%5')", str _purchaserUID, str _sellerUID, str _itemClassname, _quantitySold, _soldPricePer];
    [_insertQuery, 1] call RDB_fnc_asyncCall;
  };

  case "givePhysicalItem": {

    _listingData params ["_itemClassname", "_amountSold", "_soldPricePer", "_isRetracting"];

    // Inform purchaser if they are online
    if !(_isRetracting) then {
      [_purchaserUID, 5, _itemClassname, _amountSold, _soldPricePer] call _informPlayerFnc;
    };

    // Insert item into storage
    private _insertQuery = format ["INSERT INTO exchange_storage (purchaserUID, soldFromUID, itemClassname, Quantity, isPhysicalItem, sellingPricePer) VALUES ('%1', '%2', '%3', '%4', '1', '%5')", str _purchaserUID, str _sellerUID, str _itemClassname, _amountSold, _soldPricePer];
    [_insertQuery, 1] call RDB_fnc_asyncCall;
  };

  case "giveVehicle": {

    _listingData params ["_itemClassname", "_soldPricePer", "_vehicleID", "_isRetracting"];

    // Inform purchaser if they are online
    if !(_isRetracting) then {
      [_purchaserUID, 1, _itemClassname, 1, _soldPricePer] call _informPlayerFnc;
    };

    // Swap vehicle owners
    private _updateQuery = format ["UPDATE vehicles SET pid='%1', color='%2', isListedExchange=0, purchased=CURRENT_TIMESTAMP, mods='[0]' WHERE pid='%3' AND plate='%4'", _purchaserUID, -1, _sellerUID, _vehicleID];
    [_updateQuery, 1] call RDB_fnc_asyncCall;
  };

};
