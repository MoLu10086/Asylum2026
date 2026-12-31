// File: fn_handleSRT.sqf
// Author: Fitz
// Description: Client side SRT logic.

params [
  ["_caseType", "", [""]],
  "_srtdata"
];

switch (_caseType) do {

	case ("actSRT"): {
		if (side player != west) exitWith {};
		if (SRV_SRTActive select 0) exitWith {};
		private _action = [
			"Are you sure you want to activate SRT?",
			"Call SRT",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if (_action) then {
			[["initSRT"], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
			[["addSRT",player], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
		};
	};

	case ("unInitSRT"): {
		if !(SRV_SRTActive select 0) exitWith {};
		if (side player != west) exitWith {};

		private _action = [
			"Are you sure you want to disband SRT?",
			"Disband SRT",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if (_action) then {
			[["srtDisable",player], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
			[["unInitSRT"], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
		};
	};

	case ("initSRT"): {
		if (side player != west) exitWith {};
		if !(SRV_SRTActive select 0) exitWith {};
		if (player getVariable ["ga_SRTActive",false]) exitWith {};

		private _SRT = [];
		_SRT = SRV_SRTActive select 1;

		private _playerCount = count allPlayers;
		private _scale = 3;
		 switch (true) do {
			case (_playerCount >= 80) : {_scale = 6};
			case (_playerCount >= 60) : {_scale = 5};
			case (_playerCount >= 40) : {_scale = 4};
			default {_scale = 3};
		};
		if ((count _SRT) >= _scale) exitWith {["The SRT roster is already full", "basic"] spawn life_fnc_handleMessage;};

		private _action = [
			"Are you sure you want to join SRT?",
			"Join SRT",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if (_action) then {

			player setVariable ["ga_SRTActive", true, true];
			private _defaultLoadout = [["arifle_Mk20_plain_F","","","optic_Arco",["30Rnd_556x45_Stanag_red",30],[],""],[],[],["U_B_CombatUniform_mcam_worn",[["30Rnd_556x45_Stanag_red",4,30],["30Rnd_556x45_Stanag",1,30]]],["V_PlateCarrier1_blk",[["SmokeShellBlue",2,1],["30Rnd_556x45_Stanag_red",9,30]]],["B_AssaultPack_blk",[["ToolKit",1]]],"H_CrewHelmetHeli_B","G_Balaclava_blk",["Rangefinder","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]];
			player setUnitLoadout _defaultLoadout;

			[] spawn{
				uiSleep 0.5;
				[uniform player, "setUniform", ""] call life_fnc_clothingTextures;
				[backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
			};


			[["addSRT",player], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
			if (SRV_dominationEvent select 0) then {
			["initMessages"] call life_fnc_initDominationEvent;

			waitUntil {uiSleep 10; !(player inPolygon life_polygonDomination) && (player distance [8455.55,25082.9,0.00141907] > 500) && !({(position player) inPolygon (life_police_hq_polys select _x)} count [0,1,2,3,4,5] > 0)};
			["You cannot leave the domination zone while deployed as SRT! You have five seconds to return to the zone", "basic"] spawn life_fnc_handleMessage;
			uiSleep 5;

			[["srtDisable", player], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
			player setUnitLoadout [["SMG_05_F","","","optic_ACO_grn_smg",["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",30],[],""],[],["hgun_P07_F","muzzle_snds_L","","",["30Rnd_9x21_Mag",30],[],""],["U_Rangemaster",[]],["V_Rangemaster_belt",[["30Rnd_9x21_Mag",1,30],["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",1,30]]],[],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]];

			};
		};
	};

	case ("deactSRT"): {
		if !(SRV_SRTActive select 0) exitWith {};
		if !(player getVariable ["ga_SRTActive",false]) exitWith {};

		private _action = [
			"Are you sure you want to leave SRT?",
			"Leave SRT",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if (_action) then {
			player setUnitLoadout [["SMG_05_F","","","optic_ACO_grn_smg",["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",30],[],""],[],["hgun_P07_F","muzzle_snds_L","","",["30Rnd_9x21_Mag",30],[],""],["U_Rangemaster",[]],["V_Rangemaster_belt",[["30Rnd_9x21_Mag",1,30],["30Rnd_9x21_Mag_SMG_02_Tracer_Yellow",1,30]]],[],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]];

			player setVariable ["ga_SRTActive", false, true];

			[["srtDisable", player], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
		};

	};


	case ("secureCartel"): {

		_srtData params [
			["_srtComputer", objNull, [objNull]]
		];


		if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't secure the cartel without a weapon!", "basic"] spawn life_fnc_handleMessage;};
		if (_srtComputer getVariable ["ga_SRTCaptured", false]) exitWith {["The APD is already securing the cartel, wait until time has run out!", "basic"] spawn life_fnc_handleMessage;};
		private _flags = [drug_flag,arms_flag,wongs_flag,oil_flag];
		// private _flagActive = _flags param [_flags findIf {_x getVariable ["ga_raidOngoing", false]}, 0];
		// if (_flagActive isnotEqualto 0) exitWith {["You can't secure two cartels at a time", "basic"] spawn life_fnc_handleMessage;};


		// Create the progress bar
		disableSerialization;
		private _control_group = [] call life_fnc_createProgressBar;
		private _progressBar = _control_group controlsGroupCtrl 100;
		private _progressText = _control_group controlsGroupCtrl 200;

		private _increment = 1;
		private _totalTime = 100;
		private _currentPoint = 0;
		private _loopDelay = _totalTime / floor(100 / _increment);
		private _text = format ["Enabling the virus to the Cartel Computers"];
		private _pos = getPosATL _srtComputer;

		// Start progress bar
		private _startCount = 0;
		_progressBar progressSetPosition _startCount;
		_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

		// Animate progress bar and return result
		private _isSuccess = for "_i" from 0 to 1 step 0 do {

			// Loop delay
			uiSleep _loopDelay;

			// Error checks
			if (isNull _progressBar) exitWith {["You have failed to upload the virus", "basic"] spawn life_fnc_handleMessage; false};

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

		[[format ["%1 has successfully enabled the virus on the Cartel Computer for the APD", name player], "basic"], "life_fnc_handleMessage", [allPlayers]] spawn life_fnc_MP;

		_srtComputer setVariable ["ga_SRTCaptured", true, true];

		"srt_1_marker" setMarkerText "SRT Cartel Raid - APD Neutralizing";

	};

	case ("rebel"): {
		_srtData params [
			["_srtComputer", objNull, [objNull]]
		];

		if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't disable the virus without a weapon!", "basic"] spawn life_fnc_handleMessage;};
		if !(_srtComputer getVariable ["ga_SRTCaptured", false]) exitWith {["The APD virus has already been disabled", "basic"] spawn life_fnc_handleMessage;};

		// Create the progress bar
		disableSerialization;
		private _control_group = [] call life_fnc_createProgressBar;
		private _progressBar = _control_group controlsGroupCtrl 100;
		private _progressText = _control_group controlsGroupCtrl 200;

		private _increment = 1;
		private _totalTime = 50;
		private _currentPoint = 0;
		private _loopDelay = _totalTime / floor(100 / _increment);
		private _text = format ["Disabling the APD virus on the Cartel Computers"];
		private _pos = getPosATL _srtComputer;

		// Start progress bar
		private _startCount = 0;
		_progressBar progressSetPosition _startCount;
		_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

		// Animate progress bar and return result
		private _isSuccess = for "_i" from 0 to 1 step 0 do {

			// Loop delay
			uiSleep _loopDelay;

			// Error checks
			if (isNull _progressBar) exitWith {["You have failed to disable the virus", "basic"] spawn life_fnc_handleMessage; false};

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

		[[format ["%1 has successfully disabled the virus on the Cartel Computer", name player], "basic"], "life_fnc_handleMessage", [allPlayers]] spawn life_fnc_MP;

		_srtComputer setVariable ["ga_SRTCaptured", false, true];

		private _captureData = [];

		_captureData set [0, life_gang_data select 0];
		_captureData set [1, life_gang_data select 1];
		_captureData set [2, 1];
		_srtComputer setVariable ["ga_rebelInfo", _captureData, true];

		"srt_1_marker" setMarkerText "SRT Cartel Raid - Rebels Defending";

	};

	case ("initDisable"): {
		_srtData params [
			["_srtComputer", objNull, [objNull]]
		];

		if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't secure the cartel without a weapon!", "basic"] spawn life_fnc_handleMessage;};
		if (_srtComputer getVariable ["ga_SRTCaptured", false]) exitWith {["The APD is already securing the cartel, wait until time has run out!", "basic"] spawn life_fnc_handleMessage;};
		private _flags = [drug_flag,arms_flag,wongs_flag,oil_flag];
		private _flagActive = _flags param [_flags findIf {_x getVariable ["ga_raidOngoing", false]}, 0];
		if (_flagActive isnotEqualto 0) exitWith {["You can't secure two cartels at a time", "basic"] spawn life_fnc_handleMessage;};

		// Create the progress bar
		disableSerialization;
		private _control_group = [] call life_fnc_createProgressBar;
		private _progressBar = _control_group controlsGroupCtrl 100;
		private _progressText = _control_group controlsGroupCtrl 200;

		private _increment = 1;
		private _totalTime = 45;
		private _currentPoint = 0;
		private _loopDelay = _totalTime / floor(100 / _increment);
		private _text = format ["Uploading the virus to the Cartel Computers"];
		private _pos = getPosATL _srtComputer;

		// Start progress bar
		private _startCount = 0;
		_progressBar progressSetPosition _startCount;
		_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

		// Animate progress bar and return result
		private _isSuccess = for "_i" from 0 to 1 step 0 do {

			// Loop delay
			uiSleep _loopDelay;

			// Error checks
			if (isNull _progressBar) exitWith {["You have failed to upload the virus", "basic"] spawn life_fnc_handleMessage; false};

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

		[[format ["%1 has successfully uploaded the virus on the Cartel Computer, if the virus remains enabled when time runs out the cartel will be disabled for the restart.", name player], "basic"], "life_fnc_handleMessage", allPlayers] spawn life_fnc_MP;

		[["uncapSRT", _srtComputer], "TON_fnc_handleSRT_SRV", 2] spawn life_fnc_MP;

		_srtComputer setVariable ["ga_SRTCaptured", true, true];

		"srt_1_marker" setMarkerText "SRT Cartel Raid - APD Neutralizing";

	};


	case ("enableGate"): {
		_srtData params [
			["_srtComputer", objNull, [objNull]]
		];

		private _startPosition = getPosATL player;

		// Enable Systems
		if (_srtComputer isnotequalto srt_air_laptop) exitWith {[2, "This is not the laptop"] call life_fnc_broadcast};
		if !(SRV_srt_fort select 0) exitWith {["The SRT fort is not under attack", "basic"] spawn life_fnc_handleMessage;};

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
		private _text = "Repairing Defense Systems";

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

			if (_currentPoint >= 1) exitWith {true};
			if ((speed player) >= 3) exitWith {false};
			if (player distance _startPosition > 5) exitWith {false};
			if !(isNull objectParent player) exitWith {false};
			if (!life_action_in_use || !alive player) exitWith {false};
			if !(SRV_srt_fort  select 0) exitWith {["The SRT fort is not under attack", "basic"] spawn life_fnc_handleMessage;};

			false;
		};

		life_action_in_use = false;
		[] spawn life_fnc_handleAnim;

		// Close progress bar
		[_control_group] call life_fnc_deleteProgressBar;

		if !(_isSuccess) exitWith {["You have failed to repair the defense system.", "basic"] spawn life_fnc_handleMessage;};

		["You have brought the defense systems back online.", "basic"] spawn life_fnc_handleMessage;
		[["enableSecurity", 0], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
	};



	case ("disableSRTsecurity"): {
		_srtData params [
			["_srtComputer", objNull, [objNull]]
		];

		private _startPosition = getPosATL player;

		// Enable Systems
		if (_srtComputer isnotequalto srt_air_laptop) exitWith {[2, "This is not the laptop"] call life_fnc_broadcast};
		if ((SRV_srt_fort select 3) isnotEqualTo 0) exitWith {["The SRT fort is already under attack", "basic"] spawn life_fnc_handleMessage;};
		if (life_inv_usb <= 0) exitWith {[2, "You need a USB to disable the laptops"] call life_fnc_broadcast};
		if (SRV_srt_bank <= 150000) exitWith {["Are you really trying to steal the cash with less than 150k in the bank account?! Are you delusional", "basic"] spawn life_fnc_handleMessage;};
		if !([SRV_srt_fort select 2] call life_fnc_policeRequired) exitWith {};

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
		private _text = "Disabling Defense Systems";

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

			if (_currentPoint >= 1) exitWith {true};
			if ((speed player) >= 3) exitWith {false};
			if (player distance _startPosition > 5) exitWith {false};
			if !(isNull objectParent player) exitWith {false};
			if (!life_action_in_use || !alive player) exitWith {false};
			if (SRV_srt_fort  select 0) exitWith {["The SRT fort is already under attack", "basic"] spawn life_fnc_handleMessage;};

			false;
		};

		life_action_in_use = false;
		[] spawn life_fnc_handleAnim;

		// Close progress bar
		[_control_group] call life_fnc_deleteProgressBar;

		if !(_isSuccess) exitWith {["You have failed to disable the defense system.", "basic"] spawn life_fnc_handleMessage;};

		["You have uploaded the virus to the defense systems.", "basic"] spawn life_fnc_handleMessage;
		[["disableSRTsecurity", 0], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
	};


	case ("breachCompound"): {
		_srtData params [
			["_srtComputer", objNull, [objNull]]
		];

		private _startPosition = getPosATL player;

		// Enable Systems
		if (_srtComputer isnotequalto srt_middle_laptop) exitWith {[2, "This is not the laptop"] call life_fnc_broadcast};
		if !(SRV_srt_fort select 0) exitWith {["The SRT fort is not already under attack", "basic"] spawn life_fnc_handleMessage;};
		if ((SRV_srt_fort select 3) isnotEqualTo 2) exitWith {["The defenses are not disabled", "basic"] spawn life_fnc_handleMessage;};
		if (life_inv_usb <= 0) exitWith {[2, "You need a USB to disable the laptops"] call life_fnc_broadcast};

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
		private _text = "Disabling Gate";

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

			if (_currentPoint >= 1) exitWith {true};
			if ((speed player) >= 3) exitWith {false};
			if (player distance _startPosition > 5) exitWith {false};
			if !(isNull objectParent player) exitWith {false};
			if (!life_action_in_use || !alive player) exitWith {false};
			if ((SRV_srt_fort select 3) isnotEqualTo 2) exitWith {["The defenses are not disabled", "basic"] spawn life_fnc_handleMessage;};

			false;
		};

		life_action_in_use = false;
		[] spawn life_fnc_handleAnim;

		// Close progress bar
		[_control_group] call life_fnc_deleteProgressBar;

		if !(_isSuccess) exitWith {["You have failed to disable the defense system.", "basic"] spawn life_fnc_handleMessage;};

		["You have lubricated the gate lock.", "basic"] spawn life_fnc_handleMessage;
		[["breachCompound", 0], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
	};

	case ("disableRadio"): {
		_srtData params [
		["_srtComputer", objNull, [objNull]]
		];

		private _startPosition = getPosATL player;

		// Enable Systems
		if (_srtComputer isnotequalto srt_radio_laptop) exitWith {[2, "This is not the laptop"] call life_fnc_broadcast};
		if !(SRV_srt_fort  select 0) exitWith {["The SRT fort is not already under attack", "basic"] spawn life_fnc_handleMessage;};
		if ((SRV_srt_fort select 3) isnotEqualTo 3) exitWith {["The defenses are not disabled", "basic"] spawn life_fnc_handleMessage;};
		if (life_inv_usb <= 0) exitWith {[2, "You need a USB to disable the laptops"] call life_fnc_broadcast};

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
		private _text = "Disabling Radio";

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

			if (_currentPoint >= 1) exitWith {true};
			if ((speed player) >= 3) exitWith {false};
			if (player distance _startPosition > 5) exitWith {false};
			if !(isNull objectParent player) exitWith {false};
			if (!life_action_in_use || !alive player) exitWith {false};
			if ((SRV_srt_fort select 3) isnotEqualTo 3) exitWith {["The defenses are not disabled", "basic"] spawn life_fnc_handleMessage;};

			false;
		};

		life_action_in_use = false;
		[] spawn life_fnc_handleAnim;

		// Close progress bar
		[_control_group] call life_fnc_deleteProgressBar;

		if !(_isSuccess) exitWith {["You have failed to disable the radio system.", "basic"] spawn life_fnc_handleMessage;};

		["You have started jamming the radio", "basic"] spawn life_fnc_handleMessage;
		[["disableRadio", 0], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
	};


	case ("startConvoy"): {
		_srtData params [
			["_srtComputer", objNull, [objNull]]
		];

		if (SRV_srt_bank <= 5000) exitWith {["There is not enough to deliver!", "basic"] spawn life_fnc_handleMessage;};
		if !((call life_copLevel) >= 3) exitWith {["You don't have authorization to start the convoy.", "basic"] spawn life_fnc_handleMessage;};


		private _startPosition = getPosATL player;

		// Enable Systems
		if (_srtComputer isnotequalto srt_radio_laptop) exitWith {[2, "This is not the laptop"] call life_fnc_broadcast};
		if ((SRV_srt_fort select 3) isEqualTo 5) exitWith {["There is already a convoy active", "basic"] spawn life_fnc_handleMessage;};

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
		private _text = "Contacting Command";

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

			if (_currentPoint >= 1) exitWith {true};
			if ((speed player) >= 3) exitWith {false};
			if (player distance _startPosition > 5) exitWith {false};
			if !(isNull objectParent player) exitWith {false};
			if (!life_action_in_use || !alive player) exitWith {false};
			if (SRV_srt_fort  select 0) exitWith {["The SRT fort is under attack", "basic"] spawn life_fnc_handleMessage;};

			false;
		};

		life_action_in_use = false;
		[] spawn life_fnc_handleAnim;

		// Close progress bar
		[_control_group] call life_fnc_deleteProgressBar;

		if !(_isSuccess) exitWith {["You have failed to get authorization for the convoy.", "basic"] spawn life_fnc_handleMessage;};

		["You have started the convoy", "basic"] spawn life_fnc_handleMessage;
		[["startConvoy", 0], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
	};


	case ("deliver"): {

		_srtData params [
			["_vehicle", objNull, [objNull]]
		];

		if !(_vehicle getVariable ["ga_SRTconvoy", false]) exitWith {["What are you trying to deliver", "basic"] spawn life_fnc_handleMessage;};
		if (_vehicle getVariable ["ga_delivery", false]) exitWith {["Someone else is already delivering the convoy", "basic"] spawn life_fnc_handleMessage;};
		_vehicle setVariable ["ga_delivery", true, true];

		// Create the progress bar
		disableSerialization;
		private _control_group = [] call life_fnc_createProgressBar;
		private _progressBar = _control_group controlsGroupCtrl 100;
		private _progressText = _control_group controlsGroupCtrl 200;

		private _increment = 1;
		private _totalTime = 50;
		private _currentPoint = 0;
		private _loopDelay = _totalTime / floor(100 / _increment);
		private _text = format ["Delivering the shipment"];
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
			if (isNull _progressBar) exitWith {["You have failed to deliver the money", "basic"] spawn life_fnc_handleMessage; false};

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

		if !(_isSuccess) exitWith {_vehicle setVariable ["ga_delivery", false, true]};

		[[format ["%1 has successfully delivered the convoy shipment for the APD", name player], "basic"], "life_fnc_handleMessage", [allPlayers]] spawn life_fnc_MP;

		_vehicle setVariable ["ga_SRTconvoy", false, true];
		_vehicle setVariable ["ga_delivery", false, true];

		[["deliver", _vehicle], "TON_fnc_handleSRT_SRV", 2] call life_fnc_MP;
	};
};
