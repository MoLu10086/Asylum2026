// File: fn_ignBomb.sqf
// Author: Mr. SLick
// Description: Makes a car go boom. when the engine is turned on

if !(params [
    ["_vehicle", objNull, [objNull]]
]) exitWith {};

private _className = typeOf _vehicle;

if !((_vehicle isKindOf "Car") || (_vehicle isKindOf "Air") || (_vehicle isKindOf "Ship")) exitWith {["The explosive cannot be fitted to this vehicle!"] spawn life_fnc_handleMessage};
if (isEngineOn _vehicle) exitWith {["This vehicle must have its engine turned off, before you start adding explosives!"] spawn life_fnc_handleMessage};
if (speed (vehicle player) > 0) exitWith {["This vehicle must be at a standstill before you start adding explosives!"] spawn life_fnc_handleMessage};
if (player isNotEqualTo (driver (vehicle player))) exitWith {["You must be in the driver seat of a vehicle to use this."] spawn life_fnc_handleMessage};
if !([false, "ignitionbomb", 1] call life_fnc_handleInv) exitWith {["You don't have an ignition bomb in your inventory!"] spawn life_fnc_handleMessage};

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;
private _text = "Attaching ignition bomb";
_pgText ctrlSetText format ["%2 (1%1)...","%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;
private _success = false;
life_action_in_use = true;

for "_i" from 0 to 1 step 0 do {
    uiSleep 0.25;
    _cP = _cP + 0.01;
    _progress progressSetPosition _cP;
    _pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
    if (_cP >= 1) exitWith {_success = true;};
    if (isNull objectParent player) exitWith {["You cannot exit the vehicle while planting the explosives."] spawn life_fnc_handleMessage};
    if (speed (vehicle player) > 0) exitWith {["The vehicle cannot move while planting the explosives."] spawn life_fnc_handleMessage};
    if (isEngineOn _vehicle) exitWith {};
    if !(alive player) exitWith {};
    if !(life_action_in_use) exitWith {};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
if !(_success) exitWith {[true, "ignitionbomb", 1] call life_fnc_handleInv;};
life_side_exp = life_side_exp + 20;

[[_vehicle, profileName, getPlayerUID player, player], "TON_fnc_ignBombSRV", 2] spawn life_fnc_MP;

[format ["You have attached an ignition bomb to this %1!", (getText (configFile >> "CfgVehicles" >> _className >> "displayName"))]] spawn life_fnc_handleMessage;
