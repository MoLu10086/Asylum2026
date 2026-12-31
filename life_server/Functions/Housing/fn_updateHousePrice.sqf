// File: fn_updateHousePrice.sqf
// Author: Jesse "tkcjesse"

params [
	["_building", objNull, [objNull]],
	["_houseID", -1, [0]],
	["_playerObj", objNull, [objNull]],
	["_price", -2, [0]]
];

private _owner = _building getVariable ["ga_homeOwner",""];
private _id = _building getVariable ["ga_houseID",-1];
private _pid = getPlayerUID _playerObj;

if (isNull _building || isNull _playerObj || _houseID isEqualTo -1) exitWith {};
if ([_playerObj, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

if !(_owner isEqualTo _pid) exitWith {};
if !(_houseID isEqualTo _id) exitWith {};
if (_price isEqualTo -2) exitWith {};

[format ["UPDATE %1 SET sellprice='%3' WHERE id='%2'", SRV_houseTable, _id, _price], 1] call RDB_fnc_asyncCall;