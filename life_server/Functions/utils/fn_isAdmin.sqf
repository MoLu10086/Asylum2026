// File: fn_isAdmin.sqf
// Author: WitZ
// Description: Check if player is an admin.
// Usage: if ([_playerObject] call TON_fnc_isAdmin) exitWith {};
params [
	["_object", objNull, [objNull]]
];

if (isNull _object) exitWith {false};

private _playerUID = getPlayerUID _object;
if (_playerUID isEqualTo "") exitWith {false};

private _return = false;

if !(_playerUID in SRV_adminList) then {
	_return = true;
	//["-HACKLOG-", _object, name _object, format ["is using an admin function without being an admin. File: %1", _fnc_scriptNameParent]] spawn TON_fnc_logIt;
	[_object, [101, _fnc_scriptNameParent]] spawn TON_fnc_wacServer;
};

_return;