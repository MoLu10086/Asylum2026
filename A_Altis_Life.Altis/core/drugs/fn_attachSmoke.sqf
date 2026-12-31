//	File: fn_attachSmoke.sqf
//	Author: Paratus
//	Description: Marijuana is bad, mmkay?
//  Doesn't work when ran on the server

params [
    ["_unit",objNull,[objNull]]
];

if (isNull _unit) exitWith {};

private _smoke = "#particlesource" createVehicleLocal [0,0,100000];
_smoke setParticleCircle [0, [0, 0, 0]];
_smoke setParticleRandom [2, [0.1, 0.1, 0], [0.05, 0.05, 0.3], 0.3, 0.25, [1, 1, 1, 1], 0, 0];
_smoke setParticleParams [["\A3\data_f\ParticleEffects\Universal\Universal", 1, 2, 8,0], "", "Billboard", 1, 3, [0, 0, 0], [0, 0, 0.5], 0, 10.1, 7.9, 0.01, [0.1, 0.1, 0.2], [[1,1,1,1], [1,1,1,1]], [0.3,0.2], 1, 0, "", "", nil];
_smoke setDropInterval 0.015;
_smoke attachTo [_unit, [0,0,2]];

private _endTime = time + 300;
waitUntil {uiSleep 2.5; (isNull _unit || !(alive _unit) || time > _endTime)};

deleteVehicle _smoke;
