// File: fn_mresToArray.sqf
// Author: Tonic";
// Description: Acts as a mres (MySQL Real Escape) for arrays so they can be properly inserted into the database without causing any problems. The return method is 'hacky' but it's effective.

params [
	["_array", "", ["",[]]]
];

if (_array isEqualType []) exitWith {_array};
if (_array isEqualTo "") exitWith {[]};

_array = toString ((toArray _array) apply {[_x, 39] select (_x isEqualTo 96)});

call compile _array;
