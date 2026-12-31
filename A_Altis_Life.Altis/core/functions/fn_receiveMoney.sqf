// File: fn_receiveMoney.sqf
// Author: Tonic
// Description: Receives money

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
  ["_to", objNull, [objNull]],
  ["_val", 0, [0]],
  ["_from", objNull, [objNull]]
];

if ((isNull _to) || (isNull _from ) || (_val <= 0)) exitWith {};
if (player != _to) exitWith {};
if (_to isEqualTo _from) exitWith {}; //Bad boy, trying to exploit his way to riches.

// Self give checks
if (((remoteExecutedOwner isEqualTo clientOwner) || !isRemoteExecuted) && ((call life_adminLevel) <= 2)) exitWith {
	//[["-HACKEDMONEY-", player, profileName, format ["tried to give $%1 to themselves at position %2.", [_val] call life_fnc_numberText, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	[player, [75, [_val] call life_fnc_numberText, str (getPosATL player)]] remoteExec ["TON_fnc_wacClient", 2];
};

if (_to distance2D _from > 40) exitWith {
	//[["-HACKEDMONEY-", player, profileName, format ["was attempted to be given $%1 by %2 (%3), %4 meters away. Given at %5, received at %6.", [_val] call life_fnc_numberText, name _from, getPlayerUID _from, _to distance2D _from, getPosATL _from, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	[player, [76, [[_val] call life_fnc_numberText, name _from, getPlayerUID _from, _to distance2D _from, str (getPosATL _from), str (getPosATL player)] call life_fnc_numberText, str (getPosATL player)]] remoteExec ["TON_fnc_wacClient", 2];
};

// Player not passed checks
if ((isNull _from) || !(_from in allPlayers)) exitWith {
	//[["-HACKEDMONEY-", player, profileName, format ["was attempted to be given $%1 from someone who did not pass their player object at position %2.", [_val] call life_fnc_numberText, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	[player, [77, [_val] call life_fnc_numberText, str (getPosATL player)]] remoteExec ["TON_fnc_wacClient", 2];
};

// High Value Checks
if (_val > 999999) exitWith {
	//[["-HACKEDMONEY-", _from, name _from, format ["tried to give $%1 to %2 (%3), over the allowed limit, at position %4.", [_val] call life_fnc_numberText, profileName, getPlayerUID player, getPosATL _from]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	[player, [78, [_val] call life_fnc_numberText, name _from, getPlayerUID _from, str (getPosATL player)]] remoteExec ["TON_fnc_wacClient", 2];
};

[format ["%1 has given you $%2",(name _from),[_val] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

life_cash = life_cash + _val;
life_ucashCacheC = ((life_cash / 2) + 5);
[0] call life_fnc_ClUpdatePartial;

[["-CASHRECEIVE-", player, (profileName), format ["received $%1 cash from %2 (%3).", [_val] call life_fnc_numberText, (name _from), (getPlayerUID _from)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

["cash_received", _val] call life_fnc_statArrUpdate;

// Drug tracing
private _time = _from getVariable ["ga_drugtrace", -1000];
if (time - _time < 400) then {
	systemChat "Druggies!";
	[[getPlayerUID player, "ga_drugtrace", _time],"TON_fnc_varPersist", 2] spawn life_fnc_MP;
	[_time] spawn{
		params ["_time"];
		waitUntil {uiSleep 1; (life_cash isEqualTo 0) || ((time - _time) > 400)};
		if (life_cash isEqualTo 0) then {[[getPlayerUID player, "ga_drugtrace", -1000],"TON_fnc_varPersist", 2] spawn life_fnc_MP;};
	};
};
