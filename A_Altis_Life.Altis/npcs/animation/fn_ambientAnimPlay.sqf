// File: fn_ambientAnim.sqf
// Author: Warka & Mr. Slick
// Description: Modified version of a play function inside BIS_fnc_ambientAnim

if (isNull _this) exitWith {};
if !(alive _this && canMove _this) exitWith {};

private _unit = _this;
private _anims 	= _unit getVariable ["ASY_fnc_ambientAnim__anims", []];
private _linkedUnits = _unit getVariable ["ASY_fnc_ambientAnim__linked", []];
private _linkedAnims = [];
private _time = time - 10;

if (_anims isEqualTo []) exitWith {};

{
    _xTime = _x getVariable ["ASY_fnc_ambientAnim__time", _time];
    if (_xTime > _time) then {
        _linkedAnims = _linkedAnims + [animationState _x];
    };
} forEach _linkedUnits;

private _available = _anims - _linkedAnims;

if (count _available isEqualTo 0) then {
    _available = _anims;
};

private _anim = _available call BIS_fnc_selectRandom;
private _interpolate = _unit getVariable ["ASY_fnc_ambientAnim__interpolate", false];

if (_interpolate) then {
    _unit playMoveNow _anim;
} else {
    _unit switchMove _anim;
};
