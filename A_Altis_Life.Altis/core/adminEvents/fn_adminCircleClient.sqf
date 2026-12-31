// File: fn_adminCircleClient.sqf
// Author: Fitz / ObiWoki
// Description: Initiates admin event circle

params [
	["_mode",0,[0,""]]
];

// Draws the circle markers locally off life_adminCircle, fired from the public variable handler in fn_setupEVH.
if (_mode isEqualTo "sync") exitWith {

private _markers = ["event_marker", "event_marker1", "admin_tracker_target", "admin_tracker_circle"];

// Runs during init too, before the server's public variable has necessarily landed
if (isNil "life_adminCircle") exitWith {{deleteMarkerLocal _x} forEach _markers;};

life_adminCircle params [
	["_active", false, [false]],
	["_spawnActive", false, [false]],
	["_spawnPos", [0,0,0], [[]]],
	["_tracked", objNull, [objNull]],
	["_circleName", "", [""]],
	["_circleSize", 0, [0]],
	["_markerColor", "ColorRed", [""]],
	["_markerType", "Contact_dot1", [""]]
];

if !(_active) exitWith {{deleteMarkerLocal _x} forEach _markers;};

// Fixed spawn location the admin nominated when starting the circle
if (_spawnActive) then {
	private _spawnIcon = createMarkerLocal ["event_marker", _spawnPos];
	_spawnIcon setMarkerShapeLocal "ICON";
	_spawnIcon setMarkerTypeLocal _markerType;
	_spawnIcon setMarkerSizeLocal [1.1, 1.1];
	_spawnIcon setMarkerColorLocal _markerColor;
	_spawnIcon setMarkerTextLocal "Admin Event Spawn";

	private _spawnArea = createMarkerLocal ["event_marker1", _spawnPos];
	_spawnArea setMarkerShapeLocal "ELLIPSE";
	_spawnArea setMarkerBrushLocal "Solid";
	_spawnArea setMarkerSizeLocal [150, 150];
	_spawnArea setMarkerColorLocal _markerColor;
	_spawnArea setMarkerAlphaLocal 0.8;
};

if (isNull _tracked) exitWith {};

private _targetMarker = createMarkerLocal ["admin_tracker_target", getPosATL _tracked];
_targetMarker setMarkerShapeLocal "ICON";
_targetMarker setMarkerTypeLocal _markerType;
_targetMarker setMarkerSizeLocal [1.1, 1.1];
_targetMarker setMarkerColorLocal _markerColor;
_targetMarker setMarkerTextLocal _circleName;

private _circleMarker = createMarkerLocal ["admin_tracker_circle", getPosATL _tracked];
_circleMarker setMarkerShapeLocal "ELLIPSE";
_circleMarker setMarkerBrushLocal "Solid";
_circleMarker setMarkerSizeLocal [_circleSize, _circleSize];
_circleMarker setMarkerColorLocal _markerColor;
_circleMarker setMarkerAlphaLocal 0.8;

// Follow the admin running the event until the circle is switched off
while {(life_adminCircle param [0, false]) && {!(isNull _tracked)}} do {
	private _updatedPosition = getPosATL _tracked;
	_targetMarker setMarkerPosLocal _updatedPosition;
	_circleMarker setMarkerPosLocal _updatedPosition;
	uiSleep 10;
};

{deleteMarkerLocal _x} forEach _markers;

};

switch (_mode) do {
case 1: {
if (((call life_adminLevel) < 3) && ((call life_eventCoordinatorLevel) < 1)) exitWith {["Insufficient permissions", "basic"] spawn life_fnc_handleMessage;};

private _action = [
	"Are you sure you want to add a circle to yourself?",
	"Event Circle Add",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if (_action) then {

	["<t align='center'>Enter the circle name.</t>", "Admin Circle Name", "Submit"] call life_fnc_inputMenu;
	if (life_input_response isEqualTo "") exitWith {["You failed to enter a name.",""] spawn life_fnc_handleMessage;};
	private _circleName = life_input_response;
	life_input_response = "";

	["<t align='center'>Enter the circle size.</t>", "Admin Circle Size", "Submit"] call life_fnc_inputMenu;
	if (life_input_response isEqualTo "") exitWith {["You failed to enter a size.",""] spawn life_fnc_handleMessage;};
	private _circleSize = parseNumber life_input_response;
	if (_circleSize <= 5 || _circleSize > 1500) exitWith {["Your circle needs to be between 5 and 1500M in size",""] spawn life_fnc_handleMessage;};
	life_input_response = "";

	private _markerColor = ["pickColor"] call life_fnc_adminMarkerCfg;
	if (_markerColor isEqualTo "") exitWith {["You didn't pick a marker color.", "basic"] spawn life_fnc_handleMessage;};

	private _markerType = ["pickType"] call life_fnc_adminMarkerCfg;
	if (_markerType isEqualTo "") exitWith {["You didn't pick a marker icon.", "basic"] spawn life_fnc_handleMessage;};

	private _action1 = [
		"Do you want to allow civilians to be able to spawn at YOUR location?",
		"Event Circle Add",
		"Yes",
		"No"
	] call BIS_fnc_guiMessage;

	if (_action1) then {
	private _spawnPos = getpos player;
	life_adminCircle set [2, _spawnPos];
	life_adminCircle set [1, true];
	publicVariable "life_adminCircle";
	};

	if ((life_adminCircle  select 0)) exitWith {["There is already an admin circle active.", "basic"] spawn life_fnc_handleMessage;};
	[["turnOn",player ,_circleName,_circleSize,_markerColor,_markerType], "TON_fnc_adminCircle", 2] spawn life_fnc_MP;
};
};

case 2: {

private _action = [
"Are you sure you want to turn off the circle?",
"Event Circle Remove",
"Yes",
"No"
] call BIS_fnc_guiMessage;

if (_action) then {
[["turnOff"], "TON_fnc_adminCircle", 2] spawn life_fnc_MP;
};

};

};
