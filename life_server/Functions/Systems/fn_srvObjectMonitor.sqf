// File: fn_srvObjectMonitor.sqf
// Author: Henry
// Description: Creates a temporary object serverside to be removed later

params [
	["_object", objNull, [objNull]],
	["_mode", "", [""]]
];

switch (_mode) do {
	case "crankSmoke": {

		if (isNull _object || !(alive _object)) exitWith {};

		private _smoke = "test_EmptyObjectForSmoke" createVehicle [0, 0, 100000];
		_smoke setPosATL ASLToATL (AGLToASL (_object modelToWorld [0, 0, 2]));

		waitUntil {uiSleep 5; (isNull _object || !(alive _object) || !(_object getVariable ["ga_labMode", false]))};
		deleteVehicle _smoke;
	};
/*
	case "initLSDsmokestacks": {
		if (isNull _object) exitWith {};

		private _smoke = "test_EmptyObjectForSmoke" createVehicle [0, 0, 100000];
		_smoke setPosATL ASLToATL (AGLToASL (_object modelToWorld [0.56, 0.961, 18.354]));
		_smoke setVectorDirAndUp [[0,1,0],[0,0,1]];
	};
*/
	case "ufoSmoke": {
		if (isNull _object) exitWith {};

		private _smoke = "test_EmptyObjectForSmoke" createVehicle [0, 0, 100000];
		_smoke setPosATL ASLToATL (AGLToASL (_object modelToWorld [0, 0, 2]));

		waitUntil {uiSleep 5; (isNull _object)};
		deleteVehicle _smoke;
	};
 /*
	case "mentalAsylumSmokeStack": {

		if (isNull _object || !(alive _object)) exitWith {};

		private _smoke = "test_EmptyObjectForSmoke" createVehicle [0, 0, 100000];
		_smoke setPosATL ASLToATL (AGLToASL (_object modelToWorld [-1.8, 3.7, 29.75]));
	};
 */

	default {};
};
