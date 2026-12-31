// File: fn_fetchPlayerGang

private _result = [format ["SELECT gangid, gangname, `rank` FROM gangmembers WHERE playerid='%1'", _this], 2] call RDB_fnc_asyncCall;
if (_result isEqualTo []) exitWith {missionNamespace setVariable [format ["gang_%1", _this], []]};
private _result2 = [format ["SELECT tag, talents FROM gangs WHERE id='%1'", _result select 0], 2] call RDB_fnc_asyncCall;
private _result3 = [format ["SELECT pos FROM %1 WHERE gangid='%2' AND owned='1'", SRV_houseTable, _result select 0], 2] call RDB_fnc_asyncCall;
// Gang Skins
private _result4 = SRV_gangSkinsMap getOrDefault [_result select 0, [[],[]]];

{_result pushBack _x;} forEach _result2;
if (_result3 isEqualTo []) then {
	_result pushBack [0,0,0];
} else {
	_result pushBack (parseSimpleArray (_result3 select 0));
};

_result pushBack _result4;


missionNamespace setVariable [format ["gang_%1", _this], _result];
