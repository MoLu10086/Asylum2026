// File: fn_keyManagement.sqf
// Author: Tonic
// Description: Keeps track of an array locally on the server of a players keys.

params [
	["_player",objNull,[objNull,[],""]],
	["_input",objNull,[objNull,[]]],
	["_mode",0,[0]]
];

private _arr = [];

switch (_mode) do {
	case 0: {
		if (isNull _player) exitWith {};
		_arr = [];
		{
			if (!isNull _x && {!(_x isKindOf "House")}) then {
				_arr pushBack _x;
			};
		} forEach _input;

		_arr = _arr - [objNull];
		missionNamespace setVariable [format ["%1_KEYS_%2", getPlayerUID _player, side _player], _arr];
	};

	case 1: {
		if (isNull _player) exitWith {};
		if (_input isKindOf "House") exitWith {};
		_arr = missionNamespace getVariable [format ["%1_KEYS_%2", getPlayerUID _player, side _player], []];
		_arr pushBack _input;
		_arr = _arr - [objNull];
		missionNamespace setVariable [format ["%1_KEYS_%2", getPlayerUID _player, side _player], _arr];
	};

	case 2: {
		if (isNull _player) exitWith {};
		_arr = missionNamespace getVariable [format ["%1_KEYS_%2", getPlayerUID _player, side _player], []];
		_arr = _arr - [objNull];
		missionNamespace setVariable [format ["%1_KEYS_%2", getPlayerUID _player, side _player], _arr];
	};

	// Remove vehicle keys
	case 3: {
		if (_input isKindOf "House") exitWith {};
		if (_player isEqualType []) then {
			if (_player isEqualTo []) exitWith {};
			{
				_arr = missionNamespace getVariable [format ["%1_KEYS_%2", getPlayerUID _x, side _x], []];
				private _idx = _arr findIf {_x isEqualTo _input};
				if !(_idx isEqualTo -1) then {_arr deleteAt _idx};
				_arr = _arr - [objNull];
				missionNamespace setVariable [format ["%1_KEYS_%2", getPlayerUID _x, side _x], _arr];
			} forEach _player;
		} else {
			if (isNull _player) exitWith {};
			_arr = missionNamespace getVariable [format["%1_KEYS_%2", getPlayerUID _player, side _player], []];
			private _idx = _arr findIf {_x isEqualTo _input};
			if !(_idx isEqualTo -1) then {_arr deleteAt _idx};
			_arr = _arr - [objNull];
			missionNamespace setVariable [format ["%1_KEYS_%2", getPlayerUID _player, side _player], _arr];
		};
	};

	// Persistent Vehicle Loading
	case 4: {
		_arr = missionNamespace getVariable [format ["%1_KEYS_%2", _player, civilian], []];
		_arr pushBack _input;
		_arr = _arr - [objNull];
		missionNamespace setVariable [format ["%1_KEYS_%2", _player, civilian], _arr];
	};
};
