// File: fn_loadoutPreview
// Author: Jesse "tkcjesse"

params[["_controlData", [], [[]]]];

// Event params
_controlData params [
	"_control",
	"_selectedIndex"
];

// Find display
private _asy_display = findDisplay 39400;
if (isNull _asy_display) exitWith {};

// Controls
private _itemPreview = _asy_display displayCtrl 39403;

// Fetch selected item data
private _class = _control lnbData [_selectedIndex, 0];
if (_class isEqualTo "") exitWith {_itemPreview ctrlSetText ""};
private _picture = if (_class in ([2] call life_fnc_virtItemCfg)) then {["getIcon", _class] call life_fnc_virtItemCfg} else {(([_class] call life_fnc_fetchCfgDetails) param [2, ""])};

// Update item preview
_itemPreview ctrlSetText _picture;