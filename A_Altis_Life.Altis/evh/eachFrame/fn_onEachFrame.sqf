// File: fn_onEachFrame.sqf
// Adapted from: https://github.com/CBATeam/CBA_A3/blob/master/addons/common/init_perFrameHandler.sqf

if !(diag_frameNo isEqualTo life_nextFrameNo) then {
    life_nextFrameNo = diag_frameNo;
};

{
    _x params ["_function", "_args", "_delay", "_delta", "", "_handle"];

    if (diag_tickTime > _delta) then {
        _x set [3, _delta + _delay];
        [_args, _handle] call _function;
    };
} forEach life_eachFrameHandlerArray;

{
    _x params ["_execTime", "_code", "_args"];

    if (diag_tickTime > _execTime) then {
        _args call _code;
        life_waitAndExecArray deleteAt (life_waitAndExecArray find _x);
    };
} forEach life_waitAndExecArray;

life_nextFrameBufferA = life_nextFrameBufferB;
life_nextFrameBufferB = [];
life_nextFrameNo = diag_frameNo + 1;

{
    _x params ["_condition", "_code", "_args"];

    if (_args call _condition) then {
        _args call _code;
        life_waitUntilAndExecArray deleteAt (life_waitUntilAndExecArray find _x);
    };
} forEach life_waitUntilAndExecArray;
