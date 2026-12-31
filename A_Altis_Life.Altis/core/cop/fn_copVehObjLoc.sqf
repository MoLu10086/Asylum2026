// Filename: fn_CopVehObjLoc.sqf
// Author: Infamous
// Description: finds the local location for object placement on cop cars

params ["_vehicle"];

private _objectPositions = switch (true) do {

	case ("Hatchback" in (typeOf _vehicle)): {

		_positions = true;
		[[-0.04,2.15,-0.8],[-0.04,-0.1,0.2],_positions];

	};

	case ("SUV_01" in (typeOf _vehicle)): {

		_positions = true;
		[[0,2.3,-0.75],[-0.04,-0.1,0.35],_positions];
	};
	default {
		_positions = false;
		[[],[],_positions];
	};
};

_objectPositions;