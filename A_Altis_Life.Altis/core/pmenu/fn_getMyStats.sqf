#include "..\..\macro.h"
//	File: fn_getMyStats.sqf
//	Author: Jesse "tkcjesse"

params [["_isTitleApp", false, [false]]];

if (!_isTitleApp) exitwith {["Stats menu is currently disabled.", "basic"] spawn life_fnc_handleMessage;};


if (scriptAvailable(300)) exitWith {if (_isTitleApp) then {[] call life_fnc_titleMenu} else {[] spawn life_fnc_statsMenu};};

if (_isTitleApp) then {
    ["Attempting to fetch your stats to unlock your titles...", "basic"] spawn life_fnc_handleMessage;
} else {
    ["Attempting to fetch your stats to display MyAsylum Stats...", "basic"] spawn life_fnc_handleMessage;
};

//asyv_statTotals = -1;
[[player], "TON_fnc_getStatsArr", 2] call life_fnc_MP;
private _timer = time;
waitUntil {uiSleep 0.1; (count asyv_statTotals) > 0 || (time - _timer) > 15};

if (time - _timer > 15) exitWith {["Server did not respond.", "basic"] spawn life_fnc_handleMessage;};

if ((count asyv_statTotals) isEqualTo 0) exitWith {["We could not find any stats for supplied playerid.", "basic"] spawn life_fnc_handleMessage;};
    
if (_isTitleApp) then {[] call life_fnc_titleMenu} else {[] spawn life_fnc_statsMenu};
