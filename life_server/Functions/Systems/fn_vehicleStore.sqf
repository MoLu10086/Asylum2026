// File: fn_vehicleStore.sqf
// Author: Tonic
// Description: Stores the vehicle in the 'Garage'

params [
	["_vehicle", objNull, [objNull]],
	["_impound", false, [true]],
	["_unit", objNull, [objNull]],
	["_uid", "", [""]],
	["_plate", -1, [0]],
	["_forExchange", false, [true]]
];

if (_impound) then {
	life_impound_inuse = false;
	(owner _unit) publicVariableClient "life_impound_inuse";
} else {
	life_garage_store = false;
	(owner _unit) publicVariableClient "life_garage_store";
};

if (isNull _vehicle || isNull _unit) exitWith {};

if (_uid isEqualTo "" || _plate isEqualTo -1) then {
	_uid = (_vehicle getVariable ["ga_dbInfo", []]) param [0, ""];
	_plate = (_vehicle getVariable ["ga_dbInfo", []]) param [1, -1];
};

// delete vehicle objects
private _objects = attachedObjects _vehicle;

{
	// delete those objects
	deleteVehicle _x;
} forEach _objects;


// Admin vehicles etc
if (_uid isEqualTo "" || _plate isEqualTo -1) exitWith {
	if (_impound) then {
		deleteVehicle _vehicle;
	} else {
		[[1, "That vehicle is not yours to store."], "life_fnc_broadcast", _unit] spawn life_fnc_MP;
	};
};

private _exit = false;

if !(_impound) then {
	if !(_uid isEqualTo (getPlayerUID _unit)) exitWith {
		[[1, "That vehicle doesn't belong to you. Therefore you cannot store it in your garage."], "life_fnc_broadcast", _unit] spawn life_fnc_MP;
		_exit = true;
	};

	if (_forExchange) then {
		[["Your vehicle has been sent to the Asylum Exchange Storage Facility", "basic"], "life_fnc_handleMessage", _unit] spawn life_fnc_MP;
		format ["-EXCHANGEVEHSTORED- %1 (%2) stored a %3 (%4), POS: %5", (name _unit), (getPlayerUID _unit), getText (configFile >> "CfgVehicles" >> typeOf _vehicle >> "displayName"), _plate, (getPos _unit)] call TON_fnc_diagLog;
	} else {
		[["The vehicle has been stored in your garage.", "basic"], "life_fnc_handleMessage", _unit] spawn life_fnc_MP;
		format ["-VEHICLESTORE- %1 (%2) stored a %3 (%4), POS: %5", (name _unit), (getPlayerUID _unit), getText (configFile >> "CfgVehicles" >> typeOf _vehicle >> "displayName"), _plate, (getPos _unit)] call TON_fnc_diagLog;
	};
};

if (_exit) exitWith {};

private _query = format ["UPDATE vehicles SET active='0', vehwear='%1' WHERE pid='%2' AND plate='%3'", [damage _vehicle, fuel _vehicle, 0], _uid, _plate];
[_query, 1] call RDB_fnc_asyncCall;

deleteVehicle _vehicle;
