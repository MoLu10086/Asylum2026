#include "..\..\macro.h"
if (scriptAvailable(0.275)) exitWith {};
// File: fn_eventVirtualShopManage.sqf
// Description: Free copy of fn_virtualShopManage.sqf used by the admin Event Rebel Crate.
// Buy-only - gives the selected item for free, no tax, no cartel/gov cut, no cash/debit charge.

if ([] call life_fnc_checkIntegrity) exitWith {};

// Init
params [
	["_shopType", ""],
	["_control", controlNull],
	["_manageType", ""]
];

// Exit checks
if (isNull _control) exitWith {};
if (_shopType isEqualTo "") exitWith {};
if !(ctrlEnabled _control) exitWith {};
if !(_manageType isEqualTo "buyItem") exitWith {};

// Find display
private _asy_display = findDisplay 39500;
if (isNull _asy_display) exitWith {};

// Controls
private _mainListGroup = _asy_display displayCtrl 39503;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListEdit = _mainListGroup controlsGroupCtrl 1004;

// Error checks
private _mainItemListSelect = lbCurSel _mainItemList;
if (_mainItemListSelect isEqualTo -1) exitWith {["You need to select an item to take", "basic"] spawn life_fnc_handleMessage;};

// Item info
private _selectedData = [_mainItemList lnbData [_mainItemListSelect, 0], _mainItemList lnbValue [_mainItemListSelect, 1], _mainItemList lnbValue [_mainItemListSelect, 2]];
_selectedData params ["_item", "_price"];

private _shopInfo = [_shopType] call life_fnc_virt_shops;
_shopInfo params [
	["_shopTitle", ""],
	["_buyItems", []]
];

if !(_item in _buyItems) exitWith {["You can't take this item!", "basic"] spawn life_fnc_handleMessage;};

// Items excluded from this free event shop, per shop type - backstop in case one got selected
private _excludedItems = switch (_shopType) do {
	case "rebel": {["phonebomb", "remotekillswitch", "arsonistkit", "ied", "speedbomb", "ignitionbomb", "ziptie", "blindfold", "boltCutter", "demoCharge", "thermite", "usb", "jewelCrowbar", "drill", "quad", "ammo", "weapDrop", "fireextinguisher"]};
	case "cop": {["spikeStrip", "quad", "roadCone", "roadConelight", "roadBarrier", "roadBarrierSmall", "demoCharge", "jewelCrowbar", "cncBarrier", "cncBarrierL", "barGate", "tracker", "caralarm", "airalarm"]};
	default {[]};
};
if (_item in _excludedItems) exitWith {["This item is not available here.", "basic"] spawn life_fnc_handleMessage;};

// Init item info
private _amount = parseNumber (ctrlText _mainItemListEdit);

if !([str _amount] call life_fnc_isNumber) exitWith {["Invalid number.","basic"] spawn life_fnc_handleMessage;};
if (_amount > life_maxWeight) exitWith {["You cannot take more than 112 at a time.", "basic"] spawn life_fnc_handleMessage;};
if (_amount <= 0) exitWith {["You need to take at least one", "basic"] spawn life_fnc_handleMessage;};

// Check if player can hold the amount they wish to take
private _diff = [_item, _amount, life_carryWeight, life_maxWeight] call life_fnc_calWeightDiff;
if (_diff <= 0) exitWith {["You don't have enough space for that amount!", "basic"] spawn life_fnc_handleMessage;};
private _amount = _diff;

private _itemName = ["getName", _item] call life_fnc_virtItemCfg;

if ([true, _item, _amount] call life_fnc_handleInv) then {

	// Prevent purchase error
	_control ctrlEnable false;

	[_shopType, _mainItemListSelect] call life_fnc_virtualShopUpdate;

	private _index = life_purchasedVItems findIf {_x select 0 == _itemName};
	if (_index isEqualTo -1) then {
		life_purchasedVItems pushBack [_itemName, _amount, 0, 0];
	}	else {
		private _oldValues = life_purchasedVItems select _index;
		_oldValues params ["_itemName", "_xAmount"];
		life_purchasedVItems set [_index, [_itemName, _xAmount + _amount, 0, 0]];
	};

	["buy", _item, _amount] call life_fnc_handleQuest;

	[["-EVENTITEMBOUGHT-", player, (profileName), format ["received %1 FREE %2 at POS: %3", [_amount] call life_fnc_numberText, ["getName", _item] call life_fnc_virtItemCfg, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

} else {
	[format ["You do not have room in your inventory for %1 %2", _amount, _itemName], "basic"] spawn life_fnc_handleMessage;
};
