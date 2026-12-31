// File: fn_airplaneDrugrunner.sqf
// Description: Creates drug running airplane task

if ([] call life_fnc_checkIntegrity) exitWith {};
private _height = [];
private _checks = 0;

params ["_target", "_caller", "_actionId", "_arguments"];
_arguments params [["_start", 0, [0]]];

// Player wants to abandon
if (_start isEqualTo 0) exitWith {

	// Double check that player wants to abandon
	if !(["Are you sure you want to abandon the job? The smugglers will take $3,000 for their troubles.", "Drug Runner", "Yes, I'm sure!", "No, keep going", findDisplay 46, false, false] call BIS_fnc_guiMessage) exitWith {};
	life_drug_stage = 4;
};

// Error checks
if !(playerSide isEqualTo civilian) exitWith {["Only civilians can perform drug delivery missions!", "basic"] spawn life_fnc_handleMessage};
//if (395180 in (getDLCs 2)) exitWith {["You need to own the Apex DLC in order to do a Drug Runner mission!", "basic"] spawn life_fnc_handleMessage};
if ((count (nearestObjects [getMarkerPos format ["drug_spawn_%1", _start], ["Car", "Ship", "Air"], 5])) >= 1) exitWith {["Unable to continue as there's another vehicle on the plane spawn point!", "basic"] spawn life_fnc_handleMessage};

// Double check to do mission
if !(["We'll supply you with the plane and drugs, but if you fail you'll be held liable for $15,000! Are you up for it?", "Drug Runner", "I'll do it!", "No, I'm afraid.", findDisplay 46, false, false] call BIS_fnc_guiMessage) exitWith {};

