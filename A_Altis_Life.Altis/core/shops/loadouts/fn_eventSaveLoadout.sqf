#include "..\..\..\macro.h"
if (scriptAvailable(5)) exitWith {["You spam this action...", "basic"] spawn life_fnc_handleMessage;};
// File: fn_eventSaveLoadout.sqf
// Description: Free copy of fn_saveLoadout.sqf used by the admin Event Rebel Crate.
// Saving a loadout slot has never cost anything - this only exists so the flow stays
// inside the Event Loadout System instead of reopening the real one.

params [
	["_type", "", [""]],
	["_controlData", [], [[]]]
];

// Find display
private _asy_display = findDisplay 39400;
if (isNull _asy_display) exitWith {};

// Controls
private _filterList = _asy_display displayCtrl 39402;
private _mainListGroup = _asy_display displayCtrl 39404;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;
private _sideListGroup = _asy_display displayCtrl 39405;
private _sideItemList = _sideListGroup controlsGroupCtrl 1000;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;
private _deleteButton = _sideListGroup controlsGroupCtrl 1005;
private _saveButton = _sideListGroup controlsGroupCtrl 1004;

{_x ctrlEnable false;} forEach [_deleteButton, _saveButton, _sideItemListButton];

private _indexValZero = (_sideItemList lnbValue [lbCurSel _sideItemList, 0]);
private _indexValOne = (_sideItemList lnbValue [lbCurSel _sideItemList, 1]);

// Confirm Save
private _message = if (_indexValZero isEqualTo -4) then {"Are you sure you want to save your current loadout to an empty slot?"} else {"Are you sure you want to update the selected loadout with your current loadout?"};
private _action = [
	_message,
	"Loadout Save Confirmation",
	"Continue",
	"Cancel"
] call BIS_fnc_guiMessage;
if !(_action) exitWith {};

// Get LoadoutName
["<t align='center'>Enter desired loadout name.</t>", "Loadout Name", "Submit"] call life_fnc_inputMenu;
if (life_input_response isEqualTo "") exitWith {["You failed to enter a name.",""] spawn life_fnc_handleMessage;};
private _loadoutName = life_input_response;
life_input_response = "";

// Check loadout name stuff
if (((_loadoutName find "call ") != -1) || ((_loadoutName find "spawn ") != -1) || ((_loadoutName find "execVM") != -1) || ((_loadoutName find "_fnc_") != -1)) exitWith {["Invalid loadout name. Please try again.", "basic"] spawn life_fnc_handleMessage};
private _length = count (toArray _loadoutName);
private _chrByte = toArray _loadoutName;
private _allowed = toArray ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_ ");
if (_length < 3) exitWith {["The minimum character limit for a loadout name is 3.", "basic"] spawn life_fnc_handleMessage;};
if (_length > 20) exitWith {["The maximum character limit for a loadout name is 20.", "basic"] spawn life_fnc_handleMessage;};
private _badChar = false;
{if (!(_x in _allowed)) exitWith {_badChar = true;};} forEach _chrByte;
if (_badChar) exitWith {["Your loadout name contains unsupported characters!", "basic"] spawn life_fnc_handleMessage;};

// Verify Loadout can be saved
private _loadout = getUnitLoadout player;
private _virtualInv = [_type] call life_fnc_getVirtualInv;
private _loadoutPrice = [_type, _loadout, _virtualInv, true] call life_fnc_getLoadoutPrice;
private _skins = [life_uniformBackpack_skins select 0, life_uniformBackpack_skins select 1];

{ if (isNil "_x") then { _skins set [_forEachIndex, -1]; }; } forEach _skins;

if (_loadoutPrice isEqualTo -1) exitWith {};
// Stop weight issues from occuring
if (life_carryWeight > 90) exitWith {["The maximum virtual weight for a loadout is 90.", "basic"] spawn life_fnc_handleMessage;};

// Empty Slot
if (_indexValZero isEqualTo -4) then {
	private _uniqueID = round(serverTime);
	[[2, getPlayerUID player, _uniqueID, playerSide, _type, _loadoutName, _loadout, _virtualInv, _skins], "TON_fnc_handleLoadouts", 2] call life_fnc_MP;
	life_loadoutHolder set [_indexValOne, [_uniqueID, _type, _loadoutName, _loadout, _virtualInv, _skins]];
	[format ["You have successfully added the %1 loadout!", _loadoutName], "basic"] spawn life_fnc_handleMessage;
};

// Update Slot (overwrite)
if (_indexValZero isEqualTo -3 || (_indexValZero >= 0 && _indexValZero <= 5)) then {
	private _uniqueID = ((life_loadoutHolder select _indexValZero) select 0);
	[[3, getPlayerUID player, _uniqueID, playerSide, _type, _loadoutName, _loadout, _virtualInv, _skins], "TON_fnc_handleLoadouts", 2] call life_fnc_MP;
	life_loadoutHolder set [_indexValZero, [_uniqueID, _type, _loadoutName, _loadout, _virtualInv, _skins]];
	[format ["You have successfully created the %1 loadout!", _loadoutName], "basic"] spawn life_fnc_handleMessage;
};

[["-EVENTLOADOUTSAVE-", player, (profileName), format ["attempted to save loadout %1 at POS: %2 - %3 - %4", _loadoutName, getPosATL player, _loadout, _virtualInv]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

closeDialog 0;
waitUntil {!dialog};
[nil, nil, nil, _type] spawn life_fnc_eventLoadoutMenu;
