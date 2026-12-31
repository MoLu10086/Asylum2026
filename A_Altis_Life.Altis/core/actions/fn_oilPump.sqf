// File: fn_oilPump.sqf
// Author: Gnashes
// Description: Toggles oil truck pumps on and off

params [
	["_vehicle",objNull,[objNull]]
];

if (isNull _vehicle || life_action_in_use) exitWith {};
if !(alive _vehicle) exitWith {};
if (player distance2D _vehicle > 7) exitWith {["You are too far from the vehicle!", "basic"] spawn life_fnc_handleMessage;};
if ({player distance getMarkerPos format ["oil_%1",_x] < 150} count [1,2,3,4,5] isEqualTo 0) exitWith {["You can't drill for oil at this location!", "basic"] spawn life_fnc_handleMessage;};

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;
_progress progressSetPosition 0.01;
private _cP = 0.01;
private _success = false;

[_vehicle, 1200] call life_fnc_setVehicleIdle;

if !(_vehicle getVariable ["ga_oilPump", false]) then {
	["The pump and drill are setting up.", "basic"] spawn life_fnc_handleMessage;

	private _text = "Setting up the drill and pump.";
	_pgText ctrlSetText format ["%2 (1%1)...","%",_text];

	life_is_processing = true;
	life_action_in_use = true;
	_vehicle enableRopeAttach false;

	private _sleep = 0.3;
	for "_i" from 0 to 1 step 0 do {
		uiSleep _sleep;
		_cP = _cP + 0.01;
		_progress progressSetPosition _cP;
		_pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
		if (_cP >= 1) exitWith {_success = true;};
		if (player distance _vehicle > 10) exitWith {["You need to stay within 10m to setup the drill.","basic"] spawn life_fnc_handleMessage;};
		if !(life_action_in_use) exitWith { ["Action cancelled. Aborted lab warm up!","basic"] spawn life_fnc_handleMessage;};
		if !(alive player) exitWith {["You need to be alive to setup the drill.","basic"] spawn life_fnc_handleMessage;};
		if (count(crew _vehicle) > 0) exitWith {["No one should be inside the truck without special gear.","basic"] spawn life_fnc_handleMessage;};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	life_is_processing = false;
	life_action_in_use = false;
	if !(_success) exitWith {};
	_vehicle setHit [getText (configfile >> "CfgVehicles" >> typeOf _vehicle >> "HitPoints" >> "HitEngine" >> "name"), 1];
	_vehicle setVariable ["ga_oilPump", true, true];
} else {
	["You are retracting the drill.", "basic"] spawn life_fnc_handleMessage;
	private _text = "Retracting the Drill.";
	_pgText ctrlSetText format ["%2 (1%1)...","%",_text];

	life_is_processing = true;
	life_action_in_use = true;
	_vehicle enableRopeAttach true;
	private _sleep = 0.1;

	for "_i" from 0 to 1 step 0 do {
		uiSleep _sleep;
		_cP = _cP + 0.01;
		_progress progressSetPosition _cP;
		_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
		if (_cP >= 1) exitWith {_success = true;};
		if (player distance _vehicle > 10) exitWith { ["You need to stay within 10m to setup the drill.","basic"] spawn life_fnc_handleMessage; };
		if !(life_action_in_use) exitWith { ["Action cancelled. Aborted lab warm up!","basic"] spawn life_fnc_handleMessage; };
		if !(alive player) exitWith { ["You need to be alive to retract the drill.","basic"] spawn life_fnc_handleMessage; };
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	life_is_processing = false;
	life_action_in_use = false;
	if !(_success) exitWith {};
	(_vehicle setVariable ["ga_oilPump", false, true]);
	_vehicle setHit [getText (configfile >> "CfgVehicles" >> typeOf _vehicle >> "HitPoints" >> "HitEngine" >> "name"), 0];
};
