// File: fn_getPlayer.sqf
params [
	["_uid","",[""]],
	["_mode",true,[false]]
];

private _return = 0;
if (_uid isEqualTo "") exitWith {_return};

private _playerObject = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid}, objNull];

if (_mode) then {
	_return = if (isNull _playerObject) then {0} else {owner _playerObject};
} else {
	_return = if (isNull _playerObject) then {objNull} else {_playerObject};
};

_return;
