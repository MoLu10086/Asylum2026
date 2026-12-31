// File: fn_setGroupRestrainMarker.sqf
// Author: Solarmender
// Description: Creates a marker for group members when a member is restrained by cops or blindfolded

// Mode specifies why the player is disappearing. true means blindfolded. false means restrained by cop.
params [
	["_mode", false, [false]],
	["_restrained", objNull, [objNull]]
];

if (isNull _restrained) exitWith {};
if ((_restrained getVariable ["ga_restrained", false]) && !(_restrained getVariable ["ga_civRestrained", false]) && _mode) exitWith {};

private _uid = getPlayerUID _restrained;
private _name = name _restrained;
private _pos = getPos _restrained;

deleteMarkerLocal format ["restrained_dot_group_%1", _uid];

private _marker = createMarkerLocal [format ["restrained_dot_group_%1", _uid], _pos];
_marker setMarkerShapeLocal "ICON";
_marker setMarkerTypeLocal "mil_dot";
_marker setMarkerColorLocal "ColorOrange";
_marker setMarkerTextLocal format ["Last Known Location of %1", _name];

private _group = group player;
private _endTime = time + (5 * 60);

waitUntil {
    uiSleep 5; (time > _endTime) || (isNull _restrained) || !(_group isEqualTo group player) || (_mode && !(_restrained getVariable ["ga_blinded", false])) || (!_mode && !(_restrained getVariable ["ga_restrained", false]));
};

deleteMarkerLocal format ["restrained_dot_group_%1", _uid];
