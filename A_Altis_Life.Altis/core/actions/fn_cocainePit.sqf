// File: fn_cocainePit.sqf
// Description: Handles the coke pit functionality


//Process Pit Code
// Check if the script is already running
if (!isNil "life_cocainePitRunning") exitWith {[]};
life_cocainePitRunning = true;

private _item = "cocainep";
private _qtyPerTick = 1;
private _checks = 0;
life_cocaine_process = true;
life_cokePoly = [[14587.2,20763.7,0.00143814],[14596.8,20763.7,0.00143814],[14596.8,20756.6,0.00143814],[14587.3,20756.7,0.00143814]];

while {life_cocaine_process && (life_inv_cocaine > 0)} do {
    if (life_inv_cocaine < 1) exitWith {
        titleText [format["You don't have any more cocaine to process"], "PLAIN"];
        life_cocaine_process = false;
    };

    while {(speed player >= 1) && (player inPolygon life_cokePoly) && life_cocaine_process} do {
        uiSleep 1.25;

        private _sound = format["CokeSlosh%1", ceil (random 3)];
        playSound _sound;
        _checks = _checks + 1;

        if !(speed player >= 1) exitWith {};
        if !(isNull objectParent player) exitWith {};
        if !(player inPolygon life_cokePoly) exitWith {};

        if (_checks == 2) exitWith {
            if ([false, "cocaine", _qtyPerTick] call life_fnc_handleInv) then {
                [true, _item, _qtyPerTick] call life_fnc_handleInv;
                _checks = 0;
                life_cocaine_process = false;
                titleText [format ["Processed %1 cocaine, %2 remaining", _qtyPerTick, life_inv_cocaine], "PLAIN DOWN"];
                life_cocaine_process = true;
            };
        };
    };

    _checks = 0;
};

life_cocainePitRunning = nil;


/*
Gather Pit Code

// Check if the script is already running
if (!isNil "life_cocainePitRunning") exitWith {[]};
life_cocainePitRunning = true;

private _item = "cocaine";
private _qtyPerTick = 1;
private _checks = 0;
life_cocaine_gather = true;
life_cokePoly = [[11592.2,16305.2,0],[11602.7,16306.5,0],[11603.5,16297.7,0],[11592.8,16296.8,0]];

while {life_cocaine_gather && (life_carryWeight < life_maxWeight)} do {
    private _sum = [_item, _qtyPerTick, life_carryWeight, life_maxWeight] call life_fnc_calWeightDiff;
    if (_sum < _qtyPerTick) exitWith {
        titleText [format["You can't hold more %1.", _item], "PLAIN"];
        life_cocaine_gather = false;
    };

    while {(speed player >= 1) && (player inPolygon life_cokePoly) && life_cocaine_gather} do {
        uiSleep 1.25;

        private _sound = format["CokeSlosh%1", ceil (random 3)];
        playSound _sound;
        _checks = _checks + 1;

        if !(speed player >= 1) exitWith {};
        if !(isNull objectParent player) exitWith {};
        if !(player inPolygon life_cokePoly) exitWith {};

        if (_checks == 2) exitWith {
            if ([true, _item, _qtyPerTick] call life_fnc_handleInv) then {
                _checks = 0;
                life_cocaine_gather = false;
                titleText [format ["Gathered %1 Unprocessed Cocaine. %2/%3", _qtyPerTick, life_carryWeight, life_maxWeight], "PLAIN DOWN"];
                life_cocaine_gather = true;
            };
        };
    };

    _checks = 0;
};

life_cocainePitRunning = nil;
*/