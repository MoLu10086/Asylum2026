// File: fn_createVehicleSmokeTrajectory.sqf
// Description: Computes a realistic multi-canister smoke discharge for _vehicle from its vanilla CfgVehicles smokeLauncher* config, then creates the shells as normal networked objects (createVehicle + setVelocity, not the vehicle's own now-client-local-only native discharge) so they fly and land in sync for everyone; triggered from life_server\init.sqf's ProjectileCreated handler.

params [
	["_vehicle", objNull, [objNull]]
];

if (isNull _vehicle) exitWith {};

private _smokeColor = _vehicle getVariable ["smokeColor", "white"];
private _config = configFile >> "CfgVehicles" >> typeOf _vehicle;
private _num = getNumber (_config >> "smokeLauncherGrenadeCount");
private _vel = getNumber (_config >> "smokeLauncherVelocity");
private _useTDir = getNumber (_config >> "smokeLauncherOnTurret");
private _angle = getNumber (_config >> "smokeLauncherAngle");

if !(_num > 0) exitWith {};

private _dir = direction _vehicle;
if (_useTDir isEqualTo 1 && {count weapons _vehicle > 0}) then {
	private _wDir = _vehicle weaponDirection ((weapons _vehicle) select 0);
	_dir = (((_wDir select 0) atan2 (_wDir select 1)) + 360) % 360;
};

private _deltaDir = _angle / _num;
private _arc = _deltaDir * (_num - 1);
private _initDist = ((boundingBox _vehicle select 1 select 2) - (boundingBox _vehicle select 0 select 2));
private _posV = visiblePositionASL _vehicle;
private _vDirAngle = 30;
private _vH = _vel * cos _vDirAngle;
private _vV = _vel * sin _vDirAngle;
private _shells = [];

for "_i" from 0 to (_num - 1) do {
	private _hDir = ((_i * _deltaDir) + _dir) - _arc / 2;
	private _gVel = [_vH * sin _hDir, _vH * cos _hDir, _vV];
	private _pH = _initDist * cos _vDirAngle;
	private _pV = _initDist * sin _vDirAngle;

	private _shell = createVehicle [
		"SmokeShellVehicle",
		ASLtoATL [(_pH * sin _hDir) + (_posV select 0), (_pH * cos _hDir) + (_posV select 1), _pV + (_posV select 2)],
		[], 0, "CAN_COLLIDE"
	];
	_shell setVectorUp (_gVel call BIS_fnc_unitVector);
	_shell setVelocity _gVel;
	_shells pushBack _shell;
};

// JIP-persistent so players who connect mid-discharge still get the particle effect attached to the already-networked shells; cancelled once the effect's own duration elapses so late JIP replays don't spawn a fresh cloud from a long-expired discharge.
private _duration = 58;
private _expireTime = time + _duration;
private _jipID = format ["smoke_%1", netId (_shells param [0, objNull])];

[[_shells, _smokeColor, _expireTime], "life_fnc_attachVehicleSmokeEffect", 0, _jipID] spawn life_fnc_MP;

[_jipID, _duration] spawn {
	params ["_jipID", "_duration"];
	sleep (_duration + 5);
	remoteExec ["", _jipID];
};
