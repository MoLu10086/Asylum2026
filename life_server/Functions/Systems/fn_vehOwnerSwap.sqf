// File: fn_vehOwnerSwap.sqf
// Description: Initates changing the owner of a vehicle serverside in the database

params [
    ["_playerObject", objNull, [objNull]],
    ["_vehicle", objNull, [objNull]],
    ["_claimPrice", 0, [0]]
];

if (isNull _playerObject || isNull _vehicle) exitWith {};

if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _playerUID = getPlayerUID _playerObject;
if (_playerUID isEqualTo "") exitWith {};

private _dbInfo = _vehicle getVariable ["ga_dbInfo", []];
if (_dbInfo isEqualTo []) exitWith {};

_dbInfo params [
    ["_vehicleOwnerUID", "", [""]],
    ["_vehiclePlateID", -1, [0]],
    ["_isGang", false, [false]]
];

if (_vehicleOwnerUID isEqualTo "" || _vehiclePlateID isEqualTo -1) exitWith {};

// insured='0' rides along with the ownership change: cover is bought by a person for their own vehicle,
// so it dies with the claim rather than being inherited free by whoever claimed it. A claimed vehicle never comes back either way.
private _query = if (_isGang) then {
    format ["UPDATE vehicles SET gangid=0, pid='%1', color='%2', insured='0' WHERE gangid='%3' AND plate='%4' AND active='%5'", _playerUID, -1, _vehicleOwnerUID, _vehiclePlateID, ASY_Server]
} else {
    format ["UPDATE vehicles SET pid='%1', color='%2', insured='0' WHERE pid='%3' AND plate='%4' AND active='%5'", _playerUID, -1, _vehicleOwnerUID, _vehiclePlateID, ASY_Server]
};

[_query, 1] call RDB_fnc_asyncCall;

if (_isGang) then {
    ["-CHOPCLAIMGANGVEH-", _playerObject, name _playerObject, format ["chop claimed a %1 (%2) for $%3, owned by gang ID: (%4) at POS: %5", (getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")), _vehiclePlateID, [_claimPrice] call life_fnc_numberText, _vehicleOwnerUID, (getPosATL _playerObject)]] spawn TON_fnc_logIt;
} else {
    ["-CHOPCLAIM-", _playerObject, name _playerObject, format ["chop claimed a %1 (%2) for $%3, owned by (%4) at POS: %5", (getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")), _vehiclePlateID, [_claimPrice] call life_fnc_numberText, _vehicleOwnerUID, (getPosATL _playerObject)]] spawn TON_fnc_logIt;
};

_vehicle setVariable ["ga_dbInfo", [_playerUID, _vehiclePlateID], true];
_vehicle setVariable ["ga_vehOwners", [[_playerUID, name _playerObject]], true];