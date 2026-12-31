params [
	["_position", [], []]
];

if (_position isEqualTo []) exitWith {objNull};

private _houses = (nearestObjects [_position, ["House_F"], 10, true]) select { !(isObjectHidden _x) };
private _house = _houses param [0, objNull];

_house;