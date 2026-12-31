// File: fn_cocaine.sqf
// Author: Paratus
// Description: Use effect of processed cocaine

params [["_isForced", false, [false]]];

// Use cocaine
if ((_isForced) || ([false, "cocainep", 1] call life_fnc_handleInv)) then {

	// Update variable
	if (life_cocaine_effect select 0) then {

		// Init
		life_cocaine_effect = [true, time];
	} else {

		// Init
		life_cocaine_effect = [true, time];

		[] spawn{

			// Wait for effect to end
			waitUntil {uiSleep 1; (!alive player || ((time - (life_cocaine_effect select 1)) > (6 * 60)));};

			// Reset fatigue
			player enableFatigue true;
			life_cocaine_effect = [false, time];
			life_fatigueEnabled = true;

			// Reset running speed
			player setAnimSpeedCoef 1;
		};
	};

	// Update HUD
	[] call life_fnc_hudUpdate;

	// Disable fatigue
	life_fatigueEnabled = false;
	player setFatigue 0;
	player enableFatigue false;
	titleText ["You feel unstoppable!", "PLAIN DOWN"];

	// Increase running speed
	player setAnimSpeedCoef 1.1;

	// Set as used
	["cocainep"] call life_fnc_drugUsed;
	life_drug_level = selectMin [1, life_drug_level + 0.15];
} else {

	["You have no cocaine to use.", "basic"] spawn life_fnc_handleMessage;
};
