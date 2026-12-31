// File: fn_timeTrialAirCfg.sqf
// Author:
// Description: Handles the waypoints for air-based time trials

// IMPORTANT:
// A time trial is always required to atleast have 3 waypoints (Start, checkpoint, finish)
// There can only be ONE start checkpoint
// There can only be ONE finish checkpoint
// Air trials should include altitude in coordinates

params [
	["_mode", "", [""]],
	["_timeTrialToFind", -1, [0]]
];

if (_mode isEqualTo "") exitWith {};

// IDX 0 - SCALAR - timeTrial IDX - Unique
// IDX 1 - SCALAR - start(0), checkpoint (1), finish (2)
// IDX 2 - SCALAR - X,Y,Z coordinates (Z is altitude in meters)
private _timeTrialWPHelicopterCourse1 = [
	[0, 0, [14094.7,16428.4,200]],
	[1, 1, [14594.4,16992.1,200]],
	[2, 1, [15144.9,17545.9,200]],
	[3, 1, [15801.5,17417.3,200]],
	[4, 2, [15981,16803.1,200]]
];

private _timeTrialWPPlaneCourse1 = [
	[0, 0, [3245.8,12474.1,500]],
	[1, 1, [5000,14000,500]],
	[2, 1, [7000,15000,500]],
	[3, 1, [9000,14000,500]],
	[4, 2, [3245.8,12474.1,500]]
];

private _timeTrialWPJetCourse1 = [
	[0, 0, [10000,15000,1000]],
	[1, 1, [12000,17000,1000]],
	[2, 1, [14000,16000,1000]],
	[3, 1, [16000,15000,1000]],
	[4, 2, [10000,15000,1000]]
];

// IDX 0 - SCALAR	- timeTrial IDX - Unique
// IDX 1 - SCALAR	- Aircraft CFG
// IDX 2 - ARRAY	- Aircraft X,Y,Z location (Z is altitude for spawn)
// IDX 3 - SCALAR	- Aircraft direction in degrees
// IDX 4 - ARRAY 	- time trial waypoints
// IDX 5 - SCALAR 	- Waypoint size (radius in meters)
// IDX 6 - SCALAR	- Start waypoint size (radius in meters)
// IDX 7 - SCALAR	- Min altitude (meters)
// IDX 8 - SCALAR	- Max altitude (meters)
// IDX 9 - STRING	- Course type (heli or plane)
private _airTimeTrials = [
	// Helicopter courses: ID range 200-249
	[200, "B_Heli_Light_01_F", [14094.7,16428.4,50], 310.206, _timeTrialWPHelicopterCourse1, 50, 20, 50, 300, "heli"],

	// Plane courses: ID range 250-299
	[250, "B_Plane_CAS_02_F", [3245.8,12474.1,100], 260.000, _timeTrialWPPlaneCourse1, 100, 50, 300, 1000, "plane"],

	// Jet courses: ID range 300-349
	[300, "B_Jet_F", [10000,15000,200], 0.000, _timeTrialWPJetCourse1, 150, 75, 800, 2000, "jet"]
];

private "_returnValue";
switch (_mode) do {
	case "getAirTimeTrialByID": {
		if (_timeTrialToFind == -1) exitWith {};
		_returnValue = _airTimeTrials param [_airTimeTrials findIf {_timeTrialToFind isEqualTo (_x select 0)}, []];
	};
};
_returnValue;
