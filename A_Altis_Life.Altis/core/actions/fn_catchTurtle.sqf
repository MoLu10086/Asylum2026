// File: fn_catchTurtle.sqf
// Author: Tonic
// Description: Catches a dead turtle?

private _turtleArray = nearestObjects [player, ["Turtle_F"], 5];
if (_turtleArray isEqualTo []) exitWith {};

private _turtle = _turtleArray select 0;

if (alive _turtle) exitWith {["The turtle must be dead before you can pick it up!"] spawn life_fnc_handleMessage};
if (isNull _turtle) exitWith {};

if ([true,"turtle",1] call life_fnc_handleInv) then {
	deleteVehicle _turtle;
	titleText ["You have taken some turtle meat","PLAIN DOWN"];

	// HandleQuestActions (Search me to find all handlers)
	["kill", "turtle", 1] call life_fnc_handleQuest;

	life_side_exp = life_side_exp + 6;
	["turtlescaught", 1] call life_fnc_statArrUpdate;

	[["-GATHER-", player, profileName, format ["gathered %1 %2 at position %3.", 1, "Turtle Meat", getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
} else {
	["You don't have enough inventory space for that.", "basic"] spawn life_fnc_handleMessage;
};
