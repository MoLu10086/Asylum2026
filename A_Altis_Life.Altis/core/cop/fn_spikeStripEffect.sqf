// File: fn_spikeStripEffect.sqf
// Author: Tonic
// Description: Doesn't work without the server-side effect but shifted part of it clientside so code can easily be changed. Ultimately it just pops the tires.

params [
  ["_vehicle",objNull,[objNull]]
];

if (isNull _vehicle) exitWith {};

private _wheels = count (configFile >> "CfgVehicles" >> typeOf _vehicle >> "Wheels");
private _wheelPop = "";

for "_i" from 1 to _wheels do {
  _wheelPop = format ["wheel_%1_%2_steering", floor (random [1,2,3]), ceil (random (_wheels / 2))];
  _vehicle setHit [_wheelPop, 1];
};
