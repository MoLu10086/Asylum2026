// File: fn_weaponShopMenu.sqf
// Author: Tonic & Pizza Man
// Description: Opens and initializes the weapon shop menu.

params [
	"_target",
	"_caller",
	"_actionID",
	["_parameters","",["",[]]]
];

private _shopType = if !(_parameters isEqualType []) then {_parameters} else {_parameters select 0};
private _bloodMoneyShop = if !(_parameters isEqualType []) then {false} else {_parameters select 1};

//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
//if (ASY_Server isEqualTo 2 && !(_shopType in ["genstore","gas","rebelwep"])) exitWith {["This action is currently disabled on Server 2. Only General Stores, Gas Stations, and Rebels are allowed for the purchase of goods at this time", "basic"] spawn life_fnc_handleMessage;};
if (_shopType isEqualTo "") exitWith {};
if (isNull _target) exitWith { [player, [61, _shopType]] remoteExec ["TON_fnc_wacClient", 2]; };
if (_target isEqualTo _caller) exitWith { [player, [62, _shopType]] remoteExec ["TON_fnc_wacClient", 2]; };
if (player getVariable ["ga_restrained",false]) exitWith {};
if (player getVariable ["ga_surrendered",false]) exitWith {};
if (life_passiveModeJIP) exitWith {["You cannot buy a gun while in passive mode! You can disable it on your phone (Y).", "basic"] spawn life_fnc_handleMessage;};

private _shopType = if (_shopType isEqualTo "police_weapons" && (player getvariable ["ga_SRTActive", false])) then {"srt_weapons"} else {_shopType};

["life_weapon_shop"] call life_fnc_createDialog;
private _asy_display = findDisplay 39400;
if (isNull _asy_display) exitWith {};

if (_bloodMoneyShop) then {life_bloodMoneyShop = true;};
private _preBloodMoney = life_bloodMoney;

// Cartel Caching system to avoid updates per buy
if !(_bloodMoneyShop) then {
	if (_shopType == "rebelwep") then {
		private _pointData = arms_flag getVariable ["ga_capData", [0,"Neutral",-1]];
		_pointData params ["_flagGangID", "", "_progress"];
		if (_flagGangID isEqualTo 0) exitWith {};
		// life_armsCartel = [owner?,amount to send,gangid of owner]
		life_armsCartel = [false,0,_flagGangID];

		if ((count life_gang_data) > 0) then {
			if ([life_gang_data select 0, arms_flag] call life_fnc_doesGangGetCartelBenefits) then {
				life_armsCartel set [0, true];
			};
		};
	};
};

private _title = _asy_display displayCtrl 39401;
private _filterList = _asy_display displayCtrl 39402;
private _mainListGroup = _asy_display displayCtrl 39404;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListButton = _mainListGroup controlsGroupCtrl 1001;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;
private _sideListGroup = _asy_display displayCtrl 39405;
private _sideItemList = _sideListGroup controlsGroupCtrl 1000;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;
private _sideItemListBackground = _sideListGroup controlsGroupCtrl 1003;

private _titleText = ([_shopType] call life_fnc_weaponShopCfg) select 0;
if (_bloodMoneyShop) then {_titleText = _titleText + (format [" - %1 BM", life_bloodMoney])};
_title ctrlSetText _titleText;

{_x lnbAddColumn 0.70} forEach [_mainItemList, _sideItemList];

{

	_x params [["_title", ""], ["_type", ""]];
	private _allItems = ([_shopType] call life_fnc_weaponShopCfg) select 1;
	private _listItems = _allItems select {(toLower _type) isEqualTo (toLower (([_x select 0] call BIS_fnc_itemType) select 0))};

	if ((count _listItems) >= 1) then {

		private _index = _filterList lbAdd _title;
		_filterList lbSetData [_index, _type];
	};
} forEach [["Weapons", "weapon"], ["Throwables", "magazine"], ["Items", "item"]];

if ((lbSize _filterList) <= 1) then {

	_filterList ctrlShow false;

	private _filterListPosition = ctrlPosition _filterList;
	private _controls = ((allControls _asy_display) select {((ctrlParentControlsGroup _x) isEqualTo _mainListGroup) && !((ctrlIDC _x) in [1000, 1002, 1003])});

	_mainListGroup ctrlSetPosition [_filterListPosition select 0, _filterListPosition select 1];
	{_x ctrlSetPosition [(ctrlPosition _x) select 0, ((ctrlPosition _x) select 1) + (_filterListPosition select 3) + 0.0055]} forEach _controls;
	{_x ctrlSetPosition [(ctrlPosition _x) select 0, (ctrlPosition _x) select 1, (ctrlPosition _x) select 2, ((ctrlPosition _x) select 3) + (_filterListPosition select 3) + 0.0055]} forEach [_mainItemList, _mainItemListBackground];
	{_x ctrlCommit 0} forEach (allControls _asy_display);
};

private _headerInfo = [["Name", false], ["Price", true]];

