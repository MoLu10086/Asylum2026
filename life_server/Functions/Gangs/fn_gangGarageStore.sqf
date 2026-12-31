// File: fn_gangGarageStore.sqf
// Author: Mr. Slick
// Description: Stores gang garage vehicle

params [
	["_gangID", 0, [0, ""]],
	["_vehicle", objNull, [objNull]],
	["_playerObj", objNull, [objNull]],
	["_playerUID", "", [""]],
	["_copImpound", false, [false]]
];

if (_gangID isEqualTo 0 || isNull _vehicle || isNull _playerObj || _playerUID isEqualTo "") exitWith {};

if (_copImpound) exitWith {
	(_vehicle getVariable ["ga_dbInfo", []]) params [
		["_uid", "", [0, ""]],
		["_plate", -1, [0]],
		["_isGang", false, [false]]
	];

	life_impound_inuse = false;
	(owner _playerObj) publicVariableClient "life_impound_inuse";

	if (_uid isEqualTo "" || _plate isEqualTo -1) exitWith {deleteVehicle _vehicle;};
	private _query = format ["UPDATE vehicles SET active='0', vehwear='%1' WHERE gangid='%2' AND plate='%3'", [damage _vehicle, fuel _vehicle, 0], _uid, _plate];
	[_query, 1] call RDB_fnc_asyncCall;
	deleteVehicle _vehicle;
};

// Make sure our player is in said gang
private _playerInGang = (_playerObj in ([_gangID] call life_fnc_getOnlineMembers));
if !(_playerInGang) exitWith {};

(_vehicle getVariable ["ga_dbInfo", []]) params [
	["_uid", "", [""]],
	["_plate", 0, [0]],
	["_isGang", false, [false]]
];

if ((parseNumber _uid) isNotEqualTo _gangID) exitWith {};

life_garage_store = false;
(owner _playerObj) publicVariableClient "life_garage_store";

// Admin vehicles etc
if (_gangID isEqualTo 0 || _plate isEqualTo -1) exitWith {
	deleteVehicle _vehicle;
};

[["The vehicle has been stored in your gang's garage.", "basic"], "life_fnc_handleMessage", _playerObj] spawn life_fnc_MP;
format ["-GANGVEHICLESTORE- %1 (%2) stored a %3 (%4), POS: %5", (_playerObj getVariable ["ga_name", name _playerObj]), _playerUID, getText (configFile >> "CfgVehicles" >> typeOf _vehicle >> "displayName"), _plate, (getPosATL _playerObj)] call TON_fnc_diagLog;

private _query = format ["UPDATE vehicles SET active='0', vehwear='%1' WHERE gangid='%2' AND plate='%3'", [damage _vehicle, fuel _vehicle, 0], _uid, _plate];
[_query, 1] call RDB_fnc_asyncCall;

deleteVehicle _vehicle;
