// File: fn_srvChopShopSell.sqf
// Author: Tonic
// Description: Checks whether or not the vehicle is persistent or temp and sells it.

params [
  ["_unit",objNull,[objNull]],
  ["_vehicle",objNull,[objNull]],
  ["_price",500,[0]],
  ["_cash",0,[0]]
];

if (isNull _vehicle || isNull _unit) exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};

if ([_unit, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _dbInfo = _vehicle getVariable ["ga_dbInfo", []];
if (_dbInfo isEqualTo []) exitWith {};
_dbInfo params ["_uid", "_plate"];

private _displayName = getText (configFile >> "CfgVehicles" >> typeOf _vehicle >> "displayName");

if (_uid != "EVENTVEHICLE") then {
    // insured='0' as well as alive='0': a chopped vehicle never comes back, cover or not. It is deleted
    // below while still alive, so it never reaches the payout branch in TON_fnc_clean1up.
    private _query = format ["UPDATE vehicles SET alive='0', insured='0' WHERE pid='%1' AND plate='%2'", _uid, _plate];
    [_query, 1] call RDB_fnc_asyncCall;
};

// retrieved data and log
private _vehOwner = ((_vehicle getVariable ["ga_vehOwners", getPlayerUID _unit]) select 0) select 0;
//private _plate = if (count _dbInfo > 0) then {_dbInfo select 1} else {0};
private _vehString = (typeOf _vehicle);

["-CHOPSOLD-", _unit, name _unit, format ["chop sold a %1 (%2) for $%3, owned by (%4) at POS: %5", (getText (configFile >> "CfgVehicles" >> _vehString >> "displayName")), _plate, [_price] call life_fnc_numberText, _vehOwner, (getPosATL _unit)]] spawn TON_fnc_logIt;

deleteVehicle _vehicle;

[["life_action_in_use", false],"life_fnc_netSetVar", remoteExecutedOwner, false] spawn life_fnc_MP;
[["life_cash", _cash],"life_fnc_netSetVar", remoteExecutedOwner, false] spawn life_fnc_MP;
[[2, format ["You have sold a %1 for $%2", _displayName, [_price] call life_fnc_numberText]],"life_fnc_broadcast", remoteExecutedOwner, false] spawn life_fnc_MP;
