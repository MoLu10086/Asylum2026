// File: fn_colorVehicle.sqf
// Author: Tonic

params [
	["_object", objNull, [objNull]],
	["_skinID", -1, [0]]
];

if (isNull _object || _skinID isEqualTo -1) exitWith {};

if (local _object) then {
	_object setVariable ["ga_vehicleColor", _skinID, true];
};

private _classname = (typeOf _object);


waitUntil {!isNil {_object getVariable "ga_vehicleColor"}};

private ["_texture1", "_texture2", "_texture3", "_texture4", "_rvmat"];
private _textureRow = ["specific", _classname, _skinID] call life_fnc_vehicleTextures;

// TODO
if (_textureRow isEqualTo []) exitWith {diag_log "Skin texturing error occured!"};

private _textureArray = _textureRow select 11;
private _rvmatArray = _textureRow select 12;

private _maxIndex = ((count _textureArray) max (count _rvmatArray));

for "_index" from 0 to (_maxIndex - 1) do {
	private _texture = "";
	private _rvmat = "";

	if (_index < count _textureArray) then { _texture = _textureArray select _index; };
	if (_index < count _rvmatArray) then { _rvmat = _rvmatArray select _index; };

	// Call the setTexture function for each iteration until finished
	[_object, _index, _texture, _rvmat] call life_fnc_setTexture;
};


if (_classname == "I_APC_Wheeled_03_cannon_F") then {
	_object setObjectTexture [4, "#(argb,8,8,3)color(0,0,0,1)"];
};