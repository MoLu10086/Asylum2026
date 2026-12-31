// File: fn_medSupplyPay.sqf
// Author: Henry
// Description: Pays medic who owns a medical supply crate that is being bought from

params [
	["_buyer", objNull, [objNull]],
	["_shopOwner", objNull, [objNull]],
	["_value", 0, [0]]
];

// Error check
if (isNull _buyer || isNull _shopOwner) exitWith {};

[[2, _value, format ["medSupplyPay - Paid by %1 (%2)", name _buyer, getPlayerUID _buyer]], "life_fnc_adjustMoney", _shopOwner] spawn life_fnc_MP;
