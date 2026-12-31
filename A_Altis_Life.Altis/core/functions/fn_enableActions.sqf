// File: fn_enableActions.sqf
// Description: Enable actions for several seconds.

//if (life_scrollDisabled) exitWith {};
if (player getVariable ["ga_restrained",false] || (isWeaponDeployed player)) exitWith {};
if (life_show_actions) exitWith {};

life_show_actions = true;
if (ASY_Server isEqualTo 2) then {[] spawn life_fnc_dominationSetupActions} else {[] spawn life_fnc_setupActions};
life_action_time = time + 7;

waitUntil { uiSleep 0.25; life_action_time < time };

private _obj_main = player;
removeAllActions _obj_main;
life_actions = [];
life_show_actions = false;
