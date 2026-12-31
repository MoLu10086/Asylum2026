// File: fn_duelArenaSystemSRV.sqf
// Author: ObiWoki
// Description: The duel arena system server side

if !(SRV_duelArenaData select 0) exitWith {};

private _civilians = (allPlayers select {side _x == civilian});
private _playerOne = _civilians param [_civilians findIf {(getPlayerUID _x) isEqualTo (SRV_duelArenaData select 2)}, objNull];
private _playerTwo = _civilians param [_civilians findIf {(getPlayerUID _x) isEqualTo (SRV_duelArenaData select 3)}, objNull];
if (isNull _playerOne || isNull _playerTwo) exitWith {};


private _positionPlayerOne = selectRandom [0, 1];
private _positionPlayerTwo = if (_positionPlayerOne == 0) then {1} else {0};

private _positions = [[13843.4,18568.7,0.00143886], [13836.5,18614.5,0.00143886]];

// inviting player
["joinArena", [_positions select _positionPlayerOne]] remoteExec ["life_fnc_duelArenaSystem", _playerOne];

// joining player
["joinArena", [_positions select _positionPlayerTwo]] remoteExec ["life_fnc_duelArenaSystem", _playerTwo];