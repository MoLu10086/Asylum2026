#include "..\..\macro.h"
if (scriptAvailable(5)) exitWith {["Wait a few seconds before depositing more money in your bank account or try the deposit all feature instead.","basic"] spawn life_fnc_handleMessage;};
// File: fn_bankDeposit.sqf
// Author: Tonic
// Description: Deposits cash to players bank account.

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_depositAll",false,[false]]
];

private _preBalance = life_atmcash;
private _value = 0;
_value = if (_depositAll) then {life_cash} else {parseNumber (ctrlText 2702)};

if !(_value isEqualType 0) exitWith {};
if (!_depositAll && (_value > 999999)) exitWith {["You can't deposit more than $999,999", "basic"] spawn life_fnc_handleMessage;};
if (!_depositAll && !([str(_value)] call life_fnc_isNumber)) exitWith {["You can't deposit an exponential value due to the A3 Engine limitations... Try an amount below $999,999.", "basic"] spawn life_fnc_handleMessage;};
if (_value <= 0) exitWith {["You did not enter an amount to deposit!", "basic"] spawn life_fnc_handleMessage;};
if (_value > life_cash) exitWith { ["You do not have that much cash on you.", "basic"] spawn life_fnc_handleMessage; };

if ([] call life_fnc_checkIntegrity) exitWith {};

life_cash = life_cash - _value;
life_ucashCacheC = ((life_cash / 2) + 5);
life_atmcash = life_atmcash + _value;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);

[6] call life_fnc_ClupdatePartial;
[] call life_fnc_atmMenu;
[format ["You have deposited $%1 into your bank account", [_value] call life_fnc_numberText]] spawn life_fnc_handleMessage;

[["-DEPOSIT-", player, (profileName), format ["deposited $%1 into their bank account. Pre Bal: $%2 - Post Bal: $%3", [_value] call life_fnc_numberText, [_preBalance] call life_fnc_numberText, [life_atmcash] call life_fnc_numberText]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

if (playerSide isEqualTo civilian && {A_stats_civTime < 300 && _value >= 74999}) then {
	[["-MONEYWARNING-", player, profileName, format ["deposited $%1 to their bank. Civ time: %2 minutes | Bank: $%3 | Cash: $%4 | Position: %5 | Experience: %6.", [_value] call life_fnc_numberText, A_stats_civTime, [life_atmCash] call life_fnc_numberText, [life_cash] call life_fnc_numberText, getPosATL player, [life_side_exp] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
};
