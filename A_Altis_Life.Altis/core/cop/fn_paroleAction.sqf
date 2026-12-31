// File: fn_paroleAction.sqf
// Description: Offers parole to a wanted civilian, Corporal+ only. TON_fnc_paroleSRV re-validates everything; these checks only give the officer a useful error.

params [
	["_unit", objNull, [objNull]]
];

private _minCopLevel = ["minCopLevel"] call life_fnc_paroleCfg;
private _minBounty = ["minBounty"] call life_fnc_paroleCfg;

if (isNull _unit || {!(isPlayer _unit)}) exitWith {["That person no longer exists.", "basic"] spawn life_fnc_handleMessage;};
if !(alive _unit) exitWith {["That person is dead.", "basic"] spawn life_fnc_handleMessage;};
if !(side _unit isEqualTo civilian) exitWith {["You can only offer parole to civilians.", "basic"] spawn life_fnc_handleMessage;};
if ((call life_copLevel) < _minCopLevel) exitWith {["You must be a Corporal or higher to offer parole.", "basic"] spawn life_fnc_handleMessage;};
if ((player distance _unit) > 3.5) exitWith {["You are too far away.", "basic"] spawn life_fnc_handleMessage;};
if !(_unit getVariable ["ga_restrained", false]) exitWith {["They need to be restrained first.", "basic"] spawn life_fnc_handleMessage;};
if (_unit getVariable ["ga_onParole", false]) exitWith {[format ["%1 is already on parole.", [name _unit] call life_fnc_cleanName], "basic"] spawn life_fnc_handleMessage;};

if ((_unit getVariable ["ga_wantedAmt", 0]) < _minBounty) exitWith {
	[format ["%1 must be wanted for at least $%2 to be offered parole.", [name _unit] call life_fnc_cleanName, [_minBounty] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
};

["offer", _unit] remoteExec ["TON_fnc_paroleSRV", 2];

[format ["You have offered parole to %1.", [name _unit] call life_fnc_cleanName], "basic"] spawn life_fnc_handleMessage;

[["-PAROLE-", player, profileName, format ["offered parole to %1 (%2) wanted for $%3 at POS: %4", name _unit, getPlayerUID _unit, _unit getVariable ["ga_wantedAmt", 0], getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
