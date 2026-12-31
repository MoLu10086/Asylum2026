// File: fn_weaponShopBuy.sqf
// Author: Paratus & Pizza Man
// Description: Master handling of the weapon shop for buying an item.

params [
	["_shopType", ""],
	["_control", controlNull],
	["_qty", 1, [0]]
];

// One cart line arrives as one call; 10 is the web armory's own per-line ceiling.
_qty = ((round _qty) max 1) min 10;

if (isNull _control) exitWith {};
if (_shopType isEqualTo "") exitWith {};
if !(ctrlEnabled _control) exitWith {};

private _display = findDisplay 39400;
if (isNull _display) exitWith {};

private _title = _display displayCtrl 39401;
private _filterList = _display displayCtrl 39402;
private _mainListGroup = _display displayCtrl 39404;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListButton = _mainListGroup controlsGroupCtrl 1001;
private _sideListGroup = _display displayCtrl 39405;
private _sideItemList = _sideListGroup controlsGroupCtrl 1000;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;

private _filterListSelect = lbCurSel _filterList;
private _sideItemListSelect = lbCurSel _sideItemList;
private _mainItemListSelect = lbCurSel _mainItemList;
if ((_control isEqualTo _mainItemListButton) && (_mainItemListSelect isEqualTo -1)) exitWith {["You need to select an item to buy", "basic"] spawn life_fnc_handleMessage;};
if ((_control isEqualTo _sideItemListButton) && (_sideItemListSelect isEqualTo -1)) exitWith {["You need to select an item to buy", "basic"] spawn life_fnc_handleMessage;};

private _itemInfo = switch (_control) do {
	case _mainItemListButton: {[_mainItemList lnbData [_mainItemListSelect, 0], parseNumber (_mainItemList lnbData [_mainItemListSelect, 1])]};
	case _sideItemListButton: {[_sideItemList lnbData [_sideItemListSelect, 0], parseNumber (_sideItemList lnbData [_sideItemListSelect, 1])]};
	default {[]};
};

if !(_itemInfo params ["_class", "_basePrice"]) exitWith {};
// Display-only stock. The button is already disabled from the row colour, so this is the backstop.
if (_basePrice < 0) exitWith {["That one is not for sale. The magazines for it are.", "basic"] spawn life_fnc_handleMessage};
private _itemDetails = [_class] call life_fnc_fetchCfgDetails;

private _exit = false;
if !((_itemDetails select 6) isEqualTo "CfgVehicles") then {
	if (((_itemDetails select 4) in [4096, 131072, 0]) || ((_itemDetails select 6) isEqualTo "CfgMagazines")) then {
		if !(player canAdd [_class, _qty]) then {_exit = true};
	};
};

if (_exit) exitWith {[if (_qty > 1) then {format ["You don't have enough room for %1 of those", _qty]} else {"You don't have enough room for that item"}, "basic"] spawn life_fnc_handleMessage;};

private _action = true;

// [isDlc, isOwned, isInstalled, isAvailable, appID, DLCName]
private _dlcInfo = getAssetDLCInfo [_class, configFile >> "CfgWeapons"];

if (_dlcInfo select 0 && !(_dlcInfo select 1)) then {
	_action = [
		format ["You need the %1 DLC in order to re-equip this weapon if you place it on the ground or into a vehicle/crate. Purchase anyway?", _dlcInfo select 5],
		"Purchase anyway?",
		"Yes",
		"No"
	] call BIS_fnc_guiMessage;
};

if !(_action) exitWith {};

private _itemType = switch (true) do {
	case (_class isKindOf ["Rifle", configFile >> "CfgWeapons"]): {[!((primaryWeapon player) isEqualTo ""), "primary weapon"]};
	case (_class isKindOf ["Launcher", configFile >> "CfgWeapons"]): {[!((secondaryWeapon player) isEqualTo ""), "secondary weapon"]};
	case (_class isKindOf ["Pistol", configFile >> "CfgWeapons"]): {[!((handgunWeapon player) isEqualTo ""), "handgun"]};
	default {[false, ""]};
};

// Player already has weapon
private _action = if (_itemType select 0) then {
	[
		format ["You already have a %1 equipped, buying another will replace it. Purchase anyway?", _itemType select 1],
		"Duplicate Item Warning",
		"Yes",
		"No"
	] call BIS_fnc_guiMessage;
} else {true};

if !(_action) exitWith {};

([_basePrice, _shopType] call life_fnc_getWeaponBuyPrice) params [
	["_price", 0, [0]],
	["_tax", 0, [0]],
	["_armsCut", 0, [0]]
];

// Unit figures are already rounded up, so the line total is qty x unit - exactly what buying them one at a time would have cost.
_price = _price * _qty;
_tax = _tax * _qty;
_armsCut = _armsCut * _qty;

private _priceText = if (life_bloodMoneyShop) then {format ["%1 BM", [_price] call life_fnc_numberText]} else {format ["$%1", [_price] call life_fnc_numberText]};
private _currency = if (life_bloodMoneyShop) then {life_bloodMoney} else {life_cash};
private _exit = false;

if ((_price > _currency) && ((_shopType in ["rebelwep", "turf"]) && !(call life_fnc_isDominationActive))) exitWith {[format ["You do not have enough cash on you to pay for this. You need %1.", _priceText], "basic"] spawn life_fnc_handleMessage;};

