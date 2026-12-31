// File: fn_medicSiren.sqf
// Author: Tonic
// Description: Start playing the siren for medics.

params [
	["_vehicle",objNull,[objNull]],
	["_sirenType","",[""]],
	["_sirenObject",objNull,[objNull]],
	["_driver",objNull,[objNull]]
];

if (isNull _vehicle || _sirenType isEqualTo "") exitWith {};
if (isNil {_vehicle getVariable "ga_siren"}) exitWith {};

private _length = switch (_sirenType) do {
	case "medicWail": {5.5688};
	case "medicYelp": {3.914};
	case "medicQwail": {14.895};
};

while {!isNull _vehicle && !isNull (driver _vehicle) && alive _vehicle} do {
	_sirenObject say3D [_sirenType, 650];
	uiSleep _length;
};

if (_driver isEqualTo player) then {
	if !(isNull life_siren_obj) then {
		deleteVehicle life_siren_obj;
		_vehicle setVariable ["ga_siren", false, true];
	};
};
