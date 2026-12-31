
// File: fn_doesGangGetCartelBenefits.sqf
// Author: Pizza Man
// Description: Check if a particular gang benefits from a particular cartel

// Exit if default variable values are used
params [["_gang_id", -1], ["_cartel_flag", objNull]];
if ((_gang_id isEqualTo -1) || (_cartel_flag isEqualTo objNull)) exitWith {false};

// Get the flag cap data
private _cap_data = _cartel_flag getVariable ["ga_capData", [0, "Neutral", 0.5]];
_cap_data params ["_flag_gang_id", "_", "_"];

// Check if the gang owns the cartel flag
if (_gang_id isEqualTo _flag_gang_id) exitWith {true};

// Get the cartel's recent owners
private _gangs_that_recently_captured = _cartel_flag getVariable ["ga_recent_full_captures", []];

// Exclude any captures that are older than 15 minutes
_gangs_that_recently_captured = _gangs_that_recently_captured select {((_x select 1) + (call life_cartel_benefits_duration)) > serverTime};

// Find the gang id in the recent captures
private _gang_index_in_recent_captures = _gangs_that_recently_captured findIf {(_x select 0) isEqualTo _gang_id};

// Check if the gang is in the recent captures
if (_gang_index_in_recent_captures isNotEqualTo -1) exitWith {true};

// ...
false;
