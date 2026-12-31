// File: srvCycAdjust.sqf

params [
	["_mode","",[""]],
	["_value",-1,[0]]
];

if (_mode isEqualTo "" || _value < 0) exitWith {};
if ((call life_adminLevel) <= 2) exitWith {["Insufficient Permissions", "basic"] spawn life_fnc_handleMessage;};

disableSerialization;

private _typeNames = ["SOFT","HARD","UPDATE"];

switch (_mode) do {
	// Set the type of restart that the time buttons will trigger
	case "type": {
		if !(_value in [0,1,2]) exitWith {};
		life_srvCycType = _value;

		private _display = findDisplay 12900;
		if (isNull _display) exitWith {};

		{
			(_display displayCtrl _x) ctrlSetText ([_typeNames select _forEachIndex, format ["> %1 <", _typeNames select _forEachIndex]] select (_forEachIndex isEqualTo _value));
		} forEach [12930, 12931, 12932];

		(_display displayCtrl 12938) ctrlSetText format ["SELECTED: %1", _typeNames select _value];
	};

	// Adjust the restart timer using the currently selected restart type
	case "time": {
		if (_value <= 0) exitWith {};
		private _type = missionNamespace getVariable ["life_srvCycType", 0];

		private _action = [
			format ["You are about to set a %1 RESTART in %2 minute(s). Are you sure?", _typeNames select _type, _value],
			"Server Restart Adjustment",
			"Confirm",
			"Cancel"
		] call BIS_fnc_guiMessage;

		if (_action) then {
			[[_type, _value, player, getPlayerUID player],"TON_fnc_changeServCycle", 2] spawn life_fnc_MP;
		} else {
			["Server restart adjustment canceled.", "basic"] spawn life_fnc_handleMessage;
		};
	};
};
