// File: fn_srvSellVehicle.sqf
// Description: Initates changing the owner of a vehicle serverside in the database

params [
  ["_UID","",[""]],
  ["_plate",0,[0]],
  ["_price",0,[0]]
];

if (_uid isEqualTo "" || _plate isEqualTo 0 || _price isEqualTo 0) exitWith {};

private _query = format ["DELETE FROM vehicles WHERE pid='%1' AND plate='%2'", _UID, _plate];
[_query, 1] call RDB_fnc_asyncCall;

if (remoteExecutedOwner isEqualTo 0) exitWith {};

[2, _price, "srvSellVehicle"] remoteExec ["life_fnc_adjustMoney", remoteExecutedOwner];
