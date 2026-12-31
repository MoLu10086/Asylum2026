private _display = findDisplay 12900;
private _playerList = _display displayCtrl 12901;
private _selectedIndex = lbCurSel _playerList;
if (_selectedIndex isEqualTo -1) exitWith {
	["No player selected", "basic"] spawn life_fnc_handleMessage;
};

private _targetUnit = missionNamespace getVariable (_playerList lbData _selectedIndex);
if (isNil "_targetUnit" || {isNull _targetUnit}) exitWith {};

private _playerID = getPlayerUID _targetUnit;

copyToClipboard _playerID;

disableSerialization;
life_input_response = "";
createDialog "life_input_dialog";
waitUntil {!isNull (findDisplay 3650)};

private _inputDisplay = findDisplay 3650;
(_inputDisplay displayCtrl 3651) ctrlSetText "Copy Player ID";
(_inputDisplay displayCtrl 3654) ctrlSetStructuredText parseText "Press Ctrl+A then Ctrl+C to copy the player ID below.";

private _inputBox = _inputDisplay displayCtrl 3652;
_inputBox ctrlSetText _playerID;
ctrlSetFocus _inputBox;