{

	private _itemListGroup = _x;
	private _itemList = _x controlsGroupCtrl 1000;

	private _itemListWidth = (ctrlPosition _itemList) select 2;
	private _columnPositions = lnbGetColumnsPosition _itemList;

	{

		private _currentColumnPosition = _x * _itemListWidth;
		(_headerInfo select _forEachIndex) params [
			["_headerText", ""],
			["_sortByValue", false]
		];

		private _nextColumnPosition = if !(_forEachIndex isEqualTo ((count _columnPositions) - 1)) then {_columnPositions select (_forEachIndex + 1)} else {1};
		_nextColumnPosition = _nextColumnPosition * _itemListWidth;

		private _control = _asy_display ctrlCreate ["Life_RscListNBoxHeaderButton", 1002, _itemListGroup];
		_control ctrlSetPosition [_currentColumnPosition, 0, (_nextColumnPosition - _currentColumnPosition) + 0.0002, 0.05];
		_control ctrlSetStructuredText parseText format["<t size='0.8'>%1</t><t align='right' size='0.6'><img image='%2'/></t>", _headerText, "icons\arrows.paa"];
		_control ctrlCommit 0;

		_control ctrlAddEventHandler ["ButtonClick", format["[%1, %2, %3, false, _this select 0] call life_fnc_listNBoxSort;", format["((findDisplay 39400) displayCtrl %1) controlsGroupCtrl 1000", ctrlIDC _itemListGroup], _forEachIndex, _sortByValue]];
		if (_forEachIndex isEqualTo 0) then {[_itemList, _forEachIndex, _sortByValue, false, _control] call life_fnc_listNBoxSort};
	} forEach _columnPositions;
} forEach [_mainListGroup, _sideListGroup];

{_x ctrlEnable false} forEach [_mainItemListButton, _sideItemListButton];

_mainItemList ctrlAddEventHandler ["LBSelChanged", format["['%1', _this] call life_fnc_weaponShopSelection;", _shopType]];
_sideItemList ctrlAddEventHandler ["LBSelChanged", format["['%1', _this] call life_fnc_weaponShopSelection;", _shopType]];
_filterList ctrlAddEventHandler ["LBSelChanged", format["['%1', _this] call life_fnc_weaponShopFilter;", _shopType]];
{_x ctrlAddEventHandler ["ButtonClick", format["['%1', _this select 0] spawn life_fnc_weaponShopBuy;", _shopType]]} forEach [_mainItemListButton, _sideItemListButton];
_filterList lbSetCurSel 0;

private _allControls = allControls _asy_display;
if ((lbSize _filterList) <= 1) then {_allControls = _allControls - [_filterList]};
{waitUntil {ctrlCommitted _x}; _x ctrlSetFade 0; _x ctrlCommit 0.05} forEach _allControls;
ctrlSetFocus _mainItemList;

waitUntil {isNull (findDisplay 39400)};

if (life_bloodMoneyShop) then {
	life_bloodMoneyShop = false;
	if !(life_bloodMoney isEqualTo _preBloodMoney) then {
		[18] call life_fnc_ClupdatePartial;
	};
};

[false] call life_fnc_saveGear;

if (life_lastSynced_gear != str(life_gear)) then {
	[3] call life_fnc_ClupdatePartial;
	[6] call life_fnc_ClupdatePartial;
};

if !(_bloodMoneyShop) then {
	// Send money cache to gang bank of cartel owner
	if (!((life_armsCartel select 2) isEqualTo -1) && !((life_armsCartel select 1) isEqualTo 0)) then {
		[[0, 0, life_armsCartel select 1], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;
		// life_armsCartel = [owner?,amount to send,gangid of owner]
		life_armsCartel = [false, 0, -1];
	};
};

if (life_purchasedGear isEqualTo []) exitWith {};

private _gear = "";
private _totalPrice = 0;
private _armsTax = 0;

{
	_x params ["_item", "_amount", "_tax", "_itemName", "_price"];
	_gear = _gear + format ["%1 - %2<br/>", _amount, _itemName];
	_totalPrice = _totalPrice + _price;
	_armsTax = _armsTax + _tax;
} forEach life_purchasedGear;

private _extra = switch ((life_purchasedGear param [0, []]) param [5, "Woops"]) do {
	case ("Arms"): {format [", with <t color='#7FFF00'>$%1</t> going to the %2", [_armsTax] call life_fnc_numberText, "Arms Dealer"]};
	case ("Tax"): {format [", including a tax of <t color='#7FFF00'>$%1</t>", [_armsTax] call life_fnc_numberText]};
	default {""};
};

if (_bloodMoneyShop) then {_armsTax = 0;};
_extra = if !(_armsTax isEqualTo 0) then {_extra} else {""};

// Add money to pot while in domination rebel
if ((SRV_dominationEvent select 0) &&  ({player distance getMarkerPos format ["gangf_rebel_c_%1", _x] < 170} count [0,1] > 0) && ((call life_adminLevel) <= 2)) then {
	([] call life_fnc_getDominationTaxRate) params ["_govRate", "_lottoRate", "_potRate"];
	["payDominationPot", [_totalPrice]] spawn life_fnc_govSystem;
    _extra = format [", contributing $%1 to the Domination event prize pool, $%2 to the governor and $%3 to the lottery!", [_totalPrice * _potRate] call life_fnc_numberText, [_totalPrice * _govRate] call life_fnc_numberText, [_totalPrice * _lottoRate] call life_fnc_numberText];
};

private _formatText = if !(_bloodMoneyShop) then {
	format ["<t align='center'>You bought:<br/>%1for <t color='#7FFF00'>$%2</t>%3", _gear, [_totalPrice] call life_fnc_numberText, _extra];
} else {
	format ["<t align='center'>You bought:<br/>%1for <t color='#7FFF00'>%2 BM</t>%3", _gear, [_totalPrice] call life_fnc_numberText, _extra]
};

private _rebelOutposts = ["Rebelop_1", "Rebelop_2", "Rebelop_3", "Rebelop_8", "Rebelop_5", "Rebelop_6", "Rebelop_12", "Rebelop_7"];
if !(({player distance (getMarkerPos _x) <= 200} count _rebelOutposts) isEqualTo 0) then {["moneyspentrebel", _totalPrice] call life_fnc_statArrUpdate;};

[_formatText, "weppurchase"] spawn life_fnc_handleMessage;

life_purchasedGear = [];
