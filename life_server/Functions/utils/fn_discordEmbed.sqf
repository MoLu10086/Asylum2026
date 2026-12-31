// File: fn_discordEmbed
// Author: Jesse "tkcjesse"

params [
	["_mode", -1, [0]],
	["_object", objNull, [objNull]],
	["_title", "", [""]],
	["_msg", ""],
	["_msgTwo", ""]
];

if (_mode isEqualTo -1 || isNull _object) exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};

if ([_object, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _objName = name _object;
private _objUID = getPlayerUID _object;
private _url = 'https:/'+'/www.battlemetrics.com/rcon/players?filter%5Bsearch%5D='+ _objUID +'&filter%5Bservers%5D=3267120%2C6292118&sort=score&showServers=true';

if (_mode isEqualTo 6) exitWith {
	// Dev Msg
	// [[6, player, "This is my title", "Description goes here...", "Trump 2020"], "TON_fnc_discordEmbed", 2] call life_fnc_MP; <-- always pass the player object if possible...
	params [
		"",
		["_object", objNull, [objNull]],
		["_title", "", [""]],
		["_description", "", [""]],
		["_msg", ""]
	];

	["devmsg", [round diag_fps, count allPlayers, _title, _description, _msg]] call DiscordEmbedBuilder_fnc_buildCfg;
};

if (_mode isEqualTo 5) exitWith {
	// Inventory Modification
	private _val1 = param [2, "Error - Do Not Ban", [0]];
	private _val2 = param [3, "Error - Do Not Ban", [0]];
	private _val3 = param [4, "Error - Do Not Ban", [""]];
	["inv_hack", [round diag_fps, count allPlayers, _objUID, _objName, _url, _val1, _val2, _val3, getPosATL _object]] call DiscordEmbedBuilder_fnc_buildCfg;
};

// [title, player count, fps, objectpid, url, playername, info string, <info string 2 on _2 types>]
private _array = switch (_mode) do {
	case 1: {["easymsg_yellow_1", [_title, round diag_fps, count allPlayers, _objUID, _url, _objName, _msg]]};
	case 2: {["easymsg_yellow_2", [_title, round diag_fps, count allPlayers, _objUID, _url, _objName, _msg, _msgTwo]]};
	case 3: {["easymsg_red_1", [_title, round diag_fps, count allPlayers, _objUID, _url, _objName, _msg]]};
	case 4: {["easymsg_red_2", [_title, round diag_fps, count allPlayers, _objUID, _url, _objName, _msg, _msgTwo]]};
	case 5: {/* Do not use */};
	case 6: {/* Do not use */};
	default {[]};
};

if !(_array isEqualTo []) then {
	_array call DiscordEmbedBuilder_fnc_buildCfg;
};