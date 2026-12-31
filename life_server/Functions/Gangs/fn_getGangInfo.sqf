// File: fn_getGangInfo.sqf

params [
	["_gangID", -1, [0]],
	["_player", objNull, [objNull]]
];

if (_gangID isEqualTo -1) exitWith {
	["life_gangMembersList", []] remoteExec ["life_fnc_netSetVar", _player];
	["life_gangMembersList_ready", true] remoteExec ["life_fnc_netSetVar", _player];
};

private _membersQuery = format ["SELECT playerid, name, `rank` FROM gangmembers WHERE gangid='%1' ORDER BY `rank` ASC", _gangID];
private _membersResult = [_membersQuery, 2, true] call RDB_fnc_asyncCall;

["life_gangMembersList", _membersResult] remoteExec ["life_fnc_netSetVar", _player];
["life_gangMembersList_ready", true] remoteExec ["life_fnc_netSetVar", _player];
