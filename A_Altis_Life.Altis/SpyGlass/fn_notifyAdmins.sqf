#include "..\macro.h"
// File: fn_notifyAdmins.sqf
// Author: Tonic
// Description: Checks if player is admin and notifies them that of the flagged person.

params [
	["_name", "", [""]],
	["_uid", "", [""]],
	["_log", "", [""]]
];

if (isServer && !hasInterface) exitWith {};
if (remoteExecutedOwner != 2) exitWith {};
if (isNil "life_adminLevel") exitWith {};
if (call(life_adminLevel) <= 1) exitWith {};

[format ["<t align='center'><t color='#FF0000'><t size='2'>WAC</t></t><br/>Flag Warning</t><br/><br/>Player: %1 (%2) <br/><br/>Detection:<br/>%3", _name, _uid, _log], "basic"] spawn life_fnc_handleMessage;

systemChat format ["WAC >> Player %1 (%2) Detection: %3", _name, _uid, _log];