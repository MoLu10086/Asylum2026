// File: fn_eventGunGameSRV.sqf
// Author: Henry
// Description: Setup gun game serverside

// Init
params [
	["_mode", 0, [0]],
	["_winner", objNull, [objNull]],
	["_locationID", -1, [0]]
];

// Error check
if !(_mode in [1, 2]) exitWith {};

// Switch mode
switch (_mode) do {

	// Admin start case
	case 1: {

		// Error checks
		if (serverTime >= ((serverStartTime + serverCycleLength) - 1200)) exitWith {
			[[0, 1], "It is too close to restart to do this event type."] remoteExec ["life_fnc_broadcast", (allPlayers select {(getPlayerUID _x) in SRV_adminList})];
		};

		if (_locationID isEqualTo -1) exitWith {};
		private _location = (["getLocationByID", _locationID] call life_fnc_eventCfg) select 2;

		if (({_x distance _location < 300} count allPlayers) > 0) exitWith {[[0, 1], "There are players in range of this admin event, the start will be aborted."] remoteExec ["life_fnc_broadcast", (allPlayers select {(getPlayerUID _x) in SRV_adminList})];};

		// Init
		// [inProgress, started, eventID, locationID]
		SRV_adminEvent = [true, false, 1, _locationID, 0];
		publicVariable "SRV_adminEvent";

		["important_alert", ["1499966014027464863", "Admin Event Alert", format ["An admin has started the Gun Game Event on Server %1!", ASY_Server], "FF9900"]] call DiscordEmbedBuilder_fnc_buildCfg; // Discord role: Server Event

		// Ask players to join
		["ADMIN EVENT: Press 9 to join the Gun Game Event! You have 30 seconds to join! Your physical gear and position will return after the event. Your y-inventory will not return, so store it! Event disruption is a bannable offense.", "event"] remoteExec ["life_fnc_handleMessage", civilian];

		uiSleep 30;

		// Disallow join in progress
		SRV_adminEvent = [true, true, 1, _locationID, 0];
		publicVariable "SRV_adminEvent";

		// Temporary 300m redzone
		createMarkerLocal ["GunGame1", _location];
		"GunGame1" setMarkerShapeLocal "ELLIPSE";
		"GunGame1" setMarkerSizeLocal [300, 300];
		"GunGame1" setMarkerTypeLocal "mil_dot";
		"GunGame1" setMarkerBrushLocal "SolidBorder";
		"GunGame1" setMarkerColorLocal "ColorOPFOR";
		"GunGame1" setMarkerText "Gun Game Event";

		createMarkerLocal ["GunGame2", _location];
		"GunGame2" setMarkerShapeLocal "ICON";
		"GunGame2" setMarkerTypeLocal "mil_dot";
		"GunGame2" setMarkerColorLocal "ColorBlack";
		"GunGame2" setMarkerText "Gun Game Event";

		// Not enough players check
		if (count (SRV_eventParticipants select {isPlayer _x && !(isNull _x)}) < 10) exitWith {

			// Reset variables
			SRV_adminEvent = [false, false, -1, nil, serverTime];
			publicVariable "SRV_adminEvent";
			SRV_eventParticipants = [];

			// Delete redzone
			deleteMarker "GunGame1";
			deleteMarker "GunGame2";

			[[0, 1], "There were not enough players to start the event"] remoteExec ["life_fnc_broadcast", civilian];
		};
	};

	// Winner case
	case 2: {

		if !(SRV_adminEvent select 0) exitWith {};

		// Init
		private _reward = 50000;

		// Broadcast winners name
		[[0, 1], format ["%1 has won the Gun Game Event!", name _winner]] remoteExec ["life_fnc_broadcast", civilian];
		[[2, _reward, "gunGame"], "life_fnc_adjustMoney", _winner] spawn life_fnc_MP;
		[format ["You have been rewarded with $%1 for your gun game win!", [_reward] call life_fnc_numberText], "basic"] remoteExec ["life_fnc_handleMessage", _winner];
		["gungamewon", 1] remoteExec ["life_fnc_statArrUpdate", _winner];

		// Delete redzone
		deleteMarker "GunGame1";
		deleteMarker "GunGame2";

		// Cleanup
		{_x setUnitLoadout [[],[],[],["U_C_Poloshirt_salmon",[]],[],[],"","",[],["ItemMap","","","ItemCompass","ItemWatch",""]];} forEach SRV_eventParticipants;

		// Reset variables
		SRV_adminEvent = [false, false, -1, nil, serverTime];
		publicVariable "SRV_adminEvent";
		SRV_eventParticipants = [];
	};

	default {};
};
format ["-ADMINEVENT- -LOGGED(%1)- Gun Game Event Completed", ASY_Server] call A3Log;