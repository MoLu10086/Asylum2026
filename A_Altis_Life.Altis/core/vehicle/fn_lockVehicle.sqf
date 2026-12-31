// File: fn_lockVehicle.sqf
// Author: Tonic
// Description: Locks the vehicle (used through the network when the person calling it isn't local).

params [
  ["_vehicle", objNull, [objNull]],
  ["_state", 2, [0, false]]
];

if (isNull _vehicle) exitWith {};

_vehicle lock _state;
_vehicle enableRopeAttach (_state isEqualTo 0);
