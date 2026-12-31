// File: fn_medSupplyDestroy.sqf
// Author: Henry
// Description: Destroys a medical supply crate

// Init
params [["_supplyCrate", objNull, [objNull]]];

// Error checks
if (isNull _supplyCrate) exitWith {};
if !((typeOf _supplyCrate) isEqualTo "C_IDAP_supplyCrate_F" && _supplyCrate getVariable ["ga_medSupply", false]) exitWith {};
if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["How do you expect to destroy this without a weapon?", "basic"] spawn life_fnc_handleMessage;};

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;
life_action_in_use = true;

// Init [out of 100]
private _increment = 1;
private _totalTime = 30;
private _currentPoint = 0;
private _loopDelay = _totalTime / floor (100 / _increment);
private _text = "Destroying medical supplies";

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

	// Loop delay
	uiSleep _loopDelay;

	// Error checks
	if (isNull _progressBar) exitWith {[2, "You have failed to destroy the supplies."] call life_fnc_broadcast; false};

	// Update current position
	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

	// Update progress bar
	_progressBar progressSetPosition _currentPoint;
	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

	// Check to exit
	if (_currentPoint >= 1) exitWith {true};
	if ((speed player) >= 2) exitWith {[2, "You have failed to destroy the supplies."] call life_fnc_broadcast; false};
	if !((vehicle player) isEqualTo player) exitWith {[2, "You have failed to destroy the supplies."] call life_fnc_broadcast; false};
	if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {[2, "You have failed to destroy the supplies."] call life_fnc_broadcast; false};
	if ((!life_action_in_use) || (!alive player) || ((player distance _supplyCrate) >= 3)) exitWith {[2, "You have failed to destroy the supplies."] call life_fnc_broadcast; false};

	false;
};

// Update
life_action_in_use = false;
[] spawn life_fnc_handleAnim;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

// Check to destroy
if (_isSuccess) then {
	deleteVehicle _supplyCrate;
	["You have successfully destroyed the medical supplies.", "basic"] spawn life_fnc_handleMessage;
	[[0, format ["%1 has destroyed your medical supplies!", profileName]], "life_fnc_broadcast", _supplyCrate getVariable ["ga_Owner", player], false, false] spawn life_fnc_MP;
};
