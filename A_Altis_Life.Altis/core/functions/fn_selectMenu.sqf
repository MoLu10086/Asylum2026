// File: fn_selectMenu.sqf
// Description: Makes the user pick an entry from a dropdown, the dropdown version of life_fnc_inputMenu. The picked entry lands in life_input_response, "" if cancelled or nothing picked.

// Parameter(s):
// 0 - Message: STRING or STRUCTURED TEXT
// 1 - Title: STRING
// 2 - Entries: ARRAY of [display text, returned value]
// 3 - Submit Button Label: STRING
disableSerialization;

params [
	["_msg", "", [""]],
	["_title", "Select", [""]],
	["_entries", [], [[]]],
	["_submit", "OK", [""]]
];

life_input_response = "";
if (_entries isEqualTo []) exitWith {};

createDialog "life_select_dialog";

waitUntil {!isNull (findDisplay 3660)};

private _display = findDisplay 3660;
private _titleBox = _display displayCtrl 3661;
private _selectBox = _display displayCtrl 3662;
private _submitButton = _display displayCtrl 3663;
private _label = _display displayCtrl 3664;

_label ctrlSetStructuredText (parseText _msg);
_submitButton ctrlSetText _submit;
_titleBox ctrlSetText _title;

lbClear _selectBox;
{
	_x params [["_text", "", [""]], ["_value", "", [""]]];
	private _index = _selectBox lbAdd _text;
	_selectBox lbSetData [_index, _value];
} forEach _entries;

_selectBox lbSetCurSel 0;

waitUntil {isNull (findDisplay 3660)};
