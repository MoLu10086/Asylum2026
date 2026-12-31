//fn_warningSystem.sqf
//Handles the serverside of the warning System
//Fitz
params ["_admin", "_player", "_severity", "_violation"];

// Get the player's unique ID.
private _playerID = getPlayerUID _player;
private _severityToAdd = _severity;
private _updatedSeverity = 0;

private _warningData = missionNamespace getVariable ["warningData", []];

private _playerIndex = -1;
{
    if ((_x select 0) isEqualTo _playerID) then {
        _playerIndex = _forEachIndex;
    };
} forEach _warningData;

if (_playerIndex == -1) then {
    _warningData pushBack [_playerID, [[_violation, _severityToAdd]]];
} else {
    private _entry = _warningData select _playerIndex;
    private _violationArray = _entry select 1;

    private _violationIndex = -1;
    {
        if ((_x select 0) isEqualTo _violation) then {
            _violationIndex = _forEachIndex;
        };
    } forEach _violationArray;

    if (_violationIndex == -1) then {
        _violationArray pushBack [_violation, _severityToAdd];
    } else {
        private _existingEntry = _violationArray select _violationIndex;
        private _currentSeverity = _existingEntry select 1;



         _updatedSeverity = _currentSeverity + _severityToAdd;
        _violationArray set [_violationIndex, [_violation, _updatedSeverity]];

    };

    _warningData set [_playerIndex, [_playerID, _violationArray]];
};

missionNamespace setVariable ["warningData", _warningData];

// Finally, display the warning on screen

if (_updatedSeverity >= 3) then {
	[1, _admin, _player, _severity, _violation] remoteExec ["life_fnc_warnMe", _player];
} else {

[0,name _admin, _player, _severity, _violation] remoteExec ["life_fnc_warnMe", _player];
};