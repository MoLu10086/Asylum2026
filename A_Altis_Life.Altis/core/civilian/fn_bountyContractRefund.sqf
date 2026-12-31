// File: fn_bountyContractRefund.sqf
// Description: Hands the money back when the server refuses a contract the placing client already paid for, and says why.

params [
	["_amount", 0, [0]],
	["_reason", "", [""]]
];

// Only the server may issue a refund; a locally faked call is logged and dropped.
if ([] call life_fnc_checkSender) exitWith {};
if (_amount <= 0) exitWith {};

// Refund the full charge, fee included -- no contract was placed, so nothing was earned.
private _refund = round (_amount * 1.05);

life_atmcash = life_atmcash + _refund;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);

[1] call life_fnc_ClupdatePartial;

[format ["%1 Your $%2 has been refunded.", _reason, [_refund] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
