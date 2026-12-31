// File: fn_doRespawn.sqf
// Author: Paratus
// Description: Force respawn when at death screen.

closeDialog 0;
life_respawned = true;
life_inCombat = false;

// Set all players that you were aggresive with to passive
{
  _x setVariable ["ga_aggressive", nil];
} forEach allPlayers;

// send players that were actively responding a message that they are no longer needed
private _toSend = (allPlayers - [allDeadMen] - [player]) select {(side _x isEqualTo west && _x getVariable ["ga_copRole", ""] in ["medic", "all"]) || side _x isEqualTo independent};

if !(_toSend isEqualTo []) then {
    [[player, player],"life_fnc_medicRespondDone", _toSend] spawn life_fnc_MP;
};

// Get hud for respawning player
[] spawn life_fnc_spawnMenu;
