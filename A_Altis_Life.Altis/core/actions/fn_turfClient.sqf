// File: fn_turfClient.sqf
// Author: Fitz
// Description: Clientside activation of Turf Capturability

params [
	["_flag", objNull, [objNull]]
];

private _cooldownEnd = _flag getVariable ["captureCooldownEnd", -1800];
if (_cooldownEnd > (serverTime - (60 * 30))) exitWith {[format ["This turf is currently cooling down from a recent capture, try again in %1 minutes.", ceil ((_cooldownEnd - (serverTime - (60 * 30))) / 60)], "basic"] spawn life_fnc_handleMessage;};
if (_flag getVariable ["turfActive", false]) exitWith {[format ["This turf is already active"], "basic"] spawn life_fnc_handleMessage;};

private _startPosition = getPosATL player;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;
life_action_in_use = true;

// Init [out of 100]
private _increment = 1;
private _totalTime = 45;
private _currentPoint = 0;
private _loopDelay = _totalTime / floor(100 / _increment);
private _text = "Activating Turf";

// Start progress bar
private _startCount = 0;
_progressBar progressSetPosition _startCount;
_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

// Animate action
private _duration = 20;
private _animation = "AinvPknlMstpSnonWnonDnon_medic_1";
[_animation, _duration] spawn life_fnc_handleAnim;

// Animate progress bar and return result
private _isSuccess = for "_i" from 0 to 1 step 0 do {

	uiSleep _loopDelay;
	if (isNull _progressBar) exitWith {false};
	_currentPoint = (progressPosition _progressBar) + (_increment / 100);
	_progressBar progressSetPosition _currentPoint;
	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

	private _distanceToStartPosition = (getPosATL player) distance _startPosition;

	if (_currentPoint >= 1) exitWith {true};
	if ((speed player) >= 3) exitWith {false};
	if (_distanceToStartPosition > 5) exitWith {false};
	if !(isNull objectParent player) exitWith {false};
	if (!life_action_in_use || !alive player) exitWith {false};

	false;
};

life_action_in_use = false;
[] spawn life_fnc_handleAnim;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

if !(_isSuccess) exitWith {["You failed to activate the turf.", "basic"] spawn life_fnc_handleMessage;};

private _turfFlags = ["rodo_flag", "syrta_flag", "panagia_flag", "zaros_flag"];
private _title = if ((str _flag) in _turfFlags) then {"turf"} else {"Stash House"};

[format ["You have activated the %1 for capturing, capture the %1 to claim it for your gang!",_title], "basic"] spawn life_fnc_handleMessage;
[[_flag], "TON_fnc_turfSRV", 2] call life_fnc_MP;
