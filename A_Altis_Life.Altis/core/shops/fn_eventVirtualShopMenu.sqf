// File: fn_eventVirtualShopMenu.sqf
// Description: Free copy of fn_virtualShopMenu.sqf used by the admin Event Rebel Crate.
// Buy-only (selling is disabled), no cartel/gov tax, purchases wired to fn_eventVirtualShopManage (free).

private _doubleClickItem = {
	params [["_control", controlNull], ["_selectedIndex", -1]];
	if (_selectedIndex isEqualTo -1) exitWith {};
	if (isNull _control) exitWith {};

	private _asy_display = findDisplay 39500;
	if (isNull _asy_display) exitWith {};

	private _mainListGroup = _asy_display displayCtrl 39503;
	private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
	private _mainItemListEdit = _mainListGroup controlsGroupCtrl 1004;
	private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;

	if ((lbCurSel _mainItemList) isEqualTo -1) exitWith {};

	private _selectedData = [_mainItemList lnbData [_selectedIndex, 0], _mainItemList lnbValue [_selectedIndex, 1], _mainItemList lnbValue [_selectedIndex, 2]];
	_selectedData params ["_itemName", "_itemPrice", "_itemInvAmount"];

	private _currentQty = missionNamespace getVariable (format ["life_inv_%1", _itemName]);
	if !(_currentQty isEqualTo _itemInvAmount) exitWith {_mainItemListEdit ctrlSetText "1"};
	_mainItemListEdit ctrlSetText format ["%1", _itemInvAmount];
};

private _clickSelectedItem = {
	params [["_control", controlNull], ["_selectedIndex", -1], ["_shopType", ""]];
	if (_selectedIndex isEqualTo -1) exitWith {};
	if (isNull _control) exitWith {};
	if (_shopType isEqualTo "") exitWith {};

	private _asy_display = findDisplay 39500;
	if (isNull _asy_display) exitWith {};

	private _mainListGroup = _asy_display displayCtrl 39503;
	private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
	private _mainItemListBuyButton = _mainListGroup controlsGroupCtrl 1005;
	_mainItemListBuyButton ctrlEnable false;

	private _shopInfo = [_shopType] call life_fnc_virt_shops;
	_shopInfo params [
		["_shopTitle", ""],
		["_buyItems", []]
	];

	private _selectedData = [_mainItemList lnbData [_selectedIndex, 0], _mainItemList lnbValue [_selectedIndex, 1], _mainItemList lnbValue [_selectedIndex, 2]];
	_selectedData params ["_itemName", "_itemPrice", "_itemInvAmount"];

	// Toggle button - only items available to buy at this shop can be taken
	if ((_control isEqualTo _mainItemList) && !(_selectedIndex isEqualTo -1)) then {
		if (_itemName in _buyItems) then {
			_mainItemListBuyButton ctrlEnable true;
		};
	};
};

// Init
params [
	"_target",
	"_caller",
	"_actionID",
	["_shopType","",[""]]
];

