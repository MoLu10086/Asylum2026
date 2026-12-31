// File: fn_dominationEnded.sqf
// Author: Mr. Slick

params [
    ["_winningGang", "", [""]],
    ["_captureFlagObj", objNull, [objNull]]
];

if (life_dominationStatCache isNotEqualTo []) then {
    [[life_dominationStatCache], "TON_fnc_dominationStats", 2] spawn life_fnc_MP;
    life_dominationStatCache = [];
};

if (life_isDead) then {
    private _gear = if (playerSide isEqualTo west && {life_activeSWAT || life_eviSpawn}) then [{life_deadcop_gear}, {life_dead_gear}];
    [_gear] call life_fnc_loadDeadGear;
    life_respawned = true;
    player setDir (getDir life_corpse);
    player setPosASL (getPosASL life_corpse);
    closeDialog 0;
    life_deathCamera cameraEffect ["TERMINATE","BACK"];
    camDestroy life_deathCamera;
    [_gear] call life_fnc_loadDeadGear;
    if !(isNil "life_suicide") then {life_suicide = nil};
    {
        if !(isNil {player getVariable _x}) then {
            player setVariable [_x, nil, true];
        };
    } forEach ["ga_revivable", "ga_reviving", "ga_executing"];
    life_isDead = false;
    [] call life_fnc_hudUpdate;
    player switchMove "amovppnemstpsnonwnondnon";
    [] spawn{
        uiSleep 3;
        [] call life_fnc_ClUpdateRequest;
    };
};

[[
    ["EMERGENCY BROADCAST SYSTEM","<t color='#8b0000' align = 'center' size = '1.5'font='PuristaBold'>%1</t><br/>"],
    ["US GOVERMENT HAS REACHED DEFCON-1","<t color='#000000' align = 'center' size = '1.5'>%1</t><br/>"],
    [format ["NORAD: MINUTEMAN-III ICBM LAUNCHED AT %1", toUpper ASY_worldName],"<t color='#00FF00' align = 'center' size = '1.2'>%1</t><br/>"],
    ["!!!-BRACE FOR IMPACT-!!!","<t color='#ffff00' align = 'center' size = '1.2'>%1</t>"]
]]  spawn BIS_fnc_typeText;

uiSleep 14;

playSound "nuclear_boom";

uiSleep 14;

// Camera and nuke cutscene
[_winningGang, _captureFlagObj] spawn life_fnc_dominationCutscene;

// Scoreboard Overview UI
uiSleep 35;

[] spawn life_fnc_domOverviewMenu;
