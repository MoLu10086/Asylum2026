// File: fn_VehicleWeight.sqf
// Author: Tonic
// Description: Vehicle weight calculations.

params [
  ["_vehicle",objNull,[objNull]],
  ["_virtual",false,[false]]
];

if (isNull _vehicle) exitWith {};

private _weight = -1;
private _used = (_vehicle getVariable "ga_vinv") select 1;

_weight = if (_vehicle isKindOf "House_F") then {
  // Houses
  if (_virtual) then {
    _vehicle getVariable ["ga_vcap", 0];
  } else {
    _vehicle getVariable ["ga_phys_cap", 0];
  };
} else {
  // Vehicles
  if (_virtual) then {
    _vehicle getVariable ["ga_vcap", 0];
  } else {
    0
  };
};

if (isNil "_used") then {_used = 0};
[_weight, _used];
