// File: fn_eventWeaponShopFilter.sqf
// Description: Free copy of fn_weaponShopFilter.sqf used by the admin Event Rebel Crate.
// Shows every item as FREE and always purchasable.

// Init
params[
	["_shopType", "", [""]],
	["_controlData", [], [[]]]
];

// Exit checks
if (_shopType isEqualTo "") exitWith {};
if (_controlData isEqualTo []) exitWith {};

// Event params
_controlData params [
	"_control",
	"_selectedIndex"
];

// Exit checks
if (_selectedIndex isEqualTo -1) exitWith {};

// Find display
private _display = findDisplay 39400;
if (isNull _display) exitWith {};

// Controls
private _itemPreview = _display displayCtrl 39403;
private _mainListGroup = _display displayCtrl 39404;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListButton = _mainListGroup controlsGroupCtrl 1001;
private _sideListGroup = _display displayCtrl 39405;
private _sideItemList = _sideListGroup controlsGroupCtrl 1000;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;

// Items excluded from this free event shop, per shop type
private _excludedItems = switch (_shopType) do {
	case "rebelwep": {["HandGrenade", "launch_RPG7_F", "RPG7_F"]};
	default {[]};
};

// life_fnc_weaponShopCfg checks these licenses and returns nothing at all if missing -
// this event shop is free/license-free, so bypass them just for this lookup.
private _oldLicenses = [license_civ_rebel, license_civ_bounty, license_civ_union, license_civ_gun];
license_civ_rebel = true; license_civ_bounty = true; license_civ_union = true; license_civ_gun = true;

// Init
private _filterType = _control lbData _selectedIndex;
private _allItems = ([_shopType] call life_fnc_weaponShopCfg) select 1;

license_civ_rebel = _oldLicenses select 0;
license_civ_bounty = _oldLicenses select 1;
license_civ_union = _oldLicenses select 2;
license_civ_gun = _oldLicenses select 3;
private _listItems = (_allItems select {(toLower _filterType) isEqualTo (toLower (([_x select 0] call BIS_fnc_itemType) select 0))}) select {!((_x select 0) in _excludedItems)};

// Reset
_mainItemList ctrlSetFade 1.00;
_mainItemList ctrlCommit 0.00;
{_x lbSetCurSel -1} forEach [_mainItemList, _sideItemList];
{lbClear _x} forEach [_mainItemList, _sideItemList];

// Disable purchase buttons
{_x ctrlEnable false} forEach [_mainItemListButton, _sideItemListButton];

{

	// Init
	_x params [
		["_class", ""],
		["_name", ""],
		["_basePrice", 0]
	];

	// Error check
	if !(_class isEqualTo "") then {

		// Init item details
		([_class] call life_fnc_fetchCfgDetails) params [
			"_class",
			"_displayName",
			"_picture"
		];

		// Init
		_displayName = if !(_name isEqualTo "") then {_name} else {_displayName};
		if (_displayName isEqualTo "") exitWith {};

		// Populate item list - always FREE, always purchasable
		private _rowIndex = _mainItemList lnbAddRow [_displayName, "FREE"];
		_mainItemList lnbSetPicture [[_rowIndex, 0], _picture];
		_mainItemList lnbSetValue [[_rowIndex, 1], 0];
		_mainItemList lnbSetData [[_rowIndex, 0], _class];
		_mainItemList lnbSetData [[_rowIndex, 1], str _basePrice];

		for "_columnIndex" from 0 to 1 do {_mainItemList lnbSetColor [[_rowIndex, _columnIndex], [1,1,1,1]]};
	};
} forEach _listItems;

{

	// Init
	private _itemListGroup = _x;
	private _itemList = _itemListGroup controlsGroupCtrl 1000;

	// Toggle header buttons
	private _headerButtons = (allControls (ctrlParent _itemListGroup)) select {((ctrlClassName _x) isEqualTo "Life_RscListNBoxHeaderButton") && ((ctrlParentControlsGroup _x) isEqualTo _itemListGroup)};
	{_x ctrlEnable ((lbSize _itemList) >= 1)} forEach _headerButtons;
} forEach [_mainListGroup, _sideListGroup];

// Focus and sort
ctrlSetFocus _mainItemList;
[_mainItemList, 0, false, false] call life_fnc_listNBoxSort;
_mainItemList ctrlSetFade 0.00;
_mainItemList ctrlCommit 0.00;
