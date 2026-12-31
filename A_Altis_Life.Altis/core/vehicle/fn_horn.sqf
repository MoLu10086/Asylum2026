// File: fn_horn.sqf
// Author: Chronic [MIT]
// Description: Plays an airhorn sound from the given object

params [
    ["_vehicle", objNull, [objNull]],
    ["_hornType", "", [""]]
];

if (isNull _vehicle || _hornType isEqualTo "") exitWith {};

_vehicle say3D [_hornType, 650];
