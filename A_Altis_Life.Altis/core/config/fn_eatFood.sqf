// File: fn_eatFood.sqf
// Author: Tonic
// Description: Main handling system for eating food. *Needs to be revised and made more modular and more indept effects*

params [
	["_food", "", [""]]
];

if (_food isEqualTo "") exitWith {};
if !([false, _food, 1] call life_fnc_handleInv) exitWith {};

private _hungerGain = switch (_food) do {
	case "apple": {10};
	case "rabbitp": {20};
	case "dogp": {30};
	case "chickenp": {20};
	case "salema": {30};
	case "ornate": {25};
	case "mackerel": {30};
	case "tuna": {100};
	case "mullet": {80};
	case "catshark": {100};
	case "turtle": {100};
	case "turtlesoup": {100};
	case "donuts": {30};
	case "manfleshp": {100};
	case "tbacon": {40};
	case "peach": {10};
	case "berry": {
		asyv_thirst = selectMin [asyv_thirst + 5, 100];
		5;
	};
	case "redburger": {
		if (life_smoking) then {
			systemChat "You satisfy the munchies.";
		};

		[40, 80] select life_smoking;
	};
	case "kebab": {60};
	case "donerkebab": {15};
	case "pizza_cheese": {40};
	case "pizza_pepperoni": {40};
	case "pizza_hawaiian": {40};
	case "pizza_supreme": {40};
	default {0};
};

private _newHungerValue = asyv_hunger + _hungerGain;

asyv_hunger = selectMin [_newHungerValue, 100];

if (_food == "manfleshp") then {
	if (random 10 < 1) then {
		asyv_hunger = 0;
		asyv_thirst = 0;
		player setFatigue 1;
		["You feel incredibly ill from eating this meat!", "basic"] spawn life_fnc_handleMessage;
		[["cannibalism", player], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP;
		["manfleshp", 1] call life_fnc_statArrUpdate;
	};
};

if (_food isEqualTo "kebab") then {["kebab", 1] call life_fnc_statArrUpdate;};
if (_food isEqualTo "donuts") then {["donuts", 1] call life_fnc_statArrUpdate;};

// HandleQuestActions (Search me to find all handlers)
["use", _food, 1] call life_fnc_handleQuest;

[] call life_fnc_hudUpdate;
