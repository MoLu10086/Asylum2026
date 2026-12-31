params [
	["_self", false]
];

private _targetUnit = if (_self) then {player} else {
	private _display = findDisplay 12900;
	private _playerList = _display displayCtrl 12901;
	private _selectedIndex = lbCurSel _playerList;
	if (_selectedIndex isEqualTo -1) exitWith {
		["No player selected", "basic"] spawn life_fnc_handleMessage;
		objNull
	};
	missionNamespace getVariable (_playerList lbData _selectedIndex)
};

if (isNil "_targetUnit" || {isNull _targetUnit}) exitWith {};

private _pos = getPosATL _targetUnit;
private _posString = format ["[%1, %2, %3]", round (_pos select 0), round (_pos select 1), round (_pos select 2)];

copyToClipboard _posString;

disableSerialization;
life_input_response = "";
createDialog "life_input_dialog";
waitUntil {!isNull (findDisplay 3650)};

private _inputDisplay = findDisplay 3650;
(_inputDisplay displayCtrl 3651) ctrlSetText "Copy Position";
(_inputDisplay displayCtrl 3654) ctrlSetStructuredText parseText "Press Ctrl+A then Ctrl+C to copy the position below.";

private _inputBox = _inputDisplay displayCtrl 3652;
_inputBox ctrlSetText _posString;
ctrlSetFocus _inputBox;
