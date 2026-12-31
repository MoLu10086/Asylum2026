#include "..\macro.h"
// File: fn_initMedic.sqf
// Author: Tonic
// Description: Initializes the medic..

waitUntil {!(isNull (findDisplay 46))};

if (call life_medicBlacklisted) exitWith {
	["MedicBlacklisted",false,true] call BIS_fnc_endMission;
	uiSleep 30;
};

// if ((call life_medicLevel) < 1) exitWith {
// 	["NotWhitelisted",false,true] call BIS_fnc_endMission;
// 	uiSleep 35;
// };

// private _publicSlots = ["med_1", "med_2", "med_3", "med_4", "med_5"];

// if ((call life_medicLevel) <= 1 && !(str player in _publicSlots)) then {
// 	["NotWhitelisted",false,true] call BIS_fnc_endMission;
// 	uiSleep 35;
// };

["waitForPlay"] call life_fnc_welcomeUI;

player setVariable ["ga_medLevel",(call life_medicLevel),true];
life_medPartners = [];
player setVariable ["ga_eventSpawn", false, false];

[] call life_fnc_spawnMenu;
waitUntil {!isNull (findDisplay 38500)}; //Wait for the spawn selection to be open.
waitUntil {isNull (findDisplay 38500)}; //Wait for the spawn selection to be done.

life_maxWeight = 90;
life_maxTalents = 16;

[uniform player, "setUniform", ""] call life_fnc_clothingTextures;

[] spawn life_fnc_medicMarkers;
[] spawn life_fnc_medicHexs;
