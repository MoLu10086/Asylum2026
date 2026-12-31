// File: fn_adminCircle.sqf
// Author: Fitz
// Description: Initiates admin event circle.
// Markers used to be built here with createMarkerLocal, but this only ever runs on the server
// (TON_fnc_adminCircle is allowedTargets = 2) so they existed nowhere else and clients could not
// see the circle or spawn at it. The tracking state now rides along on life_adminCircle and every
// client draws its own markers off it - see fn_adminCircleClient "sync".
params [
	["_caseType", "", [""]],
	["_playerObject", objNull, [objNull]],
	["_circleName", "", [""]],
	["_circleSize", 0, [0]],
	["_markerColor", "ColorRed", [""]],
	["_markerType", "Contact_dot1", [""]]
];

switch (_caseType) do {

	case ("turnOn"): {
		if (life_adminCircle select 0) exitWith {};

		life_adminCircle set [0, true];
		life_adminCircle set [3, _playerObject];
		life_adminCircle set [4, _circleName];
		life_adminCircle set [5, _circleSize];
		life_adminCircle set [6, _markerColor];
		life_adminCircle set [7, _markerType];
		publicVariable "life_adminCircle";

		[2, format ["An Admin event circle has been created! Be on the lookout for an Admin Event!"]] remoteExecCall ["life_fnc_broadcast", -2];
		format ["-ADMINEVENT- -LOGGED(%1)- %2 started a %3 big Admin Circle with a name of %4", ASY_Server, getPlayerUID _playerObject, _circleSize, _circleName] call A3Log;
	};

	case ("turnOff"): {
		life_adminCircle set [0, false];
		life_adminCircle set [1, false];
		life_adminCircle set [2, [0,0,0]];
		life_adminCircle set [3, objNull];
		life_adminCircle set [4, ""];
		life_adminCircle set [5, 0];
		life_adminCircle set [6, "ColorRed"];
		life_adminCircle set [7, "Contact_dot1"];
		publicVariable "life_adminCircle";

		[2, format ["The Admin Circle has been disabled, thank you for participating!"]] remoteExecCall ["life_fnc_broadcast", -2];
	};
};
