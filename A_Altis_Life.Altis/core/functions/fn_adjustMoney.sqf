// File: fn_adjustMoney.sqf
// Author: Jesse "tkcjesse"
// Description: Adjusts cash on players from remoteExec
// ONLY USE THIS FILE FOR REMOTE EXECUTIONS! NEVER CALL/SPAWN THIS FILE!

if (isNil "life_atmcash" || isNil "life_cash") exitWith {};
if !(life_session_completed) exitWith {};

if ([] call life_fnc_checkIntegrity) exitWith {};

if ([] call life_fnc_checkSender) exitWith {};

if (remoteExecutedOwner isEqualTo clientOwner) exitWith {
	//[["-REHACK-", player, (profileName), "attempted to use the file adjustMoney"], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	[player, [67, remoteExecutedOwner, clientOwner]] remoteExec ["TON_fnc_wacClient", 2];
};

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_mode",-1,[0]],
	["_value",0,[0]],
	["_msg","",[""]]
];

if (_mode isEqualTo -1 || _msg isEqualTo "" || _value isEqualTo 0) exitWith {};

private _preVal = 0;
if (_mode isEqualTo 1) then {
	_preVal = life_cash;
	life_cash = (round(life_cash + _value)) max 0;
	life_ucashCacheC = ((life_cash / 2) + 5);
	[["-ADJUSTMON-", player, (profileName), format ["had their cash (PRE: $%1 - POST: $%2) adjusted by $%3 by server file: %4", _preVal, life_cash, _value, _msg]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};

if (_mode isEqualTo 2) then {
	_preVal = life_atmcash;
	life_atmcash = (round(life_atmcash + _value)) max 0;
	life_uatmcashCacheC = ((life_atmcash / 2) + 8);
	[["-ADJUSTMON-", player, (profileName), format ["had their bank (PRE: $%1 - POST: $%2) adjusted by $%3 by server file: %4", _preVal, life_atmcash, _value, _msg]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};

if (_mode isEqualTo 3) then {
	_preVal = life_atmcash;
	life_atmcash = (round(life_atmcash + _value)) max 0;
	life_uatmcashCacheC = ((life_atmcash / 2) + 8);
	[["-BANKTRANSFERADJUSTMON-", player, (profileName), format ["had their bank (PRE: $%1 - POST: $%2) adjusted by $%3 by server for a bank transfer: %4", _preVal, life_atmcash, _value, _msg]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};

[6] call life_fnc_ClupdatePartial;

if (_msg isEqualTo "ProcessMailbox") then {["mailbox_received", _value] call life_fnc_statArrUpdate;};
