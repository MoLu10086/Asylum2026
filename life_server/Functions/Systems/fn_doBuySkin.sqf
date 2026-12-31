/*
	File: fn_doBuySkin.sqf
	Author: Mitch
	Description:
	Player has bought a skin
*/

params [
	["_unit",objNull,[objNull]],
	["_ID",0,[0]],
	["_PID","",[""]]
];

if (isNull _unit || (_ID < 1500 || _ID >= 1600)) exitWith { diag_log format ["[doBuySkin] BAD SKIN RANGE"] };

private _query = format ["SELECT `lootrewards` FROM `players` WHERE playerid='%1'", _PID];
private _ret = [_query, 2, false] call RDB_fnc_asyncCall;
if (_ret isEqualTo []) exitWith { diag_log format ["[doBuySkin] No global player for ID %1", _PID] };

private _owned = [_ret select 0] call RDB_fnc_mresToArray;
if (_owned isEqualType "") then {_owned = parseSimpleArray _owned};

// Update the database accordingly
_reward = _ID;
_owned pushBack _reward;
_query = format ["UPDATE `players` SET `lootrewards`='%2' WHERE playerid='%1'", _PID, _owned];
_ret = [_query,1] call RDB_fnc_asyncCall;

["-VEHICLESKINUNLOCKED-", _unit, name _unit, format ["%1 unlocked skin %2.", name _unit, _reward]] spawn TON_fnc_logIt;