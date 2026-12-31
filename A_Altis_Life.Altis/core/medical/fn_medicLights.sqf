// File: fn_medicLights.sqf
// Author: mindstorm, modified by Adanteh
// Link: http://forums.bistudio.com/showthread.php?157474-Offroad-Police-sirens-lights-and-underglow
// Description: Adds the light effect to medic vehicles, specifically the offroad.

params [
	["_vehicle", objNull, [objNull]],
	["_lightTime", 0.22, [0]]
];

if (isNil "_vehicle" || {isNull _vehicle || {!(_vehicle getVariable "ga_lights")}}) exitWith {};
private _lightRed = [25, 0.1, 0.1];
private _lightWhite = [25, 25, 25];

//Format: [[left position], [right position]]
private _lightPositions = switch (true) do {
	// Quadbikes
	case ("Quadbike" in (typeOf _vehicle)): {
		[[-0.37, 0.9, -0.6], [0.37, 0.9, -0.6]];
	};
	// Offroads
	case ("Offroad_01" in (typeOf _vehicle)): {
		[[-0.37, 0.0, 0.56], [0.37, 0.0, 0.56]];
	};
	// Jeeps
	case ("Offroad_02" in (typeOf _vehicle)): {
		[[-0.37, -0.6, 0.4], [0.37, -0.6, 0.4]];
	};
	// Hunters
	case ("MRAP_01" in (typeOf _vehicle)): {
		[[-0.37, -1.9, 0.7], [0.37, -1.9, 0.7]];
	};
	// Striders
	case ("MRAP_03" in (typeOf _vehicle)): {
		[[-0.6, 0.5, 0.45], [0.6, 0.5, 0.45]];
	};
	// SUVS
	case ("SUV_01" in (typeOf _vehicle)): {
		[[-0.37,-1.2,0.42], [0.37,-1.2,0.42]];
	};
	// Hatchbacks
	case ("Hatchback" in (typeOf _vehicle)): {
		[[-0.35,-0.2,0.25], [0.35,-0.2,0.25]];
	};
	// Laws of War Vans
	case ("Van_02" in (typeOf _vehicle)): {
		[[-0.4, 1, 1.1], [0.4, 1, 1.1]];
	};
	// Prowlers
	case ("LSV_01" in (typeOf _vehicle)): {
		[[-0.4, 0.5, -0.15], [0.4, 0.5, -0.15]];
	};
	// Qilins
	case ("LSV_02" in (typeOf _vehicle)): {
		[[-0.4, 0.5, -0.15], [0.4, 0.5, -0.15]];
	};
	// Hummingbirds
	case ("Heli_Light_01" in (typeOf _vehicle)): {
		[[-0.37, 0.0, -0.80], [0.37, 0.0, -0.80]];
	};
	// Ghosthawks
	case ("Heli_Transport_01" in (typeOf _vehicle)): {
		[[-0.5, 0.0, 0.81], [0.5, 0.0, 0.81]];
	};
	// Orcas
	case ("Heli_Light_02" in (typeOf _vehicle)): {
		[[-0.8,3,-1.5], [0.8,3,-1.5]];
	};
	// Hellcats
	case ("Heli_light_03" in (typeOf _vehicle)): {
		[[-0.8,3,-1.2], [0.8,3,-1.2]];
	};
	// Tempest
	case ("O_Truck_03" in (typeOf _vehicle)): {
		[[-0.4, 1.5, 1.1], [0.4, 1.5, 1.1]];
	};
	// Taru
	case ("O_Heli_Transport_04" in (typeOf _vehicle)): {
		[[-0.4, 1.5, 1.1], [0.4, 1.5, 1.1]];
	};
	default {
		[[-1], [-1]];
	};
};
_lightPositions params ["_leftOffset", "_rightOffset"];

if (_leftOffset isEqualTo [-1]) exitWith {
	diag_log format ["Vehicle emergency lights not set for: %1", _vehicle];
};

private _lightLeft = "#lightpoint" createVehicleLocal getPos _vehicle;
uiSleep 0.2;
_lightLeft setLightColor _lightRed;
_lightLeft setLightBrightness 0.2;
_lightLeft setLightAmbient [0.1, 0.1, 1];

_lightLeft lightAttachObject [_vehicle, _leftOffset];

_lightLeft setLightAttenuation [0.14, 0, 1000, 20];
_lightLeft setLightIntensity 2;
_lightLeft setLightFlareSize 0.3;
_lightLeft setLightFlareMaxDistance 200;
_lightLeft setLightUseFlare true;

private _lightRight = "#lightpoint" createVehicleLocal getPos _vehicle;
uiSleep 0.2;

_lightRight setLightColor _lightWhite;
_lightRight setLightBrightness 0.2;
_lightRight setLightAmbient [0.1, 0.1, 1];

_lightRight lightAttachObject [_vehicle, _rightOffset];

_lightRight setLightAttenuation [0.14, 0, 1000, 20];
_lightRight setLightIntensity 2;
_lightRight setLightFlareSize 0.3;
_lightRight setLightFlareMaxDistance 200;
_lightRight setLightUseFlare true;

_lightLeft setLightDayLight true;
_lightRight setLightDayLight true;

private _brightness = 0;

private _leftRed = true;
while {alive _vehicle} do {
	if !(_vehicle getVariable "ga_lights") exitWith {};
	_brightness = switch (true) do {
		case (dayTime > 6 && dayTime <= 17.5): {35};
		case (dayTime >= 5.25 && dayTime <= 6): {5};
		case (dayTime > 17.5 && dayTime <= 18.5): {10};
		default {2.5};
	};
	if (_leftRed) then {
		_lightRight setLightBrightness 0.0;
		_lightLeft setLightBrightness _brightness;
	} else {
		_lightLeft setLightBrightness 0.0;
		_lightRight setLightBrightness _brightness;
	};
	_leftRed = !_leftRed;
	uiSleep _lightTime;
};

deleteVehicle _lightLeft;
deleteVehicle _lightRight;
