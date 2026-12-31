// File: fn_usePainkillers.sqf
// Author: Mitch
// Description: Removes revive fatigue

// Exit checks
if (life_revive_fatigue == 0) exitWith {["You don't need painkillers right now", "basic"] spawn life_fnc_handleMessage;};

// Use Painkillers
if ([false, "painkillers", 1] call life_fnc_handleInv) then {

  // Set the var to the current time, this will make it exit the loop in fn_revived and do everything else there
	life_revive_fatigue = time;

	// Show popup
	titleText ["You popped some painkillers", "PLAIN DOWN", -1, true, true];

} else {
	["You don't have any painkillers", "basic"] spawn life_fnc_handleMessage;
};
