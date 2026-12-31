// File: fn_vehiclesPurchase.sqf

disableSerialization;

private _display = findDisplay 31900;
if (isNull _display) exitWith {};

private _list = _display displayCtrl 31901;

if ([] call life_fnc_checkIntegrity) exitWith {};

if ((lbCurSel _list) isEqualTo -1) exitWith {["Please select an item to purchase.", "basic"] spawn life_fnc_handleMessage;};


// Get selected vehicle info
private _selectedIndex = lbCurSel _list;
private _virtItemName = _list lbData _selectedIndex;
private _displayName = _list lbText _selectedIndex;
private _price = _list lbValue _selectedIndex;

private _diff = [_virtItemName, 1, life_carryWeight, life_maxWeight] call life_fnc_calWeightDiff;
if (_diff <= 0) exitWith {["You don't have enough space in your inventory.", "basic"] spawn life_fnc_handleMessage;};

closeDialog 0;
// Check if vehicle is locked
if (_virtItemName isEqualTo "") exitWith {["This item is locked behind a talent. Purchase the respective prestige talent to unlock it.", "basic"] spawn life_fnc_handleMessage;};

// Deduct money from player
if (life_atmcash < _price) exitWith {[format ["You do not have $%1 in your bank to purchase this.", [_price] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage};
life_atmcash = life_atmcash - _price;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClupdatePartial;

[true, _virtItemName, 1] call life_fnc_handleInv;
PlaySound "purchase";

[format ["Your %1 has been added to your inventory!", _displayName], "basic"] spawn life_fnc_handleMessage;