// Check that the player can afford to do a mission
if (life_atmcash < 15000) exitWith {["You don't have enough money in your bank account to put a deposit on the plane!", "basic"] spawn life_fnc_handleMessage};
life_atmcash = life_atmcash - 15000;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClupdatePartial;
[format ["A deposit of $%1 was taken from your bank account.", [15000] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

// Inform police?
private _informant = ((random 100) < 30);

private _classname = "";
if (497 in life_completedLifetimeQuests) then {_classname = "C_Plane_Civil_01_racing_F"} else {_classname = "C_Plane_Civil_01_F"};
// Create plane
private _plane = _classname createVehicle (getMarkerPos format ["drug_spawn_%1", _start]);
_plane setDir (markerDir format ["drug_spawn_%1", _start]);
_plane setFuel 0.5;

// Plane event handlers
// _plane addEventHandler["Killed", {_this spawn ASY_fnc_vehicleDead}];
// _plane addEventHandler["GetOut", {_this call life_fnc_vehicleExit}];
// _plane addEventHandler["GetIn", {_this call life_fnc_vehicleEnter}];
[_plane] spawn{while {uiSleep 0.5; !isNull (_this select 0)} do {(_this select 0) action ["cancelLand", (_this select 0)]}};

// Configure plane variables
_plane setVariable ["ga_side", "civ", true];
_plane setVariable ["ga_vinv", [[],0], true];
_plane setVariable ["ga_vcap", ["getVirtCap", "", typeOf _plane] call life_fnc_vehicleConfig, true];
_plane setVariable ["ga_vehOwners", [[getPlayerUID player, profileName]], true];
_plane setVariable ["ga_canChop", false, true];

// All drug running locations
private _drugRunners = ([1, 2, 3, 4, 5, 6]) - [_start];
private _targetID = selectRandom _drugRunners;
_drugRunners = _drugRunners - [_targetID];
_drugRunners = _drugRunners + [_start];

// Find drug runner targets
life_drug_end = missionNamespace getVariable (format ["drugrunner_%1", _targetID]);
life_drug_start = _target;

// Figure total time - [1/4 mins/meter + 1 min]
private _totalDistance = life_drug_start distance life_drug_end;
private _timer = time + (floor (((life_drug_start distance life_drug_end) * (0.3 / 1000)) * 60)) + 60 + 180;
_timer = if (_timer < (time + 360)) then [{time + 360}, {_timer}];
private _startTime = time;

// Log start
private _instanceID = floor (random 999999);
private _startLogTime = time;
private _collectionTime = 0;
[["-AIRDRUGRUNNER-", player, (profileName), format ["Air Drug Runner Started (ID: %1), Start Port: %2, Start Pos: %3, Time To Collect: %4 minutes", _instanceID, _start, getPosATL player, ((_timer - 60) / 60)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

life_drug_distanceTraveled = 0;

// Create task and inform player
private _task = player createSimpleTask [format ["Delivery_%1", _start]];
["DeliveryAssigned", ["Collect the drugs"]] call BIS_fnc_showNotification;
private _notice = format ["Bring the plane to the drug runner airfield at location %1 and load it with the drugs. You have %2 minutes!", _targetID, floor((_timer - time) / 60)];
_task setSimpleTaskDescription [_notice, "Drug Running", "Drug Running"];
_task setSimpleTaskDestination (getPos life_drug_end);
_task setTaskState "Assigned";
player setCurrentTask _task;
systemChat _notice;
[_notice, "basic"] spawn life_fnc_handleMessage;

// Inform the police
if (_informant) then {
	private _message = format ["You receive word that a plane may land at Drug Runner Airfield %1 to pickup drugs within the next %2 minutes.", _targetID, floor ((_timer - time) / 60)];
	[[_message,"copalert"],"life_fnc_handleMessage",west,false,false] spawn life_fnc_MP;
};

// Draw line to target destination when map is open
(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {(_this select 0) drawLine [getPosATL player, getPosATL life_drug_end, [0,0,1,1]]}];

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;
_progressText ctrlSetText "Time to collect";
_progressBar progressSetPosition 1;

// Set drug stage
life_drug_stage = 1;

// Start mission one conditions [COLLECT]
private _completed = while {(_timer - time) >= 0} do {

	_checks = _checks + 1;

	// Create time remaining string
	private _timeRemaining = toArray([_timer - time, "MM:SS"] call BIS_fnc_secondsToString);
	if ((_timeRemaining select 0) in [48]) then {_timeRemaining deleteAt 0};
	private _isSeconds = ((_timeRemaining select 0) in [48]);
	_timeRemaining = toString(_timeRemaining);

	// Update progress bar
	_progressText ctrlSetText format ["Time to collect: %1 %2", _timeRemaining, if (_isSeconds) then [{"seconds"}, {"minutes"}]];
	_progressBar progressSetPosition (1 - ((time - _startTime) / (_timer - _startTime)));

	if (((getpos player select 2) >= 2) && (_checks >= 10000)) then
	{
	_height pushBack (getPos player select 2);
	_checks = 0;
	};

	// Success condition
	private _success = if (life_drug_stage isEqualTo 2) then {

		// Error checks
		if (isNull _plane) exitWith {["Your plane could not be found!", "basic"] spawn life_fnc_handleMessage; life_drug_stage = 1; false};
		if ((_plane distance life_drug_end) > 50) exitWith {["The supplied plane must be within 50 meters to load the drugs!", "basic"] spawn life_fnc_handleMessage; life_drug_stage = 1; false};

		true
	} else {false};

	// Bonus infamy for collecting with time to spare
	if (_success && ((_timer - time) >= 120)) then {
		[20, true] call life_fnc_addInfamy;
		["You collected the drugs with time to spare! Bonus infamy awarded.", "basic"] spawn life_fnc_handleMessage;
	};

	// Condition checks
	if (_success) exitWith {[true, 0]};
	if (!alive player) exitWith {[false, 1]};
	if ((isNull _plane) || (!alive _plane)) exitWith {[false, 2]};
	if (life_drug_stage isEqualTo 4) exitWith {[false, 3]};

	// Failed
	[false, 0];
};

// Check if mission failed
if !(_completed select 0) exitWith {

	// Inform player
	systemChat "The smugglers keep the $15,000 you loaned them to cover their expenses";
	switch (_completed select 1) do {

		// Died
		case 1: {
			["DeliveryFailed", ["You failed to collect the drugs because you died!"]] call BIS_fnc_showNotification;
			// [931, player, format ["Failed a drug delivery mission (died) and was charged $15,000."]] remoteExecCall ["ASY_fnc_logIt",2];
		};

		// Crash
		case 2: {
			["DeliveryFailed", ["Your vehicle has been destroyed. You've failed!"]] call BIS_fnc_showNotification;
			// [931, player, format ["Failed a drug delivery mission (plane destroyed) and was charged $15,000."]] remoteExecCall ["ASY_fnc_logIt",2];
		};

		// Quit
		case 3: {
			[[0,1,2], "You've abandoned the job! The smugglers keep $3,000 from the money you loaned them."] call life_fnc_broadcast;
			life_atmcash = life_atmcash + 12000;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		};

		// Timer
		default {
			["DeliveryFailed", ["You've taken too long to get the drugs. You've failed!"]] call BIS_fnc_showNotification;
			// [931, player, format ["Failed a drug delivery mission (time) and was charged $15,000."]] remoteExecCall ["ASY_fnc_logIt",2];
		};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	// Fail mission
	_task setTaskState "Failed";
	player removeSimpleTask _task;
	life_drug_stage = 0;

	// Wait to remove plane
	if (!isNull _plane) then {
		while {!isNull _plane} do {
			if ({alive _x} count (crew _plane) isEqualTo 0) exitWith {
				deleteVehicle _plane;
				(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
			};
		};
	};
};

// Prepare for mission two
if (isNull _plane) exitWith {["Your plane could not be found!", "basic"] spawn life_fnc_handleMessage};
if ((_plane distance life_drug_end) > 50) exitWith {["The supplied plane must be within 50 meters to load the drugs!", "basic"] spawn life_fnc_handleMessage};

life_drug_distanceTraveled = life_drug_distanceTraveled + ((getPosATL life_drug_start) distance2D (getPosATL life_drug_end));
private _collectID = _targetID;
_collectionTime = time - _startLogTime;

// Find next delivery location
life_drug_start = life_drug_end;
_targetID = selectRandom _drugRunners;
life_drug_end = missionNamespace getVariable format ["drugrunner_%1", _targetID];

// Reset timer [1/4 mins/meter + 1 min]
_totalDistance = _totalDistance + (life_drug_start distance life_drug_end);
_timer = time + (floor (((life_drug_start distance life_drug_end) * (0.3 / 1000)) * 60)) + 60 + 180;
_timer = if (_timer < (time + 360)) then [{time + 360}, {_timer}];
_startTime = time;

[["-AIRDRUGRUNNER-", player, (profileName), format ["Air Drug Runner Collected (ID: %1), Collect Port: %2, Collect Pos: %3, Time To Deliver: %4 minutes", _instanceID, _collectID, getPosATL player, ((_timer - 60) / 60)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

// Update task information
_task setTaskState "Succeeded";
player removeSimpleTask _task;
_task = player createSimpleTask [format ["Delivery_%1", _targetID]];
systemChat "The aircraft is now loaded with drugs. Don't get caught!";
["DeliveryAssigned", ["Deliver drugs to smuggler"]] call BIS_fnc_showNotification;
_notice = format ["Return the plane, with the drugs, to location %1. You have %2 minutes.", _targetID, floor ((_timer - time) / 60)];
_task setSimpleTaskDescription [_notice, "Drug Running"," Drug Running"];
_task setSimpleTaskDestination (getPos life_drug_end);
_task setTaskState "Assigned";
player setCurrentTask _task;
systemChat _notice;
[_notice, "basic"] spawn life_fnc_handleMessage;

// Set variable
_plane setVariable ["ga_drugrunning", true, true];

// Inform police
if (_informant) then {
	private _message = format ["You receive word that a plane laden with drugs may land at Drug Runner Airfield %1 within the next %2 minutes.", _targetID, floor ((_timer - time) / 60)];
	[[_message, "copalert"], "life_fnc_handleMessage", west] spawn life_fnc_MP;
};

// Start mission two conditions [DELIVER]
_completed = while {(_timer - time) >= 0} do {

	_checks = _checks + 1;

	// Create time remaining string
	private _timeRemaining = toArray([_timer - time, "MM:SS"] call BIS_fnc_secondsToString);
	if ((_timeRemaining select 0) in [48]) then {_timeRemaining deleteAt 0};
	private _isSeconds = ((_timeRemaining select 0) in [48]);
	_timeRemaining = toString(_timeRemaining);

	// Update progress bar
	_progressText ctrlSetText format ["Time to deliver: %1 %2", _timeRemaining, if (_isSeconds) then [{"seconds"}, {"minutes"}]];
	_progressBar progressSetPosition (1 - ((time - _startTime) / (_timer - _startTime)));

if (((getpos player select 2) >= 2) && (_checks >= 10000)) then
	{
	_height pushBack (getPos player select 2);
	_checks = 0;
	};

	// Success condition
	private _success = if (life_drug_stage isEqualTo 3) then {

		// Error checks
		if (isNull _plane) exitWith {["Your plane could not be found!", "basic"] spawn life_fnc_handleMessage; life_drug_stage = 2; false};
		if ((_plane distance life_drug_end) > 50) exitWith {["The supplied plane must be within 50 meters to load the drugs!", "basic"] spawn life_fnc_handleMessage; life_drug_stage = 2; false};

		true
	} else {false};

	// Bonus infamy for delivering with time to spare
	if (_success && ((_timer - time) >= 120)) then {
		[20, true] call life_fnc_addInfamy;
		["You delivered the drugs with time to spare! Bonus infamy awarded.", "basic"] spawn life_fnc_handleMessage;
	};

	// Condition checks
	if (_success) exitWith {[true, 0]};
	if (!alive player) exitWith {[false, 1]};
	if ((isNull _plane) || (!alive _plane)) exitWith {[false, 2]};
	if (life_drug_stage isEqualTo 4) exitWith {[false, 3]};

	// Failed
	[false, 0];
};

// Check if mission failed
if !(_completed select 0) exitWith {

	// Inform player
	systemChat "The smugglers keep the $15,000 you loaned them to cover their expenses!";
	switch (_completed select 1) do {

		// Died
		case 1: {
			["DeliveryFailed", ["You failed to deliver the drugs because you died!"]] call BIS_fnc_showNotification;
			// [931, player, format ["Failed a drug delivery mission (died) and was charged $15,000."]] remoteExecCall ["ASY_fnc_logIt",2];
		};

		// Crash
		case 2: {
			["DeliveryFailed", ["Your vehicle has been destroyed. You've failed!"]] call BIS_fnc_showNotification;
			// [931, player, format ["Failed a drug delivery mission (plane destroyed) and was charged $15,000."]] remoteExecCall ["ASY_fnc_logIt",2];
		};

		// Quit
		case 3: {
			[[0,1,2], "You've abandoned the job! The smugglers keep $3,000 from the money you loaned them."] call life_fnc_broadcast;
			life_atmcash = life_atmcash + 12000;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		};

		// Timer
		default {
			["DeliveryFailed", ["You've taken too long to deliver the drugs. You've failed!"]] call BIS_fnc_showNotification;
			// [931, player, format ["Failed a drug delivery mission (time) and was charged $15,000."]] remoteExecCall ["ASY_fnc_logIt",2];
		};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	// Fail mission
	_task setTaskState "Failed";
	player removeSimpleTask _task;
	life_drug_stage = 0;
	_height = [];

	// Wait to remove plane
	if (!isNull _plane) then {
		while {!isNull _plane} do {
			if ({alive _x} count (crew _plane) isEqualTo 0) exitWith {
				deleteVehicle _plane;
				(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
			};
		};
	};
};

// Give reward
private _sum = 0;
{
	_sum = _sum + _x;
} forEach _height;

private _averageHeight = (_sum / (count _height));
private _money = switch (true) do{
	case (_averageHeight <= 10) : {1.4};
	case (_averageHeight <= 15) : {1.2};
	case (_averageHeight <= 20) : {1.0};
	case (_averageHeight <= 30) : {.90};
	case (_averageHeight <= 40) : {.75};
	default {.65};
};

private _reward = (floor(_totalDistance * _money));

life_cash = life_cash + _reward;
life_ucashCacheC = ((life_cash / 2) + 5);
life_atmcash = life_atmcash + 15000;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[format ["You were rewarded $%1 for completing the Drug Runner mission, with an average height of %3 and $%2 was transferred back to your bank account.", [_reward] call life_fnc_numberText, [15000] call life_fnc_numberText,[_averageHeight] call life_fnc_numbertext], "basic"] spawn life_fnc_handleMessage;
life_side_exp = life_side_exp + 10;
_height = [];
["drugrunnerplanes", 1] call life_fnc_statArrUpdate;

if ((_money isEqualTo 1.4) || (_money isEqualTo 1.2)) then {
	["action", "lowdrugrunner", 1] call life_fnc_handleQuest;
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

// Reset and exit
deleteVehicle _plane;
(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
_task setTaskState "Succeeded";
player removeSimpleTask _task;
life_drug_stage = 0;

// Inform player and update to server
if ((((life_lastPersistVar select 0) isEqualTo "ga_drugtrace") && ((life_lastPersistVar select 1) < time)) || !((life_lastPersistVar select 0) isEqualTo "ga_drugtrace")) then {
	[[getPlayerUID player, "ga_drugtrace", time],"TON_fnc_varPersist", 2] spawn life_fnc_MP;
	life_lastPersistVar = ["ga_drugtrace", time + 30];
};

[80, true] call life_fnc_addInfamy;

// HandleQuestActions (Search me to find all handlers)
["action", "completedrugrunner", 1] call life_fnc_handleQuest;

life_drug_distanceTraveled = life_drug_distanceTraveled + ((getPosATL life_drug_start) distance2D (getPosATL life_drug_end));

// Save drug runner statistics to database
private _totalTime = time - _startLogTime;
private _deliveryTime = _totalTime - _collectionTime;
[player, _start, _collectID, _targetID, _collectionTime, _deliveryTime, _totalTime] remoteExecCall ["TON_fnc_drugRunnerSRV", 2];

[["-AIRDRUGRUNNER-", player, (profileName), format ["Air Drug Runner Completed (ID: %1), Complete Port: %2, Complete Pos: %3, Took: %4 minutes, Time Left To Deliver: %5 minutes, Total Distance Traveled: %6 meters, Payment: $%7", _instanceID, _targetID, getPosATL player, ((time - _startLogTime) / 60), ((_timer - time) / 60), [life_drug_distanceTraveled] call life_fnc_numberText, [_reward] call life_fnc_numberText]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
