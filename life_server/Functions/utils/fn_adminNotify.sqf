// File: fn_adminNotify.sqf
// Author: WitZ
// Description: Notify admins about hacks.
// Usage:
//			Clientside: [[player, "reason"], "TON_fnc_adminNotify", 2] spawn life_fnc_MP;
//			Serverside: [_playerObject, "reason"] spawn TON_fnc_adminNotify;
params [
	["_playerObject", objNull, [objNull]],
	["_log", "", [""]]
];

if (isNull _playerObject) exitWith {};

//if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _playerName = name _playerObject;
private _playerUID = getPlayerUID _playerObject;

private _onlineAdmins = allPlayers select {(getPlayerUID _x) in SRV_adminList};

if (_onlineAdmins isEqualTo []) exitWith {};

[_playerName, _playerUID, _log] remoteExec ["life_fnc_notifyAdmins", _onlineAdmins];