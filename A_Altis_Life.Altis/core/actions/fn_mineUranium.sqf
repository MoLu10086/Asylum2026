#include "..\..\macro.h"
if (scriptAvailable(3)) exitWith {["You cannot mine so fast!", "basic"] spawn life_fnc_handleMessage;};
// File: fn_mineUranium.sqf
// Author: Henry
// Description: Uranium mining script

// Exit Checks
if (life_action_in_use) exitWith {};
if (isNil "life_action_gathering") then {life_action_gathering = false;};
if (life_action_gathering) exitWith {};
if (life_inv_pickaxe < 1) exitWith { ["You must have a pickaxe in order to mine uranium.", "basic"] spawn life_fnc_handleMessage; };

titleText [format ["Mining..."], "PLAIN DOWN"];
playSound "pickaxe";

life_action_gathering = true;
life_action_in_use = true;
private _startPos = getPos player;
private _delay = 4;
private _exit = false;
private _amount = 1;
private _distance = 300;
private _totalGathered = 0;
["AinvPercMstpSnonWnonDnon_Putdown_AmovPercMstpSnonWnonDnon", 2.5] spawn life_fnc_handleAnim;

// Mining loop
for "_i" from 0 to 1 step 0 do {
	if (_exit || (player distance2D _startPos) > 4 || (player distance (getMarkerPos "illegal_marker_4_0") > _distance) || !(isNull objectParent player) || !(life_action_in_use)) exitWith {};

	// Random item generator
	private _random = floor (random 500);
	private _item = if (_random < 3) then { "diamondf" } else { "uraniumu" };
	private _amount = 1;
	uiSleep _delay;

	if ([true, _item, _amount] call life_fnc_handleInv) then {
		titleText[format["Mined %1 %2. %3/%4", _amount, (["getName", _item] call life_fnc_virtItemCfg), life_carryWeight, life_maxWeight],"PLAIN DOWN"];

		if (_item isEqualTo "uraniumu") then {
			_totalGathered = _totalGathered + _amount;
		};

		if (life_currentTalents < 15) then {life_side_exp = life_side_exp + 2;};
	} else {
		_exit = true;
	};
};

if (_exit) then {
	titleText ["Mining done. You can't hold more uranium.", "PLAIN DOWN"];
	playSound "ziptie";
	playSound "ziptie";
	playSound "ziptie";
} else {
	titleText ["Mining cancelled.", "PLAIN DOWN"];
};

// Cleanup variables
[] spawn life_fnc_handleAnim;
life_action_gathering = false;
life_action_in_use = false;

[["-GATHER-", player, profileName, format ["gathered %1 %2 at position %3.", _totalGathered, "Uranium Ore", getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
