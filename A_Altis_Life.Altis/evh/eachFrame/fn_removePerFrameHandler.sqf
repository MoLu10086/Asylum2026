// File: fn_removePerFrameHandler.sqf
// Adapted from: https://github.com/CBATeam/CBA_A3/blob/master/addons/common/fnc_removePerFrameHandler.sqf

params [["_handle", -1, [0]]];

if (_handle < 0) exitWith {false};

[{
    params ["_handle"];

    life_eachFrameHandlerArray deleteAt (life_eachFrameHandles select _handle);
    life_eachFrameHandles set [_handle, nil];

    {
        _x params ["", "", "", "", "", "_index"];

        life_eachFrameHandles set [_index, _forEachIndex];
    } forEach life_eachFrameHandlerArray;

    true
}, _handle] call life_fnc_directCall;
