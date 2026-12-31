// File: fn_rappelCfg.sqf
// Description: Tunables for fast roping out of a helicopter.

params [
	["_mode", "", [""]],
	["_toFind", "", [""]]
];

// Airframes you can rope from, and where the ropes hang on each in model space:
// [sideways, fore and aft] in metres, positive being the right hand side and the nose. Two anchors
// each, picked by the side of the cabin you sat on. Most hang at the doors; the Huron ropes off the ramp.
private _airframes = [
	["B_Heli_Light_01_F", [[1.15, 0], [-1.15, 0]]],                  // MH-9 Hummingbird
	["C_Heli_Light_01_civil_F", [[1.15, 0], [-1.15, 0]]],            // M900
	["O_Heli_Light_02_unarmed_F", [[1.5, 0], [-1.5, 0]]],            // Orca
	["B_Heli_Transport_01_F", [[1.6, 0], [-1.6, 0]]],                // Ghost Hawk
	["B_Heli_Transport_03_unarmed_F", [[0.8, -7], [-0.8, -7]]],      // Huron, off the ramp
	["B_Heli_Transport_03_F", [[0.8, -7], [-0.8, -7]]]               // Huron, armed
];

private _return = switch (_mode) do {
	case "classes": {_airframes apply {_x select 0}};

	// Both rope anchors for one airframe. Falls back to the Hummingbird's.
	case "anchors": {
		(_airframes param [_airframes findIf {(_x select 0) isEqualTo _toFind}, ["", [[1.15, 0], [-1.15, 0]]]]) select 1
	};

	// Below this you may as well step out, above it the descent drags. Metres AGL.
	case "minAltitude": {5};
	case "maxAltitude": {35};

	// The pilot has to be close to a hover. km/h.
	case "maxSpeed": {15};

	// How fast you slide down the rope, metres per second.
	case "descentRate": {6.25};

	default {0};
};

_return;
