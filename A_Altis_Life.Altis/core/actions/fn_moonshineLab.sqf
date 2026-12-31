// File: fn_moonshineLab.sqf
// Author: Mr. Slick
// Description: Toggles a mobile distillery (White lightning) lab on and off

params [
	["_vehicle", objNull, [objNull]]
];

if (isNull _vehicle) exitWith {systemChat "Error! Null vehicle.";};
if !(alive _vehicle) exitWith {systemChat "Error! Dead vehicle.";};
if (player distance2D _vehicle > 7) exitWith {systemChat "Error! Too far away."};
if (life_action_in_use) exitWith {};

// Looping safety checks
private _exit = false;

{
	if (_vehicle distance (getMarkerPos _x) < 1000) exitWith {_exit = true;};
} forEach ["city","city_athira","city_pyrgos","city_sofia"];
if (_exit) exitWith {["Starting a distillery this close to a city would be unwise.","basic"] spawn life_fnc_handleMessage;};

for "_i" from 1 to 25 do {
	if (_vehicle distance (getMarkerPos format ["dp_1_%1", _i]) < 300) exitWith {_exit = true;};
};
if (_exit) exitWith {["I think the delivery man is watching you. Did he just call the cops?","basic"] spawn life_fnc_handleMessage;};

{
	// Current result is saved in variable _x
	private _housePosition = parseSimpleArray (_x select 0);
	if (_vehicle distance _housePosition < 400) exitWith {_exit = true;};

} forEach life_houses;

{
	if (player distance (getMarkerPos _x) < 400) exitWith {_exit = true;};
} forEach life_sharedHouseMarkerArray;

if (_exit) exitWith {["You can not start a distillery so close to a house you can access","basic"] spawn life_fnc_handleMessage;};

// non looping safety checks
if (_vehicle distance (getMarkerPos "gang_fortress_marker") < 500) exitWith {["The enemy gangs are lurking, starting up a distillery here wouldn't be smart.","basic"] spawn life_fnc_handleMessage;};
if (_vehicle distance (getMarkerPos "arms_island_crank") < 3200) exitWith {["The arms dealers don't like moonshiners around, starting a distillery here is not possible.","basic"] spawn life_fnc_handleMessage;};
if (_vehicle distance (getMarkerPos "skull_island_crank") < 600) exitWith {["The spirits of those who have been sacrificed can not be desecrated in this manner. Try starting the distillery elsewhere.","basic"] spawn life_fnc_handleMessage;};
if (_vehicle distance (getMarkerPos "courtroom") < 300) exitWith {["Really???","basic"] spawn life_fnc_handleMessage;};
if (_vehicle distance (getMarkerPos "Respawn_west") < 1000) exitWith {["Really???","basic"] spawn life_fnc_handleMessage;};
if (_vehicle distance (getMarkerPos "admin_island") < 1000) exitWith {["This island is not a suitable place to distill.","basic"] spawn life_fnc_handleMessage;};
if (_vehicle distance (getMarkerPos "oilrig_1") < 500) exitWith {["You would have to be drunk on this stuff to think this is a good idea.","basic"] spawn life_fnc_handleMessage;};
if (count (nearestObjects [_vehicle, ["Land_i_Shed_Ind_F", "Land_u_Shed_Ind_F"], 20]) > 0) exitWith {["You cannot prep your distillery this close to an industrial shed!","basic"] spawn life_fnc_handleMessage;};
if ({_vehicle distance getMarkerPos format ["police_hq_%1",_x] < 300} count [1,2,3,4,5,6,7] > 0) exitWith {["You want to go to jail right?","basic"] spawn life_fnc_handleMessage;};
if (_vehicle distance (nearestBuilding _vehicle) <= 40) exitWith {["You're too close to a building to be messing with a mobile distillery.","basic"] spawn life_fnc_handleMessage};
if (surfaceIsWater (getPosATL _vehicle)) exitWith {["You cannot setup the lab in water.","basic"] spawn life_fnc_handleMessage;};
if (_vehicle distance (getMarkerPos "casino_marker") < 250) exitWith {["Gambling with life? The Casino bouncer would kill you if you tried this here.","basic"] spawn life_fnc_handleMessage;};

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;
_progress progressSetPosition 0.01;
private _cP = 0.01;

private _success = false;

if !(_vehicle getVariable ["ga_labMode", false]) then {
	["The distillery is warming up.","basic"] spawn life_fnc_handleMessage;

	private _text = "Warming up the distillery";
	_pgText ctrlSetText format ["%2 (1%1)...","%",_text];

	life_is_processing = true;
	life_action_in_use = true;
	_vehicle enableRopeAttach false;

	private _sleep = 0.3;
	for "_i" from 0 to 1 step 0 do {
		uiSleep _sleep;
		_cP = _cP + 0.01;
		_progress progressSetPosition _cP;
		_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
		if (_cP >= 1) exitWith {_success = true;};
		if (player distance _vehicle > 10) exitWith { ["You need to stay within 10m to warm up the distillery.","basic"] spawn life_fnc_handleMessage; };
		if !(life_action_in_use) exitWith {["Action cancelled. Aborted distillery warm up!","basic"] spawn life_fnc_handleMessage;};
		if !(alive player) exitWith {["You need to be alive to warm up the distillery.","basic"] spawn life_fnc_handleMessage;};
		if (speed _vehicle > 1) exitWith {["Moving this will make it explode!","basic"] spawn life_fnc_handleMessage;};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	life_is_processing = false;
	life_action_in_use = false;
	if !(_success) exitWith {};
	_vehicle setHit [getText (configfile >> "CfgVehicles" >> typeOf _vehicle >> "HitPoints" >> "HitEngine" >> "name"), 1];
	_vehicle setVariable ["ga_labMode", true, true];

	[_vehicle] spawn{
		params ["_vehicle"];

		private _labPos = getPosATL _vehicle;

		// Check for moving crank lab
		while {_vehicle getVariable ["ga_labMode", false] && alive _vehicle && !(isNull _vehicle)} do {
			if (speed _vehicle > 1 || (_vehicle distance2D _labPos) > 7) exitWith {
				_vehicle setHit [getText (configfile >> "CfgVehicles" >> typeOf _vehicle >> "HitPoints" >> "HitEngine" >> "name"), 1];
				_vehicle setVariable ["ga_labMode", false, true];
				_vehicle enableRopeAttach false;
				["The distillery shut down while being moved!","basic"] spawn life_fnc_handleMessage;
			};
			uiSleep 4;
		};
	};

	// Generate crank smoke serverside
	[[_vehicle, "crankSmoke"], "TON_fnc_srvObjectMonitor", 2, false, false] spawn life_fnc_MP;
} else {
	["You are breaking down the distillery equipment.","basic"] spawn life_fnc_handleMessage;

	private _text = "Breaking down the distillery";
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
		if (player distance _vehicle > 10) exitWith { ["You need to stay within 10m to break down the distillery.","basic"] spawn life_fnc_handleMessage; };
		if !(life_action_in_use) exitWith {["Action cancelled. You didn't break down the distillery!","basic"] spawn life_fnc_handleMessage;};
		if !(alive player) exitWith {["You need to be alive to break down the distillery.","basic"] spawn life_fnc_handleMessage;};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	life_is_processing = false;
	life_action_in_use = false;
	if !(_success) exitWith {};

	_vehicle setVariable ["ga_labMode", false, true];
	_vehicle setHit [getText (configfile >> "CfgVehicles" >> typeOf _vehicle >> "HitPoints" >> "HitEngine" >> "name"), 0];
};
