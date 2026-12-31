// File: fn_nonLethal
// Author: Alan
// Description: Handles lethal and non lehtal weapons for cops

if !(playerSide isEqualTo west) exitWith {};

private _lethalState = player getVariable ["ga_nonlethal", false];
player setVariable ["ga_nonlethal", !(_lethalState), true];

private _text = if (_lethalState) then {"lethals"} else {"non-lethals"};
[format ["You switched to %1.", _text], "basic"] spawn life_fnc_handleMessage;

private _curWep = currentWeapon player;
private _curAmmo = player ammo _curWep;

private _asy_player = player;

_asy_player setAmmo [_curWep, 0];
uiSleep 0.5;
_asy_player setAmmo [_curWep, _curAmmo];