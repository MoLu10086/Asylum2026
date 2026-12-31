//	File: fn_requestSwat
//	Author: Jesse "tkcjesse"

params [
	["_player", objNull, [objNull]],
	["_event", -1, [0]]
];
if (_event isEqualTo -1) exitWith {};

SRV_SWATEvent = _event;
private _text = switch (_event) do {
	case 0: {"Prison Break"};
	case 1: {"Federal Reserve"};
	case 2: {"Altis Bank"};
	case 3: {"APD Evidence Lockup"};
	// case 4: {"Altis Bank Robbery (Athira)"};
	case 5: {"Altis Shipping"};
	case 6: {"Mental Asylum"};
	case 7: {"Jewelry Emporium"};
	case 8: {"Sheik Abdul's Hideout"};
	case 9: {"Vinny's Hideout"};
	case 11: {"Mafia Compound"};
	case 12: {"Athira HQ"};
	case 13: {"Kavala HQ"};
	case 14: {"Pyrgos HQ"};
	case 15: {"Sofia HQ"};

	default {"Unknown"};
};

// Send out messages to all APD/AFD since requestSWAT is always called for every event.
[_text, "federaleventcop"] remoteExec ["life_fnc_handleMessage", west];
[_text, "federaleventmedic"] remoteExec ["life_fnc_handleMessage", independent];

// Get Group Count
private _groupCount = 1;
private _gangCount = 1;

if !(isNull _player) then {
	_groupCount = count units group _player;
	private _gangID = (_player getVariable ["gang_data", [-1]]) param [0, -1];
	if !(_gangID isEqualTo -1) then {
		_gangCount = count (allPlayers select {((_x getVariable ["gang_data", [-2]]) param [0, -2]) isEqualTo _gangID});
	};
};

// Get nearby players
private _nearbyUnits = switch (_event) do {
	case 0: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D [16767,13625,0] <= 625 && !(_x getVariable ["ga_arrested", false])})};
	case 1: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D [16079.7,17001.7,0] <= 500})};
	case 2: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D [14794.1,10757.3,0] <= 1000 /*&& !(surfaceIsWater getPos _x)*/})};
	case 3: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "armory_fence") <= 200}) + count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "armory_marker") <= 700})};
	case 5: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "life_convoy_start") <= 500})};
	case 6: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "life_mentalHospital") <= 400})};
	case 7: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "life_jewelryEmporiumMarker") <= 750})};
	case 8: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "mafia_pyrgos") <= 250})};
	case 9: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "mafia_kavala") <= 250})};
	case 11: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "marker_81") <= 250})};
	case 12: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "city_athira") <= 250})};
	case 13: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "city") <= 250})};
	case 14: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "city_pyrgos") <= 250})};
	case 15: {count (allPlayers select {side _x isEqualTo civilian && _x distance2D (getMarkerPos "city_sofia") <= 250})};
	default {1};
};

// LargeCaliberCount (only group is supported for now)
private _largeCaliberCount = 0;
{
	private _weapon = primaryWeapon _x;
	if ("AK12" in _weapon || "AKM" in _weapon || "RPK12" in _weapon || "SPAR_03" in _weapon ||
		"Zafir" in _weapon || "DMR_01" in _weapon || "DMR_03" in _weapon || "DMR_06" in _weapon ||
		"srifle_EBR" in _weapon || "Mk200" in _weapon) then {
		_largeCaliberCount = _largeCaliberCount + 1;
	}
} foreach (units group _player);

// 0.0 - 1.0 value
private _largeCaliberPercentage = (_largeCaliberCount / _groupCount);

private _copCount = count (allPlayers select {side _x isEqualTo west});
private _highestVal = selectMax [_nearbyUnits, _groupCount, _gangCount];

if (_highestVal <= 3) exitWith {};
//private _allowedCopsSWAT = if (((_copCount / 2) / _highestVal) > 1) then {_highestVal} else {ceil (_copCount / 2)};

private _allowedCopsSWAT = ceil (_highestVal / 2);
if (_allowedCopsSWAT <= 3) then { _allowedCopsSWAT = 4; };
if (_allowedCopsSWAT > 8) then { _allowedCopsSWAT = 8; };

private _allowedCopsEnhancedResponse = SelectMax [_allowedCopsSWAT, ceil(_allowedCopsSWAT * (_largeCaliberPercentage * (SRV_EnhancedResponseSettings select 0)))];

// Activate SWAT
[_text, "swat"] remoteExec ["life_fnc_handleMessage", west, "SWAT_JIP"];
SRV_activeSWAT = [_allowedCopsSWAT, 0];
publicVariable "SRV_activeSWAT";
SRV_activeEnhancedResponse = [_allowedCopsEnhancedResponse, 0];
publicVariable "SRV_activeEnhancedResponse";
SRV_SWATrequested = true;
publicVariable "SRV_SWATrequested";
SRV_EnhancedResponserequested = true;
publicVariable "SRV_EnhancedResponserequested";

// Wait for SWAT to not be needed or fill up roster
waitUntil {uiSleep 30; ((SRV_activeSWAT select 1) >= (SRV_activeSWAT select 0)) || !([] call life_fnc_activeFederalEvent)};

// Reward cops
private _cops = allPlayers select {side _x isEqualTo west};
private _copPayout = 20000;

if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0) && (random 3 < 1)) then {
	[2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
	[[0, 1], format ["You received $%1 for assisting the APD in countering this event.", [_copPayout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
};

// Remove SWAT JIP
SRV_SWATrequested = false;
publicVariable "SRV_SWATrequested";
SRV_EnhancedResponserequested = false;
publicVariable "SRV_EnhancedResponserequested";
SRV_activeSWAT = [0, 0];
publicVariable "SRV_activeSWAT";
SRV_activeEnhancedResponse = [0, 0];
publicVariable "SRV_activeEnhancedResponse";
remoteExecCall ["", "SWAT_JIP"];
[format ["The SWAT roster has been filled or SWAT is no longer needed at the %1.", _text], "copalert"] remoteExec ["life_fnc_handleMessage", west];
