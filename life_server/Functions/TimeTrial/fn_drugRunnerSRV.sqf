// File: fn_drugRunnerSRV.sqf
// Description: Stores drug runner mission data into the database

if !(params [
	["_playerObj", objNull, [objNull]],
	["_startLocation", -1, [0]],
	["_collectionLocation", -1, [0]],
	["_deliveryLocation", -1, [0]],
	["_timeToCollection", -1, [0]],
	["_timeToDelivery", -1, [0]],
	["_totalTime", -1, [0]]
]) exitWith {};

private _insertQuery = format ["INSERT INTO timetrials_drug (playerid, name, start_location, collection_location, delivery_location, time_to_collection, time_to_delivery, total_time, completed_at) VALUES('%1','%2','%3','%4','%5','%6','%7','%8', NOW())",
	getPlayerUID _playerObj,
	name _playerObj,
	_startLocation,
	_collectionLocation,
	_deliveryLocation,
	_timeToCollection,
	_timeToDelivery,
	_totalTime
];

[_insertQuery, 1] call RDB_fnc_asyncCall;
