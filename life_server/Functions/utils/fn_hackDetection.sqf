// File: fn_hackDetection.sqf
// Author: Jesse "tkcjesse"

params [
	["_mode", -1, [0]],
	["_playerObject", objNull, [objNull]],
	"_extraStuff"
];

if ((_mode isEqualTo -1 || isNull _playerObject) && !(_mode isEqualTo 3)) exitWith {};

if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _playerUID = getPlayerUID _playerObject;
private _playerName = name _playerObject;
private _string = "";
private _ban = false;

// AFK mode
if (_mode isEqualTo 20) exitWith {};

switch (_mode) do {
	case 1: {_string = format ["-HACKDETECTION- Player (%1 - %2 - %3) attempted to open a shop menu from a null source.", _playerObject, _playerName, _playerUID]};
	case 2: {_string = format ["-HACKDETECTION- Player (%1 - %2 - %3) attempted to open a shop menu from a self added menu attached to themselves.", _playerObject, _playerName, _playerUID]};
	case 3: {
		private _playerObject = allPlayers param [allPlayers findIf {owner _x isEqualTo _extraStuff}, objNull];
		if (isNull _playerObject) exitWith {_string = ""};
		_string = format ["-HACKDETECTION- Player (%1 - %2 - %3) attempted to send a rogue message with the message system.", _playerObject, _playerName, _playerUID];
	};
	case 4: {
		if !(_playerUID in SRV_adminList) then {_ban = true;};
		_string = format ["-HACKDETECTION- Player (%1 - %2 - %3) attempted use the admin wire transfer system.", _playerObject, _playerName, _playerUID];
	};
	case 5: {_string = format ["-HACKDETECTION- Player (%1 - %2 - %3) exceeded allowed amount of inventory items.", _playerObject, _playerName, _playerUID]};
	case 6: {_string = format ["-HACKDETECTION- Player (%1 - %2 - %3) attempted to netSetVar a variable on themselves.", _playerObject, _playerName, _playerUID]};
	case 7: {_string = format ["-HACKDETECTION- Player (%1 - %2 - %3) See the logs tagged -SpyG-.", _playerObject, _playerName, _playerUID]};
	case 8: {_string = format ["-HACKDETECTION- Player (%1 - %2 - %3) Too many life_fnc_MP calls - %4.", _playerObject, _playerName, _playerUID, _extraStuff]};
	default {_string = "";};
};

[1, _playerObject, "Possible Hacks", _string] call TON_fnc_discordEmbed;

if (_string isEqualTo "") exitWith {};
[_string] call A3Log;

//if ((_mode in [2,3,5,6,7]) || _ban) exitWith {
//	"JtzgjcqeFqQEckWJxfCB" serverCommand ("#kick " + _playerUID);
//};
