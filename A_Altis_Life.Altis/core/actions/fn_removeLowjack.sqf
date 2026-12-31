//fn_removeLowjack 

params [
    ["_vehicle", objNull, [objNull, []]]
];

life_securingVehicle = true;

// Create the progress bar
		disableSerialization;
		private _control_group = [] call life_fnc_createProgressBar;
		private _progressBar = _control_group controlsGroupCtrl 100;
		private _progressText = _control_group controlsGroupCtrl 200;

		private _increment = 1;
		private _totalTime = 10;
		private _currentPoint = 0;
		private _loopDelay = _totalTime / floor(100 / _increment);
		private _text = format ["Resetting the lowjack"];
		private _pos = getPosATL _vehicle;

		// Start progress bar
		private _startCount = 0;
		_progressBar progressSetPosition _startCount;
		_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

		// Animate progress bar and return result
		private _isSuccess = for "_i" from 0 to 1 step 0 do {

			// Loop delay
			uiSleep _loopDelay;

			// Error checks
			if (isNull _progressBar) exitWith {["You have failed to reset the lowjack!", "basic"] spawn life_fnc_handleMessage; false};

			// Update current position
			_currentPoint = (progressPosition _progressBar) + (_increment / 100);

			// Update progress bar
			_progressBar progressSetPosition _currentPoint;
			_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];


			if (player distance _pos > 12 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {false};
			if !(isNull objectParent player) exitWith {false};
			if (_currentPoint >= 1) exitWith {true};

			false;
		};

		life_securingVehicle = false;

		// Close progress bar
		[_control_group] call life_fnc_deleteProgressBar;

		if !(_isSuccess) exitWith {};

		[[false, _vehicle], "TON_fnc_trackUnionCars", 2] spawn life_fnc_MP;

		_vehicle setVariable ["ga_unionStolen", false, true];

		["You have reset the lowjack! The vehicle has been removed from APD tracking", "basic"] spawn life_fnc_handleMessage;