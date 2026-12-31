// File: fn_handleAdminEvent.sqf
// Author: Henry
// Description: Handles event starts

// Init display vars
disableSerialization;

private _display = findDisplay 12900;
if (isNull _display) exitWith {["Admin menu not open.", "basic"] spawn life_fnc_handleMessage;};

private _eventList = _display displayCtrl 3901;
private _locationList = _display displayCtrl 3902;

if ((lbCurSel _eventList) isEqualTo -1) exitWith {["You must select an event to host.", "basic"] spawn life_fnc_handleMessage;};
if ((lbCurSel _locationList) isEqualTo -1) exitWith {["You must select a location to host the event.", "basic"] spawn life_fnc_handleMessage;};

if (SRV_adminEvent select 0) exitWith {["There is already an event in progress.", "basic"] spawn life_fnc_handleMessage;};
if (life_seasonalEvent select 0) exitWith {["A seasonal event is already in progress / about to start and therefore no events can be started", "basic"] spawn life_fnc_handleMessage;};

private _eventID = parseNumber (_eventList lbData (lbCurSel _eventList));
private _locationID = parseNumber (_locationList lbData (lbCurSel _locationList));

// Confirm
private _exit = false;
private _confirm = [
	"Do you want to start the event?",
	"Start Event",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;
if !(_confirm) then {_exit = true;};
if (_exit) exitWith {};

_locationID call ((["getEventByID", _eventID] call life_fnc_eventCfg) select 3);
