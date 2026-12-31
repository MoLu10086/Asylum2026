// File: fn_redgull.sqf
// Author: Paratus
// Description: Removes fatigue temporarily

// Exit checks
if (life_revive_fatigue > 0) exitWith {["This item has no effect due to revive fatigue.", "basic"] spawn life_fnc_handleMessage;};
if (life_inv_goldbar > 0) exitWith {["This item has no effect when carrying a goldbar.", "basic"] spawn life_fnc_handleMessage;};
if (call life_fnc_isDominationActive) exitWith {["This item has no effect on domination!", "basic"] spawn life_fnc_handleMessage;};

private _effectDuration = 3;
if (7 in life_infamy_talents && license_civ_rebel) then {_effectDuration = _effectDuration + 1;}; // INFAMY

// Use redgull
if ([false, "redgull", 1] call life_fnc_handleInv) then {

	// Update variable
	if (life_redgull_effect select 0) then {

		// Init
		life_redgull_effect = [true, time];
	} else {

		// Init
		life_redgull_effect = [true, time];

		[_effectDuration] spawn{
			params ["_effectDuration"];

			// Wait for effect to end
			waitUntil {uiSleep 1; (!alive player || ((time - (life_redgull_effect select 1)) > (_effectDuration * 60)));};

			// Reset fatigue
			player enableFatigue true;
			life_redgull_effect = [false, time];
			life_fatigueEnabled = true;
		};
	};

	// Update HUD
	asyv_thirst = 100;
	[] call life_fnc_hudUpdate;

	// Disable fatigue
	life_fatigueEnabled = false;
	player setFatigue 0;
	player enableFatigue false;
	titleText [format ["You can now run without rest for %1 minutes", _effectDuration], "PLAIN DOWN", -1, true, true];

	// HandleQuestActions (Search me to find all handlers)
	["use", "redgull", 1] call life_fnc_handleQuest;

	// Update stat
	["redgull", 1] call life_fnc_statArrUpdate;
} else {
	["You have no redgull to drink.", "basic"] spawn life_fnc_handleMessage;
};
