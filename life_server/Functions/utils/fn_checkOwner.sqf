// File: fn_checkOwner.sqf
// Author: WitZ
// Description: Compare owner of the object to remoteExecutedOwner, to prevent manipulation.
// Usage: if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

params[
	["_object", objNull, [objNull]],
	["_remoteExecOwner", 0, [0]]
];

private _return = false;

if (isNull _object) exitWith {true};
if (_remoteExecOwner isEqualTo 0) exitWith {true};
if ((owner _object) isEqualTo 2) exitWith {false}; // Client disconnected, let it continue
if ((owner _object) isEqualTo 0) exitWith {true};

if ((owner _object) != _remoteExecOwner) then {
	_return = true;

    private _players = allPlayers;
    private _findPlayer = _players findIf {(owner _x) isEqualTo _remoteExecOwner};

    if (_findPlayer != -1) then {
        private _realObject = _players select _findPlayer;
        private _realName = name _realObject;
        private _realUID = getPlayerUID _realObject;

        //["-HACKLOG-", _realObject, _realName, format ["tried to pass another player's object of %1 (%2). File: %3 | remoteExecutedOwner: %4 | owner: %5.", name _object, getPlayerUID _object, _fnc_scriptNameParent, _remoteExecOwner, owner _object]] spawn TON_fnc_logIt;
        [_realObject, [100, name _object, getPlayerUID _object, _fnc_scriptNameParent, _remoteExecOwner, owner _object]] spawn TON_fnc_wacServer;
    } else {
    	["-CHECKOWNER-", _object, name _object, format ["made an invalid request. REO does not match. File: %1 | remoteExecutedOwner: %2 | owner: %3.", _fnc_scriptNameParent, _remoteExecOwner, owner _object]] spawn TON_fnc_logIt;
    };
};

_return;