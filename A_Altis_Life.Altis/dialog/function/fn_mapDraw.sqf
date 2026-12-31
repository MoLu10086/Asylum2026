// File: fn_mapDraw.sqf
// Author: Mr. Slick
// Desc: Draws group icons on map instead of markers on domination

params [
	["_mapCtrl", controlNull, [controlNull]]
];

private _getIconColor = {
	params ["_unit"];
	if (_unit isEqualTo player) exitWith {[0, 0.709, 0.8, 1]};
	if !(isNull objectParent _unit) exitWith {[0, 0.709, 0.8, 1]};
	if (side _unit isEqualTo civilian) exitWith {[0, 0.709, 0.8, 1]};
	if (side _unit isEqualTo west) exitWith {[0.121, 0.227, 0.576, 1]};
	if (side _unit isEqualTo independent) exitWith {[0, 0.901, 0.25, 1]};
};

private _getIconPicture = {
	params ["_unit"];
	if (isNull objectParent _unit) exitWith {getText (configFile >> 'CfgVehicles' >> "B_soldier_exp_F" >> 'icon')};
	if !(isNull objectParent _unit) exitWith {getText (configFile >> "CfgVehicles" >> (typeOf (objectParent _unit)) >> "icon")};
};

private _getIconText = {
	params ["_unit"];
	if ((_unit isEqualTo player) && (isNull objectParent _unit)) exitWith {"YOU"};
	if ((_unit isEqualTo player) && !(isNull objectParent _unit)) exitWith {format ["YOU - (%1)", count (crew (objectParent _unit))]};
	if (isNull objectParent _unit) exitWith {format ["%1", (_unit getVariable ["ga_name", name _unit])]};
	if !(isNull objectParent _unit) exitWith {format ["%1 - (%2)", (_unit getVariable ["ga_name", name _unit]), count (crew (objectParent _unit))]};
};

private _vehicleDrawnCache = [];

{
	private _playerObj = _x;
	private _color = [_playerObj] call _getIconColor;
	private _text = [_playerObj] call _getIconText;
	private _icon = [_playerObj] call _getIconPicture;
	private _visualPos = getPosATLVisual _playerObj;
	private _visualDir = getDirVisual _playerObj;

	// map drawIcon [texture, color, position, width, height, angle, text, shadow, textSize, font, align]
	if (!(isNull objectParent _playerObj) && !((objectParent _playerObj) in _vehicleDrawnCache)) then {
		_mapCtrl drawIcon [_icon, _color, _visualPos, 28, 28, _visualDir, _text, 2, 0.055, "RobotoCondensed"];
		_vehicleDrawnCache pushBack (objectParent _playerObj);
	} else {
		if (isNull objectParent _playerObj) then {
			_mapCtrl drawIcon [_icon, _color, _visualPos, 28, 28, _visualDir, _text, 2, 0.055, "RobotoCondensed"];
		};
	};

} forEach ((units group player) select {!isNull _x && alive _x && (_x distance2D (getMarkerPos "respawn_west") >= 1000) && !(_x getVariable ["ga_blinded", false]) && !(_x getVariable ["ga_restrained", false])});
