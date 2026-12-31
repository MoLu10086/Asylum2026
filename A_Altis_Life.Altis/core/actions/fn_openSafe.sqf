// File: fn_openSafe.sqf
// Author: Paratus & Pizza Man
// Description: Try to open a fed safe.

// Parameters
params [
	["_target", player],
	["_caller", player],
	["_actionID", 0],
	["_useExplosive", false]
];

private _safe = cursorTarget;

// Error checks
if !(playerSide isEqualTo civilian) exitWith {};
if ((life_fed_robbed param [1, -1800]) > (serverTime - (60 * 60))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot open this safe. Try again in %1 minute(s).", ceil (((life_fed_robbed param [1, -1800]) - (serverTime - (60 * 60))) / 60)]] call life_fnc_broadcast};
if ((life_inv_demoCharge <= 0) && _useExplosive) exitWith {[2, "You need a demolition charge to do this."] call life_fnc_broadcast};
if !((vehicle player) isEqualTo player) exitWith {[2, "You cannot do this from within a vehicle."] call life_fnc_broadcast};
if (["fed"] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;};
if (!(life_fed_robbed select 0) && !([life_fed_robbed select 2, true] call life_fnc_policeRequired)) exitWith {}; // Already has a title text
if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot open this safe. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast};

// Find closest safe
private _nearbySafes = (nearestObjects [player, ["Land_Research_house_V1_F", "Land_Research_HQ_F"], 30]);
private _safe = if ((count _nearbySafes) >= 1) then {_nearbySafes select 0} else {objNull};

// Error checks
if (isNull _safe || !((typeOf _safe) in ["Land_Research_house_V1_F", "Land_Research_HQ_F"])) exitWith {[2, "There is no safe nearby."] call life_fnc_broadcast};
if ((_safe getVariable ["ga_vaultlocked", 1]) isEqualTo 0) exitWith {[2, "The safe is already unlocked."] call life_fnc_broadcast};

// Find closest vault
private _nearbyVaults = (nearestObjects [player, ["Land_Dome_Big_F", "Land_Dome_Small_F"], 30]);
private _vault = if ((count _nearbyVaults) >= 1) then {_nearbyVaults select 0} else {objNull};
if (isNull _vault) exitWith {[2, "There is no vault nearby."] call life_fnc_broadcast};
if ((_vault getVariable ["ga_vaultlocked", 1]) isEqualTo 1) exitWith {[2, "The vault needs to be unlocked before breaching the safe."] call life_fnc_broadcast};

// Find closest safe door
private _selectionNames = (selectionNames _safe) select {(_x find "door") >= 0};
private _closestSafeDoor = _selectionNames select 0;

{

	// Figure door distance
	private _distance = player distance (_safe modelToWorld (_safe selectionPosition _x));
	if ((_distance) < (player distance (_safe modelToWorld (_safe selectionPosition _closestSafeDoor)))) then {_closestSafeDoor = _x};
} forEach _selectionNames;

// Closest door position
private _closestSafeDoorPos = (_safe modelToWorld (_safe selectionPosition _closestSafeDoor));

if ((_useExplosive) && (life_inv_demoCharge <= 0)) exitWith {[2, "You need a demolition charge to do this."] call life_fnc_broadcast};
if ((player distance _closestSafeDoorPos) >= 3) exitWith {[2, "You are not close enough to the safe door."] call life_fnc_broadcast};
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
private _totalTime = if !(_useExplosive) then {25} else {10};
private _currentPoint = 0;
private _loopDelay = _totalTime / floor (100 / _increment);
private _text = if !(_useExplosive) then {"Cracking safe security locks"} else {"Planting a demolition charge"};

// Start progress bar
private _startCount = 0;
_progressBar progressSetPosition _startCount;
_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

// Animate action
private _duration = if (_useExplosive) then {5.882} else {20};
private _animation = if (_useExplosive) then {"AinvPknlMstpSnonWnonDnon_medic_1"} else {"AinvPknlMstpSnonWnonDnon_medic_1"};
[_animation, _duration] spawn life_fnc_handleAnim;

// Animate progress bar and return result
private _isSuccess = for "_i" from 0 to 1 step 0 do {

	// Loop delay
	uiSleep _loopDelay;

	// Error checks
	if (isNull _progressBar) exitWith {[2, "You have failed to hack the safe."] call life_fnc_broadcast; false};

	// Update current position
	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

	// Update progress bar
	_progressBar progressSetPosition _currentPoint;
	_progressText ctrlSetText format ["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

	// Check to exit
	if (_currentPoint >= 1) exitWith {true};
	if ((speed player) >= 2) exitWith {[2, "You have failed to hack the safe."] call life_fnc_broadcast; false};
	if !((vehicle player) isEqualTo player) exitWith {[2, "You have failed to hack the safe."] call life_fnc_broadcast; false};
	if ((!life_action_in_use) || (!alive player) || ((player distance _closestSafeDoorPos) >= 3)) exitWith {[2, "You have failed to hack the safe."] call life_fnc_broadcast; false};
	if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {[2, "You have failed to hack the safe."] call life_fnc_broadcast; false};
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

	// Check breach type
	if (_useExplosive) then {

		// Successful plant. Remove charge from inventory
		[false, "demoCharge", 1] call life_fnc_handleInv;

		// Get nearby players
		private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 30};

		// Inform player
		[2, "Blasting charge activated, move away from the door."] call life_fnc_broadcast;
		[[player, "bombarm"], "life_fnc_playSound", _toSend, false, false] spawn life_fnc_MP;
		uiSleep 2.5;

		// Init
		private _demoChargeClass = "GrenadeHand";
		private _maxTime = serverTime + 6;

		// Create demolition charge blast
		private _demoCharge = _demoChargeClass createVehicle _closestSafeDoorPos;
		private _asy_pos = _closestSafeDoorPos;
		while {(!isNull _demoCharge) && (serverTime < _maxTime)} do {_demoCharge setPos _asy_pos; uiSleep 0.01};

		// "Blast" the safe door open
		{_safe animate [_x, 0.2]} forEach ((animationNames _safe) select {(_x find _closestSafeDoor) >= 0});
	};

	// Find and unlock all the doors of the safe
	private _doorCount = getNumber(configFile >> "CfgVehicles" >> (typeOf _safe) >> "numberOfDoors");
	for "_i" from 1 to _doorCount do {_safe setVariable [format ["bis_disabled_door_%1", _i], 0, true]};
	_safe setVariable ["ga_vaultlocked", 0, true];

	// Vault has been hacked
	[25, true] call life_fnc_addInfamy; // fed has 15 safes
	life_side_exp = life_side_exp + 25;
	[2, "The safe doors have been breached, and are now unlocked."] call life_fnc_broadcast;
	["fedsafeopened", 1] call life_fnc_statArrUpdate;

	// In case somehow the fed alarm has not been activated
	if !(life_fed_robbed select 0) then {[[player], "TON_fnc_fedRobbery", 2] spawn life_fnc_MP;};
};
