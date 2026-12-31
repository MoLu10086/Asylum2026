// File: fn_changeGangHouseSRV.sqf

params [
    ["_oldHouse", objNull, [objNull]],
    ["_newHouse", objNull, [objNull]],
    ["_gangID", -1, [0]]
];

if (isNull _oldHouse || isNull _newHouse || _gangID isEqualTo -1) exitWith {};

[format ["UPDATE %1 SET gangid='-1' WHERE gangid='%2'", SRV_houseTable, _gangID], 1] spawn RDB_fnc_asyncCall;
uiSleep 0.1; // Somehow the 2nd query doesn't reliably run without this
[format ["UPDATE %1 SET gangid='%2' WHERE `id`=%3", SRV_houseTable, _gangID, _newHouse getVariable ["ga_houseID", -1]], 1] spawn RDB_fnc_asyncCall;

_oldHouse setVariable ["ga_house_gang", -1, true];
_newHouse setVariable ["ga_house_gang", _gangID, true];
