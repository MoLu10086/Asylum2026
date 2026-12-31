// File: fn_blindfoldClient.sqf
// Author: Henry
// Description: Blindfold actions with new DLC blindfold

params [
	["_mode", 0, [0]],
	["_kidnapper", objNull, [objNull]]
];

// Exit checks
if !(_mode in [1, 2]) exitWith {};
if (isNull player) exitWith {};

switch (_mode) do {

	// Apply blindfold
	case 1: {

		// Exit checks
		if !(alive player) exitWith {};
		if !(player getVariable ["ga_restrained", false]) exitWith {};
		if (player getVariable ["ga_blinded", false]) exitWith {};

		// Save old goggles
		life_old_goggles = (goggles player);
		removeGoggles player;

		// Add blindfold
		private _blindfold = "G_blindfold_01_black_F";
		player addGoggles _blindfold;

		// Cut to black screen
		systemChat format ["You were blindfolded by %1.", _kidnapper getVariable ["ga_name", [name _kidnapper] call life_fnc_cleanName]];
		player setVariable ["ga_blinded", true, true];
		cutText["You are blindfolded.", "BLACK FADED"];
		0 cutFadeOut 9999999;

		// Set group to null and create marker for group members
		life_old_group = group player;

		if !((units group player) isEqualTo []) then {
			[player] join grpNull;
		
			if ("ItemGPS" in (assignedItems player)) then {
				player setVariable ["hadGPS", true];
				[[true, player], "life_fnc_setGroupRestrainMarker", units life_old_group] spawn life_fnc_MP;
			};
		};


		// Remove map and GPS
		player unlinkItem 'ItemMap';
		player unlinkItem 'ItemGPS';
		player removeItem 'ItemMap';
		player removeItem 'ItemGPS';

		// Wait until not blindfolded
		waitUntil {uiSleep 1; !(player getVariable ["ga_blinded", false]); !(player getVariable ["ga_restrained", false]);};
		[2] spawn life_fnc_blindfoldClient;
	};

	// Remove blindfold
	case 2: {

		// Remove blindfold
		if ((goggles player) in ["G_blindfold_01_black_F", "G_blindfold_01_white_F"]) then {
			removeGoggles player;
		};

		// Add back old goggles
		if (life_old_goggles != "") then {
			player addGoggles life_old_goggles;
			life_old_goggles = nil;
		};

		// Rejoin group
		if !(isNull life_old_group) then {
			[player] joinSilent life_old_group;
			life_old_group = grpNull;
		};

		// Reset variable
		player setVariable ["ga_blinded", false, true];

		// Remove effect and add map/gps
		player linkItem 'ItemMap';
		if (player getVariable ["hadGPS", false]) then {
			player linkItem 'ItemGPS';
			player setVariable ["hadGPS", nil];
		};
		0 cutFadeOut 1;
	};
};
