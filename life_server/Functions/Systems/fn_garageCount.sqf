// File: fn_garageCount.sqf
// Author: Jesse "tkcjesse"

params [
	["_uid","",[""]],
	["_side",sideUnknown,[civilian]],
	["_pObj",objNull,[objNull]]
];

if (_uid isEqualTo "" || _side isEqualTo sideUnknown || isNull _pObj) exitWith {};

private _side = switch (_side) do {
	case civilian: {"civ"};
	case west: {"cop"};
	case independent: {"med"};
};

private _queryResult = [format ["SELECT COUNT(id) FROM vehicles WHERE pid='%1' AND alive='1' AND side='%2' AND gangid=0", _uid, _side], 2, false] call RDB_fnc_asyncCall;

if (remoteExecutedOwner isEqualTo 0 || isNull _pObj) exitWith {};
["life_garageCount", _queryResult select 0] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
