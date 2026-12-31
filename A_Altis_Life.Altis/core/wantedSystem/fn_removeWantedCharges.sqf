// File: fn_removeWantedCharges
// Author: Jesse "tkcjesse"

params [
	["_uid", "", [""]],
	["_crimeID", "", [""]],
	["_amount", -1, [0]]
];

if (_uid isEqualTo "" || _crimeID isEqualTo "" || _amount isEqualTo -1) exitWith {};
if !(_uid isEqualTo (getPlayerUID player)) exitWith {};
if !(playerside isEqualTo civilian) exitWith {};

private _amountOfCharges = [_crimeID] call life_fnc_getChargeCount;

if (_amount >= _amountOfCharges) then {
	A_stats_crimes deleteAt _crimeID;
} else {
	A_stats_crimes set [_crimeID, _amountOfCharges - _amount];
};

[] call life_fnc_updateWantedAmount;