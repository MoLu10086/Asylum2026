// File: fn_bountyContractPayout.sqf
// Description: Paid out by TON_fnc_bountyContractSRV when you kill someone carrying a contract. The server is the only caller and the amount is the one it holds.

params [
	["_amount", 0, [0]],
	["_targetName", "", [""]]
];

// Only the server may pay this out; a locally faked call is logged and dropped.
if ([] call life_fnc_checkSender) exitWith {};
if (_amount <= 0) exitWith {};

life_atmcash = life_atmcash + _amount;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);

[1] call life_fnc_ClupdatePartial;

[format ["You collected the $%1 contract on %2. It went straight to your bank.", [_amount] call life_fnc_numberText, _targetName], "success"] spawn life_fnc_handleMessage;
PlaySound "purchase";
