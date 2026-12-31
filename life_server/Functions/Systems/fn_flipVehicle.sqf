/*
		File: fn_flipVehicle.sqf
		Author: Revir

		Description: Flips a vehicle
*/

params [
	["_car",objNull,[objNull]]
];

if (isNull _car) exitWith {};

_car setVectorUp surfaceNormal position _car;
_car setPosASL [getPosASL _car select 0, getPosASL _car select 1, (getPosASL _car select 2) + 2.2];
