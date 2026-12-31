// Author: Pizza Man
// File: fn_dropCharge.sqf
// Description: Remove specified charge from the unit

params [
	["_removeButton", controlNull, [controlNull]]
];
disableSerialization;

// Error checks
if ((player getVariable ["ga_surrendered",false]) || (player getVariable ["ga_downed",false]) || (player getVariable ["ga_restrained",false])) exitWith {["How could you possibly remove a charge right now?", "basic"] spawn life_fnc_handleMessage;};

// Info went bad
private _asy_menuReset = {closeDialog 0; [true] call life_fnc_wantedMenu;};

// Find display
private _display = ctrlParent _removeButton;
if (isNull _display) exitWith {[] call _asy_menuReset};

// Controls
private _wantedList = _display displayCtrl 2402;
private _bountyPrice = _display displayCtrl 2404;
private _chargesList = _display displayCtrl 2405;
private _removeInput = _display displayCtrl 2406;
private _button1 = _display displayCtrl 2408;
private _button2 = _display displayCtrl 2409;
private _button3 = _display displayCtrl 2410;

// Prevent errors
{if (ctrlShown _x) then {_x ctrlEnable false}} forEach [_button1, _button2, _button3, _removeInput, _removeButton];

// Find wanted data
private _wantedSelected = lbCurSel _wantedList;
if (_wantedSelected isEqualTo -1) exitWith {[] call _asy_menuReset};
private _wantedData = _wantedList lbData _wantedSelected;
private _wantedData = parseSimpleArray _wantedData;

// Init wanted data
if !(_wantedData isEqualType []) exitWith {[] call _asy_menuReset};
if !(_wantedData params ["_name", "_unitUID", "_charges", "_bounty"]) exitWith {[] call _asy_menuReset;};

// Check if player is trying to pardon himself
if (((getPlayerUID player) isEqualTo _unitUID) && ((call life_adminLevel) <= 2)) exitWith {["You cannot remove your own charges. Corruption only goes so far!", "basic"] spawn life_fnc_handleMessage;};

// Find charge selected data
private _chargeSelected = lbCurSel _chargesList;
if (_chargeSelected isEqualTo -1) exitWith {[] call _asy_menuReset};
private _currentChargeID = _chargesList lbData _chargeSelected;
private _currentChargeCount = _chargesList lbValue _chargeSelected;
private _currentChargeTitle = ["getChargeName", _currentChargeID] call life_fnc_wantedChargesConfig;

// Find charge count
private _amount = round(parseNumber (ctrlText _removeInput));
if (_amount isEqualTo 0) exitWith {[] call _asy_menuReset};

// Max charge amount to remove
private _amount = if ((_currentChargeCount - _amount) < 0) then {_currentChargeCount} else {_amount};

// Find unit object
private _unit = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _unitUID}, objNull];

// Figure name of unit
private _unitName = if (isNull _unit) then {_name} else {name _unit};

// Remove charge from server & target
[[_unitUID, _name, _currentChargeID, _amount], "TON_fnc_wantedRemoveCharge", 2] call life_fnc_MP;

// Log
[["-DROPCHARGE-", player, (profileName), format ["removed %1 count(s) of %2 from %3 (%4).", _amount, _currentChargeTitle, _unitName, _unitUID]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;