#include "..\..\macro.h"
// File: fn_settingsInit.sqf

// Init
// See core\configuration.sqf for the AsylumClientSettings index list
private _clientSettings = profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings];
private _markerSettings = profileNamespace getVariable ["AsylumMarkerSettings", life_markerDefaultSettings];

// Check if new client settings have been added, if so add them to the saved settings
if !((count _clientSettings) isEqualTo (count life_clientDefaultSettings)) then {
	private _missingSettings = life_clientDefaultSettings select [count _clientSettings, (count life_clientDefaultSettings) - 1];
	_clientSettings append _missingSettings;
	profileNamespace setVariable ["AsylumClientSettings", _clientSettings];
};

// Check if new marker settings have been added, if so add them to the saved marker settings
if !((count _markerSettings) isEqualTo (count life_markerDefaultSettings)) then {
	private _missingSettings = life_markerDefaultSettings select [count _markerSettings, (count life_markerDefaultSettings) - 1];
	_markerSettings append _missingSettings;
	profileNamespace setVariable ["AsylumMarkerSettings", _markerSettings];
};

// Check for possible cheating
private _corruptSettings = [];

{

	// Init
	_x params ["_value"];

	// Double check settings
	private _passed = switch (true) do {
		case (_forEachIndex isEqualTo 0): {((life_wallpapers findIf {(_value isEqualTo (_x select 0)) && (call (_x select 3))}) >= 0)};
		case (_forEachIndex isEqualTo 7): {(!(_value) || (call (life_adminLevel) >= 3))};
		default {true};
	};

	// Check type of value
	private _passed = if (!isNil "_x" && {_value isEqualType (life_clientDefaultSettings select _forEachIndex)}) then [{_passed}, {false}];

	// Add to corrupt settings
	if !(_passed) then {
		_corruptSettings pushBack [_forEachIndex, life_clientDefaultSettings select _forEachIndex];

		[player, [303, "AsylumClientSettings", _forEachIndex, str _value]] remoteExec ["TON_fnc_wacClient", 2];
	};
} forEach _clientSettings;

// Set corrupted settings to default
{_clientSettings set [_x select 0, _x select 1]} forEach _corruptSettings;

{

	// Check if value is a number
	if (_x isEqualType 1) then {

		// Check if value falls out of range
		if ((_x > 1) || (_x < 0)) then {_markerSettings set [_forEachIndex, 1]};
	} else {_markerSettings set [_forEachIndex, 1]};
} forEach _markerSettings;

// Update namespace
profileNamespace setVariable ["AsylumClientSettings", _clientSettings];
profileNamespace setVariable ["AsylumMarkerSettings", _markerSettings];

// Set namespace to global variables
life_wallpaper = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 0;
tawvd_foot = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 1;
tawvd_car = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 2;
tawvd_air = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 3;
life_volume = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 4;

life_isRingEnabled = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 5;
life_envSounds = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 6;
life_scrollDisabled = false;
life_hexMode = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 8;
life_showTitle = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 9;
life_earplugsToggle = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 10;
life_incomingCallsIgnored = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 11;
life_gangInvitesIgnored = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 12;
life_ambientLifeEnabled = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 13;
life_isCustomHexesEnabled = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 14;
life_enableDomHUD = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 15;
life_enableDomHUDIcons = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 16;
life_enableFlagIcons = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 17;
life_enableAsylumPlusIcon = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 18;
life_enableKillNotifications = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 19;
life_nightBrightness = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 20;
life_enableGroupHud = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 21;
life_enableInteractiveLockpicking = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 22;
life_compassHudToggle = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 23;
life_vehicleChatSwitch = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 24;
life_civSpawnNvgBino = (profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings]) select 25;


["init"] call life_fnc_brightNight;

tawvd_addon_disable = true;
life_playerTags = true;
life_sidechat = true;

if (life_hexMode) then {
	[] spawn life_fnc_coloredHexes;
};

// Set variable to show/hide Asylum Plus icon on init
player setVariable ["ga_ShowAsylumPlusIcon", life_enableAsylumPlusIcon, true];

// Figure environment sound
enableEnvironment [life_ambientLifeEnabled, life_envSounds];

{
	// Set marker transparency variables
	missionNamespace setVariable [_x, (profileNamespace getVariable ['AsylumMarkerSettings', life_markerDefaultSettings]) select _forEachIndex];
} forEach ["Marker_Town","Marker_Cop","Marker_Race","Marker_Illegal","Marker_Reb","Marker_DMV","Marker_Gas","Marker_Legal","Marker_DPs","Marker_Turfs","Marker_Garage","Marker_PlayerHouse","Marker_Misc"];

[] spawn{

	{
		private _marker = _x;

		// Admin event markers set their own visibility, they aren't one of the player's marker categories
		if (["adminspawn_", "event_marker", "admin_tracker_"] findIf {(_marker find _x) isEqualTo 0} > -1) then {continue};

		// Find marker by color
		private _alpha = switch (MarkerColor _x) do {
			case ("ColorGreen");
			case ("ColorWhite"): {Marker_Town};
			case ("ColorWEST"): {Marker_Cop};
			case ("ColorBrown"): {Marker_Race};
			case ("ColorRed"): {Marker_Illegal};
			case ("ColorEAST"): {Marker_Reb};
			case ("ColorBlue"): {Marker_DMV};
			case ("ColorGUER"): {Marker_Gas};
			case ("ColorYellow");
			case ("ColorCIV"): {Marker_Legal};
			case ("ColorKhaki"): {Marker_DPs};
			case ("ColorUNKNOWN"): {Marker_Turfs};
			case ("ColorOrange"): {Marker_Garage};
			case ("ColorBlack"): {Marker_Misc};
			default {0};
		};

		// Check if markers is player house
		if !((_x find "phouse_") >= 0) then {_x setMarkerAlphaLocal _alpha} else {_x setMarkerAlphaLocal Marker_PlayerHouse};
	} forEach allMapMarkers;
};
