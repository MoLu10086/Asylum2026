#include "..\..\macro.h"
if (scriptAvailable(8)) exitWith {["You can only attempt to open the Asylum Exchange every 8 seconds!", "basic"] spawn life_fnc_handleMessage;};
//  File: fn_exchangeMenu.sqf
//  Author: Mr.Slick
//	Description: Opens exchange menu, populates various things, and sets up buttons

params ["_target", "_caller", "_actionID"];

if (!alive player || life_action_in_use) exitWith {};
if !(SRV_exchangeIsReady) exitWith {["The Asylum Exchange is still being initialized, wait a moment!", "basic"]};

// Fetch their asylum exchange self owned listing counts
if (life_exchangePlayerOwnedListings isEqualTo [] || life_exchangeAllListings isEqualTo [] || !(life_exchangeRequested)) then {
	life_exchangeRequested = false;
	[[5, [0, getPlayerUID player, player]], "TON_fnc_exchangeSystemSRV", 2] call life_fnc_MP;
	waitUntil {uiSleep 0.1; life_exchangeRequested};
};
life_exchangeRequested = false;

// Fetch their exchange storage for self owned listing counts
if (life_exchangeStorageMaxListings isEqualTo [0, 0] || !(life_exchangeStorageRequested)) then {
	life_exchangeStorageRequested = false;
	[[7, [1, getPlayerUID player, player]], "TON_fnc_exchangeSystemSRV", 2] call life_fnc_MP;
	waitUntil {uiSleep 0.1; life_exchangeStorageRequested};
};
life_exchangeStorageRequested = false;

while { dialog } do { closeDialog 0 };

disableSerialization;
["exchangeMenu"] call life_fnc_createDialog;

private _asy_display = findDisplay 875000;
private _menuTitle = _asy_display displayCtrl 875002;

private _mainFilterList = _asy_display displayCtrl 875003;
private _leftFilterList = _asy_display displayCtrl 875004;

private _mainListGroup = _asy_display displayCtrl 875005;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;

private _leftListGroup = _asy_display displayCtrl 875006;
private _leftItemList = _leftListGroup controlsGroupCtrl 1000;
private _leftItemListBackground = _mainListGroup controlsGroupCtrl 1003;

private _rightListGroup = _asy_display displayCtrl 875007;
private _rightItemList = _rightListGroup controlsGroupCtrl 1000; // Textbox not a Listbox

private _retractListingButton = _mainListGroup controlsGroupCtrl 1001;
private _purchaseListingButton = _rightListGroup controlsGroupCtrl 1001;
private _checkAvailButton = _leftListGroup controlsGroupCtrl 1001;

_mainFilterList lbSetCurSel 0;
_leftFilterList lbSetCurSel 0;

_menuTitle ctrlSetText (format ["Asylum Grand Exchange", profileName, (getPlayerUID player)]);

// Create filter lists
{
  _x params ["_title"];

  if !(_title in ["My Listings", "All Listings"]) then {
    private _index = _leftFilterList lbAdd _title;
    _leftFilterList lbSetData [_index, _title];
  } else {
    private _index = _mainFilterList lbAdd _title;
    _mainFilterList lbSetData [_index, _title];
  };
} forEach ["Virtual Items", "Weapons", "Vehicles", "Ammo", "Attachments", "Headgear", "Glasses", "Vests", "Uniforms", "Backpacks", "My Listings", "All Listings"];

{ _x lnbAddColumn 0.70 } forEach [_mainItemList, _leftItemList];

if ((lbSize _mainFilterList) <= 1) then {
  _mainFilterList ctrlShow false;
  private _mainFilterListPosition = ctrlPosition _mainFilterList;
  private _controls = ((allControls _asy_display) select { ((ctrlParentControlsGroup _x) isEqualTo _mainListGroup) && !((ctrlIDC _x) in [1000, 1002, 1003]) });
  _mainListGroup ctrlSetPosition [_mainFilterListPosition select 0, _mainFilterListPosition select 1];

  { _x ctrlSetPosition[(ctrlPosition _x) select 0, ((ctrlPosition _x) select 1) + (_mainFilterListPosition select 3) + 0.0055] } forEach _controls;
  { _x ctrlSetPosition[(ctrlPosition _x) select 0, (ctrlPosition _x) select 1, (ctrlPosition _x) select 2, ((ctrlPosition _x) select 3) + (_mainFilterListPosition select 3) + 0.0055] } forEach [_mainItemList, _mainItemListBackground];
  { _x ctrlCommit 0 } forEach (allControls _asy_display);
};

