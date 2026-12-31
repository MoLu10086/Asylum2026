// File: fn_commitArsonClient.sqf
// Author: ObiWoki
// Description: Handles client side arson

params [
	["_houseObj",objNull,[objNull]]
];

if !(SRV_HousesSetup) exitWith {["The server is still initializing houses... please standby and try again later", "basic"] spawn life_fnc_handleMessage;};
if (isNull _houseObj) exitWith {["Something went wrong, this house is not an object!"] spawn life_fnc_handleMessage;};
if (_houseObj getVariable ["ga_restricted_house", false]) exitWith {["This house cannot be burned down.", "basic"] spawn life_fnc_handleMessage;};
if (((getPosATL player) inPolygon life_drugPenPoly) && (SRV_dominationEvent select 0)) exitWith {["Do you really think a huge column of fire is the best idea right now?"] spawn life_fnc_handleMessage;};


if (side player != civilian) exitWith {["I am pretty sure you should not be using this.", "basic"] spawn life_fnc_handleMessage;};

if !(alive _houseObj) exitWith {["What's the point in setting a broken house on fire? Go look somewhere else"] spawn life_fnc_handleMessage;};
if (player distance _houseObj > 10) exitWith {["You can't light a fire from this far away! You do not have the force!"] spawn life_fnc_handleMessage;};
if (_houseObj in SRV_houseOnFire) exitWith {["You are burning to a crisp, get out of here! This house is already on fire"] spawn life_fnc_handleMessage;};
if (count SRV_houseOnFire >= 5) exitWith {["There are too many housefires ongoing right now, give the fire brigade a break will ya!"] spawn life_fnc_handleMessage;};

if !([false, "arsonistkit", 1] call life_fnc_handleInv) exitWith {["You don't have an arsonist kit in your inventory!"] spawn life_fnc_handleMessage;};

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// Setup progress bar
private _text = "Lighting a fire";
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
	if (speed player > 0) exitWith {["You have failed committing arson due to movement."] spawn life_fnc_handleMessage;};
	if !(alive player) exitWith {};
	if !(alive _houseObj) exitWith {};
	if !(life_action_in_use) exitWith {};
};
["", 0, "switchMove", player] spawn life_fnc_handleAnim;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;

if (count SRV_houseOnFire >= 5) then {["There are too many housefires ongoing right now, give the fire brigade a break will ya!"] spawn life_fnc_handleMessage; _success = false;};
if !(_success) exitWith {[true, "arsonistkit", 1] call life_fnc_handleInv;};
life_side_exp = life_side_exp + 20;

// HandleQuestActions (Search me to find all handlers)
["action", "commitarson", 1] call life_fnc_handleQuest;

[["arson", player], "TON_fnc_wantedAdd", 2] spawn life_fnc_MP;
[["initArson", [_houseObj]], "TON_fnc_medicFireSRV", 2] spawn life_fnc_MP;

[["-ARSON-", player, (profileName), format ["put a house on fire at house POS: %1", getPosATL _houseObj]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

