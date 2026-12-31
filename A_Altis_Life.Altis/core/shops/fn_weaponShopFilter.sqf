// File: fn_weaponShopFilter.sqf
// Author: Tonic & Pizza Man
// Description: Applies the filter selected and changes the list.

params[
	["_shopType", "", [""]],
	["_controlData", [], [[]]]
];

if (_shopType isEqualTo "") exitWith {};
if (_controlData isEqualTo []) exitWith {};

_controlData params [
	"_control",
	"_selectedIndex"
];

if (_selectedIndex isEqualTo -1) exitWith {};

private _display = findDisplay 39400;
if (isNull _display) exitWith {};

private _itemPreview = _display displayCtrl 39403;
private _mainListGroup = _display displayCtrl 39404;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListButton = _mainListGroup controlsGroupCtrl 1001;
private _sideListGroup = _display displayCtrl 39405;
private _sideItemList = _sideListGroup controlsGroupCtrl 1000;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;

private _filterType = _control lbData _selectedIndex;
// Refused since the window opened, so the shop shut under the player. It has already said why.
private _shopCfg = [_shopType] call life_fnc_weaponShopCfg;
if ((_shopCfg param [0, ""]) isEqualTo "") exitWith {closeDialog 0};
private _allItems = _shopCfg param [1, []];
private _listItems = _allItems select {(toLower _filterType) isEqualTo (toLower (([_x select 0] call BIS_fnc_itemType) select 0))};
private _discount = [_shopType,true] call life_fnc_getDiscount;

_mainItemList ctrlSetFade 1.00;
_mainItemList ctrlCommit 0.00;
{_x lbSetCurSel -1} forEach [_mainItemList, _sideItemList];
{lbClear _x} forEach [_mainItemList, _sideItemList];

{_x ctrlEnable false} forEach [_mainItemListButton, _sideItemListButton];

private _ownAndInFortress = ([["gang_fortress_marker"], 400, player] call life_fnc_inZone) && (((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [0, -1]) isEqualTo (life_gang_data param [0, -1]));

{

	_x params [
		["_class", ""],
		["_name", ""],
		["_basePrice", 0]
	];

	if !(_class isEqualTo "") then {

		([_class] call life_fnc_fetchCfgDetails) params [
			"_class",
			"_displayName",
			"_picture"
		];

		_displayName = if !(_name isEqualTo "") then {_name} else {_displayName};
		if (_displayName isEqualTo "") exitWith {};
		private _color = [1,1,1,0.3];

		([_basePrice, _shopType] call life_fnc_getWeaponBuyPrice) params [
			["_price", 0, [0]]
		];

		// A negative base price marks a gun the shop displays but will not sell. Its magazines and
		// optics still list under attachments; the row stays dim so the Buy button never enables.
		private _displayOnly = _basePrice < 0;
		private _formatText = switch (true) do {
			case (_displayOnly): {"Not for sale"};
			case (life_bloodMoneyShop): {format ["%1 BM", [round _price] call life_fnc_numberText]};
			default {format ["$%1", [round _price] call life_fnc_numberText]};
		};
		private _rowIndex = _mainItemList lnbAddRow [_displayName, _formatText];
		_mainItemList lnbSetPicture [[_rowIndex, 0], _picture];
		_mainItemList lnbSetValue [[_rowIndex, 1], round (_price max 0)];
		_mainItemList lnbSetData [[_rowIndex, 0], _class];
		_mainItemList lnbSetData [[_rowIndex, 1], str _basePrice];

		if (!_displayOnly) then {
			if (call life_fnc_isDominationActive) then {
				_color set [3, 1]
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
		};

		for "_columnIndex" from 0 to 1 do {_mainItemList lnbSetColor [[_rowIndex, _columnIndex], _color]};
	};
} forEach _listItems;

{

	private _itemListGroup = _x;
	private _itemList = _itemListGroup controlsGroupCtrl 1000;

	private _headerButtons = (allControls (ctrlParent _itemListGroup)) select {((ctrlClassName _x) isEqualTo "Life_RscListNBoxHeaderButton") && ((ctrlParentControlsGroup _x) isEqualTo _itemListGroup)};
	{_x ctrlEnable ((lbSize _itemList) >= 1)} forEach _headerButtons;
} forEach [_mainListGroup, _sideListGroup];

ctrlSetFocus _mainItemList;
[_mainItemList, 0, false, false] call life_fnc_listNBoxSort;
_mainItemList ctrlSetFade 0.00;
_mainItemList ctrlCommit 0.00;
