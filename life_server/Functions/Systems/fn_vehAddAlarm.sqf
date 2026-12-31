// File: fn_vehAddAlarm.sqf
// Description: Initates changing the owner of a vehicle serverside in the database

params [
  ["_player",objNull,[objNull]],
  ["_ownerPID","",[""]],
  ["_plate",-1,[0]]
];

if (isNull _player || _ownerPID isEqualTo "" || _plate isEqualTo -1) exitWith {};

private _query = format ["UPDATE vehicles SET mods='[1]' WHERE pid='%1' AND plate='%2' AND active='1'", _ownerPID, _plate];
[_query, 1] call RDB_fnc_asyncCall;
