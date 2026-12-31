// File: fn_wacClient.sqf
// Author: WitZ
// Description: Handle hack detections coming from the client.
// Usage: [player, [log id, "some", "random", 4757, "paramssss"]] remoteExec ["TON_fnc_wacClient", 2];

params [
	["_playerObject", objNull, [objNull]],
	["_logArray", [], [[]]]
];

if (isNull _playerObject) exitWith {};

if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

[_playerObject, _logArray] call TON_fnc_wacServer;