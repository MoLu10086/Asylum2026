// File: fn_addGangHouse

params [
	["_playerObj", objNull, [objNull]],
	["_building", objNull, [objNull]],
	["_gangID", -1, [0]]
];

if (isNull _building || _gangID isEqualTo -1 || isNull _playerObj) exitWith {};

_building setVariable ["ga_house_gang", _gangID, true];

private _query = format ["UPDATE %1 SET gangid='%2' WHERE id='%3' AND pid='%4'", SRV_houseTable, _gangID, _building getVariable ["ga_houseID", -1], getPlayerUID _playerObj];
[_query, 1] call RDB_fnc_asyncCall;

["This building is now your gang building.", "basic"] remoteExec ["life_fnc_handleMessage", _playerObj];
