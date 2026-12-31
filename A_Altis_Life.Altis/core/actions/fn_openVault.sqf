// File: fn_openVault.sqf
// Author: Paratus & Pizza Man
// Description: Try to open a fed vault.

// Error checks
if !(playerSide isEqualTo civilian) exitWith {};
if (life_inv_drill <= 0) exitWith {[2, "You need a diamond tip drill to do this."] call life_fnc_broadcast};
if ((life_fed_robbed param [1, -1800]) > (serverTime - (60 * 60))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot open this vault. Try again in %1 minute(s).", ceil (((life_fed_robbed param [1, -1800]) - (serverTime - (60 * 60))) / 60)]] call life_fnc_broadcast};
if !((vehicle player) isEqualTo player) exitWith {[2, "You cannot do this from within a vehicle."] call life_fnc_broadcast};
if (["fed"] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;};
if (!(life_fed_robbed select 0) && !([life_fed_robbed select 2, true] call life_fnc_policeRequired)) exitWith {}; // Already has a title text
if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot open this vault. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast};

// Find closest vault
private _nearbyVaults = (nearestObjects [player, ["Land_Dome_Big_F", "Land_Dome_Small_F"], 30]);
private _vault = if ((count _nearbyVaults) >= 1) then {_nearbyVaults select 0} else {objNull};

// Error checks
if (isNull _vault) exitWith {[2, "There is no vault nearby."] call life_fnc_broadcast};
if ((_vault getVariable ["ga_vaultlocked", 1]) isEqualTo 0) exitWith {[2, "The vault is already unlocked."] call life_fnc_broadcast};

// Find closest vault door
private _selectionNames = selectionNames _vault;
private _closestVaultDoor = _selectionNames select 0;

{

	// Figure door distance
	private _distance = player distance (_vault modelToWorld (_vault selectionPosition _x));
	if ((_distance) < (player distance (_vault modelToWorld (_vault selectionPosition _closestVaultDoor)))) then {_closestVaultDoor = _x};
} forEach _selectionNames;

// Closest door position
private _closestVaultDoorPos = (_vault modelToWorld (_vault selectionPosition _closestVaultDoor));

// Error checks
if !(_closestVaultDoor in ["door_1a", "door_1b", "door_2a", "door_2b"]) exitWith {[2, "You must hack the vault from the electrical panel near the side door."] call life_fnc_broadcast};
if ((player distance _closestVaultDoorPos) >= 4) exitWith {[2, "You are not close enough to the electrical panel."] call life_fnc_broadcast};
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
private _totalTime = 60;
private _currentPoint = 0;
private _loopDelay = _totalTime / floor(100 / _increment);
private _text = "Hacking vault security locks";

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

	// Loop delay
	uiSleep _loopDelay;

	// Error checks
	if (isNull _progressBar) exitWith {[2, "You have failed to hack the vault."] call life_fnc_broadcast; false};

	// Update current position
	_currentPoint = (progressPosition _progressBar) + (_increment / 100);

	// Update progress bar
	_progressBar progressSetPosition _currentPoint;
	_progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

	// Check to exit
	if (_currentPoint >= 1) exitWith {true};
	if ((speed player) >= 2) exitWith {[2, "You have failed to hack the vault."] call life_fnc_broadcast; false};
	if !((vehicle player) isEqualTo player) exitWith {[2, "You have failed to hack the vault."] call life_fnc_broadcast; false};
	if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {[2, "You have failed to hack the vault."] call life_fnc_broadcast; false};
	if ((!life_action_in_use) || (!alive player) || ((player distance _closestVaultDoorPos) >= 4)) exitWith {[2, "You have failed to hack the vault."] call life_fnc_broadcast; false};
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

	// Find and unlock all the doors of the vault
	private _doorCount = getNumber(configFile >> "CfgVehicles" >> (typeOf _vault) >> "numberOfDoors");
	for "_i" from 1 to _doorCount do {_vault setVariable [format ["bis_disabled_door_%1", _i], 0, true]};
	_vault setVariable ["ga_vaultlocked", 0, true];

	// Vault has been hacked
	life_side_exp = life_side_exp + 50;
	[2, "The vault doors have been hacked, and are now unlocked."] call life_fnc_broadcast;

	// Close the doors of the vault if they are somehow open already
	{_vault animate [_x, 0, true]} forEach ((animationNames _vault) select {(_x find "locked") isEqualTo -1});

	// Set off federal reserve alarm
	if !(life_fed_robbed select 0) then {[[player],"TON_fnc_fedRobbery", 2] spawn life_fnc_MP;};
};
