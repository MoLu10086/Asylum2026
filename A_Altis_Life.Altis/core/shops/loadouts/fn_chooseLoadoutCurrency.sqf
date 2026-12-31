// File: fn_chooseLoadoutCurrency.sqf

// Find display
private _asy_display = findDisplay 39400;
if (isNull _asy_display) exitWith {};

// Controls
private _sideListGroup = _asy_display displayCtrl 39405;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;
private _dollarsButton = _sideListGroup controlsGroupCtrl 1006;
private _bloodMoneyButton = _sideListGroup controlsGroupCtrl 1007;

_sideItemListButton ctrlEnable false;
_sideItemListButton ctrlShow false;

{
    _x ctrlEnable true;
    _x ctrlShow true;
} forEach [_dollarsButton, _bloodMoneyButton];
