// File: fn_pushObject.sqf
// Description: Push back an object with PhysX simulation.

// Init
private _object = cursorObject;

// Exit conditions
if !(local _object) exitWith {};
if !(alive _object) exitWith {};

// Init
private _direction = getDir player;
private _speed = if (cursorObject isKindOf "Air") then {3} else {6};

// Push object
_object setVelocity [
	(sin _direction * _speed),
	(cos _direction * _speed),
	3
];

// Reset velocity
uiSleep 2;
_object setVelocity ([0, 0, 0]);
