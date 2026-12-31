// File: fn_eventWeaponShopMenu.sqf
// Description: Free copy of fn_weaponShopMenu.sqf used by the admin Event Rebel Crate.
// No cartel/Arms Dealer cut, no Blood Money toggle, purchases wired to fn_eventWeaponShopBuy (free).

// Init
params [
	"_target",
	"_caller",
	"_actionID",
	["_shopType","",[""]]
];

// Exit checks
if (_shopType isEqualTo "") exitWith {};
if (isNull _target) exitWith { [player, [61, _shopType]] remoteExec ["TON_fnc_wacClient", 2]; };
if (_target isEqualTo _caller) exitWith { [player, [62, _shopType]] remoteExec ["TON_fnc_wacClient", 2]; };
if (player getVariable ["ga_restrained",false]) exitWith {};
if (player getVariable ["ga_surrendered",false]) exitWith {};
if (life_passiveModeJIP) exitWith {["You cannot buy a gun while in passive mode! You can disable it on your phone (Y).", "basic"] spawn life_fnc_handleMessage;};

// Create display
["life_weapon_shop"] call life_fnc_createDialog;
private _asy_display = findDisplay 39400;
if (isNull _asy_display) exitWith {};

// Controls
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

// life_fnc_weaponShopCfg checks these licenses and returns nothing at all if missing -
// this event shop is free/license-free, so bypass them just for these lookups.
private _oldLicenses = [license_civ_rebel, license_civ_bounty, license_civ_union, license_civ_gun];
license_civ_rebel = true; license_civ_bounty = true; license_civ_union = true; license_civ_gun = true;

// Set title text
_title ctrlSetText (format ["Event %1 - FREE", ([_shopType] call life_fnc_weaponShopCfg) select 0]);

// Create list columns
{_x lnbAddColumn 0.70} forEach [_mainItemList, _sideItemList];

{

	// Init
	_x params [["_title", ""], ["_type", ""]];
	private _allItems = ([_shopType] call life_fnc_weaponShopCfg) select 1;
	private _listItems = _allItems select {(toLower _type) isEqualTo (toLower (([_x select 0] call BIS_fnc_itemType) select 0))};

	// List has contents
	if ((count _listItems) >= 1) then {

		// Populate filter list
		private _index = _filterList lbAdd _title;
		_filterList lbSetData [_index, _type];
	};
} forEach [["Weapons", "weapon"], ["Throwables", "magazine"], ["Items", "item"]];

license_civ_rebel = _oldLicenses select 0;
license_civ_bounty = _oldLicenses select 1;
license_civ_union = _oldLicenses select 2;
license_civ_gun = _oldLicenses select 3;

// Check to remove filter list
if ((lbSize _filterList) <= 1) then {

	// Hide filter list
	_filterList ctrlShow false;

	// Init
	private _filterListPosition = ctrlPosition _filterList;
	private _controls = ((allControls _asy_display) select {((ctrlParentControlsGroup _x) isEqualTo _mainListGroup) && !((ctrlIDC _x) in [1000, 1002, 1003])});

	// Update control position
	_mainListGroup ctrlSetPosition [_filterListPosition select 0, _filterListPosition select 1];
	{_x ctrlSetPosition [(ctrlPosition _x) select 0, ((ctrlPosition _x) select 1) + (_filterListPosition select 3) + 0.0055]} forEach _controls;
	{_x ctrlSetPosition [(ctrlPosition _x) select 0, (ctrlPosition _x) select 1, (ctrlPosition _x) select 2, ((ctrlPosition _x) select 3) + (_filterListPosition select 3) + 0.0055]} forEach [_mainItemList, _mainItemListBackground];
	{_x ctrlCommit 0} forEach (allControls _asy_display);
};

// Init list headers
private _headerInfo = [["Name", false], ["Price", true]];

{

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
		_control ctrlSetStructuredText parseText format["<t size='0.8'>%1</t><t align='right' size='0.6'><img image='%2'/></t>", _headerText, "icons\arrows.paa"];
		_control ctrlCommit 0;

		// Add event handler
		_control ctrlAddEventHandler ["ButtonClick", format["[%1, %2, %3, false, _this select 0] call life_fnc_listNBoxSort;", format["((findDisplay 39400) displayCtrl %1) controlsGroupCtrl 1000", ctrlIDC _itemListGroup], _forEachIndex, _sortByValue]];
		if (_forEachIndex isEqualTo 0) then {[_itemList, _forEachIndex, _sortByValue, false, _control] call life_fnc_listNBoxSort};
	} forEach _columnPositions;
} forEach [_mainListGroup, _sideListGroup];

// Disable purchase buttons
{_x ctrlEnable false} forEach [_mainItemListButton, _sideItemListButton];

// Event handlers
_mainItemList ctrlAddEventHandler ["LBSelChanged", format["['%1', _this] call life_fnc_eventWeaponShopSelection;", _shopType]];
_sideItemList ctrlAddEventHandler ["LBSelChanged", format["['%1', _this] call life_fnc_eventWeaponShopSelection;", _shopType]];
_filterList ctrlAddEventHandler ["LBSelChanged", format["['%1', _this] call life_fnc_eventWeaponShopFilter;", _shopType]];
{_x ctrlAddEventHandler ["ButtonClick", format["['%1', _this select 0] spawn life_fnc_eventWeaponShopBuy;", _shopType]]} forEach [_mainItemListButton, _sideItemListButton];
_filterList lbSetCurSel 0;

// Show needed controls
private _allControls = allControls _asy_display;
if ((lbSize _filterList) <= 1) then {_allControls = _allControls - [_filterList]};
{waitUntil {ctrlCommitted _x}; _x ctrlSetFade 0; _x ctrlCommit 0.05} forEach _allControls;
ctrlSetFocus _mainItemList;

waitUntil {isNull (findDisplay 39400)};

[false] call life_fnc_saveGear;

if (life_lastSynced_gear != str(life_gear)) then {
	[3] call life_fnc_ClupdatePartial;
	[6] call life_fnc_ClupdatePartial;
};

if (life_purchasedGear isEqualTo []) exitWith {};

private _gear = "";

{
	_x params ["_item", "_amount", "_tax", "_itemName", "_price"];
	_gear = _gear + format ["%1 - %2<br/>", _amount, _itemName];
} forEach life_purchasedGear;

[format ["<t align='center'>You received for FREE:<br/>%1", _gear], "weppurchase"] spawn life_fnc_handleMessage;

life_purchasedGear = [];
