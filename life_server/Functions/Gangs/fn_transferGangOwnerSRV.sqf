// File: transferGangOwnerSRV.sqf

params [
    ["_currentOwnerPID", "", [""]],
    ["_newOwnerPID", "", [""]]
];

if (_currentOwnerPID isEqualTo "" || _newOwnerPID isEqualTo "") exitWith {};

private _firstQuery = format ["UPDATE gangmembers SET `rank`=2 WHERE playerid='%1'", _currentOwnerPID];
private _secondQuery = format ["UPDATE gangmembers SET `rank`=1 WHERE playerid='%1'", _newOwnerPID];

[_firstQuery, 1] call RDB_fnc_asyncCall;
[_secondQuery, 1] call RDB_fnc_asyncCall;
