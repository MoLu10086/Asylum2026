// File: fn_attachVehicleSmokeEffect.sqf
// Description: Builds a dual-layer scripted smoke effect on every client, anchored to the shared, properly-networked SmokeShellVehicle object(s) created server-side (see life_server\Functions\Systems\fn_createVehicleSmokeTrajectory.sqf); colors come from CfgSmokes (core\config\CfgSmokes.hpp) rather than being hardcoded. Runs independently on every client (createVehicleLocal, never networked itself), but since each #particlesource anchors to the same synced shell object(s), everyone's cloud sits in the same place.

if !(canSuspend) exitWith {
	_this spawn life_fnc_attachVehicleSmokeEffect;
};

params [
	["_shells", [], [[]]],
	["_smokeColor", "white", [""]],
	["_expireTime", time, [0]]
];

// A JIP replay landing after the effect should already be over (clock skew, or the JIP cancel racing the connect) -- nothing to show.
if (_expireTime <= time) exitWith {};

private _sources = [];
sleep 0.7;
{
	private _smoke1C = getArray (missionConfigFile >> "CfgSmokes" >> _smokeColor >> "Color1");
	private _smoke2C = getArray (missionConfigFile >> "CfgSmokes" >> _smokeColor >> "Color2");

	private _source1 = "#particlesource" createVehicleLocal getpos _x;
	_source1 setParticleParams [
		["\A3\data_f\ParticleEffects\Universal\Universal", 16, 7, 48, 1],
		"",
		"Billboard",
		1,
		10,
		[0, 0, 0],
		[0, 0, 0.5],
		0,
		1.277,
		1,
		0.025,
		[2, 8, 12, 15],
		_smoke1C,
		[0.2],
		1,
		0.04,
		"",
		"",
		_x,
		0,
		false,
		0
	];
	_source1 setParticleRandom [2, [0.3, 0.3, 0.3], [1.5, 1.5, 1], 20, 0.2, [0, 0, 0, 0.1], 0, 0, 360];
	_source1 setDropInterval 0.2;

	private _source2 = "#particlesource" createVehicleLocal getpos _x;
	_source2 setParticleParams [
		["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 7, 0],
		"",
		"Billboard",
		1,
		5,
		[0, 0, 0],
		[0, 0, 0.5],
		0,
		1.277,
		1,
		0.025,
		[1.5, 8, 12, 15],
		_smoke2C,
		[0.2],
		1,
		0.04,
		"",
		"",
		_x,
		0,
		false,
		0
	];
	_source2 setParticleRandom [2, [0.3, 0.3, 0.3], [1.5, 1.5, 1], 20, 0.2, [0, 0, 0, 0.1], 0, 0, 360];
	_source2 setDropInterval 0.15;
	_sources append [_source1, _source2];
} forEach _shells;

//[_shells] spawn life_fnc_smokeProximityBlur;

sleep ((_expireTime - time) max 0);
{deleteVehicle _x} forEach _sources;