// File: fn_addPerFrameHandler.sqf
// Adapted from: https://github.com/CBATeam/CBA_A3/blob/master/addons/common/fnc_addPerFrameHandler.sqf
// Description: Add a handler that will execute every frame, or every x number of seconds.
// Parameters:
//    _function - The function you wish to execute. <CODE>
//    _args     - Parameters passed to the function executing. This will be the same array every execution. <ANY>
//    _delay    - The amount of time in seconds between executions, 0 for every frame. (optional, default: 0) <NUMBER>

params [["_function", {}, [{}]], ["_args", []], ["_delay", 0, [0]]];

if (_function isEqualTo {}) exitWith {-1};

private _handle = life_eachFrameHandles pushBack count life_eachFrameHandlerArray;
life_eachFrameHandlerArray pushBack [_function, _args, _delay, diag_tickTime, diag_tickTime, _handle];

_handle
