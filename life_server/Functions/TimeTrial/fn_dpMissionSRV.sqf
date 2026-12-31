// File: fn_dpMissionSRV.sqf
// Description: Stores DP mission data into the database

if !(params [
	["_playerObj", objNull, [objNull]],
	["_startLocation", -1, [0]],
	["_deliveryLocation", -1, [0]],
	["_missionType", -1, [0]],
	["_totalTime", -1, [0]],
	["_distance", -1, [0]]
]) exitWith {};

private _insertQuery = format ["INSERT INTO timetrials_dp (playerid, name, start_location, delivery_location, mission_type, total_time, distance, completed_at) VALUES('%1','%2','%3','%4','%5','%6','%7', NOW())",
	getPlayerUID _playerObj,
	name _playerObj,
	_startLocation,
	_deliveryLocation,
	_missionType,
	_totalTime,
	_distance
];

[_insertQuery, 1] call RDB_fnc_asyncCall;
