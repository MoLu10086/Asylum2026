// Author: Pizza Man
// File: fn_eventBRSRV.sqf
// Description: Battle royal event serverside.

// Init
params [
	["_locationID", -1, [0]]
];

if (_locationID isEqualTo -1) exitWith {};
private _location = (["getLocationByID", _locationID] call life_fnc_eventCfg) select 2;

if (({_x distance _location < 300} count allPlayers) > 0) exitWith {[[0, 1], "There are players in range of this admin event, the start will be aborted."] remoteExec ["life_fnc_broadcast", (allPlayers select {(getPlayerUID _x) in SRV_adminList})];};

// Init
private _reward = 50000;

// [inProgress, started, eventID, locationID]
SRV_adminEvent = [true, false, 2, _locationID, 0];
publicVariable "SRV_adminEvent";

["important_alert", ["1499966014027464863", "Admin Event Alert", format ["An admin has started the Battle Royale Event on Server %1!", ASY_Server], "FF9900"]] call DiscordEmbedBuilder_fnc_buildCfg; // Discord role: Server Event

// Ask players to join
["ADMIN EVENT: Press 9 to join the Battle Royale Event! You have 30 seconds to join! Your physical gear and position will return after the event. Your y-inventory will not return, so store it! Event disruption is a bannable offense.", "event"] remoteExec ["life_fnc_handleMessage", civilian];

// Sleep
uiSleep 30;

// Disallow join in progress
SRV_adminEvent = [true, true, 2, _locationID, 0];
publicVariable "SRV_adminEvent";

// Event information
private _stages = [300, 200, 100, 50, 15, 1];
private _centerPosition = _location;
private _startingRadius = _stages select 0;

// Create battle area marker
private _safeZoneMarker = createMarkerLocal ["AE_BattleRoyale_Zone", _centerPosition];
_safeZoneMarker setMarkerSizeLocal [_startingRadius, _startingRadius];
_safeZoneMarker setMarkerBrushLocal "SolidBorder";
_safeZoneMarker setMarkerColorLocal "ColorOPFOR";
_safeZoneMarker setMarkerShape "ELLIPSE";
private _safeZoneMarker2 = createMarkerLocal ["AE_BattleRoyale_Zone2", _location];
_safeZoneMarker2 setMarkerShapeLocal "ICON";
_safeZoneMarker2 setMarkerTypeLocal "mil_dot";
_safeZoneMarker2 setMarkerColorLocal "ColorBlack";
_safeZoneMarker2 setMarkerText "Battle Royale Event";

// Winner check
[_reward] spawn{

	// Init
	params [
		["_reward", 0, [0]]
	];

	// Wait for 1 person alive
	waitUntil {uiSleep 0.75; ((count (SRV_eventParticipants select {isPlayer _x})) isEqualTo 1)};
	private _winner = (SRV_eventParticipants select {isPlayer _x}) select 0;

	// Declare winner
	[[0, 1], format ["%1 has won the Battle Royale!", name _winner]] remoteExec ["life_fnc_broadcast", civilian];
	[[2, _reward, "battleRoyale"], "life_fnc_adjustMoney", _winner] spawn life_fnc_MP;
	[format ["You have been rewarded with $%1 for your battle royale win!", [_reward] call life_fnc_numberText], "basic"] remoteExec ["life_fnc_handleMessage", _winner];
	["battleroyalewon", 1] remoteExec ["life_fnc_statArrUpdate", _winner];
	uiSleep 5;
	_winner setDamage 1;

	// Reset vars
	SRV_adminEvent = [false, false, -1, nil, serverTime];
	publicVariable "SRV_adminEvent";
	SRV_eventParticipants = [];
};

[] spawn{

	// Broadcast players left
	for "_i" from 0 to 1 step 0 do {

		// Exit loop
		if !(SRV_adminEvent select 0) exitWith {};
		if (SRV_eventParticipants isEqualTo []) exitWith {};

		// Send message
		[[0, 1], format ["%1 players remaining", count (SRV_eventParticipants select {isPlayer _x})]] remoteExec ["life_fnc_broadcast", SRV_eventParticipants];
		uiSleep 30;
	};
};

// Circle shrink cycles
for "_index" from 1 to ((count _stages) - 1) do {

	// Exit conditions
	if ((getMarkerPos _safeZoneMarker) isEqualTo [0, 0, 0]) exitWith {};
	if ((count (SRV_eventParticipants select {isPlayer _x})) isEqualTo 0) exitWith {};

	// Init
	private _currentMarkerRaidus = (getMarkerSize _safeZoneMarker) select 0;
	private _newMarkerRadius = _stages select _index;

	// Create next battle area marker
	private _safeZoneMarkerPreview = createMarker ["AE_BattleRoyale_Zone_Preview", _centerPosition];
	_safeZoneMarkerPreview setMarkerSize [_newMarkerRadius, _newMarkerRadius];
	_safeZoneMarkerPreview setMarkerBrush "SolidBorder";
	_safeZoneMarkerPreview setMarkerColor "ColorWhite";
	_safeZoneMarkerPreview setMarkerShape "ELLIPSE";
	_safeZoneMarkerPreview setMarkerAlpha 0.25;

	// Intermission
    [[0, 1], "The circle will shrink in 90 seconds!"] remoteExec ["life_fnc_broadcast", SRV_eventParticipants];
    uiSleep 90;
    [[0, 1], "The circle is shrinking!"] remoteExec ["life_fnc_broadcast", SRV_eventParticipants];

	// Shrink info
	private _shrinkDuration = 30 / _index;
	private _shrinkEndTime = serverTime + _shrinkDuration;
	private _shrinkAmount = _currentMarkerRaidus - _newMarkerRadius;

	for "_i" from 0 to 1 step 0 do {
		// Exit conditions
		if ((getMarkerPos _safeZoneMarker) isEqualTo [0, 0, 0]) exitWith {};
		if (serverTime >= _shrinkEndTime) exitWith {};
		if ((count (SRV_eventParticipants select {isPlayer _x})) isEqualTo 0) exitWith {};

		// Figure new marker radius
		private _shrinkTimeLeft = _shrinkEndTime - serverTime;
		private _markerRadius = _newMarkerRadius + (_shrinkAmount * (_shrinkTimeLeft / _shrinkDuration));

		// Adjust the current marker's size
		_safeZoneMarker setMarkerSize [_markerRadius, _markerRadius];

		// Loop perf
		uiSleep 0.01;
	};

	// Delete preview
	if !((getMarkerPos _safeZoneMarkerPreview) isEqualTo [0, 0, 0]) then {deleteMarker _safeZoneMarkerPreview};
};

// Cleanup markers
deleteMarker _safeZoneMarker;
deleteMarker _safeZoneMarker2;
format ["-ADMINEVENT- -LOGGED(%1)- Battle Royale Event Completed", ASY_Server] call A3Log;