if !(life_bloodMoneyShop) then {
	if !([_price] call life_fnc_debitCard) exitWith {
		[format ["You cannot afford this item. You need $%1.", [_price] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
		_exit = true;
	};
} else {
	if (life_bloodMoney < _price) exitWith {
		[format ["You cannot afford this item. You need %1 BM", [_price] call life_fnc_numberText], "basic"];
		_exit = true;
	};
	life_bloodMoney = life_bloodMoney - _price;
	life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);
};

if (_exit) exitWith {};

if (_shopType in ["skiptracer"]) then {["action", "skiptracerspend", _price] spawn life_fnc_handleQuest;};

// Pay the tax to the governor account
//["999999", _tax, "add", player] remoteExecCall ["ASY_fnc_updateGangBank", 2];

// One payment above, qty deliveries here
for "_i" from 1 to _qty do {[_class, true, false, true, false, false, false, false] call life_fnc_handleItem;};

private _cfgClass = if ("Grenade" in _class) then {"CfgMagazines"} else {"CfgWeapons"};

// "a " for a single buy keeps every existing log line byte-identical
private _qtyText = if (_qty > 1) then {format ["%1x ", _qty]} else {"a "};

if (((_itemType select 1) in ["primary weapon", "secondary weapon", "handgun"]) || (toLower _class in ["handgrenade", "minigrenade"])) then {
	[["-WEAPONBOUGHT-", player, (profileName), format ["purchased %1%2 for %3 at POS: %4", _qtyText, getText (configFile >> _cfgClass >> _class >> "displayName"), _priceText, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

	// HandleQuestActions (Search me to find all handlers)
	if (_shopType == "gun") then {
		["buy", "gunstoregun", _qty] spawn life_fnc_handleQuest;
	}
} else {
	private _magazineClassPath = configfile >> "CfgMagazines" >> _class;
	private _isMagazine = isClass _magazineClassPath;

	if (_isMagazine) then {
		[["-AMMOBOUGHT-", player, (profileName), format ["purchased %1%2 for %3 at POS: %4", _qtyText, getText (_magazineClassPath >> "displayName"), _priceText, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	}
};

private _extra = "";
private _cut = 0;
private _domEvent = false;

if ((SRV_dominationEvent select 0) && ({player distance getMarkerPos format ["gangf_rebel_c_%1", _x] < 170} count [0,1] > 0)) then {_domEvent = true};

if ((_armsCut > 0) && !(_domEvent)) then {
	private _currentArmsCut = life_armsCartel select 1;
	private _updatedArmsCut = _currentArmsCut + _armsCut;
	life_armsCartel set [1, _updatedArmsCut];
	_cut = _armsCut;
	_extra = "Arms";
};

if (_tax > 0) then {
	private _currentGovTax = life_govTax select 1;
	private _updatedGovTax = _currentGovTax + _tax;
	life_govTax set [1, _updatedGovTax];
	_cut = _tax;
	_extra = "Tax";
};

playSound "purchase";

private _index = life_purchasedGear findIf {_x select 0 == _class};

if (_index isEqualTo -1) then {
	life_purchasedGear pushBack [_class, _qty, _cut, _itemDetails select 1, _price, _extra];
}	else {
	private _oldValues = life_purchasedGear select _index;
	_oldValues params ["_item", "_amount", "_tax", "_itemName", "_prePrice"];
	life_purchasedGear set [_index, [_item, _amount + _qty, _tax + _cut, _itemName, _prePrice + _price, _extra]];
};

{

	_x params ["_itemList", "_itemListButton"];
	private _selectedIndex = lbCurSel _itemList;

	for "_rowIndex" from 0 to ((lbSize _itemList) - 1) do {

		private _class = _itemList lnbData [_rowIndex, 0];
		private _price = _itemList lnbValue [_rowIndex, 1];
		private _color = [1,1,1,0.5];

		if (call life_fnc_isDominationActive) then {
			_color set [3, 1];
		} else {
			// Change row transparency if item is able to be purchased
			if (_shopType in ["rebelwep", "turf"]) then {
				if !(life_bloodMoneyShop) then {
					if (life_cash >= _price) then {_color set [3, 1]};
				} else {
					if (life_bloodMoney >= _price) then {_color set [3, 1]};
				};
			};

			if (((life_cash >= _price) || ((life_atmcash >= _price) && (life_inv_debitcard >= 1))) && !(_shopType in ["rebelwep", "turf"])) then {_color set [3, 1]};
		};

		for "_columnIndex" from 0 to 1 do {_itemList lnbSetColor [[_rowIndex, _columnIndex], _color]};

		if (_rowIndex isEqualTo _selectedIndex) then {_itemListButton ctrlEnable (((_itemList lnbColor [_selectedIndex, 0]) select 3) isEqualTo 1)};
	};
} forEach [[_mainItemList, _mainItemListButton], [_sideItemList, _sideItemListButton]];

private _titleText = ([_shopType] call life_fnc_weaponShopCfg) param [0, ""];
if (life_bloodMoneyShop) then {_titleText = _titleText + (format [" - %1 BM", life_bloodMoney])};
_title ctrlSetText _titleText;
