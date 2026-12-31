// File: fn_sideString.sqf

params [
	["_side", playerSide, [sideUnknown]]
];

private _sideString = switch (_side) do {
	case west: {"cop"};
	case civilian: {"civ"};
	case independent: {"med"};
	default {""};
};

_sideString;
