// File: fn_sortArray.sqf
// Author: Warka, optimised by Killzone_Kid
// Description: https://community.bistudio.com/wiki/BIS_fnc_sortBy

params [["_inputArray", []], ["_inputParams", []], ["_algorithmFnc", {}], ["_sortDirection", "ASCEND"], ["_filterFnc", {}]];

if !(_filterFnc isEqualTo {}) then  {
    _inputArray = _inputArray select _filterFnc;
};

// alternative sorting algorithm is specified
if !(_algorithmFnc isEqualTo {}) exitWith {
    _cnt = 0;
    _inputArray = _inputArray apply
    {
        _cnt = _cnt + 1;
        [_x call _algorithmFnc, _cnt, _x]
    };

    _inputArray sort (_sortDirection == "ASCEND");
    _inputArray apply {_x select 2}
};

_inputArray =+ _inputArray;
_inputArray sort (_sortDirection == "ASCEND");
_inputArray
