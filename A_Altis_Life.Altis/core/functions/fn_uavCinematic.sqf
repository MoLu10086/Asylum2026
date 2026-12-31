// File: fn_uavCinematic.sqf
// Author: Thomas, modified by Riccardo and Henry
// Description: Play a fake UAV observational sequence which serves as an establishing shot.

// Parameters:
// _this select 0: ARRAY - Target position
// _this select 1: NUMBER - Time (in seconds) for effect to last, must be 0 if condition check is to be used
// _this select 2 (Optional): BOOL - Condition to check for true to terminate effect, must be in inside code brackets {}
// _this select 3 (Optional): STRING - Text to display
// _this select 4 (Optional): NUMBER - Altitude (in meters)
// _this select 5 (Optional): NUMBER - Radius of the circular movement (in meters)
// _this select 6 (Optional): NUMBER - Viewing angle (in degrees) to start at
// _this select 7 (Optional): NUMBER - Direction of camera movement (0: anti-clockwise, 1: clockwise, default: random)
// [getPos player, 10, true, "This is a UAV camera test"] spawn life_fnc_uavCinematic;

// Init
params [
	["_target", [0, 0, 0], [[]]],
	["_time", 0, [0]],
	["_condition", {true}, [{}]],
	["_text", "", [""]],
	["_altitude", 100, [0]],
	["_radius", 200, [0]],
	["_angle", random 360, [0]],
	["_direction", round random 1, [0]]
];

// Init start time
private _startTime = time;

// Fade out to black
cutText ["", "BLACK OUT", 1];

uiSleep 2;

// Create camera
private _uavCamera = "Camera" camCreate [10,10,10];
_uavCamera cameraEffect ["INTERNAL", "BACK"];
cameraEffectEnableHUD true;

// Find target position
private _coords = [_target, _radius, _angle] call BIS_fnc_relPos;
_coords set [2, _altitude];

_uavCamera camPrepareTarget _target;
_uavCamera camPreparePos _coords;
_uavCamera camPrepareFOV 0.700;
_uavCamera camCommitPrepared 0;

// Timeout the preload after 3 seconds
_uavCamera camPreload 3;

// Apply post-process effects
private _ppColor = ppEffectCreate ["colorCorrections", 1999];
_ppColor ppEffectEnable true;
_ppColor ppEffectAdjust [1, 1, 0, [1, 1, 1, 0], [0.8, 0.8, 0.8, 0.65], [1, 1, 1, 1.0]];
_ppColor ppEffectCommit 0;
private _ppGrain = ppEffectCreate ["filmGrain", 2012];
_ppGrain ppEffectEnable true;
_ppGrain ppEffectAdjust [0.1, 1, 1, 0, 1];
_ppGrain ppEffectCommit 0;

// Cinema border
showCinemaBorder true;

// Wait for the camera to load
waitUntil {camPreloaded _uavCamera};
switchCamera _uavCamera;
if (sunOrMoon < 0.5) then {camUseNVG true;};
cutText ["", "BLACK IN", 4];

// UAV sounds
[_uavCamera] spawn{

	// Init
	params [
		["_uavCamera", objNull, [objNull]]
	];

	// Determine duration
	private _sound = "UAV_loop";
	private _duration = getNumber (configFile >> "CfgSounds" >> _sound >> "duration");

	while {!(isNull _uavCamera)} do {
		_uavCamera say _sound;
		uiSleep _duration;
	};
};

// Random sounds
[_uavCamera] spawn{

	// Init
	params [
		["_uavCamera", objNull, [objNull]]
	];

	while {!(isNull _uavCamera)} do {

		// Choose random sound
		private _sound = format ["UAV_0%1", round (1 + random 8)];
		private _duration = getNumber (configFile >> "CfgSounds" >> _sound >> "duration");

		_uavCamera say _sound;

		uiSleep (_duration + (5 + random 5));
	};
};

// Move camera in a circle
[_uavCamera, _target, _altitude, _radius, _angle, _direction] spawn{

	// Init
	params [
		["_uavCamera", objNull, [objNull]],
		["_target", [0, 0, 0], [[]]],
		["_altitude", 100, [0]],
		["_radius", 200, [0]],
		["_angle", random 360, [0]],
		["_direction", round random 1, [0]]
	];

	while {!(isNull _uavCamera)} do {

		// Rotate camera
		private _coords = [_target, _radius, _angle] call BIS_fnc_relPos;
		_coords set [2, _altitude];

		_uavCamera camPreparePos _coords;
		_uavCamera camCommitPrepared 0.5;

		waitUntil {camCommitted _uavCamera};

		_uavCamera camPreparePos _coords;
		_uavCamera camCommitPrepared 0;

		_angle = if (_direction == 0) then {_angle - 0.75} else {_angle + 0.75};
	};
};

// Display text
if !(_text isEqualTo "") then {

	private _missionStartTimeYear = systemTimeUTC select 0;
	private _missionStartTimeMonth = systemTimeUTC select 1;
	private _missionStartTimeDay = systemTimeUTC select 2;

	private _date = format ["%1 %2/%3/%4", ASY_DayName, _missionStartTimeMonth, _missionStartTimeDay, _missionStartTimeYear];

	_text = [
		[_date + " ", ""],
		["", "<br/>"],
		[_text, ""]
	];

	[_text, 0.015 * safeZoneW + safeZoneX, 0.015 * safeZoneH + safeZoneY, false, "<t align = 'left' size = '1.0' font = 'PuristaLight'>%1</t>"] spawn BIS_fnc_typeText2;
};

// Wait to end effect
if (_time isEqualTo 0) then {
	waitUntil {uiSleep 0.5; call _condition};
} else {
	waitUntil {time > _startTime + _time};
};

// Fade out
cutText ["", "BLACK OUT", 1];
uiSleep 1;

// Destroy camera
_uavCamera cameraEffect ["TERMINATE", "BACK"];
camUseNVG false;
camDestroy _uavCamera;
player switchCamera "INTERNAL";
cutText ["", "BLACK IN", 2];

// Destroy ppEffects
ppEffectDestroy _ppColor;
ppEffectDestroy _ppGrain;
