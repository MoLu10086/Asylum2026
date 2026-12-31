// File: fn_ambientFlyOver.sqf
// Author: Henry
// Description: Creates an air vehicle to precisely fly over a waypoint

params [
	["_center", [0, 0, 0], [[]]],
	["_distance", 1000, [0]],
	["_direction", floor (random 360), [0]],
	["_height", 100, [0]],
	["_speed", "NORMAL", [""]],
	["_class", "B_Heli_Light_01_F", [""]],
	["_side", civilian, [civilian]]
];

// Set height
_center set [2, _height];

// Create start and end
private _startPoint = [
	floor ((_center select 0) - (cos (_direction) * _distance)),
	floor ((_center select 1) - (sin (_direction) * _distance)),
	_height
];
private _endPoint = [
	floor ((_center select 0) + (cos (_direction) * _distance)),
	floor ((_center select 1) + (sin (_direction) * _distance)),
	_height
];

_direction = floor (_startPoint getDir _endPoint);

// Spawn the vehicle
private _vehicleContainer = [_startPoint, _direction, _class, _side] call BIS_fnc_spawnVehicle;
_vehicleContainer params [
	"_vehicle",
	"_vehicleCrew",
	"_vehicleGroup"
];

// Setup AI
_vehicle disableAI "TARGET";
_vehicle disableAI "AUTOTARGET";
_vehicle setCaptive true;
_vehicleGroup allowFleeing 0;
_vehicle allowDamage false;
{_x allowDamage false;} forEach crew _vehicle;

// Fly height
_vehicle flyInHeight _height;

// Add waypoints
private _waypointCenter = _vehicleGroup addWaypoint [_center, -1];
private _waypointEnd = _vehicleGroup addWaypoint [_endPoint, -1];

{
	// Set waypoint properties
	_x setWaypointType "MOVE";
	_x setWaypointBehaviour "CARELESS";
	_x setWaypointCombatMode "BLUE";
	_x setWaypointSpeed _speed;
} forEach [_waypointCenter, _waypointEnd];

// Prepare waypoint statements
private _atCenter = false;
_waypointCenter setWaypointStatements ["true", "(vehicle this) setVariable ['ga_atCenter', true];"];
_waypointEnd setWaypointStatements [
	"true",
	"private _vehicle = (vehicle this); {_vehicle deleteVehicleCrew _x;} forEach crew _vehicle; deleteVehicle _vehicle;"
];

_vehicle;
