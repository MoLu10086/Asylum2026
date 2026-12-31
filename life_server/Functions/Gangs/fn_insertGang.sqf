// File: fn_insertGang.sqf
// Creates the gang in the database

params [
	["_playerObj", objNull, [objNull]],
	["_gangName", "", [""]]
];

if (isNull _playerObj || _gangName isEqualTo "") exitWith {};
	
if ([_playerObj, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _gangName = [_gangName] call RDB_fnc_mresString;

// Check to see if the gang name already exists.
private _query = format ["SELECT id FROM gangs WHERE name='%1' AND active='1'", _gangName];
private _queryResult = [_query, 2] call RDB_fnc_asyncCall;

if !(_queryResult isEqualTo []) exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		[1, "There is already a gang created with that name please pick another name."] remoteExec ["life_fnc_broadcast", remoteExecutedOwner, false];
	};
};

// Check to see if a gang with that name already exists but is inactive.
_query = format ["SELECT id, active FROM gangs WHERE name='%1' AND active='0'", _gangName];
_queryResult = [_query, 2] call RDB_fnc_asyncCall;

_query = if !(_queryResult isEqualTo []) then {
	format ["UPDATE gangs SET active='1', bank='0' WHERE id='%1'", _queryResult select 0];
} else {
	format ["INSERT INTO gangs (name, talents) VALUES('%1','[0,[]]')", _gangName];
};

[_query, 1] call RDB_fnc_asyncCall;

uiSleep 0.35;

// Get gang id to send to player
_query = format ["SELECT id FROM gangs WHERE name='%1' AND active='1'", _gangName];
_queryResult = [_query, 2] call RDB_fnc_asyncCall;

[_playerObj] joinSilent grpNull;

uiSleep 0.35;

private _group = group _playerObj;
private _gangID = _queryResult select 0;
_group setVariable ["gang_name", _gangName, true];
_group setVariable ["gang_id", _gangID, true];

if !(remoteExecutedOwner isEqualTo 0) then {
	["life_gang_data", [_gangID, _gangName, 1]] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
};

_query = format ["SELECT id FROM gangmembers WHERE playerid='%1'", getPlayerUID _playerObj];
_queryResult = [_query, 2] call RDB_fnc_asyncCall;

_query = if !(_queryResult isEqualTo []) then {
	format ["UPDATE gangmembers SET name='%1', gangname='%2', gangid='%3', `rank`='1' WHERE id='%4'", name _playerObj, _gangName, _gangID, _queryResult select 0];
} else {
	format ["INSERT INTO gangmembers (playerid,name,gangname,gangid,`rank`) VALUES('%1','%2','%3','%4','%5')", getPlayerUID _playerObj, name _playerObj, _gangName, _gangID, 1];
};

[_query, 1] call RDB_fnc_asyncCall;

if !(remoteExecutedOwner isEqualTo 0) then {
	[_group, _gangName, _gangID] remoteExec ["life_fnc_gangCreated", remoteExecutedOwner];
};

["-GANG-", _playerObj, name _playerObj, format ["created the gang %1 (%2)", _gangName, _gangID]] spawn TON_fnc_logIt;
