// File: fn_virtualShopMenu.sqf
// Author: Mr. Slick
// Description: Opens and initializes the virtual shop menu.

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
	private _mainItemListBuyButton = _mainListGroup controlsGroupCtrl 1005; // Sell
	private _mainItemListSellButton = _mainListGroup controlsGroupCtrl 1006; // Buy
	{_x ctrlEnable false} forEach [_mainItemListBuyButton, _mainItemListSellButton];

	private _shopInfo = [_shopType] call life_fnc_virt_shops;
	_shopInfo params [
		["_shopTitle", ""],
		["_buyItems", []],
		["_sellItems", []]
	];

	private _selectedData = [_mainItemList lnbData [_selectedIndex, 0], _mainItemList lnbValue [_selectedIndex, 1], _mainItemList lnbValue [_selectedIndex, 2]];
	_selectedData params ["_itemName", "_itemPrice", "_itemInvAmount"];

	if ((_control isEqualTo _mainItemList) && !(_selectedIndex isEqualTo -1)) then {
		if (_itemName in _buyItems) then {
			_mainItemListBuyButton ctrlEnable true;
		};
		if ((_itemName in _sellItems) && (_itemInvAmount >= 1)) then {
			_mainItemListSellButton ctrlEnable true;
			_mainItemListBuyButton ctrlEnable true;
		};
		if ((ctrlEnabled _mainItemListBuyButton) && !(_itemName in _buyItems)) then {
			_mainItemListBuyButton ctrlEnable false;
		};
	};
};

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

["life_virtual_shop"] call life_fnc_createDialog;
private _asy_display = findDisplay 39500;
if (isNull _asy_display) exitWith {};

// Report player to the police
if ((_shopType == "heroin") && ((time - life_last_wanted) > 240) && (playerSide isEqualTo civilian) && !(call life_fnc_isDominationActive)) then {
	life_last_wanted = time;
	if (23 in life_infamy_talents && license_civ_rebel && (random 10) < 2) exitWith {}; // INFAMY
	private _toSend = allPlayers select {_x distance player <= 4000 && side _x isEqualTo west};
	if !(_toSend isEqualTo []) then {
		[[8, profileName, str life_wantedAmount, player],"life_fnc_clientMessage",_toSend,false,false] spawn life_fnc_MP;
	};
};

// Cartel Caching system to avoid updates per buy
if (_shopType == "wongs") then {
	private _pointData = wongs_flag getVariable ["ga_capData", [0,"Neutral",-1]];
	_pointData params ["_flagGangID", "", "_progress"];
	if (_flagGangID isEqualTo 0) exitWith {};
	// life_armsCartel = [owner?,amount to send,gangid of owner]
	life_wongsCartel = [false,0,_flagGangID];

	if ([life_gang_data select 0, wongs_flag] call life_fnc_doesGangGetCartelBenefits) then {
		life_wongsCartel set [0, true];
	};
};

if (_shopType == "rebel") then {
	private _pointData = arms_flag getVariable ["ga_capData", [0,"Neutral",-1]];
	_pointData params ["_flagGangID", "", "_progress"];
	if (_flagGangID isEqualTo 0) exitWith {};
	// life_armsCartel = [owner?,amount to send,gangid of owner]
	life_armsCartel = [false,0,_flagGangID];

	if ([life_gang_data select 0, arms_flag] call life_fnc_doesGangGetCartelBenefits) then {
		life_armsCartel set [0, true];
	};
};

private _inTurf = (player inArea "turf_area_rodo_flag" || player inArea "turf_area_zaros_flag" || player inArea "turf_area_panagia_flag" || player inArea "turf_area_syrta_flag");
if (_shopType isEqualTo "heroin" && _inTurf) then {
	private _nearestFlag = (nearestObjects [player, ["Flag_Red_F", "FlagPole_F"], 600] select 0);
	(_nearestFlag getVariable ["ga_turf_data", []]) params ["_flagGangID"];
	if (_flagGangID isEqualTo 0) exitWith {};
	life_turfTax = [false, 0, _flagGangID]; // [is owner, amount to send, gangid of owner]

	if (_flagGangID isEqualTo (life_gang_data param [0, -2])) then {
		life_turfTax set [0, true];
	};
};

private _topTitle = _asy_display displayCtrl 39501;
private _subTitle = _asy_display displayCtrl 39502;
private _mainListGroup = _asy_display displayCtrl 39503;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListEdit = _mainListGroup controlsGroupCtrl 1004;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;

private _mainItemListBuyButton = _mainListGroup controlsGroupCtrl 1005; // Sell
private _mainItemListSellButton = _mainListGroup controlsGroupCtrl 1006; // Buy

