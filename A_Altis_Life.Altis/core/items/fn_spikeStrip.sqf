// File: fn_spikeStrip.sqf
// Author: Tonic
// Description: Creates a spike strip and preps it.

if (objectParent player isKindOf "Air") exitWith {
    ["That's a touch dangerous to try, don't you think?", "basic"] spawn life_fnc_handleMessage;
    [true, "spikeStrip", 1] call life_fnc_handleInv;
};
if (ASY_Server isEqualTo 2) exitWith {["Not allowed mister!", "basic"] spawn life_fnc_handleMessage;};
if (life_action_in_use) exitWith {
    ["You're already busy doing something else.", "basic"] spawn life_fnc_handleMessage;
    [true, "spikeStrip", 1] call life_fnc_handleInv;
};

// Laying out the back of a moving vehicle takes a moment, on foot stays instant
private _cancelled = false;

if !(isNull objectParent player) then {
    ["Laying spike strip...", "spikestrip"] spawn life_fnc_handleMessage;

    life_action_in_use = true;
    private _finishTime = time + 3;

    for "_i" from 0 to 1 step 0 do {
        uiSleep 0.1;
        if (time >= _finishTime) exitWith {};
        if !(alive player) exitWith {_cancelled = true};
        if (life_isDowned || {player getVariable ["ga_restrained", false]}) exitWith {_cancelled = true};
        if !(life_action_in_use) exitWith {_cancelled = true};
    };

    life_action_in_use = false;
};

// Give the strip back rather than eating it on a cancel
if (_cancelled) exitWith {
    [true, "spikeStrip", 1] call life_fnc_handleInv;
    if (alive player) then {["You were interrupted before you could lay the spike strip.", "basic"] spawn life_fnc_handleMessage;};
};

private _spikeStrip = createVehicle ["Land_Razorwire_F",[random(999),random(999),999],[],0,"CAN_COLLIDE"];
private _asy_dmg = _spikeStrip;
uiSleep 0.25;
_asy_dmg setDamage 1;
_spikestrip hideObjectGlobal true;


if (isNull objectParent player) then {
    _spikeStrip attachTo [player, [0,5.5,0]];
} else {
    _spikeStrip attachTo [vehicle player, [0,-5,0]];
};

detach _spikeStrip;
private _dir = getDir (vehicle player);

if (isNull objectParent player) then {
    _spikeStrip setDir (_dir + 90);
} else {
    _spikeStrip setDir _dir;
};

_spikeStrip setPos [getPos _spikeStrip select 0, getPos _spikeStrip select 1, 0];
_spikestrip hideObjectGlobal false;
_asy_dmg setDamage 1;

_spikeStrip setVariable ["ga_placed", true, true];
[[_spikeStrip, 600],"TON_fnc_setCleanTime",2] spawn life_fnc_MP;
[[_spikeStrip],"TON_fnc_srvSpikeStrip", 2] spawn life_fnc_MP;