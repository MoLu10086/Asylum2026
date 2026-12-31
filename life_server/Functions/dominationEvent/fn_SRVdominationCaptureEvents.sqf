// file: fn_dominationCaptureEvents.sqf
// Author: Fitz
// Description: Handles the domination random events

params [
	["_eventType", "", [""]],
	["_eventPos", [], [[]]],
	"_extra"
];

if !(SRV_dominationEvent select 0) exitWith {};

switch (_eventType) do {
	case ("hotzoneEvent"):{
		_extra params [
			["_randomCapturePoint", objNull, [objNull]]
		];

		// Init
		private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _randomCapturePoint, "Capture Point"];
		_randomCapturePoint setVariable ["ga_domination_eventActive", true, true];

		private _flagPos = getPos _randomCapturePoint;
		_flagPos set [1, (_flagPos select 1) + 150];

		createMarker ["domination_hotzoneMarker", _flagPos];
		"domination_hotzoneMarker" setMarkerColor "colorRed";
		"domination_hotzoneMarker" setMarkerType "mil_dot";
		"domination_hotzoneMarker" setMarkerText "Hotzone";

		createMarker ["domination_hotzone", getPos _randomCapturePoint];
		"domination_hotzone" setMarkerSize [150, 150];
		"domination_hotzone" setMarkerBrush "Border";
		"domination_hotzone" setMarkerColor "colorRed";
		"domination_hotzone" setMarkerShape "ELLIPSE";

		// Doubles capture points & $1500 extra blood money per kill in hotzone
		_randomCapturePoint setVariable ["ga_domination_doubleRewards", true, true];

		[] spawn {
			waitUntil {uiSleep 25; !(SRV_dominationEvent select 0)};
			{ deleteMarker _randomCapturePoint } forEach ["domination_hotzoneMarker", "domination_hotzone"];
		};

		// Clean up after 7 minutes
		waitUntil {uiSleep 1; ((_randomCapturePoint getVariable ["ga_domination_ticksLeft", 0]) <= 0)};

			_randomCapturePoint setVariable ["ga_domination_doubleRewards", false, true];
			[format ["%1 is no longer a hotzone.", _defaultFlagName], "domination"] remoteExec ["life_fnc_handleMessage", allPlayers select {(side _x == civilian) && (getPlayerUID _x in SRV_dominationPlayers)}];

		{ deleteMarker _x } forEach ["domination_hotzoneMarker", "domination_hotzone"];
	};
	case ("hardpointEvent"):{

		_extra params [
			["_randomCapturePoint", objNull, [objNull]]
		];

		private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _randomCapturePoint, "Capture Point"];
		_randomCapturePoint setVariable ["ga_domination_eventActive", true, true];

		private _flagPos = getPos _randomCapturePoint;
		_flagPos set [1, (_flagPos select 1) + 100];

		createMarker ["domination_hardpointMarker", _flagPos];
		"domination_hardpointMarker" setMarkerColor "colorRed";
		"domination_hardpointMarker" setMarkerType "mil_dot";
		"domination_hardpointMarker" setMarkerAlpha 1;
		"domination_hardpointMarker" setMarkerText "Hardpoint";

		createMarker ["domination_hardpoint", getPosATL _randomCapturePoint];
		"domination_hardpoint" setMarkerSize [100, 100];
		"domination_hardpoint" setMarkerBrush "Border";
		"domination_hardpoint" setMarkerColor "colorRed";
		"domination_hardpoint" setMarkerShape "ELLIPSE";
		"domination_hardpoint" setMarkerAlpha 1;

		// Is hardpoint active, current owning gang id, current owning gang name, current owning gang count in hardpoint
		_randomCapturePoint setVariable ["ga_domination_hardpoint", [true, -1, "Unknown", 0], true];

		["hardpoint", [_randomCapturePoint]] remoteExec ["life_fnc_dominationMission", -2];

		private _startTime = serverTime;

		uiSleep 10;

		while {(_randomCapturePoint getVariable ["ga_domination_ticksLeft", 0] > 0) && (SRV_dominationEvent select 0)} do {
			(_randomCapturePoint getVariable ["ga_domination_hardpoint", [false, -1, "Unknown", 0]]) params [
				["_isHardpointActive", false, [false]],
				["_currentGangID", -1, [0]],
				["_currentGangName", "Unknown", [""]],
				["_currentGangCount", 0, [0]]
			];

			// if ((_randomCapturePoint getVariable ["ga_domination_ticksLeft", 300]) <= 0) exitWith {};
			if (count (allPlayers select {_x inArea "domination_hardpoint" && side _x == civilian}) <= 0) then {
				_randomCapturePoint setVariable ["ga_domination_hardpoint", [true, -1, "Unknown", 0], true];
			};

			if (_currentGangID != -1) then {
				private _markerText = format ["Hardpoint - Controlled by: %1", _currentGangName];
				if ((markerText "domination_hardpointMarker") isNotEqualTo _markerText) then {
					_randomCapturePoint setvariable ["ga_domEvent_data", [_currentGangID, _currentGangName], true];

					"domination_hardpointMarker" setMarkerText _markerText;
				};
			} else {
				private _markerText = format ["Hardpoint - Uncontrolled"];
				if ((markerText "domination_hardpointMarker") isNotEqualTo _markerText) then {
					_randomCapturePoint setvariable ["ga_domEvent_data", [-1, "Unknown"], true];
					"domination_hardpointMarker" setMarkerText _markerText;
				}
			};
			uiSleep 5;
		};

		_randomCapturePoint setVariable ["ga_domination_hardpoint", [false, -1, "Unknown", 0], true];
		[format ["%1 is no longer a hardpoint!", _defaultFlagName], "domination"] remoteExec ["life_fnc_handleMessage", allPlayers select {(side _x == civilian) && (getPlayerUID _x in SRV_dominationPlayers)}];
		{ deleteMarker _x } forEach ["domination_hardpointMarker", "domination_hardpoint"];
	};
	case ("defuseBombEvent"):{
		_extra params [
			["_randomCapturePoint", objNull, [objNull]]
		];

		private _capturePointPos = [(getPos _randomCapturePoint), 1, 15, 1, 0, 0, 0, [], (getPos _randomCapturePoint)] call BIS_fnc_findSafePos;
		private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _randomCapturePoint, "Capture Point"];
		_randomCapturePoint setVariable ["ga_domination_eventActive", true, true];

		private _flagPos = getPos _randomCapturePoint;
		_flagPos set [1, (_flagPos select 1) + 300];

		// Create bomb objects
		private _bombObjects = [];
		{
			_x params ["_randomCapturePointObjectStr", "_randomCapturePointRelativePosition", "_randomCapturePointDir", "_randomCapturePointVectorDirAndUp"];

			private _randomCapturePointObject = _randomCapturePointObjectStr createVehicle [0, 0, 0];
			private _position = ASLToATL (AGLToASL (_randomCapturePoint modelToWorld _randomCapturePointRelativePosition));

			_randomCapturePointObject setDir _randomCapturePointDir;
			_randomCapturePointObject setVectorDirAndUp _randomCapturePointVectorDirAndUp;
			_randomCapturePointObject setPosATL _position;
			_randomCapturePointObject allowDamage false;
			_randomCapturePointObject enableSimulationGlobal false;

			_bombObjects pushBack _randomCapturePointObject;

		} forEach [
			["Land_Bomb_Trolley_01_F",[-0.80603,-2.69971,-3.9768],646.114,[[-0.960711,0.277549,0],[0,0,1]]],
			["Land_MultiScreenComputer_01_olive_F",[-0.959961,-3.50098,-3.6908],374.237,[[0.245933,0.969287,0],[0,0,1]]],
			["Land_PortableCabinet_01_closed_olive_F",[-0.949951,-3.48877,-3.9768],554.477,[[-0.249991,-0.968248,0],[0,0,1]]]
		];

		private _bombComputer = _bombObjects param [1, objNull];

		createMarker ["dominationBombMarker", _flagPos];
		"dominationBombMarker" setMarkerColorLocal "colorRed";
		"dominationBombMarker" setMarkerTypeLocal "mil_dot";
		"dominationBombMarker" setMarkerText "Defuse Bomb";

		createMarker ["dominationBombMarkerCircle", getPos _randomCapturePoint];
		"dominationBombMarkerCircle" setMarkerShapeLocal "ELLIPSE";
		"dominationBombMarkerCircle" setMarkerSizeLocal [300, 300];
		"dominationBombMarkerCircle" setMarkerTypeLocal "mil_dot";
		"dominationBombMarkerCircle" setMarkerBrushLocal "Border";
		"dominationBombMarkerCircle" setMarkerColor "colorRed";

		private _startTime = serverTime;
		_bombComputer setVariable ["ga_dominationBombDefused", [-1, false, "", objNull], true];

		waitUntil {uiSleep 5; (!(SRV_dominationEvent select 0) || !(_startTime > serverTime - 900))};

		// If not defused in time, kaboom!
		if (!(_startTime > serverTime - 900) && !(_bombComputer getVariable ["ga_dominationBombDefused", [-1, false, "", objNull]] param [1, false])) exitWith {

			[format ["The bomb was not defused in time and will explode in 3 seconds!"], "domination"] remoteExec ["life_fnc_handleMessage", allPlayers select {(side _x == civilian) && (getPlayerUID _x in SRV_dominationPlayers)}];
			uiSleep 3;

			private _bomb = "Bo_Mk82" createVehicle [0,0,9999];
			private _asy_pos = getPosATL _bombComputer;
			_bomb setPosATL _asy_pos;
			_bomb setVelocity [100, 0, 0];
			private _nearVehicles = nearestObjects [_bomb, ["Car", "Truck", "Air", "Ship"], 10];
			{ _x setDamage 1 } forEach _nearVehicles;

			{ deleteVehicle _x } forEach _bombObjects;
			{ deleteMarker _x } forEach ["dominationBombMarker", "dominationBombMarkerCircle"];
		};

		if !(SRV_dominationEvent select 0) exitWith {
			{ deleteVehicle _x } forEach _bombObjects;
			{ deleteMarker _x } forEach ["dominationBombMarker", "dominationBombMarkerCircle"];
		};

		(_bombComputer getVariable ["ga_dominationBombDefused", [-1, false, "", objNull]]) params ["_currentGangID", "_isDefused", "_currentGangName", "_defuserObj"];

		private _defuserObjName = if (isNull _defuserObj) then {_currentGangName} else {name _defuserObj};

		if ((_currentGangID isEqualTo -1) || !(_isDefused)) exitWith {};

		[format ["%1 has successfully defused the tactical bomb at %2. %3 will now receive a bonus of 250 points to their score!", _defuserObjName, _defaultFlagName, _currentGangName], "domination"] remoteExec ["life_fnc_handleMessage", allPlayers select {(side _x == civilian) && (getPlayerUID _x in SRV_dominationPlayers)}];

		// Add points
		private _gangsData = SRV_dominationEvent select 2;

		if (_currentGangID isNotEqualTo -1) then {

			private _index = _gangsData findIf {_currentGangID isEqualTo (_x select 0)};

			if (_index == -1) then {
				_gangsData pushBack [_currentGangID, _currentGangName, 250];

			} else {
				private _storedData = _gangsData param [_gangsData findIf {_currentGangID isEqualTo (_x select 0)}];
				private _storedPoints = _storedData select 2;

				_gangsData set [_index, [_currentGangID, _currentGangName, _storedPoints + 250]];
			};
		};
		SRV_dominationEvent set [2, _gangsData];
		publicVariable "SRV_dominationEvent";

		// Clean up
		{ deleteVehicle _x } forEach _bombObjects;
		{ deleteMarker _x } forEach ["dominationBombMarker", "dominationBombMarkerCircle"];

	};
};