if (_shopType isEqualTo "") exitWith {};
if !((vehicle player) isEqualTo player) exitWith {["This action cannot be performed from within a vehicle.", "basic"] spawn life_fnc_handleMessage;};
if ((player distance _target) >= 10) exitWith {["You are too far away.", "basic"] spawn life_fnc_handleMessage;};
if (lineIntersects[eyePos player, aimPos _target, player, _target]) exitWith {["It would be hard to buy things through the wall, don't you think?", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_restrained",false]) exitWith {};
if (player getVariable ["ga_surrendered",false]) exitWith {};

// Create display
["life_virtual_shop"] call life_fnc_createDialog;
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
private _mainItemListSellButton = _mainListGroup controlsGroupCtrl 1006;

// This is a buy-only free shop - selling is not offered
_mainItemListSellButton ctrlEnable false;
_mainItemListSellButton ctrlShow false;

// Set title text
private _shopTitle = ([_shopType] call life_fnc_virt_shops) select 0;
_topTitle ctrlSetText (format ["%1 - FREE", _shopTitle]);
_subTitle ctrlSetText (format ["Event Shop Inventory - Weight: %2/%3", _shopTitle, life_carryWeight, life_maxWeight]);

// Create list columns
{_x lnbAddColumn 0.425; _x lnbAddColumn 0.7;} forEach [_mainItemList];

{
	private _headerInfo = [["Name", false], ["Price", true], ["Inv Amount", false]];
	private _idx = _forEachIndex;

	// Controls
	private _itemListGroup = _x;
	private _itemList = _x controlsGroupCtrl 1000;

	// Init
	private _itemListWidth = (ctrlPosition _itemList) select 2;
	private _columnPositions = lnbGetColumnsPosition _itemList;

	{

		// Init
		private _currentColumnPosition = _x * _itemListWidth;
		(_headerInfo select _forEachIndex) params [
			["_headerText", ""],
			["_sortByValue", false]
		];

		// Figure column positions
		private _nextColumnPosition = if !(_forEachIndex isEqualTo ((count _columnPositions) - 1)) then {_columnPositions select (_forEachIndex + 1)} else {1};
		_nextColumnPosition = _nextColumnPosition * _itemListWidth;

		// Create and configure control
		private _control = _asy_display ctrlCreate ["Life_RscListNBoxHeaderButton", 1002, _itemListGroup];
		_control ctrlSetPosition [_currentColumnPosition, 0, (_nextColumnPosition - _currentColumnPosition) + 0.0002, 0.05];
		private _arrows = if (_idx in [0, 1, 2]) then {"<img image='icons\arrows.paa'/></t>"} else {""};
		_control ctrlSetStructuredText parseText format["<t size='0.8'>%1</t><t align='right' size='0.6'>%2", _headerText, _arrows];
		_control ctrlCommit 0;

		if (_idx isEqualTo 0) then {
			// Add event handler
			_control ctrlAddEventHandler ["ButtonClick", format ["[%1, %2, %3, false, _this select 0] call life_fnc_listNBoxSort;", format["((findDisplay 39500) displayCtrl %1) controlsGroupCtrl 1000", ctrlIDC _itemListGroup], _forEachIndex, _sortByValue]];
			if (_forEachIndex isEqualTo 0) then {[_itemList, _forEachIndex, _sortByValue, false, _control] call life_fnc_listNBoxSort};
		};
	} forEach _columnPositions;
} forEach [_mainListGroup];

// Disable purchase button
_mainItemListBuyButton ctrlEnable false;

// Default numbers
{ _x ctrlSetText "1" } forEach [_mainItemListEdit];

// Event handlers
_mainItemListBuyButton ctrlAddEventHandler ["ButtonClick", format ["['%1', _this select 0, '%2'] spawn life_fnc_eventVirtualShopManage;", _shopType, "buyItem"]];

_mainItemList ctrlSetEventHandler ["LBSelChanged", format ["[_this select 0, _this select 1, '%1'] call %2", _shopType, _clickSelectedItem]];
_mainItemList ctrlSetEventHandler ["LBDblClick", format ["_this call %1", _doubleClickItem]];

// Show needed controls
private _allControls = allControls _asy_display;
{waitUntil {ctrlCommitted _x}; _x ctrlSetFade 0; _x ctrlCommit 0.05;} forEach _allControls;
ctrlSetFocus _mainItemList;

// Populate listbox
[_shopType] call life_fnc_eventVirtualShopPopulate;

waitUntil {isNull (findDisplay 39500)};

[false] call life_fnc_saveGear;
if (life_lastSynced_gear != str(life_gear)) then {
	[3] call life_fnc_ClupdatePartial;
};

if (life_purchasedVItems isNotEqualTo []) then {
	playSound "purchase";

	private _boughtItems = "";

	{
		_x params ["_itemName", "_vAmount"];
		_boughtItems = _boughtItems + format ["%1 - %2<br/>", _vAmount, _itemName];
	} forEach life_purchasedVItems;

	[format ["<t align='center'>You received for FREE:<br/>%1", _boughtItems], "weppurchase"] spawn life_fnc_handleMessage;

	life_purchasedVItems = [];
};
