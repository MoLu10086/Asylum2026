// File: fn_wantedListAdd
// Author: Jesse "tkcjesse"

params [
    ["_crimeID", "", [""]],
    ["_uid", "", [""]],
    ["_amountToAdd", 1, [0]]
];

if !(_uid isEqualTo getPlayerUID player) exitWith {};
if !(playerside isEqualTo civilian) exitWith {};
if (_crimeID isEqualTo "") exitWith {};

private _selectedCrimeAmount = [_crimeID] call life_fnc_getChargeCount;
private _crimeValue = ["getChargeValue", _crimeID] call life_fnc_wantedChargesConfig;

A_stats_crimes set [_crimeID, _selectedCrimeAmount + _amountToAdd];

[] call life_fnc_updateWantedAmount;