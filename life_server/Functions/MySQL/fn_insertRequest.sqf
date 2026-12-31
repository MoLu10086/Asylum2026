// File: fn_insertRequest.sqf
// Author: Tonic
// Description: Inserts player in to the database per insertPlayerInfo clientside
// [[player, getPlayerUID player, profileName]

params [
	["_playerObj",objNull,[objNull]],
	["_uid","",[""]],
	["_profileName","",[""]]
];

if (_uid isEqualTo "" || _profileName isEqualTo "" || isNull _playerObj) exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};

// PID spoof check
if !(getPlayerUID _playerObj isEqualTo _uid) exitWith {
	if !(getPlayerUID _playerObj isEqualTo "") then {
		["-HACKLOG-", _playerObj, _profileName, format ["attempted to spoof his player UID. Provided: %1, server: %2.", _uid, getPlayerUID _playerObj]] call TON_fnc_logIt;
	};
};

// Double check to make sure the client isn't in the database...
private _query = format ["SELECT playerid, name FROM players WHERE playerid='%1'", _uid];
private _queryResult = [_query, 2] call RDB_fnc_asyncCall;

// There was an entry!
if (remoteExecutedOwner isEqualTo 0) exitWith {};
if (_queryResult isEqualType "") exitWith {[[],"life_fnc_dataQuery",remoteExecutedOwner,false] spawn life_fnc_MP;};
if !(_queryResult isEqualTo []) exitWith {[[],"life_fnc_dataQuery",remoteExecutedOwner,false] spawn life_fnc_MP;};

//Prepare the query statement..
_query = format ["INSERT INTO players (playerid, name, bankacc) VALUES('%1', '%2', '25000')", _uid, [_profileName] call RDB_fnc_mresString];
[_query, 1] call RDB_fnc_asyncCall;

if (remoteExecutedOwner isEqualTo 0) exitWith {};
[[],"life_fnc_dataQuery",remoteExecutedOwner,false] spawn life_fnc_MP;
