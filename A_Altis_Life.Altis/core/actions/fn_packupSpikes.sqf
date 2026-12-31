// File: fn_packupSpikes.sqf
// Author: Tonic
// Description: Packs up a deployed spike strip.

private _spikes = nearestObjects [player, ["Land_Razorwire_F"], 8] select 0;
if (isNil "_spikes" || {_spikes isEqualTo []}) exitWith {};
if isNil {(_spikes getVariable "ga_placed")} exitWith {};

switch (playerSide) do {
	case west: {
		if ([true,"spikeStrip",1] call life_fnc_handleInv) then {
			titleText["You have packed up the spike strip.","PLAIN DOWN"];
			deleteVehicle _spikes;
		};
	};
	case civilian: {

		// Create the progress bar
		disableSerialization;
		private _control_group = [] call life_fnc_createProgressBar;
		private _progressBar = _control_group controlsGroupCtrl 100;
		private _progressText = _control_group controlsGroupCtrl 200;
		life_action_in_use = true;

		// Init [out of 100]
		private _increment = 1;
		private _totalTime = 10;
		private _currentPoint = 0;
		private _loopDelay = _totalTime / floor (100 / _increment);
		private _text = "Destroying spike strip";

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
			if (isNull _progressBar) exitWith {[2, "You have failed to destroy the spike strip."] call life_fnc_broadcast; false};

			// Update current position
			_currentPoint = (progressPosition _progressBar) + (_increment / 100);

			// Update progress bar
			_progressBar progressSetPosition _currentPoint;
			_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

			// Check to exit
			if (_currentPoint >= 1) exitWith {true};
			if ((speed player) >= 2) exitWith {[2, "You have failed to destroy the spike strip."] call life_fnc_broadcast; false};
			if !((vehicle player) isEqualTo player) exitWith {[2, "You have failed to destroy the spike strip."] call life_fnc_broadcast; false};
			if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {[2, "You have failed to destroy the spike strip."] call life_fnc_broadcast; false};
			if ((!life_action_in_use) || (!alive player) || ((player distance _spikes) >= 6)) exitWith {[2, "You have failed to destroy the spike strip."] call life_fnc_broadcast; false};

			false;
		};

		// Update
		life_action_in_use = false;
		[] spawn life_fnc_handleAnim;

		// Close progress bar
		[_control_group] call life_fnc_deleteProgressBar;

		// Check to destroy
		if (_isSuccess) then {
			deleteVehicle _spikes;
			["You have successfully destroyed the spike strip.", "basic"] spawn life_fnc_handleMessage;
		};
	};
	default {};
};


