// File: fn_setTexture.sqf

params [
	["_object", objNull, [objNull]],
	["_index", 0, [0]],
	["_texture", "", [""]],
	["_rvmat", "", [""]]
];

if (isNull _object) exitWith {};

if (!(_rvmat isEqualTo "")) then {
	_object setObjectMaterial [_index, _rvmat];
};

if (!(_texture isEqualTo "")) then {
	_object setObjectTexture [_index, _texture];
};