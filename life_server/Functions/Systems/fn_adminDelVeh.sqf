// File: fn_adminDelVeh.sqf
// Description: Stores a player's vehicle upon being deleted by an admin

params [
	["_vehicle", objNull, [objNull]],
	["_admin", objNull, [objNull]]
];

if (isNull _vehicle || isNull _admin) exitWith {};

if ([_admin, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if ([_admin] call TON_fnc_isAdmin) exitWith {};

if ((typeOf _vehicle) isEqualTo "I_E_CargoNet_01_ammo_F" && {_vehicle getVariable ["ga_adminCrateSide", sideUnknown] != sideUnknown}) exitWith {
	["-ADMINACTION-", _admin, name _admin, format ["deleted an admin crate at POS: %1.", getPosATL _vehicle]] spawn TON_fnc_logIt;
	deleteVehicle _vehicle;
};

if ((typeOf _vehicle) isEqualTo "B_supplyCrate_F" && {_vehicle getVariable ["ga_eventRebelCrate", false]}) exitWith {
	["-ADMINACTION-", _admin, name _admin, format ["deleted an Event Rebel Crate at POS: %1.", getPosATL _vehicle]] spawn TON_fnc_logIt;
	deleteVehicle _vehicle;
};

if !(_vehicle isKindOf "landVehicle" || _vehicle isKindOf "Ship" || _vehicle isKindOf "Air") exitWith {};

(_vehicle getVariable ["ga_dbInfo", []]) params [
	["_uid", "", [""]],
	["_plate", 0, [0]],
	["_isGang", false, [false]]
];

deleteVehicle _vehicle;

if (_isGang) then {
	["-ADMINACTION-", _admin, name _admin, format ["admin stored a %1 owned by Gang ID: (%2) POS: %3.", getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName"), _uid, getPosATL _vehicle]] spawn TON_fnc_logIt;
	["The vehicle was stored in the their gangs garage.", "basic"] remoteExec ["life_fnc_handleMessage", _admin];

	private _query = format ["UPDATE vehicles SET active='0' WHERE gangid='%1' AND plate='%2'", _uid, _plate];
	[_query, 1] call RDB_fnc_asyncCall;
} else {
	["-ADMINACTION-", _admin, name _admin, format ["admin stored a %1 owned by (%2) POS: %3.", getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName"), _uid, getPosATL _vehicle]] spawn TON_fnc_logIt;
	
	if (_vehicle getVariable ["ga_adminVehicle", false]) then {
		["The event vehicle was deleted.", "basic"] remoteExec ["life_fnc_handleMessage", _admin];
	} else {
		["The vehicle was stored in the owner's garage.", "basic"] remoteExec ["life_fnc_handleMessage", _admin];
	};

	private _query = format ["UPDATE vehicles SET active='0' WHERE pid='%1' AND plate='%2'", _uid, _plate];
	[_query, 1] call RDB_fnc_asyncCall;
};
