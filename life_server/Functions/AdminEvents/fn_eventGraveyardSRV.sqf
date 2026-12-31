// Author: Mr. Slick
// File: fn_eventGraveyardSRV.sqf
// Description: Starts 2020 Asylum Halloween Event serverside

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

		// [inProgress, started, eventID, locationID]
		SRV_adminEvent = [true, false, 4, _locationID, 0];
		publicVariable "SRV_adminEvent";

		["important_alert", ["1499966014027464863", "Admin Event Alert", format ["An admin has started the Halloween Graveyard Shift Event on Server %1!", ASY_Server], "FF9900"]] call DiscordEmbedBuilder_fnc_buildCfg; // Discord role: Server Event

		// Ask players to join
		["ADMIN EVENT: Press 9 to join the Halloween Graveyard Shift Event! You have 30 seconds to join! Your physical gear and position will return after the event. Your pre event y-inventory will not return, so store it! Event disruption is a bannable offense.", "event"] remoteExec ["life_fnc_handleMessage", civilian];

		uiSleep 30;

		// Disallow join in progress
		SRV_adminEvent = [true, true, 4, _locationID, 0];
		publicVariable "SRV_adminEvent";

		// Create marker name, and 150m cricle around graveyard
		createMarkerLocal ["graveyardshift1", _location];
		"graveyardshift1" setMarkerSizeLocal [150, 150];
		"graveyardshift1" setMarkerBrushLocal "Border";
		"graveyardshift1" setMarkerColorLocal "ColorOrange";
		"graveyardshift1" setMarkerShape "ELLIPSE";

		createMarkerLocal ["graveyardshift2", _location];
		"graveyardshift2" setMarkerShapeLocal "ICON";
		"graveyardshift2" setMarkerTypeLocal "mil_dot";
		"graveyardshift2" setMarkerColorLocal "ColorOrange";
		"graveyardshift2" setMarkerText "2020 Asylum Halloween Graveyard Event";

		// Not enough players check (5 is the limit)
		if (count (SRV_eventParticipants select {isPlayer _x && !(isNull _x)}) < 5) exitWith {

			uiSleep 5;

			// Reset variables
			SRV_adminEvent = [false, false, -1, nil, serverTime];
			publicVariable "SRV_adminEvent";
			SRV_eventParticipants = [];

			// Delete markers
			deleteMarker "graveyardshift1";
			deleteMarker "graveyardshift2";

			[[0, 1], "There were not enough players to start the event"] remoteExec ["life_fnc_broadcast", civilian];
		};

		[] spawn {
			waitUntil {SRV_adminEvent select 1};
			private _startTime = serverTime;

			for "_i" from 0 to 1 step 0 do {

				// If time exceeds 20 minutes, end event
				if ((serverTime - _startTime) > 1200) exitWith {
					[2, objNull] spawn TON_fnc_eventGraveyardSRV;
				};

				// No more players, so lets end this event
				if ((count (SRV_eventParticipants select {isPlayer _x})) isEqualTo 0) exitWith {
					[2, objNull] spawn TON_fnc_eventGraveyardSRV;
				};

				uiSleep 3.5;
			};
		};
	};

	// Winner case or ended by time exceeded
	case 2: {

		if !(SRV_adminEvent select 0) exitWith {};

		// Broadcast winners name
		if !(_winner isEqualTo objNull) then {
			[[0, 1], format ["%1 has won the Halloween Graveyard Shift Event!", name _winner]] remoteExec ["life_fnc_broadcast", civilian];
			["graveyardwon", 1] remoteExec ["life_fnc_statArrUpdate", _winner];
		};

		// Delete markers
		deleteMarker "graveyardshift1";
		deleteMarker "graveyardshift2";

		// Cleanup
		{_x setUnitLoadout [[],[],[],["U_C_Poloshirt_salmon",[]],[],[],"","",[],["ItemMap","","","ItemCompass","ItemWatch",""]];} forEach SRV_eventParticipants;

		// Reset variables
		SRV_adminEvent = [false, false, -1, nil, serverTime];
		publicVariable "SRV_adminEvent";
		SRV_eventParticipants = [];
	};

	default {};
};
format ["-RANDOMEVENT- -LOGGED(%1)- Graveyard Event Completed", ASY_Server] call A3Log;