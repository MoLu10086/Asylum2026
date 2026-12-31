// File: fn_vehicleDead.sqf
// Description: Tells the database that this vehicle has died and can't be recovered.

params [
	["_vehicle", objNull, [objNull]]
];

if (isNull _vehicle) exitWith {};

(_vehicle getVariable ["ga_dbInfo", []]) params [
	["_uid", "", [""]],
	["_plate", 0, [0]],
	["_isGang", false, [false]]
];

if (_uid isEqualTo "" || _plate isEqualTo 0) exitWith {
	deleteVehicle _vehicle;
};

private _query = "";

/*
	insured='0' rides along with alive='0'. This function has one caller - the seize branch of
	fn_impoundAction - and a seized vehicle is gone for good, cover or not. It is deleted below
	while still alive, so it never becomes a wreck for TON_fnc_clean1up to find.

	Impounding is the other half of that action and deliberately does NOT come through here: it
	stores the vehicle with TON_fnc_vehicleStore, which touches only active and vehwear, so an
	impounded vehicle keeps its cover. Destruction remains the only thing cover pays out for.
*/
if (_isGang) then {
	_query = format ["UPDATE vehicles SET alive='0', insured='0' WHERE gangid='%1' AND plate='%2'", _uid, _plate];
} else {
	_query = format ["UPDATE vehicles SET alive='0', insured='0' WHERE pid='%1' AND plate='%2'", _uid, _plate];
};

[_query, 1] call RDB_fnc_asyncCall;

if (!isNil "_vehicle" && {!isNull _vehicle}) then {
	deleteVehicle _vehicle;
};
