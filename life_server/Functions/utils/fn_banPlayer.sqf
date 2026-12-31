/*
 * fn_banPlayer.sqf
 * BattleMetrics ban function - server-side addon version
 *
 * Usage: [_playerName, _playerUID, _log] call Asylum_fnc_banPlayer;
 *
 * _playerName: STRING - player's in-game name
 * _playerUID: STRING - player's Steam ID (numeric, e.g., "76561198123456789")
 * _log: STRING - reason/log data to attach as ban note
 *
 * Note: This is fire-and-forget. Ban result is logged locally in logs/ folder.
 */

params ["_playerName", "_playerUID", "_log"];

if (_playerName isEqualType "" && _playerUID isEqualType "" && _log isEqualType "") then {
    private _jsonInput = format ["{""steamId"":""%1"",""playerName"":""%2"",""logData"":""%3""}",
        _playerUID,
        _playerName,
        _log
    ];

    // Call the extension (fire and forget)
    "arma3banext" callExtension _jsonInput;

    // Log locally
    format ["-AUTOBAN- Banned player %1 (Steam ID: %2) - Reason: %3", _playerName, _playerUID, _log] call A3Log;
} else {
    format ["-AUTOBAN- Attempt to ban failed: %1 (Steam ID: %2) - Reason: %3", _playerName, _playerUID, _log] call A3Log;
};
