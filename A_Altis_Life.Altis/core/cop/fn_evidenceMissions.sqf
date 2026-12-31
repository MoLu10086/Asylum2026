// File: fn_bankMissions.sqf
// Description: Creates bank run mission tasks

if ([] call life_fnc_checkIntegrity) exitWith {};

params ["_target", "_caller", "_actionId", "_arguments"];
_arguments params [["_start", 0, [0]]];

// Player wants to abandon
if (_start isEqualTo 0) exitWith {

	// Double check that player wants to abandon
	if !(["Are you sure you want to abandon the job? Evidence division will take 0 for their troubles.", "Evidence Mission", "Yes, I'm sure!", "No, keep going", findDisplay 46, false, false] call BIS_fnc_guiMessage) exitWith {};
	life_evidence_stage = 4;
};

// Error checks
if !(playerSide isEqualTo west) exitWith {["Only cops can perform evidence delivery missions!", "basic"] spawn life_fnc_handleMessage};
if ((count (nearestObjects [getMarkerPos format ["cop_g_%1", _start], ["Car", "Ship", "Air"], 5])) >= 1) exitWith {["Unable to continue as there's another vehicle on the truck spawn point!", "basic"] spawn life_fnc_handleMessage};

// Double check to do mission
if !(["We'll supply you with the truck, but if you fail you'll be held liable for $10,000! Are you up for it?", "Evidence Mission", "I'll do it!", "No, I'm afraid.", findDisplay 46, false, false] call BIS_fnc_guiMessage) exitWith {};