private _shopTitle = ([_shopType] call life_fnc_virt_shops) select 0;
_topTitle ctrlSetText (format ["%1", _shopTitle]);
_subTitle ctrlSetText (format ["Shop Inventory - Weight: %2/%3", _shopTitle, life_carryWeight, life_maxWeight]);

{_x lnbAddColumn 0.425; _x lnbAddColumn 0.7;} forEach [_mainItemList];

{
	private _headerInfo = [["Name", false], ["Price", true], ["Inv Amount", false]];
	private _idx = _forEachIndex;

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
		private _arrows = if (_idx in [0, 1, 2]) then {"<img image='icons\arrows.paa'/></t>"} else {""};
		_control ctrlSetStructuredText parseText format["<t size='0.8'>%1</t><t align='right' size='0.6'>%2", _headerText, _arrows];
		_control ctrlCommit 0;

		if (_idx isEqualTo 0) then {
			_control ctrlAddEventHandler ["ButtonClick", format ["[%1, %2, %3, false, _this select 0] call life_fnc_listNBoxSort;", format["((findDisplay 39500) displayCtrl %1) controlsGroupCtrl 1000", ctrlIDC _itemListGroup], _forEachIndex, _sortByValue]];
			if (_forEachIndex isEqualTo 0) then {[_itemList, _forEachIndex, _sortByValue, false, _control] call life_fnc_listNBoxSort};
		};
	} forEach _columnPositions;
} forEach [_mainListGroup];

{_x ctrlEnable false;} forEach [_mainItemListBuyButton, _mainItemListSellButton];

{ _x ctrlSetText "1" } forEach [_mainItemListEdit];

_mainItemListBuyButton ctrlAddEventHandler ["ButtonClick", format ["['%1', _this select 0, '%2'] spawn life_fnc_virtualShopManage;", _shopType, "buyItem"]];
_mainItemListSellButton ctrlAddEventHandler ["ButtonClick", format ["['%1', _this select 0, '%2'] spawn life_fnc_virtualShopManage;", _shopType, "sellItem"]];

_mainItemList ctrlSetEventHandler ["LBSelChanged", format ["[_this select 0, _this select 1, '%1'] call %2", _shopType, _clickSelectedItem]];
_mainItemList ctrlSetEventHandler ["LBDblClick", format ["_this call %1", _doubleClickItem]];

private _allControls = allControls _asy_display;
{waitUntil {ctrlCommitted _x}; _x ctrlSetFade 0; _x ctrlCommit 0.05;} forEach _allControls;
ctrlSetFocus _mainItemList;

