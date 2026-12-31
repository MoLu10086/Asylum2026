// File: fn_eventPurgeSRV.sqf
// Author: ObiWoki
// Description: Setup purge server sided

// Init
params [
	["_locationID", -1, [0]]
];

// Error checks
if (serverTime >= ((serverStartTime + serverCycleLength) - 900)) exitWith {
	[[0, 1], "It is too close to restart to do this event type."] remoteExec ["life_fnc_broadcast", (allPlayers select {(getPlayerUID _x) in SRV_adminList})];
};

if (_locationID isEqualTo -1) exitWith {};
private _locationData = (["getLocationByID", _locationID] call life_fnc_eventCfg);
private _location = _locationData select 2;

SRV_adminEvent = [true, true, 5, _locationID, 0];
publicVariable "SRV_adminEvent";

["important_alert", ["1499966014027464863", "Admin Event Alert", format ["An admin has started the Purge Event on Server %1! Head to the marked zone now.", ASY_Server], "FF9900"]] call DiscordEmbedBuilder_fnc_buildCfg; // Discord role: Server Event

// Temporary 500 redzone
createMarkerLocal ["PurgeRedzone", _location];
"PurgeRedzone" setMarkerShapeLocal "ELLIPSE";
"PurgeRedzone" setMarkerSizeLocal [500, 500];
"PurgeRedzone" setMarkerTypeLocal "mil_dot";
"PurgeRedzone" setMarkerBrushLocal "SolidBorder";
"PurgeRedzone" setMarkerColorLocal "ColorOPFOR";
"PurgeRedzone" setMarkerText "Purge Event zone";

createMarkerLocal ["PurgeDot", _location];
"PurgeDot" setMarkerShapeLocal "ICON";
"PurgeDot" setMarkerTypeLocal "mil_dot";
"PurgeDot" setMarkerColorLocal "ColorBlack";
"PurgeDot" setMarkerText "Purge Event zone";

[[], "initClient", false] remoteExec ["life_fnc_eventPurgeClient", allPlayers];
format ["-ADMINEVENT- -LOGGED(%1)- Purge event started", ASY_Server] call A3Log;