private _spawn = switch (_start) do {
	case 1: {1};
	case 4: {4};
	case 8: {8};
	case 26: {26};
	case 11: {11};
	case 13: {13};
	case 23: {23};
};
// Check that the player can afford to do a mission
if (life_atmcash < 10000) exitWith {["You don't have enough money in your bank account to put a deposit on the cash!", "basic"] spawn life_fnc_handleMessage};
life_atmcash = life_atmcash - 10000;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClupdatePartial;
[format ["A deposit of $%1 was taken from your bank account.", [10000] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

// Create Truck
private _truck = "C_Offroad_01_comms_F" createVehicle (getMarkerPos format ["cop_g_%1", _spawn]);
_truck setDir (markerDir format ["cop_g_%1", _spawn]);
_truck setFuel 0.75;

// Configure Truck variables
_truck setVariable ["ga_side", "civ", true];
_truck setVariable ["ga_vinv", [[],0], true];
_truck setVariable ["ga_vcap", ["getVirtCap", "", typeOf _truck] call life_fnc_vehicleConfig, true];
_truck setVariable ["ga_vehOwners", [[getPlayerUID player, profileName]], true];
_truck setVariable ["ga_canChop", false, true];
clearWeaponCargoGlobal _truck;
clearMagazineCargoGlobal _truck;
clearBackpackCargoGlobal _truck;
clearItemCargoGlobal _truck;
_truck enableRopeAttach false;
_truck lock true;

// All drug running locations
private _pickups = ([1,2,3,4,5,6,7,9,10,11]);
private _banks = ([1,4,8,11,13]);
private _legal = "evidence mission";

private _targetID = selectRandom _pickups;

life_evidence_pickup = missionNamespace getVariable (format ["bankpickup_%1", _targetID]);
life_evidence_start = _target;

// Figure total time - [1/4 mins/meter + 1 min]
private _totalDistance = life_evidence_start distance life_evidence_pickup;
private _timer = time + (floor (((life_evidence_start distance life_evidence_pickup) * (1.1 / 1000)) * 60)) + 60;
_timer = if (_timer < (time + 180)) then [{time + 180}, {_timer}];
private _startTime = time;

_truck setObjectTextureGlobal [0,'images\police_offroad.jpg'];

// Log start
private _instanceID = floor (random 999999);
private _startLogTime = time;
[["-EVIDELMISSION-", player, (profileName), format ["Evidence Delivery Mission Started (ID: %1), Start HQ: %2, Start Pos: %3, Time To Collect: %4 minutes", _instanceID, _start, getPosATL player, ((_timer - 60) / 60)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

life_evidence_distanceTraveled = 0;


private _nearestLocation = text (nearestLocations [(getPosATL life_evidence_pickup), ["NameCityCapital", "NameCity"], 5000] select 0);
private _nearestStart = text (nearestLocations [(getPosATL player), ["NameCityCapital", "NameCity"], 5000] select 0);

// Create task and inform player
private _task = player createSimpleTask [format ["Delivery_%1", _start]];
["DeliveryAssigned", ["Collect the cash"]] call BIS_fnc_showNotification;

private _locationName = "crime scene";


// Inform the police
if (random 3 < 1) then {
	private _message = format ["You receive word that a truck has been dispatched from the %1 APD HQ to pickup seized evidence near %2, they are expected to arrive within the next %3 minutes.",_nearestStart ,_nearestLocation , floor ((_timer - time) / 60)];
	[[_message, "copalert"], "life_fnc_handleMessage", civilian] spawn life_fnc_MP;
};

private _notice = format ["Bring the truck to the %3 near %1 and load it with the evidence. You have %2 minutes!", _nearestLocation, floor((_timer - time) / 60), _locationName];

_task setSimpleTaskDescription [_notice, "Evidence Truck Driving", "Evidence Truck Driving"];
_task setSimpleTaskDestination (getPosATL life_evidence_pickup);
_task setTaskState "Assigned";
player setCurrentTask _task;
systemChat _notice;
[_notice, "basic"] spawn life_fnc_handleMessage;

// Draw line to target destination when map is open
(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {(_this select 0) drawLine [getPosATL player, getPosATL life_evidence_pickup, [0,0,1,1]]}];

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;
_progressText ctrlSetText "Time to collect";
_progressBar progressSetPosition 1;

// Set drug stage
life_evidence_stage = 1;

// Start mission one conditions [COLLECT]
private _completed = while {(_timer - time) >= 0} do {

	// Create time remaining string
	private _timeRemaining = toArray([_timer - time, "MM:SS"] call BIS_fnc_secondsToString);
	if ((_timeRemaining select 0) in [48]) then {_timeRemaining deleteAt 0};
	private _isSeconds = ((_timeRemaining select 0) in [48]);
	_timeRemaining = toString(_timeRemaining);

	// Update progress bar
	_progressText ctrlSetText format ["Time to collect: %1 %2", _timeRemaining, if (_isSeconds) then [{"seconds"}, {"minutes"}]];
	_progressBar progressSetPosition (1 - ((time - _startTime) / (_timer - _startTime)));

	// Success condition
	private _success = if (life_evidence_stage isEqualTo 2) then {

		// Error checks
		if (isNull _truck) exitWith {["Your truck could not be found!", "basic"] spawn life_fnc_handleMessage; life_evidence_stage = 1; false};
		if ((_truck distance life_evidence_pickup) > 50) exitWith {["The supplied truck must be within 50 meters to load the evidence!", "basic"] spawn life_fnc_handleMessage; life_evidence_stage = 1; false};

		true
	} else {false};

	// Condition checks
	if (_success) exitWith {[true, 0]};
	if (!alive player) exitWith {[false, 1]};
	if ((isNull _truck) || (!alive _truck)) exitWith {[false, 2]};
	if (life_evidence_stage isEqualTo 4) exitWith {[false, 3]};

	// Failed
	[false, 0];
};

// Check if mission failed
if !(_completed select 0) exitWith {

	// Inform player
	systemChat "The evidence division keep the $10,000 you loaned them to cover their expenses";
	switch (_completed select 1) do {

		// Died
		case 1: {
			["DeliveryFailed", ["You failed to collect the cash because you died!"]] call BIS_fnc_showNotification;
		};

		// Crash
		case 2: {
			["DeliveryFailed", ["Your truck has been destroyed. You've failed!"]] call BIS_fnc_showNotification;
		};

		// Quit
		case 3: {
			[[0,1,2], "You've abandoned the job! The evidence lockup keep $0 from the money you loaned them."] call life_fnc_broadcast;
			life_atmcash = life_atmcash + 10000;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			if (!isNull _truck) then {
			while {!isNull _truck} do {
			if ({alive _x} count (crew _truck) isEqualTo 0) exitWith {
			deleteVehicle _truck;
			(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
			};
		};
	};		};

		// Timer
		default {
			["DeliveryFailed", ["You've taken too long to get the evidence. You've failed!"]] call BIS_fnc_showNotification;
		};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	// Fail mission
	_task setTaskState "Failed";
	player removeSimpleTask _task;
	life_evidence_stage = 0;

	// Wait to remove plane
	if (!isNull _truck) then {
		while {!isNull _truck} do {
			if ({alive _x} count (crew _truck) isEqualTo 0) exitWith {
				uiSleep 90;
				deleteVehicle _truck;
				(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
			};
		};
	};
};

// Prepare for mission two
if (isNull _truck) exitWith {["Your truck could not be found!", "basic"] spawn life_fnc_handleMessage};
if ((_truck distance life_evidence_pickup) > 50) exitWith {["The supplied truck must be within 50 meters to load the evidence!", "basic"] spawn life_fnc_handleMessage};

life_evidence_distanceTraveled = life_evidence_distanceTraveled + ((getPosATL life_evidence_start) distance2D (getPosATL life_evidence_pickup));
private _collectID = _targetID;

// Find next delivery location
life_evidence_start = life_evidence_pickup;
_targetID = selectRandom _banks;

//Bank near......
life_evidence_deliver = format ["cop_g_%1", _targetID];

// Reset timer [1/4 mins/meter + 1 min]
_totalDistance = _totalDistance + (life_evidence_start distance (getMarkerPos life_evidence_deliver));
_timer = time + (floor (((life_evidence_start distance (getMarkerPos life_evidence_deliver)) * (1.1 / 1000)) * 60)) + 60;
_timer = if (_timer < (time + 180)) then [{time + 180}, {_timer}];
_startTime = time;

[["-EVIDELMISSION-", player, (profileName), format ["Evidence Collected (ID: %1), Start Pos: %2, Collect Pos: %3, Time To Deliver: %4 minutes", _instanceID, _collectID, getPosATL player, ((_timer - 60) / 60)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

private _nearestLocation = text (nearestLocations [(getMarkerPos life_evidence_deliver), ["NameCityCapital", "NameCity"], 5000] select 0);
private _nearestStart = text (nearestLocations [(getPosATL player), ["NameCityCapital", "NameCity"], 5000] select 0);

// Update task information
_task setTaskState "Succeeded";
player removeSimpleTask _task;
_task = player createSimpleTask [format ["Delivery_%1", _targetID]];
systemChat "The truck is now loaded with evidence. Don't get killed!";
["DeliveryAssigned", ["Deliver evidence to the HQ"]] call BIS_fnc_showNotification;
_notice = format ["Return the truck, with the cash, to the HQ near %1. You have %2 minutes.", _nearestLocation, floor ((_timer - time) / 60)];
_task setSimpleTaskDescription [_notice, "Evidence Truck Driving"," Evidence Truck Driving"];
_task setSimpleTaskDestination (getMarkerPos life_evidence_deliver);
_task setTaskState "Assigned";
player setCurrentTask _task;
systemChat _notice;
[_notice, "basic"] spawn life_fnc_handleMessage;
(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {(_this select 0) drawLine [getPosATL player, getMarkerPos life_evidence_deliver, [0,0,1,1]]}];

// Set variable
_truck setVariable ["ga_bankdriving", true, true];

if (random 3 < 1) then {
	private _message = format ["You receive word that a truck has picked up the seized evidence from near %1, enroute to the APD HQ at %2, they are expected to arrive within the next %3 minutes.",_nearestStart ,_nearestLocation , floor ((_timer - time) / 60)];
	[[_message, "copalert"], "life_fnc_handleMessage", civilian] spawn life_fnc_MP;
};

// Start mission two conditions [DELIVER]
_completed = while {(_timer - time) >= 0} do {

	// Create time remaining string
	private _timeRemaining = toArray([_timer - time, "MM:SS"] call BIS_fnc_secondsToString);
	if ((_timeRemaining select 0) in [48]) then {_timeRemaining deleteAt 0};
	private _isSeconds = ((_timeRemaining select 0) in [48]);
	_timeRemaining = toString(_timeRemaining);

	// Update progress bar
	_progressText ctrlSetText format ["Time to deliver: %1 %2", _timeRemaining, if (_isSeconds) then [{"seconds"}, {"minutes"}]];
	_progressBar progressSetPosition (1 - ((time - _startTime) / (_timer - _startTime)));

	// Success condition
	private _success = if (life_evidence_stage isEqualTo 3) then {

		// Error checks
		if (isNull _truck) exitWith {["Your truck could not be found!", "basic"] spawn life_fnc_handleMessage; life_evidence_stage = 2; false};
		if ((_truck distance (getMarkerPos life_evidence_deliver)) > 50) exitWith {["The supplied truck must be within 50 meters to deliver the evidence!", "basic"] spawn life_fnc_handleMessage; life_evidence_stage = 2; false};

		true
	} else {false};

	// Condition checks
	if (_success) exitWith {[true, 0]};
	if (!alive player) exitWith {[false, 1]};
	if ((isNull _truck) || (!alive _truck)) exitWith {[false, 2]};
	if (life_evidence_stage isEqualTo 4) exitWith {[false, 3]};

	// Failed
	[false, 0];
};

// Check if mission failed
if !(_completed select 0) exitWith {

	// Inform player
	systemChat "The bank keep the $10,000 you loaned them to cover their expenses!";
	switch (_completed select 1) do {

		// Died
		case 1: {
			["DeliveryFailed", ["You failed to deliver the evidence because you died!"]] call BIS_fnc_showNotification;
		};

		// Crash
		case 2: {
			["DeliveryFailed", ["Your truck has been destroyed. You've failed!"]] call BIS_fnc_showNotification;
		};

		// Quit
		case 3: {
			[[0,1,2], "You've abandoned the job! The evidence division keep $2,500 from the money you loaned them."] call life_fnc_broadcast;
			life_atmcash = life_atmcash + 7500;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			if (!isNull _truck) then {
			while {!isNull _truck} do {
				if ({alive _x} count (crew _truck) isEqualTo 0) exitWith {
					deleteVehicle _truck;
					(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
				};
			};
		};
	};

		// Timer
		default {
			["DeliveryFailed", ["You've taken too long to deliver the evidence. You've failed!"]] call BIS_fnc_showNotification;
		};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	// Fail mission
	_task setTaskState "Failed";
	player removeSimpleTask _task;
	life_evidence_stage = 0;

	// Wait to remove plane
	if (!isNull _truck) then {
		while {!isNull _truck} do {
			if ({alive _x} count (crew _truck) isEqualTo 0) exitWith {
				uiSleep 90;
				deleteVehicle _truck;
				(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
			};
		};
	};
};

// Give reward
private _reward = (floor(_totalDistance * 1.25)); //2.5k per km


life_cash = life_cash + _reward;
life_ucashCacheC = ((life_cash / 2) + 5);
life_atmcash = life_atmcash + 10000;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[format ["You were rewarded $%1 for completing the evidence delivery mission and $%2 was transferred back to your bank account.", [_reward] call life_fnc_numberText, [10000] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
life_side_exp = life_side_exp + 10;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

// Reset and exit
deleteVehicle _truck;
(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
_task setTaskState "Succeeded";
player removeSimpleTask _task;
life_evidence_stage = 0;

life_evidence_distanceTraveled = life_evidence_distanceTraveled + ((getPosATL life_evidence_start) distance2D (getMarkerPos life_evidence_deliver));
[["-EVIDELMISSION-", player, (profileName), format ["Evidence Mission (ID: %1), Complete HQ: %2, Complete Pos: %3, Took: %4 minutes, Time Left To Deliver: %5 minutes, Total Distance Traveled: %6 meters, Payment: $%7, The mission was %8", _instanceID, _targetID, getPosATL player, ((time - _startLogTime) / 60), ((_timer - time) / 60), [life_evidence_distanceTraveled] call life_fnc_numberText, [_reward] call life_fnc_numberText, _legal]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
