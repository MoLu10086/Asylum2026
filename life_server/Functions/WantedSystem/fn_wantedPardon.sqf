// File: fn_wantedPardon.sqf
// Author: Tonic
// Description: Unwants / pardons a person from the wanted list.

params [
	["_uid","",[""]]
];

if (_uid isEqualTo "") exitWith {};

private _playerNetID = [_uid] call TON_fnc_getPlayer;

if !(_playerNetID isEqualTo 0) then {
	[] remoteExec ["life_fnc_clearBounty", _playerNetID];
};

life_wanted_list deleteAt _uid;
