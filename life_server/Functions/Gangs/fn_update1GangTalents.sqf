// File: fn_update1GangTalents.sqf
// Author: Jesse "tkcjesse"

params [
	["_talents",[],[[]]],
	["_gangID",-1,[0]]
];

if (_talents isEqualTo [] || _gangID isEqualTo -1) exitWith {};

private _query = format ["UPDATE gangs SET talents='%1' WHERE id='%2'", _talents, _gangID];
[_query, 1] call RDB_fnc_asyncCall;
