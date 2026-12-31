// File: fn_serviceChopper.sqf
// Author: Tonic
// Description: Main functionality for the chopper service paid, to be replaced in later version.

if ([] call life_fnc_checkIntegrity) exitWith {};

disableSerialization;
if (life_action_in_use) exitWith {["You are already doing an action. Please wait for it to end.", "basic"] spawn life_fnc_handleMessage};

private _search = nearestObjects[getPos air_sp, ["Air"],5];
if (_search isEqualTo []) exitWith {["There isn't a chopper on the helipad!", "basic"] spawn life_fnc_handleMessage};
if (life_cash < 1000) exitWith {["You need $1,000", "basic"] spawn life_fnc_handleMessage};
life_action_in_use = true;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// ..
private _text = "Servicing Chopper";
_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.2;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if (_cp >= 1) exitWith {};
};

private _nearestChopper = _search select 0;

if (!alive _nearestChopper || {_nearestChopper distance air_sp > 15}) exitWith {
    life_action_in_use = false;
    ["The vehicle is no longer alive or on the helipad!", "basic"] spawn life_fnc_handleMessage;
};

if (!local _nearestChopper) then {
    [[_nearestChopper,1],"life_fnc_setFuel",_nearestChopper] spawn life_fnc_MP;
} else {
    _nearestChopper setFuel 1;
};

private _asy_dmg = _nearestChopper;
_asy_dmg setDamage 0;
life_cash = life_cash - 1000;
life_ucashCacheC = ((life_cash / 2) + 5);

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

titleText ["Your chopper is now repaired and refuelled.","PLAIN DOWN"];
life_action_in_use = false;
