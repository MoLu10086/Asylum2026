// File: fn_painkillers.sqf
// Author: Paratus
// Description: Removes pain effects

params [
    ["_target",objNull,[objNull]]
];

private _unit = cursorObject;

if (_target isEqualTo player) then {
    _unit = player;
};

if (isNull _unit || !(_unit isKindOf "CAManBase")) exitWith {};

if (_unit isEqualTo player) then {
    [0] call life_fnc_setPain;
    titleText ["You consume pain killers.","PLAIN DOWN"];
} else {
    //[[0], "life_fnc_setPain", _unit] spawn life_fnc_MP;
    //titleText [format ["You feed painkillers to %1.", name _unit], "PLAIN DOWN"];
    //if (playerSide isEqualTo independent) then {life_side_exp = life_side_exp + 5};
};
