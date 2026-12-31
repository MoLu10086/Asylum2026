// File: fn_lagCheck.sqf
// Description: Checks if the player is lagswitchin it up or not

params [
	["_unit", objNull, [objNull]]
];

if (isNull _unit) exitWith {};
if (owner _unit isEqualTo 0) exitWith {};

life_didServerRespond = true;
(owner _unit) publicVariableClient "life_didServerRespond";
