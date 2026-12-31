// File: fn_removeGang.sqf
// Author: Tonic

params [
	["_playerObject", objNull, [objNull]],
	["_gangName", "", [""]],
	["_gangID", 0, [0]]
];

if (isNull _playerObject) exitWith {};
if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if (_gangName isEqualTo "" || _gangID isEqualTo 0) exitWith {};

[format ["UPDATE gangs SET active='0' WHERE id='%1'", _gangID], 1] call RDB_fnc_asyncCall;
[format ["UPDATE gangmembers SET gangname='', gangid='-1', `rank`='-1' WHERE gangid='%1'", _gangID], 1] call RDB_fnc_asyncCall;
[format ["UPDATE houses1 SET gangid='-1' WHERE gangid='%1'", _gangID], 1] spawn RDB_fnc_asyncCall;
[format ["UPDATE houses2 SET gangid='-1' WHERE gangid='%1'", _gangID], 1] spawn RDB_fnc_asyncCall;
[format ["UPDATE houses3 SET gangid='-1' WHERE gangid='%1'", _gangID], 1] spawn RDB_fnc_asyncCall;
[format ["DELETE FROM vehicles WHERE gangid='%1'", _gangID], 1] spawn RDB_fnc_asyncCall;

uiSleep 0.5;

private _result = [format ["SELECT id FROM gangs WHERE active='1' AND id='%1'", _gangID], 2] call RDB_fnc_asyncCall;

if (_result isEqualTo []) then {
	private _onlineMembers = [_gangID] call life_fnc_getOnlineMembers;
	[_gangID] remoteExec ["life_fnc_gang1Disbanded", _onlineMembers];

	["-GANG-", _playerObject, name _playerObject, format ["disbanded the gang %1 (%2)", _gangName, _gangID]] spawn TON_fnc_logIt;
};
