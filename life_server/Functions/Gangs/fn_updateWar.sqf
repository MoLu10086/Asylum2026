/*
	File: fn_updateWar.sqf
	Author: Paratus

	Description:
	Add or remove a gang war persistence
*/

params [
	["_gang1",-1,[0]],
	["_gang2",-1,[0]],
	["_new",true,[true]]
];

private _query = "";

if (_new) then {
  _query = format ["INSERT INTO `gangwars` (`gang1`,`gang2`) VALUES ('%1','%2')", _gang2, _gang1];
} else {
  _query = format ["DELETE FROM `gangwars` WHERE (`gang1` = '%1' AND `gang2` = '%2') OR (`gang1` = '%2' AND `gang2` = '%1')", _gang1, _gang2];
};

private _toSend = allPlayers select {side _x isEqualTo civilian && {((_x getVariable ["gang_data", [-1]] select 0) isEqualTo _gang1) || ((_x getVariable ["gang_data", [-1]] select 0) isEqualTo _gang2)}};
if !(_toSend isEqualTo []) then {
  [_gang1, _gang2, _new] remoteExec ["life_fnc_warStatus", _toSend];
};

[_query, 1] call RDB_fnc_asyncCall;
