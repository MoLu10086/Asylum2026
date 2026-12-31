#include "..\..\macro.h"
if (scriptAvailable(3)) exitWith {["You cannot metal detect so fast!", "basic"] spawn life_fnc_handleMessage;};
// File: fn_metalDetector.sqf
// Author: Mr. Slick

private _resourceZones = [ "mine_1", "mine_2", "mine_3", "mine_4", "mine_5", "mine_6"];
private _nearbyZones = _resourceZones select {player distance (getMarkerPos _x) <= 150};
private _zone = _nearbyZones param [(_nearbyZones apply {player distance (getMarkerPos _x)}) findIf {_x isEqualTo (selectMin (_nearbyZones apply {player distance (getMarkerPos _x)}))}, ""];
private _distance = 70;

if (life_action_in_use) exitWith {};
if (isNil "life_action_gathering") then {life_action_gathering = false;};
if (life_action_gathering) exitWith {};
if (life_inv_metaldetector < 1) exitWith { ["You must have a metal detector in order to scan for metals.", "basic"] spawn life_fnc_handleMessage; };
if (_zone isEqualTo "") exitWith {};

titleText [format ["Starting Metal Detection..."], "PLAIN DOWN"];
PlaySound "metalDetectScan";

life_isMetalDetecting = true;
life_action_gathering = true;
life_action_in_use = true;
private _delay = 8;
private _random = "";
private _gathered = [];
private _exit = false;
private _randomID = round (random 500);
profileNamespace setVariable ["ga_metalDetectorID", _randomID];

private _asy_player = player;
private _asy_obj = "Weapon_hgun_esd_01_antenna_02_F" createVehicleLocal [0, 0, 0];
_asy_obj attachTo [_asy_player, [0,0,0.05], "righthand"];
_asy_obj setVectorUp [1,0.5,0.5];

private _itemTable = [
    ["lockpick"],1,
    ["rubber"],8,
    ["doubloon"],16,
    ["pearl"],15,
    ["ruby"],8,
    ["cocainep"],3,
    ["uraniump"],3,
    ["silverpiece"],10,
    ["redgull"],1
];

private _delay = switch (true) do {
    case (_zone in ["mine_2","mine_3","mine_4","mine_5",""]): {7}; // Medium
    case (_zone in ["mine_1","mine_6"]): {6}; // High
};

uiSleep 1;

// Player must be constantly be moving
while {speed player >= 2} do {
    uiSleep _delay;

    private _amountEarned = 1;
    private _randomItem = switch (true) do {
        case (random 2000 < 1): {"treasuremap"};
        case (random 2000 < 1): {"goldbar"};
        case (random 2000 < 1): {"goldnugget"};
        case (random 2000 < 1): {"diamondf"};
        //case (random 2000 < 1): {"cryptoCase"};
        default {(selectRandomWeighted _itemTable) select 0};
    };
    private _amountEarned = if (_randomItem in ["treasuremap", "diamondf", "goldnugget", "plateMetal"]) then {1} else {_amountEarned};

    if ([true, _randomItem, _amountEarned] call life_fnc_handleInv) then {
        titleText [format ["Unearthed %1 %2. %3/%4", _amountEarned, ["getName", _randomItem] call life_fnc_virtItemCfg, life_carryWeight, life_maxWeight], "PLAIN DOWN"];
        if (life_currentTalents < 10) then {life_side_exp = life_side_exp + 2;};
        playSound "metalDetectScan";

        private _index = _gathered findIf {(_x select 0) isEqualTo _randomItem};
        if (_index isEqualTo -1) then {
            _gathered pushBack [_randomItem, _amountEarned];
        } else {
            private _currentAmount = (_gathered select _index) select 1;
            (_gathered select _index) set [1, _currentAmount + _amountEarned];
        };
    } else {
        _exit = true;
    };
    if (_exit || (player distance (getMarkerPos _zone) > _distance) || !(isNull objectParent player) || !(life_action_in_use) || !((profileNamespace getVariable ["ga_metalDetectorID", -1]) isEqualTo _randomID)) exitWith {};
};

if (_exit) then {
	titleText ["Metal Detecting done. You can't hold more metals.", "PLAIN DOWN"];
} else {
	titleText ["Metal Detecting cancelled.", "PLAIN DOWN"];
    ["You must be constantly moving to detect metals!", "basic"] spawn life_fnc_handleMessage;
};

life_isMetalDetecting = false;
life_action_gathering = false;
life_action_in_use = false;
deleteVehicle _asy_obj;

[["-GATHER-", player, profileName, format ["Metal Detected %1 at position %2.", _gathered apply {[["getName", _x select 0] call life_fnc_virtItemCfg, _x select 1]}, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
