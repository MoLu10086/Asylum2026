
// File: fn_wantedInfo.sqf
// Author: Tonic & Pizza Man
// Description: Pulls back information about the wanted criminal.

params ["_wantedList", "_selectedIndex"];
disableSerialization;

// Find display
private _display = ctrlParent _wantedList;
if (isNull _display) exitWith {};

// Controls
private _connection = _display displayCtrl 2401;
private _criminalState = _display displayCtrl 2403;
private _bountyPrice = _display displayCtrl 2404;
private _chargesList = _display displayCtrl 2405;
private _removeInput = _display displayCtrl 2406;
private _removeButton = _display displayCtrl 2407;
private _button1 = _display displayCtrl 2408;
private _button2 = _display displayCtrl 2409;
private _button3 = _display displayCtrl 2410;

// Reset controls
lbClear _chargesList;
_chargesList lbSetCurSel -1;
{if (ctrlShown _x) then {_x ctrlEnable false}} forEach [_removeInput, _removeButton];

// Check to exit
if ((lbCurSel _wantedList) isEqualTo -1) exitWith {};

// Find data
private _data = _wantedList lbData (lbCurSel _wantedList);
private _data = parseSimpleArray _data;

// Init
if !(_data isEqualType []) exitWith {_wantedList lbDelete _selectedIndex; _wantedList lbSetCurSel -1;};
if !(_data params [["_name", ""], ["_unitUID", ""], ["_charges", []], ["_bounty", 0]]) exitWith {_wantedList lbDelete _selectedIndex; _wantedList lbSetCurSel -1;};

// Find target
private _players = allPlayers;
private _unit = _players param [_players findIf {(getPlayerUID _x) isEqualTo _unitUID}, objNull];
if (isNull _unit) exitWith {_wantedList lbDelete _selectedIndex;};
if (_charges isEqualTo []) exitWith {_wantedList lbAdd "Failed to display crimes";};

// Create List of already added charges to only display them once..
{
    _x params ["_chargeID", "_chargeAmount"];

    private _chargeName = ["getChargeName", _chargeID] call life_fnc_wantedChargesConfig;
    private _index = _chargesList lbAdd format ["%1 count(s) of %2", _chargeAmount, _chargeName];
    _chargesList lbSetData [_index, _chargeID];
    _chargesList lbSetValue [_index, _chargeAmount];
} forEach _charges;

// Add spacer
private _index = _chargesList lbAdd "";
_chargesList lbSetData [_index, ""];

// Set static text
_bountyPrice ctrlSetText format["Current Bounty Price: $%1", [_bounty] call life_fnc_numberText];
_criminalState ctrlSetText format["Criminal Status: %1", if (_unit getVariable ["ga_arrested", false]) then {"Arrested"} else {"Not Arrested"}];

// Toggle controls
private _isPardon = (ctrlText _button1) isEqualTo (toUpper "Pardon");
private _toggle = !((_unit getVariable ["ga_arrested", false]) && ((call life_adminLevel) <= 2));
if (_isPardon) then {_button1 ctrlEnable _toggle} else {_button1 ctrlEnable true};
if !(life_bounty_list isEqualTo []) then {_button2 ctrlEnable true};
if (((getPlayerUID player) isEqualTo _unitUID) && (call life_adminLevel <= 2)) then {{_x ctrlEnable false} forEach [_button1, _button2]};

// onChargeSelect
private _chargeSelected = {
	params [["_basic", []], ["_unitUID", ""]];
	_basic params [["_control", controlNull], ["_selectedIndex", -1]];
	if (_selectedIndex isEqualTo -1) exitWith {};
	if (isNull _control) exitWith {};

	// Find display
	private _display = ctrlParent _control;
	if (isNull _display) exitWith {};

	// Controls
	private _wantedList = _display displayCtrl 2402;
	private _chargesList = _display displayCtrl 2405;
	private _removeInput = _display displayCtrl 2406;
	private _removeButton = _display displayCtrl 2407;
	private _button1 = _display displayCtrl 2408;

	// Find target
	private _players = allPlayers;
	private _unit = _players param [_players findIf {(getPlayerUID _x) isEqualTo _unitUID}, objNull];
	if (isNull _unit) exitWith {_wantedList lbDelete (lbCurSel _wantedList)};

	// Init data
	private _data = _wantedList lbData (lbCurSel _wantedList);
	private _data = parseSimpleArray _data;

	// Exit if spacer selected
	if ((_selectedIndex + 1) > (count (_data select 2))) exitWith {

		// Toggle remove charges
		_removeInput ctrlSetText "1";
		{if (ctrlShown _x) then {_x ctrlEnable false}} forEach [_removeInput, _removeButton];
	};

	// Find charge count
	private _crimeName = (_chargesList lbData _selectedIndex);
	private _amount = (_chargesList lbValue _selectedIndex);

	// Toggle controls
	private _toggle = !((_unit getVariable ["ga_arrested", false]) && ((call life_adminLevel) <= 2));
	{if (ctrlShown _x) then {_x ctrlEnable _toggle}} forEach [_removeInput, _removeButton];
	if ((ctrlShown _removeInput) && !(_count isEqualTo _amount)) then {_removeInput ctrlSetText "1"};
};

// onChargeDoubleClick
private _chargeDoubleClick = {
	params [["_control", controlNull], ["_selectedIndex", -1]];
	if (_selectedIndex isEqualTo -1) exitWith {};
	if (isNull _control) exitWith {};

	// Find display
	private _display = ctrlParent _control;
	if (isNull _display) exitWith {};

	// Controls
	private _wantedList = _display displayCtrl 2402;
	private _chargesList = _display displayCtrl 2405;
	private _removeInput = _display displayCtrl 2406;

	// Check to exit
	if ((lbCurSel _wantedList) isEqualTo -1) exitWith {};

	// Check control is being used
	if ((ctrlShown _removeInput) && (ctrlEnabled _removeInput)) then {

		// Init data
		private _data = _wantedList lbData (lbCurSel _wantedList);
		if (_data isEqualTo "") exitWith {_removeInput ctrlSetText "1"};
		private _data = parseSimpleArray _data;

		// Find charge count
		private _crimeName = (_chargesList lbData _selectedIndex);
		private _amount = (_chargesList lbValue _selectedIndex);

		// Update text
		_removeInput ctrlSetText format["%1", _amount];
	};
};

// Event handlers
_chargesList ctrlSetEventHandler ["LBSelChanged", format["[_this, '%2'] call %1", _chargeSelected, _unitUID]];
_chargesList ctrlSetEventHandler ["LBDblClick", format["_this call %1", _chargeDoubleClick]];
