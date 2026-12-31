// File: fn_eventWeaponShopBuy.sqf
// Description: Free copy of fn_weaponShopBuy.sqf used by the admin Event Rebel Crate.
// Gives the selected item for free - no debit card charge, no tax, no Arms Dealer cut.

// Init
params [
	["_shopType", ""],
	["_control", controlNull]
];

// Exit checks
if (isNull _control) exitWith {};
if (_shopType isEqualTo "") exitWith {};
if !(ctrlEnabled _control) exitWith {};

// Find display
private _display = findDisplay 39400;
if (isNull _display) exitWith {};

// Controls
private _title = _display displayCtrl 39401;
private _filterList = _display displayCtrl 39402;
private _mainListGroup = _display displayCtrl 39404;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListButton = _mainListGroup controlsGroupCtrl 1001;
private _sideListGroup = _display displayCtrl 39405;
private _sideItemList = _sideListGroup controlsGroupCtrl 1000;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;

// Error checks
private _sideItemListSelect = lbCurSel _sideItemList;
private _mainItemListSelect = lbCurSel _mainItemList;
if ((_control isEqualTo _mainItemListButton) && (_mainItemListSelect isEqualTo -1)) exitWith {["You need to select an item to buy", "basic"] spawn life_fnc_handleMessage;};
if ((_control isEqualTo _sideItemListButton) && (_sideItemListSelect isEqualTo -1)) exitWith {["You need to select an item to buy", "basic"] spawn life_fnc_handleMessage;};

// Item info
private _itemInfo = switch (_control) do {
	case _mainItemListButton: {[_mainItemList lnbData [_mainItemListSelect, 0], parseNumber (_mainItemList lnbData [_mainItemListSelect, 1])]};
	case _sideItemListButton: {[_sideItemList lnbData [_sideItemListSelect, 0], parseNumber (_sideItemList lnbData [_sideItemListSelect, 1])]};
	default {[]};
};

// Init item info and details
if !(_itemInfo params ["_class", "_basePrice"]) exitWith {};

// Items excluded from this free event shop, per shop type
private _excludedItems = switch (_shopType) do {
	case "rebelwep": {["HandGrenade", "launch_RPG7_F", "RPG7_F"]};
	default {[]};
};
if (_class in _excludedItems) exitWith {["This item is not available here.", "basic"] spawn life_fnc_handleMessage;};
private _itemDetails = [_class] call life_fnc_fetchCfgDetails;

// Error check
private _exit = false;
if !((_itemDetails select 6) isEqualTo "CfgVehicles") then {
	if (((_itemDetails select 4) in [4096, 131072, 0]) || ((_itemDetails select 6) isEqualTo "CfgMagazines")) then {
		if !(player canAdd _class) then {_exit = true};
	};
};

// Exit if item cannot be stored
if (_exit) exitWith {["You don't have enough room for that item", "basic"] spawn life_fnc_handleMessage;};

private _action = true;

// [isDlc, isOwned, isInstalled, isAvailable, appID, DLCName]
private _dlcInfo = getAssetDLCInfo [_class, configFile >> "CfgWeapons"];

// Check if item is DLC
if (_dlcInfo select 0 && !(_dlcInfo select 1)) then {
	_action = [
		format ["You need the %1 DLC in order to re-equip this weapon if you place it on the ground or into a vehicle/crate. Purchase anyway?", _dlcInfo select 5],
		"Purchase anyway?",
		"Yes",
		"No"
	] call BIS_fnc_guiMessage;
};

// Exit checks
if !(_action) exitWith {};

// Figure item type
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

// Exit checks
if !(_action) exitWith {};

// Give player the item for free
[_class, true, false, true, false, false, false, false] call life_fnc_handleItem;

private _cfgClass = if ("Grenade" in _class) then {"CfgMagazines"} else {"CfgWeapons"};

if (((_itemType select 1) in ["primary weapon", "secondary weapon", "handgun"]) || (toLower _class in ["handgrenade", "minigrenade"])) then {
	[["-EVENTWEAPONBOUGHT-", player, (profileName), format ["received a FREE %1 at POS: %2", getText (configFile >> _cfgClass >> _class >> "displayName"), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
} else {
	private _magazineClassPath = configfile >> "CfgMagazines" >> _class;
	private _isMagazine = isClass _magazineClassPath;

	if (_isMagazine) then {
		[["-EVENTAMMOBOUGHT-", player, (profileName), format ["received a FREE %1 at POS: %2", getText (_magazineClassPath >> "displayName"), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	}
};

// Inform player of purchase
playSound "purchase";

private _index = life_purchasedGear findIf {_x select 0 == _class};

if (_index isEqualTo -1) then {
	life_purchasedGear pushBack [_class, 1, 0, _itemDetails select 1, 0, ""];
}	else {
	private _oldValues = life_purchasedGear select _index;
	_oldValues params ["_item", "_amount", "_tax", "_itemName", "_prePrice"];
	life_purchasedGear set [_index, [_item, _amount + 1, 0, _itemName, 0, ""]];
};

{

	// Init
	_x params ["_itemList", "_itemListButton"];
	private _selectedIndex = lbCurSel _itemList;

	// Loop through list rows - everything stays FREE and enabled
	for "_rowIndex" from 0 to ((lbSize _itemList) - 1) do {
		for "_columnIndex" from 0 to 1 do {_itemList lnbSetColor [[_rowIndex, _columnIndex], [1,1,1,1]]};
		if (_rowIndex isEqualTo _selectedIndex) then {_itemListButton ctrlEnable true};
	};
} forEach [[_mainItemList, _mainItemListButton], [_sideItemList, _sideItemListButton]];
