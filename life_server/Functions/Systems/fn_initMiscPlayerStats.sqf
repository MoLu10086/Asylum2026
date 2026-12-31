// File: fn_initMiscPlayerStats.sqf
// Author: Mr. Slick
// Desc: More stats (add more if you want)

params [
	["_playerUID", "", [""]],
	["_playerObj", objNull, [objNull]]
];

if (_playerUID isEqualTo "" || isNull _playerObj) exitWith {};

private _statLine = "dominationkills, dominationdeaths, dominationcaptures, dominationwon, srtdominationkills, srtdominationdeaths, srtdominationuncaps";
A_stats_dominationStats = [0, 0, 0, 0];
A_stats_dominationStatsSRT =  [0, 0, 0];

// Grab domination stats
private _statQuery = [format ["SELECT %1 FROM stats WHERE playerid=%2", _statLine, _playerUID], 2] call RDB_fnc_asyncCall;

A_stats_dominationStats = +[_statQuery param [0, 0], _statQuery param [1, 0], _statQuery param [2, 0], _statQuery param [3, 0]];
A_stats_dominationStatsSRT = +[_statQuery param [4, 0], _statQuery param [5, 0], _statQuery param [6, 0]];

{(owner _playerObj) publicVariableClient _x} forEach ["A_stats_dominationStats", "A_stats_dominationStatsSRT"];
