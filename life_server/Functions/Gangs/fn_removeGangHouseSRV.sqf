// File: fn_removeGangHouseSRV

params [
    ["_house", objNull, [objNull]],
    ["_gangID", -1, [0]]
];

if (isNull _house || _gangID isEqualTo -1) exitWith {};

[format ["UPDATE %1 SET gangid='-1' WHERE gangid='%2'", SRV_houseTable, _gangID], 1] spawn RDB_fnc_asyncCall;
_house setVariable ["ga_house_gang", -1, true];
