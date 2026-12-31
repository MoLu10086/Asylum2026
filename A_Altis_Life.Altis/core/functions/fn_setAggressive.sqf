// File: fn_setAggressive.sqf
// Author: Paratus
// Description: Sets all online members of a gang or group as aggressive

params [
	["_unit", objNull, [objNull]],
	["_recursive", false, [false]]
];

// Exit checks
if (group _unit isEqualTo group player) exitWith {};

private _lastTime = _unit getVariable ["ga_aggressive", 0];
_unit setVariable ["ga_aggressive", time]; // We're setting it twice but that's ok, because this must be fast as a thread lock

// If this is the initial call, notify all of your friends
if (_lastTime < (time - 10) && !(_recursive)) then {
	private _toSend = (units player - [player]) select {player distance _x <= 2000};
	if !(isNull _unit) then {
		[[_unit, true], "life_fnc_setAggressive", _toSend, false, false] spawn life_fnc_MP;
	};
};

// Mark those bad guys!
{
	if (_unit distance _x < 2000) then {
		_x setVariable ["ga_aggressive", time];
	};
} forEach units _unit;
