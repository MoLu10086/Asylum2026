// File: fn_srvFullPercent.sqf
// Author: Henry
// Description: Returns how full the server is based on max player count
// ["civilian"] call life_fnc_srvFullPercent;

params [
	["_side", "", [""]]
];

// only gets human players
private _headlessClients = entities "HeadlessClient_F";
private _humanPlayers = allPlayers - _headlessClients;

// Init
//private _civilianMax = (playableSlotsNumber civilian);
//private _westMax = (playableSlotsNumber west);
//private _independantMax = (playableSlotsNumber independent);
private _maxPlayers = 141; // TODO - find a command that returns max players from server.cfg

// Find percent full based on side
private _percent = switch (_side) do {
	case "civilian": {
		(civilian countSide _humanPlayers) / _maxPlayers;
	};
	case "west": {
		(west countSide _humanPlayers) / _maxPlayers;
	};
	case "independent": {
		(independent countSide _humanPlayers) / _maxPlayers;
	};

	default {
		(count _humanPlayers) / _maxPlayers;
	};
};

// Return percent between 0-1
_percent;
