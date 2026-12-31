// File: fn_checkWhiteSpace.sqf
// Author: WitZ
// Description: Returns true if a text start/ends with a space or double spaces.
params [
	["_string", "", [""]]
];

if (_string isEqualTo "") exitWith {true};

private _stringArray = toArray _string;

if ((_stringArray select 0) isEqualTo 32 || (_stringArray select ((count _stringArray) - 1)) isEqualTo 32) exitWith {true};
if (_string find "  " > -1) exitWith {true};

false;