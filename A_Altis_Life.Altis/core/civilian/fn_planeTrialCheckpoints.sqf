// File: fn_planeTrialCheckpoints.sqf
// Description: Manages progressive plane trial checkpoint spawning (3 at a time)

params [
	["_player", objNull, [objNull]],
	["_courseID", 250, [0]]
];

if (isNull _player) exitWith {};

// Course checkpoint data: [circle position, vr selector position, direction vector]
private _courseCheckpoints = [
	// Checkpoint 1-21 pairs
	[[14286.9, 15823.2, 53.7832], [14286.9, 15823.2, 77.6022], [0.695615, 0.718415, 0]],
	[[13240.2, 15103.3, 168.181], [13240.2, 15103.3, 192.001], [0.892115, 0.451808, 0]],
	[[12462.5, 14303.8, 81.608], [12462.5, 14303.8, 105.427], [0.668264, 0.743924, 0]],
	[[11776.5, 13542.2, 76.2292], [11776.6, 13542.2, 100.047], [0.668264, 0.743924, 0]],
	[[11276.6, 12471.5, 150.43], [11276.6, 12471.5, 174.249], [0.668264, 0.743924, 0]],
	[[11124.9, 11062.2, 148.711], [11124.9, 11062.2, 172.529], [0.109045, 0.994037, 0]],
	[[11294, 9997.11, 130.754], [11294, 9997.12, 154.572], [-0.157061, 0.987589, 0]],
	[[11780.7, 8989.05, 155.934], [11780.8, 8989.06, 179.752], [-0.423898, 0.90571, 0]],
	[[12553.9, 8577.62, 242.231], [12553.9, 8577.63, 266.053], [-0.881093, 0.472943, 0]],
	[[13528.9, 8817.46, 204.378], [13528.9, 8817.47, 228.197], [-0.965436, -0.260642, 0]],
	[[14306.2, 9185.18, 99.2036], [14306.2, 9185.19, 123.023], [-0.904938, -0.425544, 0]],
	[[14841.4, 9836.82, 38.8457], [14841.4, 9836.83, 62.6657], [-0.638495, -0.769626, 0]],
	[[15437.2, 10525.7, 102.296], [15437.2, 10525.7, 126.114], [-0.655922, -0.754829, 0]],
	[[16149.1, 11495, 139.709], [16149.1, 11495, 163.528], [-0.231347, -0.972871, 0]],
	[[15758.7, 12355.9, 119.86], [15758.7, 12355.9, 143.678], [0.404578, -0.914503, 0]],
	[[14830.9, 13408.5, 68.1951], [14830.9, 13408.5, 92.0149], [0.662853, -0.748749, 0]],
	[[13816.8, 14344.9, 70.966], [13816.8, 14344.9, 94.786], [0.731971, -0.681336, 0]],
	[[13873.5, 15151.2, 71.5518], [13873.5, 15151.2, 95.3709], [-0.0640596, -0.997946, 0]],
	[[14351.2, 15892, 72.052], [14351.2, 15892, 95.8711], [-0.543726, -0.839263, 0]],
	[[14719.9, 16265.6, 38.619], [14719.9, 16265.6, 62.438], [-0.654481, -0.756078, 0]],
	[[15170.2, 16738.4, 33.5732], [15170.2, 16738.4, 57.3923], [-0.654481, -0.756078, 0]]
];

private _totalCheckpoints = count _courseCheckpoints;
private _currentCheckpoint = 0;
private _passedCheckpoints = 0;
private _activeCheckpoints = [];
private _checkpointRadius = 75;

_player setVariable ["ga_planeTrialCheckpoint", 0, true];

