// File: fn_virtualShopPopulate.sqf
// Author: Mr. Slick
// Description: Populates shop listbox on menu open

params[
	["_shopType", "", [""]]
];

if (_shopType isEqualTo "") exitWith {};

private _asy_display = findDisplay 39500;
if (isNull _asy_display) exitWith {};

private _topTitle = _asy_display displayCtrl 39501;
private _subTitle = _asy_display displayCtrl 39502;
private _mainListGroup = _asy_display displayCtrl 39503;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListEdit = _mainListGroup controlsGroupCtrl 1004;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;

private _mainItemListBuyButton = _mainListGroup controlsGroupCtrl 1005; // Sell
private _mainItemListSellButton = _mainListGroup controlsGroupCtrl 1006; // Buy

private _shopInfo = [_shopType] call life_fnc_virt_shops;
_shopInfo params [
	["_shopTitle", ""],
	["_buyItems", []],
	["_sellItems", []]
];

_subTitle ctrlSetText (format ["Player Weight: %2/%3", _shopTitle, life_carryWeight, life_maxWeight]);

_mainItemList ctrlSetFade 1.00;
_mainItemList ctrlCommit 0.00;
lbClear _mainItemList;

{_x ctrlEnable false} forEach [_mainItemListBuyButton, _mainItemListSellButton];

private _ownAndInFortress = ([["gang_fortress_marker"], 400, player] call life_fnc_inZone) && (((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [0, -1]) isEqualTo (life_gang_data param [0, -1]));
private _isDomination = call life_fnc_isDominationActive;
//private _excludeInfamy = ["water", "apple", "redgull", "adrenalineShot", "fuelF", "tbacon", "lockpick", "ziptie", "blindfold"];

{
	_x params [ ["_item", ""] ];

	if !(_item isEqualTo "") then {

		private _name = ["getName", _item] call life_fnc_virtItemCfg;
		private _picture = ["getIcon", _item] call life_fnc_virtItemCfg;
		private _basePrice = ["getBasePrice", _item] call life_fnc_virtItemCfg;
		private _qtyInInventory = missionNameSpace getVariable [format ["life_inv_%1", _item], 0];
		private _color = [1,1,1,0.3];

		// Add discounts and such to price
		private _price = _basePrice * ([_shopType, true] call life_fnc_getDiscount);
		_price = switch (true) do {
			case ((_item isEqualTo "vammo") && (7 in life_achievements)): {0};
			default {_price};
		};

		_price = if (_shopType in ["rebel", "turf"]) then {_price} else {_price + (_price * (call life_fnc_getGovTax))};
		_price = if (_ownAndInFortress) then {_price - (_price * 0.15)} else {_price};
		_price = if (call life_fnc_isDominationActive) then {_price - (_price * 0.10)} else {_price};

		private _formatText = format ["$%1", [round _price] call life_fnc_numberText];
		private _invText = format ["%1", _qtyInInventory];
		private _rowIndex = _mainItemList lnbAddRow [_name, _formatText, _invText];

		_mainItemList lnbSetPicture [[_rowIndex, 0], _picture];
		_mainItemList lnbSetData [[_rowIndex, 0], _item];
		_mainItemList lnbSetValue [[_rowIndex, 1], round _price];
		_mainItemList lnbSetValue [[_rowIndex, 2], _qtyInInventory];

		if (_isDomination) then {
			_color set [3, 1];
		} else {
			// Change row transparency if item is able to be purchased
			if (_shopType in ["rebel"]) then {
				if (life_cash >= _price) then {_color set [3, 1]};
			};

			if (((life_cash >= _price) || ((life_atmcash >= _price) && (life_inv_debitcard >= 1))) && !(_shopType in ["rebel"])) then {_color set [3, 1]};
			for "_columnIndex" from 0 to 1 do {_mainItemList lnbSetColor [[_rowIndex, _columnIndex], _color]};
		};
	};
} forEach _buyItems;

{
	_x params [ ["_item", ""] ];

	if (!(_item isEqualTo "") && !(_item in _buyItems)) then {

		private _name = ["getName", _item] call life_fnc_virtItemCfg;
		private _picture = ["getIcon", _item] call life_fnc_virtItemCfg;
		private _qtyInInventory = missionNameSpace getVariable [format ["life_inv_%1", _item], 0];
		private _color = [1,1,1,0.3];

		if (_qtyInInventory isEqualTo 0) exitWith {};

		// No counter-price cap here, unlike fn_virtualShopManage: this loop only draws rows for items
		// the shop does not sell, so there is no counter price to cap against.
		private _demandMult = ["getMultiplier", _item] call life_fnc_marketDemandCfg;

		private _price = (["getLowestPrice", _item] call life_fnc_virtItemCfg)
		               * ([_shopType, false] call life_fnc_getDiscount)
		               * _demandMult;

		// Get buff based on quests
		private _buffPercent = ["questBuffs", false, _item] call life_fnc_getDiscount;
		private _addBuff = if (_buffPercent isEqualTo 0) then {0} else {(_price * _buffPercent)};
		_price = round (_price + _addBuff);

		// Say why the price is up, or the row just quotes a number that matches nothing.
		if (["isInDemand", _item] call life_fnc_marketDemandCfg) then {
			_name = format ["%1 (In demand!)", _name];
		};

		private _formatText = format ["$%1", [round _price] call life_fnc_numberText];
		private _invText = format ["%1", _qtyInInventory];
		private _rowIndex = _mainItemList lnbAddRow [_name, _formatText, _invText];

		_mainItemList lnbSetPicture [[_rowIndex, 0], _picture];
		_mainItemList lnbSetData [[_rowIndex, 0], _item];
		_mainItemList lnbSetValue [[_rowIndex, 1], round _price];
		_mainItemList lnbSetValue [[_rowIndex, 2], _qtyInInventory];
	};
} forEach _sellItems;

{

	private _itemListGroup = _x;
	private _itemList = _itemListGroup controlsGroupCtrl 1000;

	private _headerButtons = (allControls (ctrlParent _itemListGroup)) select {((ctrlClassName _x) isEqualTo "Life_RscListNBoxHeaderButton") && ((ctrlParentControlsGroup _x) isEqualTo _itemListGroup)};
	{_x ctrlEnable ((lbSize _itemList) >= 1)} forEach _headerButtons;
} forEach [_mainListGroup];

ctrlSetFocus _mainItemList;
[_mainItemList, 0, true, true] call life_fnc_listNBoxSort;
_mainItemList ctrlSetFade 0.00;
_mainItemList ctrlCommit 0.00;
