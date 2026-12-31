// File: fn_createP3DObjects.sqf
// Author: Infamous
// Description: creates police objects from the server side.

// params
params ["_vehicle"];

private _positions = [_vehicle] call life_fnc_copVehObjLoc;
private _pos = position _vehicle;

private _pushbar = createSimpleObject [getMissionPath "customModels\pushbar.p3d", AGLToASL _pos];
_pushbar attachTo [_vehicle,(_positions select 0)];

// adds lightbar to police vehicles
private _lightbar = createSimpleObject [getMissionPath "customModels\lightbar.p3d", AGLToASL _pos];
_lightbar attachTo [_vehicle,(_positions select 1)];

