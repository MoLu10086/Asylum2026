// 	File: fn_achievementSel.sqf

params ["_control", "_selectedIndex"];
disableSerialization;

// Find display
private _display = findDisplay 91000;
if (isNull _display) exitWith {};

// Controls
private _list = _display displayCtrl 91001;
private _infoText = _display displayCtrl 91002;
private _titleButton = _display displayCtrl 91003;

// Find index (not same as _selectedIndex)
private _index = _list lbValue _selectedIndex;

// Check if removing title
if (_index isEqualTo -1) exitWith {
	// Update text and button
	_titleButton ctrlEnable (!isNil {player getVariable "ga_title"});
	private _rmvText = if (isNil {player getVariable "ga_title"}) then {"<t size='0.25'>&#160;</t><br/><t align='center' size='0.65'>You currently do not have a title set</t>"} else {"<t size='0.25'>&#160;</t><br/><t align='center' size='0.65'>Remove your current title</t>"};
	_infoText ctrlSetStructuredText parseText _rmvText;
};

// Find achievement
private _allTitles = [1] call life_fnc_titleCfg;
private _title = _allTitles select _index;

// Init
_title params ["_id", "_name", "_sides", "_description", "_showDescription", "_unlocked"];

// Toggle button
_titleButton ctrlEnable (!(_name isEqualTo "") && _unlocked && !(((player getVariable ["ga_title", ["", "#B6B6B6"]]) param [0, ""]) isEqualTo _name));

_description = if !(_unlocked || _showDescription) then {"Unlock Requirements Hidden"} else {_description};

// Update info text
private _text = parseText format ["<t size='0.25'>&#160;</t><br/><t align='center' size='0.65'>%1</t>", _description];
_infoText ctrlSetStructuredText _text;
