//fn_secureDisabledVehicle.sqf
//Author: Fitz
//Handles the clientside securing of a disabled illegal vehicle

params [
  ["_caseType", "", [""]],
  "_missionData"
];

switch (_caseType) do {
	case "secureCiv": {
		_missionData params [
			["_vehicle", objNull, [objNull]]
		];

		life_gang_data params [
		["_playerGangID", -1, [0]],
		["_playerGangName", "Unknown", [""]]
		];

		(_vehicle getVariable ["ga_disabledVehicle", [-1, false, "", objNull]]) params ["_gangID", "_isDefused", "_gangName", "_defuserObj"];

		if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't secure the vehicle without a weapon!", "basic"] spawn life_fnc_handleMessage;};
		if (_gangID isEqualTo _playerGangID) exitWith {["Your gang is already securing the vehicle, wait until time has run out!", "basic"] spawn life_fnc_handleMessage;};
		if (life_securingVehicle) exitWith {};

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
		private _text = format ["Securing the vehicle"];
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
			if (isNull _progressBar) exitWith {["You have failed to claim the vehicle!", "basic"] spawn life_fnc_handleMessage; false};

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

		[[format ["%1 has successfully secured the vehicle for %2! Hold securing status as a gang until time has run out!", name player, _playerGangName], "basic"], "life_fnc_handleMessage", group player] spawn life_fnc_MP;

		[[2, format ["%1 has made %2 the current securing gang for the disabled vehicle!", name player, _playerGangName]], "life_fnc_broadcast", civilian,west] spawn life_fnc_MP;

		_vehicle setVariable ["ga_disabledVehicle", [_playerGangID, true, _playerGangName, player], true];
	};
	case "secureCop": {

		_missionData params [
		["_vehicle", objNull, [objNull]]
		];

		life_gang_data params [
		["_playerGangID", -1, [0]],
		["_playerGangName", "Unknown", [""]]
		];

		(_vehicle getVariable ["ga_disabledVehicle", [-1, false, "", objNull]]) params ["_gangID", "_isDefused", "_gangName", "_defuserObj"];

		if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't secure the vehicle without a weapon!", "basic"] spawn life_fnc_handleMessage;};
		if (_gangName isEqualTo "APD ") exitWith {["The APD is already securing the vehicle, wait until time has run out!", "basic"] spawn life_fnc_handleMessage;};

		// Create the progress bar
		disableSerialization;
		private _control_group = [] call life_fnc_createProgressBar;
		private _progressBar = _control_group controlsGroupCtrl 100;
		private _progressText = _control_group controlsGroupCtrl 200;

		private _increment = 1;
		private _totalTime = 10;
		private _currentPoint = 0;
		private _loopDelay = _totalTime / floor(100 / _increment);
		private _text = format ["Securing the vehicle for the APD"];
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
			if (isNull _progressBar) exitWith {["You have failed to claim the vehicle!", "basic"] spawn life_fnc_handleMessage; false};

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

		// Close progress bar
		[_control_group] call life_fnc_deleteProgressBar;

		if !(_isSuccess) exitWith {};

		[[format ["%1 has successfully secured the vehicle for the APD!", name player], "basic"], "life_fnc_handleMessage", [west,civilian, independent]] spawn life_fnc_MP;

		_vehicle setVariable ["ga_disabledVehicle", [-1, true, "APD", player], true];
	};
};