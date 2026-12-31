// File: fn_timeTrialAir.sqf
// Author:
// Description: Handles client starting and stopping air-based time trial

// time trials are only available for CIV's
if !(playerSide isEqualTo civilian) exitWith {
	["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/>Air time trials are currently only available for civilians", "shortwarning"] spawn life_fnc_handleMessage;
};

params [
    ["_caseType", "", [""]],
	["_timeTrialID", -1, [0]],
	["_failedText", "", [""]]
];

private _handleWaypoint = {
	params ["_playerObj","_posATL", "_text", "_priority", "_imageType"];

	_imageType = switch (_imageType) do {
		case 0: {"a3\ui_f\data\map\markers\military\flag_ca.paa"};
		case 1: {"a3\ui_f\data\map\mapcontrol\waypoint_ca.paa"};
		case 2: {"a3\ui_f\data\igui\cfg\actions\takeflag_ca.paa"};
		default {"a3\ui_f\data\map\markers\military\flag_ca.paa"};
	};

	// Creating a 3D waypoint in game
	private _color = if (_priority == 0) then {[1, 1, 1, 0.5]} else {[1, 1, 1, 0.2]};
	private _wpHandler = addMissionEventHandler ["Draw3D", format ["drawIcon3D ['%3', %1, %2, 1.1, 1.1, 0, '', 1, 0.05, 'TahomaB', 'center', true];", _color, _posATL, _imageType]];

	// Sent out notification
	if (_priority == 0 && _text != "") then {["timeTrial", [_text]] call BIS_fnc_showNotification;};

	private _wpTask = _playerObj createSimpleTask ["Air Time Trial"];
	_wpTask setSimpleTaskDescription [_text, "Air Time Trials", "Air Time Trials"];
	_wpTask setSimpleTaskDestination _posATL;
	_wpTask setTaskState "Assigned";
	_playerObj setCurrentTask _wpTask;

	if (_priority == 0) then {
		waitUntil {uiSleep 1; life_timeTrialRemovePrimaryWP || !(_playerObj getVariable['ga_airTimeTrialActive', false])};
		life_timeTrialRemovePrimaryWP = false;
	} else {
		waitUntil {uiSleep 1; life_timeTrialRemoveSecondaryWP || !(_playerObj getVariable['ga_airTimeTrialActive', false])};
		life_timeTrialRemoveSecondaryWP = false;
	};

	removeMissionEventHandler ["Draw3D", _wpHandler];
	_wpTask setTaskState "Succeeded";
	uiSleep(0.3);
	_playerObj removeSimpleTask _wpTask;
};

private _handleFailed = {
	params ["_playerObj","_failedText"];

	life_timeTrialRemovePrimaryWP = true;
	life_timeTrialRemoveSecondaryWP = true;
	[format ["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/>You have failed the air time trial, %1<br/>", _failedText], "airtimetrialevent"] spawn life_fnc_handleMessage;
	player setVariable['ga_airTimeTrialActive', false, true];
};

