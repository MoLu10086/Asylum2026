// File: fn_uidToPlayer.sqf
// Author: Jesse "tkcjesse"

params [
	["_uid","",[""]]
];

private _player = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid}, objNull];

_player;
