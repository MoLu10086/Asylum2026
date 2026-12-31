
// File: fn_adrenalineShot.sqf
// Author: Revir & Pizza Man
// Description: Brings a player back from being downed.

// Error checks
if ((player getVariable ["ga_restrained", false]) || (player getVariable ["ga_downed", false])) exitWith {};
if ((!alive player) || ((player distance (getMarkerPos "Respawn_west"))) <= 500) exitWith {};

// Init params
params [["_target", player], ["_caller", player], ["_actionID", 0], ["_unit", objNull, [objNull]]];

// Check for unit
private _unit = if (isNull _unit) then {cursorTarget} else {_unit};
if ((isNull _unit) || (!isPlayer _unit) || (!alive _unit)) exitWith {};

private _useAdrenaline = switch (true) do {
    case (life_coprole in ["all", "medic"] && 21 in life_cop_talents && (call life_copLevel >= 3)): {false};
    case (life_coprole in ["all", "detective"] && {32 in life_cop_talents}): {(random 10) < 7.5};
    case (804 in life_completedLifetimeQuests && playerSide isEqualTo independent): {(random 10) < 5};
    case (456 in life_completedLifetimeQuests && playerSide isEqualTo civilian): {(random 10) <= 2.5};
    default {true};
};

if (_useAdrenaline && {!([false,"adrenalineShot",1] call life_fnc_handleInv)}) exitWith {
    ["You don't have an adrenaline shot to give!", "basic"] spawn life_fnc_handleMessage;
};

// Performing action
life_action_in_use = true;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
if (isNull _control_group) exitWith {};

// Controls
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;

// Setup progress bar
private _unitText = if (_unit isEqualTo player) then {"yourself"} else {name _unit};
private _text = format ["Injecting %1 with adrenaline", _unitText];
_progressText ctrlSetText format ["%2 (0%1)...", "%", _text];
_progressBar progressSetPosition 0.00;

// Init progress counter
private _counter = progressPosition _progressBar;

// Animate player
private _animationState = animationState player;
if (_unit isEqualTo player) then {player playActionNow "Medic"} else {player playActionNow "MedicOther"};

// Continue until condition met
private _isSuccess = for "_i" from 0 to 1 step 0 do {

    // Wait
    uiSleep 0.20;

    // Update progress bar
    _counter = _counter + 0.10;
    _progressBar progressSetPosition _counter;
    _progressText ctrlSetText format ["%3 (%1%2)...", round(_counter * 100), "%", _text];

    // Exit condititons
    if (_counter >= 1) exitWith {true};
    if (!life_action_in_use) exitWith {false};
    if (isWeaponDeployed player) exitWith {false};
    if (player getVariable ["ga_restrained", false]) exitWith {false};
    if (player getVariable ["ga_downed", false]) exitWith {false};
    if (!alive player) exitWith {false};

    false;
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

// Close action
life_action_in_use = false;

player switchMove "stop";

if !(_isSuccess) exitWith {
    ["Adrenaline shot failed.","basic"] spawn life_fnc_handleMessage;

    // Return the adrenaline shot
    if (_useAdrenaline) then {
        [true, "adrenalineShot", 1] call life_fnc_handleInv;
    };
};

// Unit specific, activate adrenaline shot
if (_unit isEqualTo player) then {[] call life_fnc_adrenalineShotEffect} else {[[player],"life_fnc_adrenalineShotEffect",_unit,false,false] spawn life_fnc_MP;};

// Give player some experience
life_side_exp = life_side_exp + 15;

// Log
["adrenaline", 1] call life_fnc_statArrUpdate;

// HandleQuestActions (Search me to find all handlers)
["action", "adrenaline", 1] spawn life_fnc_handleQuest;

player switchMove "stop";
