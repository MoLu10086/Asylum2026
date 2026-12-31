// File: fn_domDeleteLoadout.sqf
// Author: Jesse "tkcjesse
params [
	["_type", "", [""]],
	["_controlData", [], [[]]]
];

// Find display
private _asy_display = findDisplay 388000;
if (isNull _asy_display) exitWith {};

// Controls
private _filterList = _asy_display displayCtrl 388002;
private _mainListGroup = _asy_display displayCtrl 388004;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;
private _sideListGroup = _asy_display displayCtrl 388005;
private _sideItemList = _sideListGroup controlsGroupCtrl 1000;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;
private _deleteButton = _sideListGroup controlsGroupCtrl 1005;
private _saveButton = _sideListGroup controlsGroupCtrl 1004;

{_x ctrlEnable false;} forEach [_deleteButton, _saveButton, _sideItemListButton];

private _indexValZero = (_sideItemList lnbValue [lbCurSel _sideItemList, 0]);
private _indexValOne = (_sideItemList lnbValue [lbCurSel _sideItemList, 1]);
private _loadoutName = if (_indexValZero in [-3, -5]) then {((life_domLoadoutHolder select _indexValOne) select 2)} else {((life_domLoadoutHolder select _indexValZero) select 2)};
private _uniqueID = if (_indexValZero in [-3, -5]) then {((life_domLoadoutHolder select _indexValOne) select 0)} else {((life_domLoadoutHolder select _indexValZero) select 0)};

// Confirm Save
private _action = [
	format ["Are you sure you want to delete the loadout named %1?", _loadoutName],
	"Loadout Delete Confirmation",
	"Delete",
	"Cancel"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};
closeDialog 0;

// Delete the loadout
if (_indexValZero in [-3, -5] || (_indexValZero >= 0 && _indexValZero <= 5)) then {
	[[1, getPlayerUID player, _uniqueID, playerSide], "TON_fnc_domHandleLoadouts", 2] call life_fnc_MP;
	if (_indexValZero in [-3, -5]) then {life_domLoadoutHolder set [_indexValOne, []];} else {life_domLoadoutHolder set [_indexValZero, []];};
	[format ["You have successfully deleted the %1 loadout!", _loadoutName], "basic"] spawn life_fnc_handleMessage;
};

[["-DOMLOADOUTDEL-", player, (profileName), format ["attempted to delete loadout %1 at POS: %2", _uniqueID, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

waitUntil {!dialog};
[nil, nil, nil, _type] spawn life_fnc_domLoadoutMenu;
