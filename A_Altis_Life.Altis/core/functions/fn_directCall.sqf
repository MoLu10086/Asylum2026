// File: fn_directCall.sqf
// Adapted from: https://github.com/CBATeam/CBA_A3/blob/master/addons/common/fnc_directCall.sqf
// Description: Executes a piece of code in unscheduled environment.

params [["_ASY_code", {}, [{}]], ["_this", []]];

private "_ASY_return";

isNil {
    _ASY_return = ([_x] apply {call _ASY_code}) select 0;
};

if (!isNil "_ASY_return") then {_ASY_return};
