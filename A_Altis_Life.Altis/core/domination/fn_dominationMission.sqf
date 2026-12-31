// File: fn_dominationMission.sqf
// Author: Mr. Slick
// Description: Handles mission stuff clientside

params [
    ["_missionType", "", [""]],
    "_missionData"
];

switch (_missionType) do {

  case ("openedGhostHawkCrate"): {
      _missionData params [
        ["_ghosthawkCrate", objNull, [objNull]]
      ];

      private _opened = _ghosthawkCrate getVariable ["ga_dom_crateOpened", false];

      life_gang_data params [
          ["_myGangID", -1, [0]],
          ["_myGangName", "", [""]],
          ["_myGangRank", -1, [0]]
      ];

      if (_myGangID isEqualTo -1) exitWith {["You need a gang to take points!", "basic"] spawn life_fnc_handleMessage;};

      // Create the progress bar
      disableSerialization;
      private _control_group = [] call life_fnc_createProgressBar;
      private _progressBar = _control_group controlsGroupCtrl 100;
      private _progressText = _control_group controlsGroupCtrl 200;

      private _increment = 1;
      private _totalTime = selectRandom [6, 7, 9, 5];
      private _currentPoint = 0;
      private _loopDelay = _totalTime / floor(100 / _increment);
      private _text = format ["Taking Ghost Hawk Crate Points"];
      private _pos = getPosATL _ghosthawkCrate;

      // Start progress bar
      private _startCount = 0;
      _progressBar progressSetPosition _startCount;
      _progressText ctrlSetText format ["%1 (%2%3)", _text, _startCount, "%"];

      // Animate progress bar and return result
      private _isSuccess = for "_i" from 0 to 1 step 0 do {

          // Loop delay
          uiSleep _loopDelay;

          // Error checks
          if (isNull _progressBar) exitWith {["You have failed to take the ghost hawk points!", "basic"] spawn life_fnc_handleMessage; false};

          // Update current position
          _currentPoint = (progressPosition _progressBar) + (_increment / 100);

          // Update progress bar
          _progressBar progressSetPosition _currentPoint;
          _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

          // Check to exit
          private _checkToExit = !(call life_fnc_isDominationActive);

          if (player distance _pos > 12 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {false};
          if (_checkToExit) exitWith {false};
          if !(isNull objectParent player) exitWith {false};
          if (_currentPoint >= 1) exitWith {true};

          false;
      };

      // Close progress bar
      [_control_group] call life_fnc_deleteProgressBar;

      if !(_isSuccess) exitWith {};

      if !(_opened) then {
          _ghosthawkCrate setVariable ["ga_dom_crateOpened", true, true];
          [["addPoints", [_myGangID, _myGangName, 200]], "TON_fnc_dominationSRV", 2] spawn life_fnc_MP;
      };
  };

  case ("captureFlagDeposit"): {
      _missionData params [
      	["_flagObject", objNull, [objNull]],
        ["_finalFlag", objNull, [objNull]]
      ];

      if (life_gang_data isEqualTo []) exitWith {["You must be in a gang first!", "basic"] spawn life_fnc_handleMessage;};

      (_flagObject getVariable ["ga_domination_captureFlag", [false, objNull, "", ""]]) params [
      	["_isActive", false, [false]],
        ["_ownerObj", objNull, [objNull]],
        ["_startFlagName", "", [""]],
        ["_endFlagName", "", [""]]
      ];

      (call life_fnc_getDomCTF) params [
        ["_startFlag", objNull, [objNull]],
        ["_endFlag", objNull, [objNull]]
      ];

      if !(_isActive) exitWith {["CTF is no longer active!", "basic"] spawn life_fnc_handleMessage;};

      life_gang_data params [
          ["_myGangID", -1, [0]],
          ["_myGangName", "", [""]],
          ["_myGangRank", -1, [0]]
      ];

      // Create the progress bar
      disableSerialization;
      private _control_group = [] call life_fnc_createProgressBar;
      private _progressBar = _control_group controlsGroupCtrl 100;
      private _progressText = _control_group controlsGroupCtrl 200;

      private _increment = 1;
      private _totalTime = selectRandom [6, 7, 9, 11];
      private _currentPoint = 0;
      private _loopDelay = _totalTime / floor(100 / _increment);
      private _text = format ["Depositing CTF Flag"];
      private _pos = getPosATL _flagObject;

      // Start progress bar
      private _startCount = 0;
      _progressBar progressSetPosition _startCount;
      _progressText ctrlSetText format ["%1 (%2%3)", _text, _startCount, "%"];

      // Animate progress bar and return result
      private _isSuccess = for "_i" from 0 to 1 step 0 do {

          // Loop delay
          uiSleep _loopDelay;

          // Error checks
          if (isNull _progressBar) exitWith {["You have failed to deposit the flag!", "basic"] spawn life_fnc_handleMessage; false};

          // Update current position
          _currentPoint = (progressPosition _progressBar) + (_increment / 100);

          // Update progress bar
          _progressBar progressSetPosition _currentPoint;
          _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

          // Check to exit
          private _checkToExit = !(call life_fnc_isDominationActive);

          if (player distance _pos > 8 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {false};
          if (_checkToExit) exitWith {false};
          if !(isNull objectParent player) exitWith {false};
          if (_currentPoint >= 1) exitWith {true};

          false;
      };

      // Close progress bar
      [_control_group] call life_fnc_deleteProgressBar;

      if !(_isSuccess) exitWith {};

      detach _flagObject;

      _flagObject setVariable ["ga_domination_captureFlag", [false, objNull, _startFlagName, _endFlagName], true]; // Is capture active, owner, start flag, end flag

      [[format ["%1 has delivered the CTF flag from %3 to %2. %4 has earned 350 points to their domination score!", profileName, _endFlagName, _startFlagName, _myGangName], "domination"], "life_fnc_handleMessage", allPlayers] spawn life_fnc_MP;

      life_dominatonCTF = [false, objNull, "", ""];

      [["addPoints", [_myGangID, _myGangName, 350]], "TON_fnc_dominationSRV", 2] spawn life_fnc_MP;

      [] spawn life_fnc_dominationMissionHardpoint;
  };

  case ("captureFlagPickUp"): {
      _missionData params [
      	["_flagObject", objNull, [objNull]]
      ];

      if (life_gang_data isEqualTo []) exitWith {["You must be in a gang first!", "basic"] spawn life_fnc_handleMessage;};

      (_flagObject getVariable ["ga_domination_captureFlag", [false, objNull, "", ""]]) params [
      	["_isActive", false, [false]],
        ["_ownerObj", objNull, [objNull]],
        ["_startFlagName", "", [""]],
        ["_endFlagName", "", [""]]
      ];

      (call life_fnc_getDomCTF) params [
        ["_startFlag", objNull, [objNull]],
        ["_endFlag", objNull, [objNull]]
      ];

      life_gang_data params [
          ["_myGangID", -1, [0]],
          ["_myGangName", "", [""]],
          ["_myGangRank", -1, [0]]
      ];

        if (_myGangID isEqualTo -1) exitWith {["You must be in a gang to hold the CTF flag!", "basic"] spawn life_fnc_handleMessage;};

      // Create the progress bar
      disableSerialization;
      private _control_group = [] call life_fnc_createProgressBar;
      private _progressBar = _control_group controlsGroupCtrl 100;
      private _progressText = _control_group controlsGroupCtrl 200;

      private _increment = 1;
      private _totalTime = selectRandom [2, 3, 4, 5];
      private _currentPoint = 0;
      private _loopDelay = _totalTime / floor(100 / _increment);
      private _text = format ["Picking Up CTF Flag"];
      private _pos = getPosATL _flagObject;

      // Start progress bar
      private _startCount = 0;
      _progressBar progressSetPosition _startCount;
      _progressText ctrlSetText format ["%1 (%2%3)", _text, _startCount, "%"];

      // Animate progress bar and return result
      private _isSuccess = for "_i" from 0 to 1 step 0 do {

          // Loop delay
          uiSleep _loopDelay;

          // Error checks
          if (isNull _progressBar) exitWith {["You have failed to pick up the flag!", "basic"] spawn life_fnc_handleMessage; false};

          // Update current position
          _currentPoint = (progressPosition _progressBar) + (_increment / 100);

          // Update progress bar
          _progressBar progressSetPosition _currentPoint;
          _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

          // Check to exit
          private _checkToExit = !(call life_fnc_isDominationActive);

          if (player distance _pos > 8 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {false};
          if (_checkToExit) exitWith {false};
          if !(isNull objectParent player) exitWith {false};
          if (_currentPoint >= 1) exitWith {true};

          false;
      };

      // Close progress bar
      [_control_group] call life_fnc_deleteProgressBar;

      if !(_isSuccess) exitWith {};

      _flagObject attachTo [player, [0, 0, -0.7]];

      _flagObject setVariable ["ga_domination_captureFlag", [true, player, _startFlagName, _endFlagName], true]; // Is capture active, owner, start flag, end flag

      [[format ["%1 has retrieved the CTF flag, escort him to %2 to win 350 points!", profileName, _endFlagName], "shortwarning"], "life_fnc_handleMessage", group player] spawn life_fnc_MP;

      life_dominatonCTF = [true, _flagObject, _startFlagName, _endFlagName];

      [] spawn life_fnc_dominationMissionHardpoint;
  };

  case ("captureFlagDrop"): {
      _missionData params [
      	["_flagObject", objNull, [objNull]]
      ];

      (_flagObject getVariable ["ga_domination_captureFlag", [false, objNull, "", ""]]) params [
      	["_isActive", false, [false]],
        ["_ownerObj", objNull, [objNull]],
        ["_startFlagName", "", [""]],
        ["_endFlagName", "", [""]]
      ];

      (call life_fnc_getDomCTF) params [
        ["_startFlag", objNull, [objNull]],
        ["_endFlag", objNull, [objNull]]
      ];

      life_gang_data params [
          ["_myGangID", -1, [0]],
          ["_myGangName", "", [""]],
          ["_myGangRank", -1, [0]]
      ];

      detach _flagObject;

      _flagObject setVariable ["ga_domination_captureFlag", [true, objNull, _startFlagName, _endFlagName], true]; // Is capture active, owner, start flag, end flag

      life_dominatonCTF = [false, objNull, "", ""];

      [[format ["%1 has dropped the CTF flag, retrieve it ASAP!", profileName], "shortwarning"], "life_fnc_handleMessage", group player] spawn life_fnc_MP;
  };

  // Jug sound effects
  case ("jugEffects"): {
      _missionData params [
      	["_juggernautMan", objNull, [objNull]]
      ];

      while {alive _juggernautMan} do {
          _juggernautMan say3D ["domJug", 100];
          uiSleep 3;
      };
  };

  // Harvest jug
  case ("scalpelJug"): {
      _missionData params [
      	["_juggernautMan", objNull, [objNull]]
      ];

      if (life_gang_data isEqualTo []) exitWith {["You must be in a gang first!", "basic"] spawn life_fnc_handleMessage;};
      if (isNull _juggernautMan || !(playerSide isEqualTo civilian) || !(_juggernautMan isKindOf "CAManBase") || alive _juggernautMan) exitWith {};
      if (player distance _juggernautMan > 2.5) exitWith {};
      if (_juggernautMan getVariable ["ga_executing", player] isNotEqualTo player) exitWith {["Someone else is already executing this person!", "basic"] spawn life_fnc_handleMessage;};

      life_gang_data params [
      	["_myGangID", -1, [0]],
      	["_myGangName", "", [""]],
      	["_myGangRank", -1, [0]]
      ];

      private _targetName = "Juggernaut";
      _juggernautMan setVariable ["ga_executing", player, true];

      // Create the progress bar
      disableSerialization;
      private _control_group = [] call life_fnc_createProgressBar;
      private _progress = _control_group controlsGroupCtrl 100;
      private _pgText = _control_group controlsGroupCtrl 200;

      // ..
      private _text = format ["Scalping %1's Head", _targetName];
      _pgText ctrlSetText format ["%2 (1%1)...", "%", _text];
      _progress progressSetPosition 0.01;
      private _cP = 0.01;

      private _success = false;
      player playMoveNow "AinvPknlMstpSnonWnonDnon_medic1";
      systemChat _text;

      for "_i" from 0 to 1 step 0 do {
      	uiSleep (selectRandom [0.038, 0.045, 0.028]);
      	_cP = _cP + 0.01;
      	_progress progressSetPosition _cP;
      	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];

      	if (isNull _juggernautMan) exitWith {};
      	if (alive _juggernautMan) exitWith {};
      	if (player distance _juggernautMan > 3) exitWith {};
      	if (isNull (_juggernautMan getVariable ["ga_executing", objNull])) exitWith {["This person can no longer be executed", "basic"] spawn life_fnc_handleMessage;};
      	if (_juggernautMan getVariable ["ga_executing", objNull] isNotEqualTo player) exitWith {["Someone else is already executing this person.", "basic"] spawn life_fnc_handleMessage;};
      	if (_cP >= 1) exitWith {_success = true;};
      };

      // Close progress bar
      [_control_group] call life_fnc_deleteProgressBar;

      life_action_in_use = false;
      player switchMove "";
      _juggernautMan setVariable ["ga_executing", nil, true];
      if (isNull _juggernautMan || !(_success)) exitWith {};

      [format ["You harvested %1's scalp", _targetName], "basic"] spawn life_fnc_handleMessage;

      player playMove "AinvPknlMstpSlayWrflDnon";

      [["addPoints", [_myGangID, _myGangName, 200]], "TON_fnc_dominationSRV", 2] spawn life_fnc_MP;

      deleteVehicle _juggernautMan;

      [[format ["%1 has scalpeled the Juggernaut! %2 will now receive 50 points to their total domination score!", profileName, _myGangName], "domination"], "life_fnc_handleMessage", allPlayers] spawn life_fnc_MP;

      [] spawn life_fnc_dominationMissionHardpoint;
  };

  // Killed HVT mission
  case ("killedHVT"): {

      _missionData params [
        ["_killedBy", objNull, [objNull]],
        ["_playerHVT", objNull, [objNull]]
      ];

      life_gang_data params [
        ["_playerGangID", -1, [0]],
        ["_playerGangName", "Unknown", [""]]
      ];

      if (_playerGangID isEqualTo -1) exitWith {};

      [[format ["Your gang member: %1 has murdered %2 for your gang. Y'all will now receive 100 bonus points!", profileName, name _playerHVT], "shortwarning"], "life_fnc_handleMessage", group player] spawn life_fnc_MP;

      (_playerHVT getVariable ["ga_domination_HVT", [true, false, -1, "", "", objNull]]) params ["_isHVT", "_isHVTKilled", "_killerGangID", "_killerGangName", "_killerName", "_killerObj"];

      // HVT data - gang id, gang name, hvt name
      _playerHVT setVariable ["ga_domination_HVT", [true, true, _playerGangID, _playerGangName, profileName, player], true]; // Is HVT, Is HVT killed, Killer Gang ID, KIller Gang Name, Killer Name, Killer Obj
  };

  // Receive HVT mission
  case ("receivedHVT"): {

      if !(call life_fnc_isDominationActive) exitWith {};

      _missionData params [
        ["_playerHVT", objNull, [objNull]]
      ];

      life_gang_data params [
          ["_playerGangID", -1, [0]],
          ["_playerGangName", "Unknown", [""]]
      ];

      titleText ["You have been targeted as an HVT by the rebels!", "PLAIN DOWN"]; titleFadeOut 10;

      player setVariable ["ga_domination_self_HVTdata", [_playerGangID, _playerGangName, profileName], true];
  };

  // Handles hardpoint stuff
  case ("hardpoint"): {

      _missionData params [
        ["_captureFlagObj", objNull, [objNull]]
      ];

      private _zone = createTrigger ["EmptyDetector", getMarkerPos "domination_hardpoint", false];
      _zone setTriggerArea [100, 100, 0, false];
      _zone setTriggerActivation ["CIV", "PRESENT", true];
      _zone setTriggerInterval 2;
      private _statements = "(vehicle player) in thislist && (vehicle player isEqualTo player) && (life_gang_data isNotEqualTo [])";
      _zone setTriggerStatements [_statements, format ["[] spawn life_fnc_dominationMissionHardpoint"], ""];
  };

  case ("enterBunker"): {

      if !(call life_fnc_isDominationActive) exitWith {};

      // Specific zones
      private _enterPos = switch (true) do {
          case (SRV_dominationID isEqualTo 1): {[9638.51,8876.62,0.00148201]};
          case (SRV_dominationID isEqualTo 2): {[11666.6,11962.9,0.0790443]};
          case (SRV_dominationID isEqualTo 13): {[5529.82,10823.3,0.00157166]};
          case (SRV_dominationID isEqualTo 16): {[9249.9,10177.8,0.0153046]};
          case (SRV_dominationID isEqualTo 17): {[8510.93,5599.26,0.264862]};
          case (SRV_dominationID isEqualTo 26): {[3291.52,10669.7,0.00146484]};
          case (SRV_dominationID isEqualTo 27): {[5166.19,7632.73,0.0012207]};
          case (SRV_dominationID isEqualTo 28): {[12646.3,9274.81,0.00141954]};
          case (SRV_dominationID isEqualTo 45): {[3954.94,4094.84,0.0424156]};
          case (SRV_dominationID isEqualTo 46): {[3764.18,2936.96,0.00143147]};
          default {_enterPos};
      };

      private _enterBunkerDialog = [
        "Would you like to enter the nuclear bunker?",
        "Nuclear Bunker",
        "Yes!",
        "No!"
      ] call BIS_fnc_guiMessage;
      if !(_enterBunkerDialog) exitWith {};

      _asy_pos = +_enterPos;
      player setPos _asy_pos;

      titleText [format ["You are currently 500 meters below %1!", ASY_worldName], "PLAIN DOWN"]; titleFadeOut 4;
  };

  case ("exitBunker"): {

      private _exitBunkerDialog = [
        "Would you like to exit the nuclear bunker and return to the surface?",
        "Nuclear Bunker",
        "Yes!",
        "No!"
      ] call BIS_fnc_guiMessage;
      if !(_exitBunkerDialog) exitWith {};

      // Specific zones
      private _exitPos = switch (true) do {
          case (SRV_dominationID isEqualTo 1): {[9649.01,8849.2,0.00152111]};
          case (SRV_dominationID isEqualTo 2): {[11677.8,11934.6,0.00145912]};
          case (SRV_dominationID isEqualTo 13): {[5539.77,10794.5,0.0013504]};
          case (SRV_dominationID isEqualTo 16): {[9260.63,10150.1,0.00143433]};
          case (SRV_dominationID isEqualTo 17): {[8521.28,5570.97,0.00144196]};
          case (SRV_dominationID isEqualTo 26): {[3302.18,10642,0.00143433]};
          case (SRV_dominationID isEqualTo 27): {[5176.73,7605.77,0.131104]};
          case (SRV_dominationID isEqualTo 28): {[12656.5,9248.75,0.00143337]};
          case (SRV_dominationID isEqualTo 45): {[3964.24,4068.47,0.104031]};
          case (SRV_dominationID isEqualTo 46): {[3775.73,2909.73,0.00144958]};
          default {_exitPos};
      };

      _asy_pos = +_exitPos;
      player setPos _asy_pos;

      titleText [format ["You have returned to the surface of %1!", ASY_worldName], "PLAIN DOWN"]; titleFadeOut 4;
  };

  // Defuse bomb mission
  case ("defuseBomb"): {

      _missionData params [
        ["_bombObj", objNull, [objNull]]
      ];

      if !(SRV_dominationEvent select 0) exitWith {};
      if (life_gang_data isEqualTo []) exitWith {};

      life_gang_data params [
        ["_playerGangID", -1, [0]],
        ["_playerGangName", "Unknown", [""]]
      ];

      (_bombObj getVariable ["ga_dominationBombDefused", [-1, false, "", objNull]]) params ["_gangID", "_isDefused", "_gangName", "_defuserObj"];

      if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't defuse the bomb without a weapon!", "basic"] spawn life_fnc_handleMessage;};
      if (_gangID isEqualTo _playerGangID) exitWith {["Your gang has already defused the bomb, wait until time has run out!", "basic"] spawn life_fnc_handleMessage;};

      // Create the progress bar
      disableSerialization;
      private _control_group = [] call life_fnc_createProgressBar;
      private _progressBar = _control_group controlsGroupCtrl 100;
      private _progressText = _control_group controlsGroupCtrl 200;

      private _increment = 1;
      private _totalTime = 10;
      private _currentPoint = 0;
      private _loopDelay = _totalTime / floor(100 / _increment);
      private _text = format ["Defusing Dirty Nuclear Bomb"];
      private _pos = getPosATL _bombObj;

      // Start progress bar
      private _startCount = 0;
      _progressBar progressSetPosition _startCount;
      _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

      // Animate progress bar and return result
      private _isSuccess = for "_i" from 0 to 1 step 0 do {

          // Loop delay
          uiSleep _loopDelay;

          // Error checks
          if (isNull _progressBar) exitWith {["You have failed to defuse the bomb!", "basic"] spawn life_fnc_handleMessage; false};

          // Update current position
          _currentPoint = (progressPosition _progressBar) + (_increment / 100);

          // Update progress bar
          _progressBar progressSetPosition _currentPoint;
          _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

          // Check to exit
          private _checkToExit = !(SRV_dominationEvent select 0);
          private _friendlyInArea = allPlayers select {(getPos _x inPolygon life_dominationPoly) && ((_x getVariable ["gang_data", [-1]] select 0) isEqualTo _playerGangID)};
          private _hasTooManyPlayers = (count _friendlyInArea > 10);

          if (player distance _pos > 8 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {false};
          if (_checkToExit) exitWith {false};
          if (_hasTooManyPlayers) exitWith {["Capture points during domination can't be captured with more than 10 friendlies in the warzone!", "basic"] spawn life_fnc_handleMessage; false};
          if !(isNull objectParent player) exitWith {false};
          if (_currentPoint >= 1) exitWith {true};

          false;
      };

     // [] spawn life_fnc_dominationMissionHardpoint;

      // Close progress bar
      [_control_group] call life_fnc_deleteProgressBar;

      if !(_isSuccess) exitWith {};

      [[format ["%1 has successfully defused the bomb for %2! Hold defusion status as a gang until time has run out!", name player, _playerGangName], "basic"], "life_fnc_handleMessage", group player] spawn life_fnc_MP;

      [[2, format ["%1 has made %2 the current defusing gang for the dirty bomb!", name player, _playerGangName]], "life_fnc_broadcast", allPlayers select {(side _x == civilian) && (getPlayerUID _x in SRV_dominationPlayers)}] spawn life_fnc_MP;

      _bombObj setVariable ["ga_dominationBombDefused", [_playerGangID, true, _playerGangName, player], true];
  };
};
