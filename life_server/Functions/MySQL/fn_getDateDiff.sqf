// File: fn_getDateDiff.sqf
// Author: Jesse
// Description: Does MYSQL Datediff compared against now to determine distance to date.
// DATE FORMAT PASSED MUST BE: YYYY-MM-DD

params [
	["_date","",[""]]
];

if (_date isEqualTo "") exitWith {};

private _query = format ["SELECT DATEDIFF('%1',NOW())", _date];

([_query, 2] call RDB_fnc_asyncCall) select 0;
