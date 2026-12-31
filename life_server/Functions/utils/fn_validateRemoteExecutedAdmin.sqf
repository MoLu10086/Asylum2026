// File: fn_validateRemoteExecutedAdmin.sqf
// Author: ObiWoki
// Description: Validate if the remote executer is actually an admin or someone trying to do some admin stuff.
// Usage: if ([remoteExecutedOwner] call TON_fnc_validateRemoteExecutedAdmin) exitWith {};
// return: true if not an admin false if admin

params[
    ["_object", objNull, [objNull]],
	["_remoteExecOwner", 0, [0]]
];

private _return = false;

if (_remoteExecOwner isEqualTo 0) exitWith {false}; // not remotely executed

private _players = allPlayers;
private _findPlayer = _players findIf {(owner _x) isEqualTo _remoteExecOwner};

if (_findPlayer != -1) then {
    private _realObject = _players select _findPlayer;
    private _realName = name _realObject;
    private _realUID = getPlayerUID _realObject;

    if !(_realUID in SRV_adminList) then {
        _return = true;
        //["-HACKLOG-", _realObject, _realName, format ["tried to pass another player's object of %1 (%2). File: %3 | remoteExecutedOwner: %4 | owner: %5.", name _object, getPlayerUID _object, _fnc_scriptNameParent, _remoteExecOwner, owner _object]] spawn TON_fnc_logIt;
        [_realObject, [140, name _object, getPlayerUID _object, _fnc_scriptNameParent, _remoteExecOwner]] spawn TON_fnc_wacServer;
    }

} else {
    ["-CHECKOWNER-", _object, name _object, format ["made an invalid request. REO does not match. File: %1 | remoteExecutedOwner: %2 | owner: %3.", _fnc_scriptNameParent, _remoteExecOwner, owner _object]] spawn TON_fnc_logIt;
};

_return;