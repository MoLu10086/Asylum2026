// File: fn_wacServer.sqf
// Author: WitZ
// Description: Handle hack detections coming from serverside. A copy of wacClient but without owner check and not whitelisted for RE.
params [
	["_playerObject", objNull, [objNull]],
	["_logArray", [], [[]]]
];

if (isNull _playerObject) exitWith {};

private _playerName = name _playerObject;
private _playerUID = getPlayerUID _playerObject;

if (_playerUID isEqualTo "") exitWith {};

_logArray params [
	["_logID", -1, [0]],
    ["_data1", "wacdata1", ["",0,true]],
    ["_data2", "wacdata2", ["",0,true]],
    ["_data3", "wacdata3", ["",0,true]],
    ["_data4", "wacdata4", ["",0,true]],
    ["_data5", "wacdata5", ["",0,true]],
    ["_data6", "wacdata6", ["",0,true]],
    ["_data7", "wacdata7", ["",0,true]],
    ["_data8", "wacdata8", ["",0,true]]
];

private _detectionConfig = [] call TON_fnc_wacConfig;

private _findLogArray = _detectionConfig findIf {(_x select 0) isEqualTo _logID};
if (_findLogArray isEqualTo -1) exitWith {};

private _selectedLog = _detectionConfig select _findLogArray;

_selectedLog params ["_selectedLogID", "_logText", "_discordEmbed", "_apiBan"];

private _exit = false;

private _logName = "-WACLOG-";
private _notifyAdmins = true;

// Do some more things for specific logs
private _playerObjectOld = _playerObject;
switch (_logID) do {
    case 60: {
         // fn_handleMessage.sqf
        private _realObject = allPlayers param [allPlayers findIf {owner _x isEqualTo _data1}, objNull];
        if (isNull _realObject) exitWith { _exit = true; };

        _playerName = name _realObject;
        _playerUID = getPlayerUID _realObject;
        _playerObject = _realObject;
    };

    case 300: {
        _logName = "-WACINFO-";
        _notifyAdmins = false;
    };

    default {};
};

if (_exit) exitWith {};

// Make the log
private _log = format [_logText, _data1, _data2, _data3, _data4, _data5, _data6, _data7, _data8];

[_logName, _playerObject, _playerName, _log] spawn TON_fnc_logIt;

_log = _log select [0, [count _log, 600] select (count _log >= 600)];

if (_discordEmbed) then {
    switch (_logID) do {
        case 3: {
            [5, _playerObject, _data1, _data2, _data3] call TON_fnc_discordEmbed;
        };

        case 41: {
            [3, _playerObject, "WAC - Potential Teleport Detected", _log] call TON_fnc_discordEmbed;
        };

        default {
            private _wac = if (_apiBan) then {"WAC -"} else {"Potential"};
            private _hText = if (_logID in [72, 73, 74, 110, 111, 112, 113, 114]) then {"Money Hack"} else {"Hack"};

            private _title = format ["%1 %2 Detected", _wac, _hText];
            private _embedMode = if (_apiBan) then {3} else {1};
            _playerObject = if (_logID == 60) then {_playerObjectOld} else {_playerObject};
            [_embedMode, _playerObject, _title, _log] call TON_fnc_discordEmbed;
        };
    };
};

if (_apiBan) then {
    [_playerName, _playerUID, _log] spawn WAC_fnc_banPlayer;
};

// Send to online admins.
if (_notifyAdmins) then {
    [_playerObject, _log] spawn TON_fnc_adminNotify;
};