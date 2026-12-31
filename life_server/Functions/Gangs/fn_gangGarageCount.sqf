// File: fn_gangGarageCount.sqf
// Author: Mr. Slick
// Description: Returns amount of gang vehicles in gang garage

params [
	["_gangID", 0, [0]],
	["_playerObj", objNull, [objNull]],
	["_playerUID", "", [""]]
];

if (_playerUID isEqualTo "" || _gangID isEqualTo 0 || isNull _playerObj) exitWith {};

// Make sure our player is in said gang
private _playerInGang = (_playerObj in ([_gangID] call life_fnc_getOnlineMembers));
if !(_playerInGang) exitWith {};

private _queryResult = [format ["SELECT COUNT(id) FROM vehicles WHERE gangid='%1' AND alive='1'", _gangID], 2, false] call RDB_fnc_asyncCall;

if (remoteExecutedOwner isEqualTo 0 || isNull _playerObj) exitWith {};
["life_garageCount", _queryResult select 0] remoteExecCall ["life_fnc_netSetVar", remoteExecutedOwner];
