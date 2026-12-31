// File: fn_openGate.sqf
// Author: Paratus & Pizza Man
// Description: Try to open a fed gate.

// Error checks
if !(playerSide in [civilian, west]) exitWith {};
if !((vehicle player) isEqualTo player) exitWith {titleText["You cannot do this from within a vehicle.","PLAIN DOWN"]};
if ((life_fed_robbed param [1, -1800]) > (serverTime - (60 * 60))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot open this gate. Try again in %1 minute(s).", ceil (((life_fed_robbed param [1, -1800]) - (serverTime - (60 * 60))) / 60)]] call life_fnc_broadcast};
if (!(life_fed_robbed select 0) && (playerSide isEqualTo west)) exitWith {[2, "You cannot unlock the gate when there is no robbery in progress."] call life_fnc_broadcast};
if ((life_inv_boltcutter <= 0) && (playerSide isEqualTo civilian)) exitWith {[2, "You need a boltcutter to do this."] call life_fnc_broadcast};
if (["fed"] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;};
if (!(life_fed_robbed select 0) && !([life_fed_robbed select 2, true] call life_fnc_policeRequired) && (playerSide isEqualTo civilian)) exitWith {}; // Already has a title text
if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot open this gate. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast};

// Find closest gate
private _nearbyGates = (nearestObjects [player, ["Land_BarGate_F"], 10]);
private _gate = if ((count _nearbyGates) >= 1) then {_nearbyGates select 0} else {objNull};

// Error checks
if (isNull _gate) exitWith {titleText ["There is no gate nearby.","PLAIN DOWN"];};
if ((_gate getVariable ["gate_max", 0]) isEqualTo 1) exitWith {[2, "The gate is already completely unlocked."] call life_fnc_broadcast};
if (life_action_in_use) exitWith {};
life_action_in_use = true;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;
life_action_in_use = true;

// Init [out of 100]
private _increment = 1;
private _totalTime = 5;
private _currentPoint = 0;
private _loopDelay = _totalTime / floor(100 / _increment);
private _text = if (playerSide isEqualTo civilian) then {"Bolt cutting federal reserve gate"} else {"Unlocking federal reserve gate"};

// Start progress bar
private _startCount = 0;
_progressBar progressSetPosition _startCount;
_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

// Animate action
private _duration = 5.882;
private _animation = "AinvPknlMstpSnonWnonDnon_medic_1";
[_animation, _duration] spawn life_fnc_handleAnim;

// Animate progress bar and return result
private _isSuccess = for "_i" from 0 to 1 step 0 do {

	// Loop delay
	uiSleep _loopDelay;

	// Error checks
	if (isNull _progressBar) exitWith {[2, "You have failed to bolt cut the gate."] call life_fnc_broadcast; false};

	// Update current position
	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

	// Update progress bar
	_progressBar progressSetPosition _currentPoint;
	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

	// Check to exit
	if (_currentPoint >= 1) exitWith {true};
	if !((vehicle player) isEqualTo player) exitWith {[2, "You have failed to bolt cut the gate."] call life_fnc_broadcast; false};
	if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {[2, "You have failed to bolt cut the gate."] call life_fnc_broadcast; false};
	if ((!life_action_in_use) || (!alive player) || ((player distance _gate) > 7)) exitWith {[2, "You have failed to bolt cut the gate."] call life_fnc_broadcast; false};
	if (["fed"] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage; false};

	false;
};

// Update
life_action_in_use = false;
[] spawn life_fnc_handleAnim;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

// Check to toggle
if (_isSuccess) then {

	// Log
	["boltcut", 1] call life_fnc_statArrUpdate;

	// Set gate's max rotation
	private _max = 1;
	_max = if ((_gate getVariable ["gate_max", 0]) isEqualTo 0.25) then {1} else {_max};
	_gate setVariable ["gate_max", _max, true];

	// Unlock/open federal reserve gate
	[2, "The gate is now unlocked."] call life_fnc_broadcast;
	_gate animateSource ["door_1_sound_source", _gate getVariable ["gate_max", 1]];

	// Possibly set off the federal reserve alarm
	if (!(life_fed_robbed select 0) && (playerSide isEqualTo civilian)) then {

		// Figure chance
		private _chance = 3;
		if ((ceil (random _chance)) isEqualTo 1) then {[[player], "TON_fnc_fedRobbery", 2] spawn life_fnc_MP;};
	};
};
