// File: fn_bankToggleLighthouse.sqf
// Author: Pizza Man
// Description: Client addAction to toggle lighthouse lights

private _object = life_bank_lighthouse;

// Init Lights
private _lights = ["Cabin_illumination_hitpoint", "Light_1_hitpoint", "Light_2_hitpoint", "Light_3_hitpoint"];

// Check if lighthouse is on
private _doShutDown = ({(_object getHit _x) < 0.90} count _lights) >= 1;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;
life_action_in_use = true;

// Init [out of 100]
private _increment = 1;
private _totalTime = 12;
private _currentPoint = 0;
private _loopDelay = _totalTime / floor(100 / _increment);
private _text = if (_doShutDown) then {
	"Shutting off lighthouse power";
} else {
	"Activating lighthouse power";
};

// Start progress bar
private _startCount = 0;
_progressBar progressSetPosition _startCount;
_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

["AinvPknlMstpSnonWnonDnon_medic_1", 21] spawn life_fnc_handleAnim;

// Animate progress bar and return result
private _isSuccess = for "_i" from 0 to 1 step 0 do {

	// Loop delay
	uiSleep _loopDelay;

	// Check progress bar still exists
	if (isNull _progressBar) exitWith { ["The process has failed", "basic"] spawn life_fnc_handleMessage; false; };

	// Update current position
	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

	// Update progress bar
	_progressBar progressSetPosition _currentPoint;
	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

	// Check to exit
	if (_currentPoint >= 1) exitWith {true};
	//if (isWeaponDeployed player) exitWith { ["The process has failed", "basic"] spawn life_fnc_handleMessage; false; };
	if !((vehicle player) isEqualTo player) exitWith { ["The process has failed", "basic"] spawn life_fnc_handleMessage; false; };
	if ((!life_action_in_use) || (!alive player) || ((player distance life_bank_generator) >= 6)) exitWith { ["The process has failed", "basic"] spawn life_fnc_handleMessage; false; };

	false;
};

// Update
[] spawn life_fnc_handleAnim;
player switchMove "";

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;

// Check to toggle
if (_isSuccess) then {
	[[_doShutDown, _object], "TON_fnc_bankLightHouseToggle", 2] spawn life_fnc_MP;
};
