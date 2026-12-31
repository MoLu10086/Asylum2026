// File: fn_eventWeaponShopSelection.sqf
// Description: Free copy of fn_weaponShopSelection.sqf used by the admin Event Rebel Crate.
// Shows every item as FREE and always purchasable.

// Init
params[
	["_shopType", "", [""]],
	["_controlData", [], [[]]]
];

// Exit checks
if (_shopType isEqualTo "") exitWith {};

// Event params
_controlData params [
	"_control",
	"_selectedIndex"
];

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

// Toggle purchase button - always enabled, everything is FREE
if ((_control isEqualTo _sideItemList) && !(_selectedIndex isEqualTo -1)) then {_sideItemListButton ctrlEnable true};
if ((_control isEqualTo _sideItemList) && (_selectedIndex isEqualTo -1)) exitWith {_sideItemListButton ctrlEnable false};

// Fetch selected item data
private _class = _control lnbData [_selectedIndex, 0];
if (_class isEqualTo "") exitWith {_itemPreview ctrlSetText ""};
([_class] call life_fnc_fetchCfgDetails) params ["_class", "_displayName", "_picture"];

// Items excluded from this free event shop, per shop type
private _excludedItems = switch (_shopType) do {
	case "rebelwep": {["HandGrenade", "launch_RPG7_F", "RPG7_F"]};
	default {[]};
};

// Fetch weapon addons
private _compatibleItems = [];
private _magazines = [_class] call life_fnc_fetchWeaponMagazines;
private _addons = ([_shopType] call life_fnc_weaponAddons) select {!((_x select 0) in _excludedItems)};

// Update item preview
_itemPreview ctrlSetText _picture;
if (_control isEqualTo _sideItemList) exitWith {};

{

	// Init
	private _cfgCompatibleItems = _x >> "compatibleItems";

	// Array type
	if (isArray _cfgCompatibleItems) then {
		{
			if !(_x in _compatibleItems) then {_compatibleItems pushBack (toLower _x)};
		} forEach getArray _cfgCompatibleItems;
	};

	// Class type
	if (isClass _cfgCompatibleItems) then {
		{
			if (((getNumber _x) >= 1) && !((configName _x) in _compatibleItems)) then {_compatibleItems pushBack (toLower (configName _x))};
		} forEach (configProperties [_cfgCompatibleItems, "isNumber _x"]);
	};
} forEach (configProperties [configFile >> "CfgWeapons" >> _class >> "WeaponSlotsInfo", "isClass _x"]);

// Reset list
_sideItemList ctrlSetFade 1.00;
_sideItemList ctrlCommit 0.00;
_sideItemList lbSetCurSel -1;
lbClear _sideItemList;

{

	// Init
	_x params [
		["_class", ""],
		["_name", ""],
		["_basePrice", 0]
	];

	// Error check
	if !(_class isEqualTo "") then {

		// Item is compatible
		if !((_class in _magazines) || (toLower _class in _compatibleItems)) exitWith {};

		// Init item details
		([_class] call life_fnc_fetchCfgDetails) params [
			"_class",
			"_displayName",
			"_picture"
		];

		// Figure display name
		_displayName = if !(_name isEqualTo "") then {_name} else {_displayName};
		if (_displayName isEqualTo "") exitWith {};

		// Populate item list - always FREE, always purchasable
		private _rowIndex = _sideItemList lnbAddRow [_displayName, "FREE"];
		_sideItemList lnbSetPicture [[_rowIndex, 0], _picture];
		_sideItemList lnbSetValue [[_rowIndex, 1], 0];
		_sideItemList lnbSetData [[_rowIndex, 0], _class];
		_sideItemList lnbSetData [[_rowIndex, 1], str _basePrice];

		for "_columnIndex" from 0 to 1 do {_sideItemList lnbSetColor [[_rowIndex, _columnIndex], [1,1,1,1]]};
	};
} forEach _addons;

// Sort list
[_sideItemList, 0, false, false, controlNull, false] call life_fnc_listNBoxSort;
_sideItemList ctrlSetFade 0.00;
_sideItemList ctrlCommit 0.00;

// Toggle header buttons
private _headerButtons = (allControls (ctrlParent _sideListGroup)) select {((ctrlClassName _x) isEqualTo "Life_RscListNBoxHeaderButton") && ((ctrlParentControlsGroup _x) isEqualTo _sideListGroup)};
{_x ctrlEnable ((lbSize _sideItemList) >= 1)} forEach _headerButtons;

// Toggle purchase button - always enabled, everything is FREE
if ((_control isEqualTo _mainItemList) && !(_selectedIndex isEqualTo -1)) then {_mainItemListButton ctrlEnable true};
if ((_control isEqualTo _mainItemList) && (_selectedIndex isEqualTo -1)) then {_mainItemListButton ctrlEnable false};