switch (_caseType) do {
	case ("start"): {
		// check if time trial is already active
		if (player getVariable['ga_airTimeTrialActive', false]) exitWith {["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/>You already have an active air time trial", "shortwarning"] spawn life_fnc_handleMessage;};
		if (_timeTrialID == -1) exitWith {["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/>Something went wrong, please send this message to a developer", "shortwarning"] spawn life_fnc_handleMessage;};

		// remove waypoints just to be sure
		life_timeTrialRemovePrimaryWP = false;
		life_timeTrialRemoveSecondaryWP = false;

		// retrieve air time trial data
		private _timeTrialCfg = ["getAirTimeTrialByID", _timeTrialID] call life_fnc_timeTrialAirCfg;
		_timeTrialCfg params ["_id", "_aircraftCFG", "_aircraftPos", "_aircraftD", "_waypoints", "_waypointRadius", "_startWaypointRadius", "_minAltitude", "_maxAltitude", "_courseType"];

		// Check if there is an aircraft on the spawnpoint
		private _checkNearAircraft = nearestObjects[_aircraftPos,["Air"],8] select 0;
		if (!isNil "_checkNearAircraft") exitWith {["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/>There is currently already an aircraft on the spawnpoint", "shortwarning"] spawn life_fnc_handleMessage;};

		// activate the air time trial
		player setVariable['ga_airTimeTrialActive', true, true];

		// spawn aircraft
		[player, _aircraftCFG, _aircraftPos, _aircraftD] remoteExec ["TON_fnc_createTimeTrialAirVehSRV", 2];
		[player, _aircraftPos, "Get in the air time trial aircraft", 0,1] spawn _handleWaypoint;
		["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/> Welcome to air time trials! <br/><br/>An aircraft that is associated with the time trial has spawned<br/><br/>Quickly move over to the aircraft to start the time trial", "airtimetrialevent"] spawn life_fnc_handleMessage;

		// wait until player gets in air trial aircraft
		waitUntil{sleep 1; !(isNull objectParent player) && (objectParent player) getVariable ["ga_airTimeTrialVehicle", false] || !(player getVariable['ga_airTimeTrialActive', false]) || (_aircraftPos distance2D player) > 200};
		life_timeTrialRemovePrimaryWP = true;
		if !(player getVariable['ga_airTimeTrialActive', false]) exitWith {[player, "due to you stopping your air time trial"] spawn _handleFailed;};
		if ((_aircraftPos distance2D player) > 200) exitWith {[player, "due to moving too far away from the start aircraft"] spawn _handleFailed;};

		// notify of success entering aircraft
		["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/>You have successfully entered your air time trial aircraft, leaving your aircraft will result in failure.<br/><br/>Now fly to the start waypoint", "airtimetrialevent"] spawn life_fnc_handleMessage;
		private _startWpPos = (_waypoints param [0]) param [2];
		[player, _startWpPos, "Fly to the start waypoint", 0,0] spawn _handleWaypoint;

		// wait until player reaches start waypoint
		waitUntil{sleep 1; isNull objectParent player || (_startWpPos distance2D player) < _startWaypointRadius || (_startWpPos distance2D player) > 3000};
		if (isNull objectParent player) exitWith {[player, "due to leaving your aircraft"] spawn _handleFailed;};
		if ((_aircraftPos distance2D player) > 3000) exitWith {[player, "due to moving too far away from the start"] spawn _handleFailed;};

		private _secondWpPos = (_waypoints param [1]) param [2];
		[player, _secondWpPos, "", 1,1] spawn _handleWaypoint;

		// start checkpoint system for plane trials
		private _timer = 0;
		private _success = false;

		if (_courseType == "plane") then {
			// Start checkpoint manager
			[player, _timeTrialID] spawn life_fnc_planeTrialCheckpoints;

			// Main loop monitoring for completion or failure
			for "_i" from 0 to 1 step 0 do {
				// failure conditions
				if (isNull objectParent player) exitWith {[player, "due to leaving your aircraft"] spawn _handleFailed;};
				if !(player getVariable['ga_airTimeTrialActive', false]) exitWith {[player, "due to stopping your air time trial"] spawn _handleFailed;};
				if (_timer > 9999) exitWith {[player, "due to running out of time"] spawn _handleFailed;};

				// altitude check
				private _currentAltitude = (getPosATL player) select 2;
				if (_currentAltitude < _minAltitude) exitWith {[player, format ["due to flying below minimum altitude of %1m", _minAltitude]] spawn _handleFailed;};
				if (_currentAltitude > _maxAltitude) exitWith {[player, format ["due to flying above maximum altitude of %1m", _maxAltitude]] spawn _handleFailed;};

				// Check if all checkpoints passed
				if ((player getVariable ["ga_planeTrialCheckpoint", 0]) >= 21) exitWith {_success = true};

				_timer = _timer + 0.125;
				uiSleep 0.125;
			};
		} else {
			// Original waypoint-based system for helicopter and jet courses
			private _checkpointCounter = 0;
			private _isSetWp = false;
			private _checkpoints = _waypoints select {_x param [1] == 1};
			private _finish = _waypoints param [_waypoints findIf {2 isEqualTo (_x select 1)}];

			for "_i" from 0 to 1 step 0 do {
				// failure conditions
				if (isNull objectParent player) exitWith {[player, "due to leaving your aircraft"] spawn _handleFailed;};
				if !(player getVariable['ga_airTimeTrialActive', false]) exitWith {[player, "due to stopping your air time trial"] spawn _handleFailed;};
				if (_timer > 9999) exitWith {[player, "due to running out of time"] spawn _handleFailed;};

				// altitude check
				private _currentAltitude = (getPosATL player) select 2;
				if (_currentAltitude < _minAltitude) exitWith {[player, format ["due to flying below minimum altitude of %1m", _minAltitude]] spawn _handleFailed;};
				if (_currentAltitude > _maxAltitude) exitWith {[player, format ["due to flying above maximum altitude of %1m", _maxAltitude]] spawn _handleFailed;};

				// distance check from course
				private _primaryCheckpoint = if !(_checkpoints param [_checkpointCounter, []] isEqualTo []) then {_checkpoints param [_checkpointCounter]} else {_finish};
				if (((_primaryCheckpoint param [2]) distance _player) > 5000) exitWith {[player, "due to leaving the course"] spawn _handleFailed;};

				// set initial waypoint
				if !(_isSetWp) then {
					life_timeTrialRemoveSecondaryWP = true;
					_isSetWp = true;
					_primaryCheckpoint = _checkpoints param [_checkpointCounter];
					private _secondaryCheckpoint = if !(_checkpoints param [_checkpointCounter + 1, []] isEqualTo []) then {_checkpoints param [_checkpointCounter + 1]} else {_finish};
					[player, _secondaryCheckpoint param [2], "", 1,1] spawn _handleWaypoint;
					[player, _primaryCheckpoint param [2], "", 0,1] spawn _handleWaypoint;
				};

				// checkpoint passing
				_primaryCheckpoint = if !(_checkpoints param [_checkpointCounter, []] isEqualTo []) then {_checkpoints param [_checkpointCounter]} else {_finish};
				if (((_primaryCheckpoint param [2]) distance player) < _waypointRadius) then {
					life_timeTrialRemovePrimaryWP = true;
					life_timeTrialRemoveSecondaryWP = true;

					if (_primaryCheckpoint param [1] == 2) exitWith {_success = true};

					_checkpointCounter = _checkpointCounter + 1;
					["timeTrial", [format ["Checkpoint %1 passed", _checkpointCounter]]] call BIS_fnc_showNotification;

					_primaryCheckpoint = if !(_checkpoints param [_checkpointCounter, []] isEqualTo []) then {_checkpoints param [_checkpointCounter]} else {_finish};
					private _secondaryCheckpoint = if !(_checkpoints param [_checkpointCounter + 1, []] isEqualTo []) then {_checkpoints param [_checkpointCounter + 1]} else {_finish};

					if (_primaryCheckpoint param [1] != 2) then {
						if (_secondaryCheckpoint param [1] != 2) then {
							[player, _secondaryCheckpoint param [2], "", 1,1] spawn _handleWaypoint;
						} else {
							[player, _secondaryCheckpoint param [2], "", 1,2] spawn _handleWaypoint;
						};
						[player, _primaryCheckpoint param [2], "", 0,1] spawn _handleWaypoint;
					} else {
						[player, _primaryCheckpoint param [2], "", 0,2] spawn _handleWaypoint;
					};
				};

				if (_success) exitWith {};

				_timer = _timer + 0.125;
				uiSleep 0.125;
			};
		};

		life_timeTrialRemovePrimaryWP = true;
		life_timeTrialRemoveSecondaryWP = true;
		if !(_success) exitWith {};

		// store in db
		[player, _id, _aircraftCFG, _timer, _courseType] remoteExec ["TON_fnc_timeTrialAirSRV", 2];

		uiSleep 2;
		player setVariable['ga_airTimeTrialActive', false, true];
		["action", "doairtimetrial", 1] spawn life_fnc_handleQuest;
	};
	case ("stop"): {
		life_timeTrialRemovePrimaryWP = true;
		life_timeTrialRemoveSecondaryWP = true;
		if (player getVariable['ga_airTimeTrialActive', false]) then {
			player setVariable['ga_airTimeTrialActive', false, true];
		};
	};
};