if ((lbSize _leftFilterList) <= 1) then {
  _leftFilterList ctrlShow false;
  private _leftFilterListPosition = ctrlPosition _leftFilterList;
  private _controls = ((allControls _asy_display) select { ((ctrlParentControlsGroup _x) isEqualTo _leftListGroup) && !((ctrlIDC _x) in [1000, 1002, 1003]) });
  _leftListGroup ctrlSetPosition [_leftFilterListPosition select 0, _leftFilterListPosition select 1];

  { _x ctrlSetPosition [(ctrlPosition _x) select 0, ((ctrlPosition _x) select 1) + (_leftFilterListPosition select 3) + 0.0055] } forEach _controls;
  { _x ctrlSetPosition [(ctrlPosition _x) select 0, (ctrlPosition _x) select 1, (ctrlPosition _x) select 2, ((ctrlPosition _x) select 3) + (_leftFilterListPosition select 3) + 0.0055] } forEach [_leftItemList, _leftItemListBackground];
  { _x ctrlCommit 0 } forEach (allControls _asy_display);
};

// Left List Box
{
  _x params ["_itemListGroup", "_itemListName"];
  private _headerInfo = if (_itemListName isEqualTo "Resources") then { [["Resource", false], ["Type", false]] } else { [["Listing Information", false], ["Price", true]] };
  private _idx = _forEachIndex;
  private _itemList = _itemListGroup controlsGroupCtrl 1000;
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

    _control ctrlAddEventHandler ["ButtonClick", format ["[%1, %2, %3, false, _this select 0] call life_fnc_listNBoxSort;", format ["((findDisplay 875000) displayCtrl %1) controlsGroupCtrl 1000", ctrlIDC _itemListGroup], _forEachIndex, _sortByValue]];
    if (_forEachIndex isEqualTo 0) then { [_itemList, _forEachIndex, _sortByValue, false, _control] call life_fnc_listNBoxSort };
  } forEach _columnPositions;

} forEach [[_mainListGroup, "Listings"], [_leftListGroup, "Resources"]];

// Disable every button until EVH is fired
{ _x ctrlEnable false; } forEach [_purchaseListingButton, _checkAvailButton, _retractListingButton];

_mainFilterList ctrlAddEventHandler ["LBSelChanged", format ["['%1', _this] call life_fnc_exchangeMenuFilter;", "listingFilter"]]; // Populate _mainFilterList
_leftFilterList ctrlAddEventHandler ["LBSelChanged", format ["['%1', _this] call life_fnc_exchangeMenuFilter;", "resourcesFilter"]]; // Populate _leftFilterList

_mainItemList ctrlAddEventHandler ["LBSelChanged", format ["['%1', _this] call life_fnc_exchangeMenuSelection;", "selectedListing"]]; // When player selects an index in _mainItemList
_leftItemList ctrlAddEventHandler ["LBSelChanged", format ["['%1', _this] call life_fnc_exchangeMenuSelection;", "selectedResource"]]; // When player selects an index in _leftItemList

_retractListingButton ctrlAddEventHandler ["ButtonClick", format ["['%1', _this select 0] spawn life_fnc_exchangeMenuManage;", "removeListing"]]; // Remove a self-player owned listing
_purchaseListingButton ctrlAddEventHandler ["ButtonClick", format ["['%1', _this select 0] spawn life_fnc_exchangeMenuManage;", "purchaseListing"]]; // Purchase selected listing
_checkAvailButton ctrlAddEventHandler ["ButtonClick", format ["['%1', _this select 0] spawn life_fnc_exchangeMenuManage;", "checkListing"]]; // Check all listings for that specific resource and populate _mainFilterList with those listings

_mainFilterList lbSetCurSel 2;
_leftFilterList lbSetCurSel 0;

private _allControls = allControls _asy_display;
if ((lbSize _mainFilterList) <= 1) then { _allControls = _allControls - [_mainFilterList] };
if ((lbSize _leftFilterList) <= 1) then { _allControls = _allControls - [_leftFilterList] };

{
  waitUntil { ctrlCommitted _x };
  _x ctrlSetFade 0;
  _x ctrlCommit 0.05
} forEach _allControls;

// Refresh after 2 minutes has passed
private _refreshTime = time + 180;

if (life_exchangeAllListings isEqualTo []) then {
	["It appears there are no listings on the Asylum Exchange", "basic"] spawn life_fnc_handleMessage;
} else {
	[format ["The top %1 cheapest listing(s) of each item type on the entire Asylum Exchange have been fetched. Check availability of other items to search for listings for that specific item.", count life_exchangeAllListings], "basic"] spawn life_fnc_handleMessage;
};


waitUntil {uiSleep 0.1; isNull _asy_display || time > _refreshTime };

life_exchangeRequested = false;
life_exchangePlayerOwnedListings = [];
life_exchangeAllListings = [];
life_exchangeStorageMaxListings = [0, 0];

if (time > _refreshTime) exitWith {
	["Refreshing the Asylum Exchange...", "basic"] spawn life_fnc_handleMessage;
	[_this] spawn life_fnc_exchangeMenu;
};
