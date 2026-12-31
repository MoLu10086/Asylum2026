// File: fn_gangBoatDefense.sqf
// Author: ObiWoki
// Description: Controls Anti-Air Defense System for the gang boat

if !(canSuspend) exitWith {_this spawn life_fnc_gangBoatDefense;};

// lets not blow up cops
if (playerSide isEqualTo independent) exitWith {};

(life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) params [
	["_gangID", -1, [0]],
	["_gangName", "Uncontrolled", [""]],
	["_active", false, [false]]
];

// The defences belong to the gang that has won the boat, so they stay down while it is being fought
// over and while nobody owns it. _active was read but never used, so the boat shot at everyone during its own capture window.
if (_active) exitWith {};
if (_gangID <= 0) exitWith {};
if (_gangID isEqualTo (life_gang_data param [0, -1])) exitWith {};

while {(((vehicle player) distance2D life_gangBoatFortressObject) < 150) && (alive player)} do {

	// Air defense system
		if (((vehicle player) isKindOf "Air") && ((currentPilot (vehicle player)) isEqualTo player)) then {

			titleText ["You are about to be shot down by the anti-air defense system! Leave now!", "PLAIN DOWN"];
			systemChat "You are about to be shot down by the anti-air defense system! Leave now!";

			uiSleep 5;

			// Dispatch a rocket at the heli
			if ((((vehicle player) distance2D life_gangBoatFortressObject) < 150)) then {
				[[10494.3,10381.8,40], "M_Titan_AA_static", 105, vehicle player, 600] spawn life_fnc_fireMissile;
			};
		}

};