// File: fn_useFireExtinguisher.sqf
// Description: Handles using a fire extinguisher to help extinguish fires

params [
	["_houseObj", objNull, [objNull]]
];

if (isNull _houseObj) exitWith {["Could not find a fire nearby to extinguish.", "basic"] spawn life_fnc_handleMessage;};
if !(_houseObj getVariable ["ga_houseOnFire", false]) exitWith {["That building is not on fire!"] spawn life_fnc_handleMessage;};
if (player distance _houseObj > 30) exitWith {["You are too far away from the fire!"] spawn life_fnc_handleMessage;};

if !([false, "fireextinguisher", 1] call life_fnc_handleInv) exitWith {["You don't have a fire extinguisher in your inventory!"] spawn life_fnc_handleMessage;};

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// Setup progress bar
private _text = "Using fire extinguisher";
_pgText ctrlSetText format ["%2 (1%1)...","%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;
private _success = false;
life_action_in_use = true;

[["Acts_TerminalOpen", 30, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.12;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
	if (_cP >= 1) exitWith {_success = true;};
	if (speed player > 0) exitWith {["You have failed using the fire extinguisher due to movement."] spawn life_fnc_handleMessage;};
	if !(alive player) exitWith {};
	if !(_houseObj getVariable ["ga_houseOnFire", false]) exitWith {["The fire has already been extinguished!"] spawn life_fnc_handleMessage;};
	if (player distance _houseObj > 30) exitWith {["You have moved too far away from the fire!"] spawn life_fnc_handleMessage;};
	if !(life_action_in_use) exitWith {};
};

["", 0, "switchMove", player] spawn life_fnc_handleAnim;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;

if !(_success) exitWith {[true, "fireextinguisher", 1] call life_fnc_handleInv;};

// Fire extinguisher was used successfully - notify all players and reduce fire
private _nearbyPlayers = allPlayers select {_x distance2D _houseObj <= 100};
["A civilian has used a fire extinguisher to help extinguish the fire!"] remoteExec ["life_fnc_handleMessage", _nearbyPlayers];

// Send to server to reduce fire impact
[["useFireExtinguisher", [_houseObj, player]], "TON_fnc_medicFireSRV", 2] spawn life_fnc_MP;

["You have used the fire extinguisher to help with the fire!"] spawn life_fnc_handleMessage;