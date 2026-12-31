// File: fn_statArrUpdate.sqf
// Author: Jesse "tkcjesse" & WitZ
// Description: Updates the stats array for the player.
// _this select 0 - index to update
// _this select 1 - value to update by
params [
	["_item", "", [""]],
	["_value", -1, [0]],
	["_statArr", [], [[]]]
];

if !(_statArr isEqualTo []) exitWith {
	{ _x call life_fnc_statArrUpdate } forEach _statArr;
};

if (_item isEqualTo "" || _value isEqualTo -1) exitWith {};

// combo checks
if (_item in ["salema", "ornate", "mackerel", "mullet", "catshark", "tuna"]) then {
	_item = "fishsales";
};

if (_item in ["timber", "timberh", "timberl"]) then {
	_item = "timber";
};

if (_item in ["timber_sold", "timberh_sold", "timberl_sold"]) then {
	_item = "timber_sold";
};

private _statList = ["getList"] call life_fnc_statsConfig;

if !(_item in _statList) exitWith {}; // systemChat format ["[WARNING] not in stat list: STAT: %1 | VAL: %2", _item, _value];
// systemChat format ["[INFORMATION] in stat list: STAT: %1 | VAL: %2", _item, _value];

private _getValue = asyv_tempStats get _item;
if (isNil "_getValue") then {
	asyv_tempStats set [_item, _value];
} else {
	asyv_tempStats set [_item, _getValue + _value];
};
