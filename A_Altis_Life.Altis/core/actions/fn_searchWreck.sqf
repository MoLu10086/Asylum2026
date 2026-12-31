#include "..\..\macro.h"
if (scriptAvailable(3)) exitWith {["You cannot excavate so fast!", "basic"] spawn life_fnc_handleMessage;};
// File: fn_searchWreck.sqf
// Author: Revir, Modified by Henry
// Description: Searches shipwrecks for the items within the _items array.

// Init excavate variables
private _wreck = cursorObject;
private _delay = 3.5;
private _depth = ((getPosASL player) select 2);
private _success = false;
private _weightGained = 0;
private _totalGathered = 0;
private _gathered = [];

// Exit checks
if (isNil "life_action_gathering") then {life_action_gathering = false;};
if !((str(_wreck) find "wreck_") >= 0) exitWith {titleText["You need to be looking at a ship wreck to use the excavator.","PLAIN DOWN"]};
if (player distance _wreck > 50) exitWith {titleText["You need to be closer to a ship wreck to use the excavator.","PLAIN DOWN"]};
if (_depth > -15) exitWith {titleText["The excavator requires more water pressure (you're not deep enough).","PLAIN DOWN"]};
if (life_carryWeight >= life_maxWeight) exitWith {titleText["You are too heavy to hold any more treasures.","PLAIN DOWN"]};
if (life_action_in_use) exitWith {};
if (isNil "life_action_gathering") then {life_action_gathering = false;};
if (life_action_gathering) exitWith {};

// Init globals
life_action_gathering = true;
life_action_in_use = true;

// Init loot table
private _itemTable = [
	["silverpiece"],30,
	["saltwater"],7,
	["lockpick"],5,
	["ziptie"],2,
	["oilp"],6,
	["doubloon"],15,
	["pearl"],6,
	["ruby"],6,
	["cocainep"],2,
	["tbacon"],1,
	["redgull"],1,
	["diamondf"], 5
	];

// Gather faster as you go deeper
_delay = (_delay * (1- ((abs(_depth + 5)) * 0.001)));

if (_delay < 3.325) then {
    _delay = 3.325; // Safety Check
};

titleText ["Searching Wreck...", "PLAIN DOWN"];
["wreckexcav", 1] call life_fnc_statArrUpdate;

// Excavate while inventory is not full
while {!_success} do {

	// Exit checks
	if ((player distance _wreck) > 50) exitWith {titleText ["You need to be closer to a ship wreck to use the excavator.", "PLAIN DOWN"]};
	if (_depth > -15) exitWith {titleText ["The excavator requires more water pressure (you're not deep enough).", "PLAIN DOWN"]};
	if (life_carryWeight >= life_maxWeight) exitWith {_success = true;};

	// Select random item to gather
   private _randomItem = switch (true) do {
        case (random 2500 < 1): {"treasuremap"};
        case (random 5000 < 1): {"goldbar"};
        case (random 3000 < 1): {"goldnugget"};
        default {(selectRandomWeighted _itemTable) select 0};
    };

	private _sum = [_randomItem, 1, life_carryWeight, life_maxWeight] call life_fnc_calWeightDiff;
	private _itemWeight = ["getItemWeight", _randomItem] call life_fnc_virtItemCfg;

	if (_sum > 0) then {
		// Add item if able
		if ([true, _randomItem, 1] call life_fnc_handleInv) then {
			uiSleep _delay;
			titleText [format ["You have collected 1 %1 from the wreck.", ["getName", _randomItem] call life_fnc_virtItemCfg], "PLAIN DOWN"];
			titleFadeOut 1.5;
			life_side_exp = life_side_exp + 2;
			_weightGained = _weightGained + _itemWeight;
			_totalGathered = _totalGathered + 1;

			private _index = _gathered findIf {(_x select 0) isEqualTo _randomItem};
			if (_index isEqualTo -1) then {
				_gathered pushBack [_randomItem, 1];
			} else {
				private _currentAmount = (_gathered select _index) select 1;
				(_gathered select _index) set [1, _currentAmount + 1];
			};

			["searchwreck"] call life_fnc_blueprintRoll;
		};
	};
};

// Set globals to false
life_action_gathering = false;
life_action_in_use = false;

if (_success) then {
	titleText ["The excavator is full, check your haul!", "PLAIN DOWN"];
	playSound "ziptie";
	playSound "ziptie";
	playSound "ziptie";

	// HandleQuestActions (Search me to find all handlers)
	["action", "excavatorfull", 1] call life_fnc_handleQuest;
} else {
	titleText ["Excavation has failed!", "PLAIN DOWN"];
};

if (_totalGathered isNotEqualTo 0) then {
	{ _gathered set [_forEachIndex, [["getName", _x select 0] call life_fnc_virtItemCfg, _x select 1]]; } forEach _gathered;
	[["-EXCAVATE-", player, profileName, format ["excavated a total of %1 items: %2 at position %3", _totalGathered, _gathered, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
};