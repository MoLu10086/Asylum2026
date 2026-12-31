// File: fn_handlePrison.sqf
// Author: WitZ
// Desc: Put the guy in jail.
params [
	["_playerObject", objNull, [objNull]],
	["_target", objNull, [objNull]],
	["_values", [], [[]]]
];

if (isNull _playerObject) exitWith {};
if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

if (isNull _target) exitWith {};

_values params [
	["_adminJail", false, [false]],
	["_isSkiptracer", false, [false]],
	["_isInterrogate", false, [false]],
	["_onLogin", false, [false]]
];

if (_adminJail && {[_playerObject] call TON_fnc_isAdmin}) exitWith {};
if (_playerObject distance2D _target > 100 && {!((getPlayerUID _playerObject) in SRV_adminList)}) exitWith {
	[_playerObject, [151, name _target, getPlayerUID _target, (_playerObject distance2d _target)]] spawn TON_fnc_wacServer;
};

[_playerObject, _adminJail, _isSkiptracer, _isInterrogate, _onLogin] remoteExec ["life_fnc_pris0n", _target];