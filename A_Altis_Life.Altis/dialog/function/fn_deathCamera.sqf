// Author: Pizza Man
// File: fn_deathCamera.sqf
// Description: Track the vehicle of the dead unit with a camera.

params [
	["_unit", objNull, [objNull]]
];

life_corpse = _unit;

// Check if death cam EVH is still active
if (life_deathCameraEVH != -1) then {
    removeMissionEventHandler ["EachFrame", life_deathCameraEVH];
	life_deathCameraEVH = -1;
};

// Create death camera
life_deathCamera = "camera" camCreate (getPosASLVisual (vehicle life_corpse));
life_deathCamera camCommit 0;
showCinemaBorder true;

// Track vehicle of player
life_deathCameraEVH = addMissionEventHandler ["EachFrame", {

	// Error check
	if ((isNull life_corpse) || (isNull life_deathCamera)) then {

		// Exit the death camera
		removeMissionEventHandler ["EachFrame", _thisEventHandler];
		life_deathCameraEVH = -1;
		life_deathCamera cameraEffect ["terminate", "back"];
		camDestroy life_deathCamera;
		[[life_corpse], "life_fnc_corpse", 0] spawn life_fnc_MP;
	} else {

		// Init
		private _unit = life_corpse;
		private _vehicle = if (!isNull (objectParent _unit)) then {objectParent _unit} else {vehicle _unit};
		private _position = AGLToASL (_unit modelToWorldVisual (_unit selectionPosition "pelvis"));

		// Figure max camera distance
		private _distance3D = [0, 3.5, 4.5];
		_distance3D = if !(_vehicle isEqualTo _unit) then {_distance3D vectorMultiply 2} else {_distance3D};

		// Get relative distance
		private _relativePosition = AGLToASL (_vehicle modelToWorldVisual _distance3D);
		_relativePosition set [2, (_position select 2) + (_distance3D select 2)];

		// Draw a line to check if line of sight was comprimised
		private _intersections = lineIntersectsSurfaces [_position, _relativePosition, _vehicle, _unit];

		// Check for any intersections
		if ((count _intersections) isEqualTo 1) then {

			// Fetch intersected surface
			private _surface = _intersections select 0;
			if (([_surface select 2, _surface select 3] findIf {(isNull _x) || (_x isKindOf "CAManBase")}) isEqualTo -1) then {
				if !((_position distance (_surface select 0)) <= 1) then {

					// Update relative position
					_relativePosition = _surface select 0;
				};
			};
		};

		// Update camera target
		life_deathCamera camSetTarget (getPosVisual _unit);
		life_deathCamera camCommit 0;

		// Update camera position
		private _asy_pos = _relativePosition;
		life_deathCamera setPosASL _asy_pos;
	};
}];

// Enter camera view
life_deathCamera cameraEffect ["internal", "back"];
