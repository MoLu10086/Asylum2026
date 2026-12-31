// File: fn_onPlayerRespawn.sqf
// Author: Tonic
// Description: Does something but I won't know till I write it...

params [["_aliveUnit", objNull], ["_deadUnit", objNull]];

private _asy_player = player;
_asy_player setCustomAimCoef 0.35;
life_corpse = _deadUnit;

if (_aliveUnit getVariable ["ga_restrained", false]) then {_aliveUnit setVariable ["ga_restrained", false, true]};
if (_aliveUnit getVariable ["ga_escorting", false]) then {_aliveUnit setVariable ["ga_escorting", false, true]};
if (_aliveUnit getVariable ["ga_transporting", false]) then {_aliveUnit setVariable ["ga_transporting", false, true]};
if (_aliveUnit getVariable ["ga_surrendered", false]) then {_aliveUnit setVariable ["ga_surrendered", false, true]};
if !(_aliveUnit getVariable ["ga_steamid", ""] isEqualTo (getPlayerUID player)) then {_aliveUnit setVariable ["ga_steamid", getPlayerUID player, true]};
if !(_aliveUnit getVariable ["ga_name", ""] isEqualTo profileName) then {_aliveUnit setVariable ["ga_name", profileName, true]};
if (call life_subscribed) then {_aliveUnit setVariable ["ga_subscriber", true, true]};

{
	_x setVariable ["ga_aggressive", nil];
} forEach allPlayers;

if (time < (_aliveUnit getVariable ["ga_next_revive", -1000])) then {
	_aliveUnit setVariable ["ga_next_revive", -1000, true];
};

player playMoveNow "amovppnemstpsraswrfldnon";

[life_sidechat, _aliveUnit] call life_fnc_manageSidechat;
