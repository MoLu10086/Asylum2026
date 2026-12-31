// File: fn_mentalAsylum.sqf
// Author: Mr. Slick
// Description: Clientside files for mental asylum, contains both cop and civ functions

params [
  ["_caseType", "", [""]],
  "_mentalData"
];

switch (_caseType) do {

  case ("stopRobberyCop"): {

    _mentalData params [
      ["_mainframeLaptop", objNull, [objNull]]
    ];

    if !(_mainframeLaptop isEqualTo life_mentalLaptopCop) exitWith {};
    if !(playerSide isEqualTo west) exitWith {["You must be an officer to do this action!", "basic"] spawn life_fnc_handleMessage;};
    if (_mainframeLaptop getVariable ["ga_mentalFirewallActive", false]) exitWith {["The Mental Asylum's firewall has already been reactivated!", "basic"] spawn life_fnc_handleMessage;};

    // 1 minute to hack laptop
    disableSerialization;
    private _control_group = [] call life_fnc_createProgressBar;
    private _progressBar = _control_group controlsGroupCtrl 100;
    private _progressText = _control_group controlsGroupCtrl 200;
    life_action_in_use = true;

    // Init [out of 100]
    private _increment = 1;
    private _totalTime = 85;
    private _currentPoint = 0;
    private _loopDelay = _totalTime / floor(100 / _increment);
    private _text = format ["Stopping Hospital Breach and Restarting Firewall"];

    // Start progress bar
    private _startCount = 0;
    _progressBar progressSetPosition _startCount;
    _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

    // Animate action
    [["Acts_TerminalOpen", _totalTime, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

    // Animate progress bar and return result
    private _isSuccess = for "_i" from 0 to 1 step 0 do {

        // Loop delay
        uiSleep _loopDelay;

        // Error checks
        if (isNull _progressBar) exitWith {["You have failed to reactivate the firewall", "basic"] spawn life_fnc_handleMessage; false};

        // Update current position
        _currentPoint = (progressPosition _progressBar) + (_increment / 100);

        // Update progress bar
        _progressBar progressSetPosition _currentPoint;
        _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

        // Check to exit
        if (_currentPoint >= 1) exitWith {true};
        if ((speed player) >= 3) exitWith {["You have failed to reactivate the firewall", "basic"] spawn life_fnc_handleMessage; false};
        if !(isNull objectParent player) exitWith {["You have failed to reactivate the firewall", "basic"] spawn life_fnc_handleMessage; false};
        if (!life_action_in_use || !alive player) exitWith {["You have failed to reactivate the firewall", "basic"] spawn life_fnc_handleMessage; false};

        false;
    };

	  ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

    life_action_in_use = false;

    // Close progress bar
    [_control_group] call life_fnc_deleteProgressBar;

    if !(_isSuccess) exitWith {["You have failed to reactivate the firewall", "basic"] spawn life_fnc_handleMessage;};

    [[format ["APD Officer %1 has re-activated the Mental Asylum firewall and stopped the breach!", profileName], "copalert"], "life_fnc_handleMessage", west] spawn life_fnc_MP;
    [[format ["APD Officer %1 has re-activated the Mental Asylum firewall and stopped the breach!", profileName], "basic"], "life_fnc_handleMessage", civilian] spawn life_fnc_MP;

    _mainframeLaptop setVariable ["ga_mentalFirewallActive", true, true];
  };

  // Inital thermite fire
  case ("thermiteEffects"): {
      _mentalData params [
          ["_frontDoorScriptedCharge", objNull, [objNull]]
       ];

       private _hiddenObject = "Land_ClutterCutter_small_F" createVehicleLocal [0, 0, 0];
       _hiddenObject setPosATL (getPos _frontDoorScriptedCharge);
       _hiddenObject hideObject true;

       private _fireParticleSource = "#particlesource" createVehicleLocal [0, 0, 0];

       _fireParticleSource setParticleParams [["\A3\data_f\ParticleEffects\Universal\Universal",16,10,32,1],"","Billboard",2,1,[1,1,1],[0,0,0],1,1,1,1,[1,1],[[1,1,1,-100],[1,1,1,-100],[0,0,0,0]],[1],0,0,"","","",0,false,0,[[0,0,0,0]]];
       _fireParticleSource setParticleRandom [0.15,[0.01,0.01,0.15],[0.04,0.04,0.2],0,0.04,[0.1,0.1,0.1,0],0,0,1,0];
       _fireParticleSource setParticleCircle [0,[0,0,0]];
       _fireParticleSource setDropInterval 0.022;
       _fireParticleSource setParticleFire [0,0,0];
       _fireParticleSource setDropInterval 0.022;
       _fireParticleSource setPosATL (_hiddenObject modelToWorld [-1, -1, -1]);
       _fireParticleSource setVectorDirAndUp [[0,1,0], [0,0,1]];

       private _exit = false;

       // Loop sound every 4 seconds until explosion is ready
       while {(life_mentalLaptopFrontDoor getVariable ["ga_mentalThermiteStarted", false])} do {
           if (_exit) exitWith {};
           if (life_mentalLaptopFrontDoor getVariable ["ga_mentalThermiteEnded", false]) exitWith {_exit = true};
           if !(SRV_mentalAsylumData param [1, false]) exitWith {_exit = true};
           _frontDoorScriptedCharge say3D ["mentalAsylumThermiteLoop", 150];
           uiSleep 2.5;
       };

       if !(SRV_mentalAsylumData param [1, false]) exitWith {deleteVehicle _fireParticleSource;};

       _frontDoorScriptedCharge say3D ["mentalAsylumThermiteEnded", 450];

       deleteVehicle _fireParticleSource;
  };

  case ("breachGateBomb"): {

    _mentalData params [
        ["_bombObject", objNull, [objNull]]
     ];

    if (life_action_in_use) exitWith {};
    if !(playerSide isEqualTo civilian) exitWith {};
    if (life_inv_demoCharge <= 0) exitWith {["You need a demo charge to breach.", "basic"] spawn life_fnc_handleMessage;};
    if ((primaryWeapon player) isEqualTo "") exitWith { ["You'll need a bigger gun to pull this off...", "basic"] spawn life_fnc_handleMessage; };
    if !(_bombObject in [life_mentalTrolleyBack, life_mentalTrolleyFront]) exitWith {};
    if (SRV_mentalAsylumData param [1, false])  exitWith { ["The Mental Asylum entrances have already been breached!", "basic"] spawn life_fnc_handleMessage; }; // Already started?
    if !([SRV_mentalAsylumData select 6] call life_fnc_policeRequired) exitWith {};
    if ([] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;};
    if ((SRV_mentalAsylumData param [0, -2700]) > serverTime - 2700) exitWith {
      [format ["The Mental Asylum has recently been breached! Try again in %1 minute(s).", ceil( (((SRV_mentalAsylumData param [0, -2700]) + 2700) - serverTime) / 60 ) ], "basic"] spawn life_fnc_handleMessage;
    };
    if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot start the robbery. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast};

    // 1 minute to hack laptop
    disableSerialization;
    private _control_group = [] call life_fnc_createProgressBar;
    private _progressBar = _control_group controlsGroupCtrl 100;
    private _progressText = _control_group controlsGroupCtrl 200;
    life_action_in_use = true;

    // Init [out of 100]
    private _increment = 1;
    private _totalTime = 25;
    private _currentPoint = 0;
    private _loopDelay = _totalTime / floor(100 / _increment);
    private _text = format ["Laying Explosives on Mental Hospital Wall"];

    // Start progress bar
    private _startCount = 0;
    _progressBar progressSetPosition _startCount;
    _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

    // Animate action
    [["Acts_TerminalOpen", _totalTime, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

    // Animate progress bar and return result
    private _isSuccess = for "_i" from 0 to 1 step 0 do {

    	// Loop delay
    	uiSleep _loopDelay;

    	// Error checks
    	if (isNull _progressBar) exitWith {["You have failed to attach the demo charge to the entrance", "basic"] spawn life_fnc_handleMessage; false};

    	// Update current position
    	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

    	// Update progress bar
    	_progressBar progressSetPosition _currentPoint;
    	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

    	// Check to exit
    	if (_currentPoint >= 1) exitWith {true};
    	if ((speed player) >= 3) exitWith {["You have failed to attach the demo charge to the gate", "basic"] spawn life_fnc_handleMessage; false};
    	if !(isNull objectParent player) exitWith {["You have failed to attach the demo charge to the gate", "basic"] spawn life_fnc_handleMessage; false};
    	if (!life_action_in_use || !alive player) exitWith {["You have failed to attach the demo charge to the gate", "basic"] spawn life_fnc_handleMessage; false};

    	false;
    };

	["", 0, "switchMove", player] spawn life_fnc_handleAnim;

    life_action_in_use = false;

    // Close progress bar
    [_control_group] call life_fnc_deleteProgressBar;

    if !(_isSuccess) exitWith {};

	private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 75};
	[[player, "bombarm"], "life_fnc_playSound", _toSend] spawn life_fnc_MP;

	[2, "Explosives have been activated!"] call life_fnc_broadcast;
    [[format ["Explosives have been activated on the compound's walls, move away from the walls now!"], "basic"], "life_fnc_handleMessage", _toSend] spawn life_fnc_MP;
    [false, "demoCharge", 1] call life_fnc_handleInv;

    uiSleep 3;
    uiSleep (random 3);
    uiSleep (random 4);
    if (SRV_mentalAsylumData param [1, false]) exitWith {[true, "demoCharge", 1] call life_fnc_handleInv;};

    [["mentalAsylumBreached", [player]], "TON_fnc_mentalAsylumSRV", 2] spawn life_fnc_MP;
  };

  // Front door thermite started
  case ("startThermiteFrontDoor"): {

    _mentalData params [
        ["_laptopObject", objNull, [objNull]]
    ];

    if (life_action_in_use) exitWith {};
    if !(playerSide isEqualTo civilian) exitWith {};
    if (life_inv_thermite <= 0) exitWith {["You need thermite to breach the front door!", "basic"] spawn life_fnc_handleMessage;};
    if ((primaryWeapon player) isEqualTo "") exitWith { ["You'll need a bigger gun to pull this off...", "basic"] spawn life_fnc_handleMessage; };
    if !(typeOf _laptopObject isEqualTo "Land_Laptop_unfolded_F") exitWith {};
    if !(_laptopObject isEqualTo life_mentalLaptopFrontDoor) exitWith {};
    if !(SRV_mentalAsylumData param [1, false]) exitWith { ["You must breach the front or back gate first!", "basic"] spawn life_fnc_handleMessage;};
    if (_laptopObject getVariable ["ga_mentalThermiteStarted", false]) exitWith {["This thermite has already been set! Wait the entire 15 minutes and hold out!", "basic"] spawn life_fnc_handleMessage;};

    // 1 minute to hack laptop
    disableSerialization;
    private _control_group = [] call life_fnc_createProgressBar;
    private _progressBar = _control_group controlsGroupCtrl 100;
    private _progressText = _control_group controlsGroupCtrl 200;
    life_action_in_use = true;

    // Init [out of 100]
    private _increment = 1;
    private _totalTime = 15;
    private _currentPoint = 0;
    private _loopDelay = _totalTime / floor(100 / _increment);
    private _text = format ["Priming Thermite and Starting Countdown"];

    // Start progress bar
    private _startCount = 0;
    _progressBar progressSetPosition _startCount;
    _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

    // Animate action
    [["Acts_TerminalOpen", _totalTime, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

    // Animate progress bar and return result
    private _isSuccess = for "_i" from 0 to 1 step 0 do {

        // Loop delay
        uiSleep _loopDelay;

        // Error checks
        if (isNull _progressBar) exitWith {["You have failed to prime the thermite laptop", "basic"] spawn life_fnc_handleMessage; false};

        // Update current position
    	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

    	// Update progress bar
    	_progressBar progressSetPosition _currentPoint;
    	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

    	// Check to exit
    	if (_currentPoint >= 1) exitWith {true};
    	if ((speed player) >= 3) exitWith {["You have failed to prime the thermite laptop", "basic"] spawn life_fnc_handleMessage; false};
    	if !(isNull objectParent player) exitWith {["You have failed to prime the thermite laptop", "basic"] spawn life_fnc_handleMessage; false};
    	if (!life_action_in_use || !alive player) exitWith {["You have failed to prime the thermite laptop", "basic"] spawn life_fnc_handleMessage; false};

    	false;
    };

	["", 0, "switchMove", player] spawn life_fnc_handleAnim;

    life_action_in_use = false;

    // Close progress bar
    [_control_group] call life_fnc_deleteProgressBar;

    if !(_isSuccess) exitWith {["You have failed to prime the thermite laptop", "basic"] spawn life_fnc_handleMessage;};

    ["The Thermite Explosive is being primed..."] spawn life_fnc_handleMessage;

    uiSleep (random 2);
    uiSleep (random 3);
    uiSleep (random 3);

    [false, "thermite", 1] call life_fnc_handleInv;

    if (_laptopObject getVariable ["ga_mentalThermiteStarted", false]) exitWith {[true, "thermite", 1] call life_fnc_handleInv; ["This thermite has already been set! Wait the entire 15 minutes and hold out!", "basic"] spawn life_fnc_handleMessage;};

    // Taken care of server side
    /*
    private _nearbyPlayers = allPlayers select {(_x distance player) <= 1500};
	[["thermiteEffects", [life_mentalGate2]], "life_fnc_mentalAsylum", _nearbyPlayers] spawn life_fnc_MP;
    */

    [[format ["The thermite has ignited. Hold out for 10 minutes until the thermite explodes!"], "warning"], "life_fnc_handleMessage", group player] spawn life_fnc_MP;

    life_mentalLaptopFrontDoor setVariable ["ga_mentalThermiteStarted", true, true];
  };

  // For all 5 main laptops in compound
  case ("uploadLaptopVirusHack"): {

    _mentalData params [
      ["_laptopObject", objNull, [objNull]],
      ["_laptopNumber", -1, [0]]
    ];

    private _countNotHacked = {
        private _mentalLaptops = [life_mentalLaptop1, life_mentalLaptop2, life_mentalLaptop3, life_mentalLaptop4, life_mentalLaptop5];
        private _count = 0;
        {
            if !(_x getVariable ["ga_mentalLaptopHacked", false]) then {
                _count = _count + 1;
            };
        } forEach _mentalLaptops;
        _count
    };

    private _mentalLaptops = [life_mentalLaptop1, life_mentalLaptop2, life_mentalLaptop3, life_mentalLaptop4, life_mentalLaptop5];
    private _laptopNumber = [1, 2, 3, 4, 5] param [_mentalLaptops find _laptopObject, -1];

    if !(playerSide isEqualTo civilian) exitWith {};
    if (_laptopObject getVariable ["ga_mentalLaptopHacked", false]) exitWith {["This laptop has already been hacked!", "basic"] spawn life_fnc_handleMessage};
    if (missionNamespace getVariable ["ga_mentalCurrentlyHacking", false]) exitWith {["You are currently already hacking a laptop", "basic"] spawn life_fnc_handleMessage};
    if (life_inv_usb <= 0) exitWith {["You need a usb to inject the virus!", "basic"] spawn life_fnc_handleMessage;};
    if !(typeOf _laptopObject isEqualTo "Land_Laptop_unfolded_F") exitWith {};
    if !(SRV_mentalAsylumData param [1, false]) exitWith { ["You must breach the front or back entrance first!", "basic"] spawn life_fnc_handleMessage;};
    if !(_laptopObject in _mentalLaptops) exitWith {};
    if !(life_mentalLaptopFrontDoor getVariable ["ga_mentalThermiteEnded", false]) exitWith { ["Wait for the thermite to explode first!", "basic"] spawn life_fnc_handleMessage;};

    private _hackMentalLaptop = {
        params [
            ["_laptopObject", objNull, [objNull]],
            ["_laptopNumber", -1, [0]],
            "_countNotHacked"
        ];

        missionNamespace setVariable ["ga_mentalCurrentlyHacking", true];

        // 1 minute to hack laptop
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
    	private _text = format ["Uploading Trojan Virus to Laptop Station %1", _laptopNumber];

    	// Start progress bar
    	private _startCount = 0;
    	_progressBar progressSetPosition _startCount;
    	_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

        // Animate action
        [["Acts_TerminalOpen", _totalTime, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

    	// Animate progress bar and return result
    	private _isSuccess = for "_i" from 0 to 1 step 0 do {

    		// Loop delay
    		uiSleep _loopDelay;

    		// Error checks
    		if (isNull _progressBar) exitWith {["You have failed to upload the virus to the laptop", "basic"] spawn life_fnc_handleMessage; false};

    		// Update current position
    		_currentPoint = (progressPosition _progressBar) + (_increment / 100);

    		// Update progress bar
    		_progressBar progressSetPosition _currentPoint;
    		_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

    		// Check to exit
    		if (_currentPoint >= 1) exitWith {true};
    		if ((speed player) >= 3) exitWith {["You have failed to upload the virus.", "basic"] spawn life_fnc_handleMessage; missionNamespace setVariable ["ga_mentalCurrentlyHacking", false]; false};
    		if !(isNull objectParent player) exitWith {["You have failed to upload the virus.", "basic"] spawn life_fnc_handleMessage; missionNamespace setVariable ["ga_mentalCurrentlyHacking", false]; false};
    		if (!life_action_in_use || !alive player) exitWith {["You have failed to upload the virus.", "basic"] spawn life_fnc_handleMessage; missionNamespace setVariable ["ga_mentalCurrentlyHacking", false]; false};

    		false;
    	};

	    ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

        life_action_in_use = false;

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        if !(_isSuccess) exitWith {["You have failed to upload the virus.", "basic"] spawn life_fnc_handleMessage; missionNamespace setVariable ["ga_mentalCurrentlyHacking", false];};

        missionNamespace setVariable ["ga_mentalCurrentlyHacking", false];
        _laptopObject setVariable ["ga_mentalLaptopHacked", true, true];

        [format ["You have hacked laptop station %1! %2 to go!", _laptopNumber, ([] call _countNotHacked)], "basic"] spawn life_fnc_handleMessage;
    };

    [_laptopObject, _laptopNumber, _countNotHacked] spawn _hackMentalLaptop;
  };

  case ("enterKeyCode"): {

      private _asy_display = findDisplay 782000;
      if (isNull _asy_display) exitWith {};

      private _churchObj = life_mentalChurch_object;
      private _enteredKey = ctrlText 782002;
      private _keypadObj = cursorObject;

      if !([_enteredKey] call life_fnc_isAlphanumeric) exitWith {["Enter a real number/letter!", "basic"] spawn life_fnc_handleMessage;};
      if (player distance2D _churchObj > 150) exitWith {};
      if !((typeOf _keypadObj) isEqualTo "Land_Tablet_01_F") exitWith {};

      if (_enteredKey isEqualTo (SRV_mentalAsylumData param [3, ""])) then {
          private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 35};
          [[_churchObj, "bombarm"], "life_fnc_playSound", _toSend] spawn life_fnc_MP;

          ["You have unlocked the tomb to the patient!", "basic"] spawn life_fnc_handleMessage;
          _keypadObj setVariable ["ga_mentalUnlockedTomb", true, true];
      };
  };

  case ("copStartBuryPatientRemains"): {
    private _keypadObj = cursorObject;
    private _churchObj = nearestObject [(getMarkerPos "life_mentalHospitalPatient"), "Land_OrthodoxChurch_03_F"];

    if (life_action_in_use) exitWith {};
    if !(playerSide isEqualTo west) exitWith {};
    if (player distance2D _churchObj > 150) exitWith {};
    if !((typeOf _keypadObj) isEqualTo "Land_Tablet_01_F") exitWith {};
    if (_keypadObj getVariable ["ga_buryInProgress", -1] != -1)  exitWith { ["The bury process has already started", "basic"] spawn life_fnc_handleMessage;};

    // do some stuff for the GUI
    disableSerialization;
    private _control_group = [] call life_fnc_createProgressBar;
    private _progressBar = _control_group controlsGroupCtrl 100;
    private _progressText = _control_group controlsGroupCtrl 200;
    life_action_in_use = true;

    // Init [out of 100]
    private _increment = 1;
    private _totalTime = 15;
    private _currentPoint = 0;
    private _loopDelay = _totalTime / floor(100 / _increment);
    private _text = format ["Starting the bury process"];

    // Start progress bar
    private _startCount = 0;
    _progressBar progressSetPosition _startCount;
    _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

    // Animate action
    [["Acts_TerminalOpen", _totalTime, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

    private _isSuccess = for "_i" from 0 to 1 step 0 do {

      // Loop delay
      uiSleep _loopDelay;

      // Error checks
      if (isNull _progressBar) exitWith {["You have failed to start the bury process", "basic"] spawn life_fnc_handleMessage; false};

      // Update current position
    	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

    	// Update progress bar
    	_progressBar progressSetPosition _currentPoint;
    	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

    	// Check to exit
    	if (_currentPoint >= 1) exitWith {true};
    	if ((speed player) >= 3) exitWith {["You have failed to start the bury process", "basic"] spawn life_fnc_handleMessage; false};
    	if !(isNull objectParent player) exitWith {["You have failed to start the bury process", "basic"] spawn life_fnc_handleMessage; false};
    	if (!life_action_in_use || !alive player) exitWith {["You have failed to start the bury process", "basic"] spawn life_fnc_handleMessage; false};

    	false;
    };
    // stop animation
    ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

    // final check
    life_action_in_use = false;

    // Close progress bar
    [_control_group] call life_fnc_deleteProgressBar;

    if !(_isSuccess) exitWith {["You have failed to start the bury process", "basic"] spawn life_fnc_handleMessage;};
    _keypadObj setVariable ["ga_buryInProgress", serverTime, true];
  };

  case ("civStopBuryPatientRemains"): {
    private _keypadObj = cursorObject;
    private _churchObj = nearestObject [(getMarkerPos "life_mentalHospitalPatient"), "Land_OrthodoxChurch_03_F"];

    if (life_action_in_use) exitWith {};
    if !(playerSide isEqualTo civilian) exitWith {};
    if (player distance2D _churchObj > 150) exitWith {};
    if !((typeOf _keypadObj) isEqualTo "Land_Tablet_01_F") exitWith {};
    if (_keypadObj getVariable ["ga_buryInProgress", -1] == -1)  exitWith { ["The bury process has not started", "basic"] spawn life_fnc_handleMessage;};

    // do some stuff for the GUI
    disableSerialization;
    private _control_group = [] call life_fnc_createProgressBar;
    private _progressBar = _control_group controlsGroupCtrl 100;
    private _progressText = _control_group controlsGroupCtrl 200;
    life_action_in_use = true;

    // Init [out of 100]
    private _increment = 1;
    private _totalTime = 15;
    private _currentPoint = 0;
    private _loopDelay = _totalTime / floor(100 / _increment);
    private _text = format ["Stopping the bury process"];

    // Start progress bar
    private _startCount = 0;
    _progressBar progressSetPosition _startCount;
    _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

    // Animate action
    [["Acts_TerminalOpen", _totalTime, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

    private _isSuccess = for "_i" from 0 to 1 step 0 do {

      // Loop delay
      uiSleep _loopDelay;

      // Error checks
      if (isNull _progressBar) exitWith {["You have failed to stop the bury process", "basic"] spawn life_fnc_handleMessage; false};

      // Update current position
    	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

    	// Update progress bar
    	_progressBar progressSetPosition _currentPoint;
    	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

    	// Check to exit
    	if (_currentPoint >= 1) exitWith {true};
    	if ((speed player) >= 3) exitWith {["You have failed to stop the bury process", "basic"] spawn life_fnc_handleMessage; false};
    	if !(isNull objectParent player) exitWith {["You have failed to stop the bury process", "basic"] spawn life_fnc_handleMessage; false};
    	if (!life_action_in_use || !alive player) exitWith {["You have failed to stop the bury process", "basic"] spawn life_fnc_handleMessage; false};

    	false;
    };
    // stop animation
    ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

    // final check
    life_action_in_use = false;

    // Close progress bar
    [_control_group] call life_fnc_deleteProgressBar;

    if !(_isSuccess) exitWith {["You have failed to stop the bury process", "basic"] spawn life_fnc_handleMessage;};
    [[format ["The rebels have stopped the bury process, go back there and restart it!"], "warning"], "life_fnc_handleMessage", west] spawn life_fnc_MP;
    _keypadObj setVariable ["ga_buryInProgress", -1, true];
  };

  case ("lootPatientsRemains"): {

    _mentalData params [
      ["_remainsObject", objNull, [objNull]]
    ];

    if (SRV_mentalAsylumData param [4, false]) exitWith {["You must unlock the tomb with a code at the door!", "basic"] spawn life_fnc_handleMessage;};
    // if !(SRV_mentalAsylumData param [1, false]) exitWIth {};
    if !(_remainsObject isEqualTo (SRV_mentalAsylumData param [5, objnull])) exitWith {};
    if (_remainsObject getVariable ["ga_remainsGathered", false]) exitWith {};
    if (isNull _remainsObject) exitWith {};

    // Give virtual item
  	if ([true, "patientbag", 3] call life_fnc_handleInv) then {

      _remainsObject setVariable ["ga_remainsGathered", true, true];
      deleteVehicle _remainsObject;

      ["Sell these patient remains at a nearby rebel!", "basic"] spawn life_fnc_handleMessage;

  	} else {
  		["You do not have room to grab the patients loot!", "basic"] spawn life_fnc_handleMessage;
  	};
  };
};
