//	File: fn_getStatsArr
//	Author: Jesse "tkcjesse"
params [
	["_playerObject", objNull, [objNull]]
];

if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _uid = getPlayerUID _playerObject;
if (_uid isEqualTo "") exitWith {};


private _statList = ["getList"] call life_fnc_statsConfig;
private _columns = _statList joinString ", ";
private _qResult = [format ["SELECT %1 FROM stats WHERE playerid = '%2'", _columns, _uid], 2] call RDB_fnc_asyncCall;
//private _qResult = [format ["CALL fetchStats(%1)", _uid], 2] call RDB_fnc_asyncCall;

private _hashMap = createHashMap;

{ _hashMap set [(_statList select _forEachIndex), _x]; } forEach _qResult;

if !(remoteExecutedOwner isEqualTo 0) then {
	["asyv_statTotals", _hashMap] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
};