// Spawn initial 3 checkpoints
private _spawnCheckpoints = {
	private _count = 0;
	{
		if (_currentCheckpoint >= _totalCheckpoints) exitWith {};
		if (_count >= 3) exitWith {};

		private _circlePos = _x select 0;
		private _selectorPos = _x select 1;
		private _direction = _x select 2;

		// Create circle (visible checkpoint)
		private _circle = createVehicleLocal ["Sign_Circle_F", _circlePos, [], 0, "CAN_COLLIDE"];
		_circle setPosWorld _circlePos;
		_circle setVectorDirAndUp [_direction, [0, 0, 1]];
		_circle setObjectTextureGlobal [0, "#(argb,8,8,3)color(1,0,0,1)"];
		_circle setObjectScale 1.2;

		// Create VR selector (hitbox)
		private _selector = createVehicleLocal ["VR_3DSelector_01_exit_F", _selectorPos, [], 0, "CAN_COLLIDE"];
		_selector setPosWorld _selectorPos;
		_selector setVectorDirAndUp [_direction, [0, 0, 1]];
		_selector setObjectScale 4.0;

		_activeCheckpoints pushBack [_circle, _selector, _circlePos];
		_currentCheckpoint = _currentCheckpoint + 1;
		_count = _count + 1;

	} forEach (_courseCheckpoints select [_currentCheckpoint, 3]);
};

call _spawnCheckpoints;

// Main checkpoint detection loop
[_player, _activeCheckpoints, _courseCheckpoints, _currentCheckpoint, _totalCheckpoints, _passedCheckpoints] spawn {
	params ["_player", "_activeCheckpoints", "_courseCheckpoints", "_currentCheckpoint", "_totalCheckpoints", "_passedCheckpoints"];
	private _loop = true;

	while {_loop && alive _player && (_player getVariable ["ga_airTimeTrialActive", false])} do {
		private _playerPos = getPosATL _player;
		private _checkpointPassed = false;

		// Check if player has passed through any active checkpoint
		for "_i" from (count _activeCheckpoints - 1) step -1 to 0 do {
			(_activeCheckpoints select _i) params ["_circle", "_selector", "_checkpointPos"];

			if (!isNull _circle && !isNull _selector) then {
				// Check if player is within checkpoint radius
				if (_playerPos distance _checkpointPos < 80) then {
					_checkpointPassed = true;
					_activeCheckpoints deleteAt _i;
					deleteVehicle _circle;
					deleteVehicle _selector;

					_passedCheckpoints = _passedCheckpoints + 1;
					_player setVariable ["ga_planeTrialCheckpoint", _passedCheckpoints, true];

					// If we have fewer than 3 active checkpoints and there are more to spawn
					if ((count _activeCheckpoints) < 3 && _currentCheckpoint < _totalCheckpoints) then {
						private _nextCheckpoint = _courseCheckpoints select _currentCheckpoint;

						private _nextCirclePos = _nextCheckpoint select 0;
						private _nextSelectorPos = _nextCheckpoint select 1;
						private _nextDirection = _nextCheckpoint select 2;

						private _newCircle = createVehicleLocal ["Sign_Circle_F", _nextCirclePos, [], 0, "CAN_COLLIDE"];
						_newCircle setPosWorld _nextCirclePos;
						_newCircle setVectorDirAndUp [_nextDirection, [0, 0, 1]];
						_newCircle setObjectTextureGlobal [0, "#(argb,8,8,3)color(1,0,0,1)"];
						_newCircle setObjectScale 1.2;

						private _newSelector = createVehicleLocal ["VR_3DSelector_01_exit_F", _nextSelectorPos, [], 0, "CAN_COLLIDE"];
						_newSelector setPosWorld _nextSelectorPos;
						_newSelector setVectorDirAndUp [_nextDirection, [0, 0, 1]];
						_newSelector setObjectScale 4.0;

						_activeCheckpoints pushBack [_newCircle, _newSelector, _nextCirclePos];
						_currentCheckpoint = _currentCheckpoint + 1;
					};

					// Check if trial is complete
					if (_passedCheckpoints >= _totalCheckpoints) then {
						systemChat format ["Plane trial complete! You passed all %1 checkpoints!", _totalCheckpoints];
						_loop = false;
					};
				};
			};
		};

		uiSleep 0.1;
	};

	// Cleanup remaining checkpoints
	{
		_x params ["_circle", "_selector"];
		if (!isNull _circle) then {deleteVehicle _circle};
		if (!isNull _selector) then {deleteVehicle _selector};
	} forEach _activeCheckpoints;
};
