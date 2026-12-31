// File: fn_respawned.sqf
// Author: Tonic
// Description: Sets the player up if he/she used the respawn option.

if ([] call life_fnc_checkIntegrity) exitWith {};

life_use_atm = true;
asyv_hunger = 100;
asyv_thirst = 100;
life_carryWeight = 0;
life_preRespawnUniformBackpackSkins = life_uniformBackpack_skins;
life_uniformBackpack_skins = [-1,-1];
life_respawned = true;
life_isDead = false;
life_do_prestige = true;

if !(playerSide isEqualTo west) then {
	life_cash = 0;
	life_ucashCacheC = ((life_cash / 2) + 5);
};

player playMove "amovpercmstpsnonwnondnon";

{
	if !(isNil {player getVariable _x}) then {
		player setVariable [_x, nil, true];
	};
} forEach ["ga_revivable", "ga_reviving", "ga_executing"];

private _handle = scriptNull;

switch (playerSide) do {
	case west: {_handle = [] spawn life_fnc_copLoadout};
	case civilian: {_handle = [] spawn life_fnc_civLoadout};
	case independent: {_handle = [] spawn life_fnc_medicLoadout};
};

waitUntil {scriptDone _handle};

// Destroy our camera...
life_deathCamera cameraEffect ["TERMINATE","BACK"];
camDestroy life_deathCamera;

// Bad boy
if ((life_is_arrested select 0) isEqualTo 1) exitWith {
	life_is_arrested set [0, 0];
	[player, false] spawn life_fnc_pris0n;
	[] call life_fnc_ClupdateRequest;
};

[] call life_fnc_ClupdateRequest;
[] call life_fnc_hudUpdate;

if (playerSide isEqualTo west && (SRV_dominationEvent select 0) && (player getVariable ["ga_srtActive",false])) then {
	["respawnedSRT"] spawn life_fnc_dominationSRT;
};