private _nearMedSupply = nearestObjects [player, ["C_IDAP_supplyCrate_F"], 6];
private _medCrate = _nearMedSupply param [_nearMedSupply findIf {_x getVariable ["ga_medSupply", false]}, objNull];
if !(isNull _medCrate) then {
	[[_medCrate, 900], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;
};

[_shopType] call life_fnc_virtualShopPopulate;

waitUntil {isNull (findDisplay 39500)};

[false] call life_fnc_saveGear;
if (life_lastSynced_gear != str(life_gear)) then {
	[3] call life_fnc_ClupdatePartial;
};

if (_shopType == "wongs") then {
	// Send money cache to gang bank of cartel owner
	if (!((life_wongsCartel select 2) isEqualTo -1) && !((life_wongsCartel select 1) isEqualTo 0)) then {
		[[0, 3, life_wongsCartel select 1], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;
		// life_wongsCartel = [owner?,amount to send,gangid of owner]
		life_wongsCartel = [false,0,-1];
	};
};

if (_shopType == "rebel") then {
	if (!((life_drugCartel select 2) isEqualTo -1) && !((life_drugCartel select 1) isEqualTo 0)) then {
		[[0, 1, life_drugCartel select 1], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;
		// life_drugCartel = [owner?,amount to send,gangid of owner]
		life_drugCartel = [false,0,-1];
	};
};

if (_shopType isEqualTo "heroin") then {
	if (!((life_turfTax select 2) isEqualTo -1) && !((life_turfTax select 1) isEqualTo 0)) then {
		[[2, [(life_turfTax select 2), player, (life_turfTax select 1)]], "TON_fnc_gangBank", false, false] spawn life_fnc_MP;
		life_turfTax = [false,0,-1]; // [is owner, amount to send, gangid of owner]
	};
};

if (_shopType in ["market", "gas", "turf", "redburger", "hospital", "oil", "fishmarket", "diamond", "salt", "cop", "commod", "home", "vig", "delivery", "meditemshop", "medicaldispensary"]) then {
	if (!((life_govTax select 2) isEqualTo -1) && !((life_govTax select 1) isEqualTo 0)) then {
		["payGovernorTax", [(life_govTax param [1, 0])]] spawn life_fnc_govSystem;
		life_govTax set [1, 0]; // Reset cash
	};
};

if ((life_purchasedVItems isNotEqualTo []) || (life_soldVItems isNotEqualTo [])) then {
	playSound "purchase";
};

if (life_purchasedVItems isNotEqualTo []) then {
	private _boughtItems = "";
	private _totalPrice = 0;
	private _armsTax = 0;

	{
		_x params ["_itemName", "_vAmount", "_tax", "_price"];
		_boughtItems = _boughtItems + format ["%1 - %2<br/>", _vAmount, _itemName];
		_totalPrice = _totalPrice + _price;
		_armsTax = _armsTax + _tax;
	} forEach life_purchasedVItems;

	private _extra = switch ((life_purchasedVItems param [0, []]) param [4, "Woops"]) do {
		case ("Arms"): {format [", with <t color='#7FFF00'>$%1</t> going to the %2", [_armsTax] call life_fnc_numberText, "Arms Dealer"]};
		case ("Tax"): {format [", including a tax of <t color='#7FFF00'>$%1</t>", [_armsTax] call life_fnc_numberText]};
		default {""};
	};

	private _extra = if !(_armsTax isEqualTo 0) then {_extra} else {""};
	private _formatText = format ["<t align='center'>You bought:<br/>%1for <t color='#7FFF00'>$%2</t>%3", _boughtItems, [_totalPrice] call life_fnc_numberText, _extra];
	[_formatText, "weppurchase"] spawn life_fnc_handleMessage;

	if ((SRV_dominationEvent select 0) && ([player] call life_fnc_inDomSafezone) && ((call life_adminLevel) <= 2)) then {
		// SRV_governorTaxCache only exists on the server; assigning to it from here built a client-local
		// copy, so this branch banked nothing while telling the player it had. Go through the governor system.
		([] call life_fnc_getDominationTaxRate) params ["_govRate", "_lottoRate", "_potRate"];
		["payDominationPot", [_totalPrice]] spawn life_fnc_govSystem;
		[format ["This purchase has added $%1 to the domination event prize pool, $%2 to the governor and $%3 to the lottery!", [_totalPrice * _potRate] call life_fnc_numberText, [_totalPrice * _govRate] call life_fnc_numberText, [_totalPrice * _lottoRate] call life_fnc_numberText]] spawn life_fnc_handleMessage;
	};

	life_purchasedVItems = [];
};

if (life_soldVItems isNotEqualTo []) then {
	private _soldItems = "";
	private _totalPrice = 0;
	private _wongsTax = 0;

	{
		_x params ["_itemName", "_vAmount", "_tax", "_price", "_cfgName"];
		_soldItems = _soldItems + format ["%1 - %2<br/>", _vAmount, _itemName];
		_totalPrice = _totalPrice + _price;
		if !(toLower(_cfgName)  in ["rum_0", "scotch_0", "scotch_3"]) then {
			_wongsTax = _wongsTax + _tax;
		};
	} forEach life_soldVItems;

	private _ownerName = "";
	private _inTurf = (player inArea "turf_area_rodo_flag" || player inArea "turf_area_zaros_flag" || player inArea "turf_area_panagia_flag" || player inArea "turf_area_syrta_flag");
	if !(_wongsTax isEqualTo 0) then {
		if (_inTurf) then {
			private _nearestFlag = (nearestObjects [player, ["Flag_Red_F", "FlagPole_F"], 600] select 0);
			private _flagName = ["Rodopoli", "Syrta", "Panagia", "Zaros"] param [[rodo_flag, syrta_flag, panagia_flag, zaros_flag] find _nearestFlag, "Capture Point"];
			_ownerName = format ["the %1 Turf", _flagName];
		} else {
			_ownerName = "Wongs Triad";
		};
	};

	private _extra = if !(_wongsTax isEqualTo 0) then {format [", with <t color='#7FFF00'>$%1</t> going to the owner of %2", [_wongsTax] call life_fnc_numberText, _ownerName]} else {""};
	private _formatText = format ["<t align='center'>You sold:<br/>%1for <t color='#7FFF00'>$%2</t>%3", _soldItems, [_totalPrice] call life_fnc_numberText, _extra];
	[_formatText, "weppurchase"] spawn life_fnc_handleMessage;

	life_soldVItems = [];
};
