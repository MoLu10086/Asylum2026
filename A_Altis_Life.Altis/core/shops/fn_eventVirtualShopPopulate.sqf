// File: fn_eventVirtualShopPopulate.sqf
// Description: Free copy of fn_virtualShopPopulate.sqf used by the admin Event Rebel Crate.
// Buy-only - every item shows FREE and is always available to take.

// Init
params[
	["_shopType", "", [""]]
];

// Exit checks
if (_shopType isEqualTo "") exitWith {};

// Find display
private _asy_display = findDisplay 39500;
if (isNull _asy_display) exitWith {};

// Controls
private _topTitle = _asy_display displayCtrl 39501;
private _subTitle = _asy_display displayCtrl 39502;
private _mainListGroup = _asy_display displayCtrl 39503;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListEdit = _mainListGroup controlsGroupCtrl 1004;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;

private _mainItemListBuyButton = _mainListGroup controlsGroupCtrl 1005;

// Init
private _shopInfo = [_shopType] call life_fnc_virt_shops;
_shopInfo params [
	["_shopTitle", ""],
	["_buyItems", []]
];

// Items excluded from this free event shop, per shop type
private _excludedItems = switch (_shopType) do {
	case "rebel": {["phonebomb", "remotekillswitch", "arsonistkit", "ied", "speedbomb", "ignitionbomb", "ziptie", "blindfold", "boltCutter", "demoCharge", "thermite", "usb", "jewelCrowbar", "drill", "quad", "ammo", "weapDrop", "fireextinguisher"]};
	case "cop": {["spikeStrip", "quad", "roadCone", "roadConelight", "roadBarrier", "roadBarrierSmall", "demoCharge", "jewelCrowbar", "cncBarrier", "cncBarrierL", "barGate", "tracker", "caralarm", "airalarm"]};
	default {[]};
};
_buyItems = _buyItems select {!(_x in _excludedItems)};

_subTitle ctrlSetText (format ["Event Shop Inventory - Weight: %2/%3", _shopTitle, life_carryWeight, life_maxWeight]);

// Reset
_mainItemList ctrlSetFade 1.00;
_mainItemList ctrlCommit 0.00;
lbClear _mainItemList;

// Disable buy button
_mainItemListBuyButton ctrlEnable false;

// Populate list - always FREE, always available to take
{
	_x params [ ["_item", ""] ];

	// Error check
	if !(_item isEqualTo "") then {

		private _name = ["getName", _item] call life_fnc_virtItemCfg;
		private _picture = ["getIcon", _item] call life_fnc_virtItemCfg;
		private _qtyInInventory = missionNameSpace getVariable [format ["life_inv_%1", _item], 0];

		// Populate item list
		private _rowIndex = _mainItemList lnbAddRow [_name, "FREE", format ["%1", _qtyInInventory]];

		_mainItemList lnbSetPicture [[_rowIndex, 0], _picture];
		_mainItemList lnbSetData [[_rowIndex, 0], _item];
		_mainItemList lnbSetValue [[_rowIndex, 1], 0];
		_mainItemList lnbSetValue [[_rowIndex, 2], _qtyInInventory];

		for "_columnIndex" from 0 to 1 do {_mainItemList lnbSetColor [[_rowIndex, _columnIndex], [1,1,1,1]]};
	};
} forEach _buyItems;

{

	// Init
	private _itemListGroup = _x;
	private _itemList = _itemListGroup controlsGroupCtrl 1000;

	// Toggle header buttons
	private _headerButtons = (allControls (ctrlParent _itemListGroup)) select {((ctrlClassName _x) isEqualTo "Life_RscListNBoxHeaderButton") && ((ctrlParentControlsGroup _x) isEqualTo _itemListGroup)};
	{_x ctrlEnable ((lbSize _itemList) >= 1)} forEach _headerButtons;
} forEach [_mainListGroup];

// Focus and sort
ctrlSetFocus _mainItemList;
[_mainItemList, 0, true, true] call life_fnc_listNBoxSort;
_mainItemList ctrlSetFade 0.00;
_mainItemList ctrlCommit 0.00;
