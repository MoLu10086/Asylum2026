// File: fn_s_onComboChange.sqf
// Author: Mr. Slick

params [
	["_mode", -1],
	["_control", controlNull],
	["_selectedIndex", -1]
];

if (_mode isEqualTo -1) exitWith {};

switch (_mode) do {

	// Hex icon
	case 0: {
		[2] spawn life_fnc_coloredHexesMenu;
	};

	// Colored Hexes
	case 1: {
		[1] spawn life_fnc_coloredHexesMenu;
	};

	// Spray image
	case 2: {
		[1] spawn life_fnc_sprayPaintMenu;
	};

	// Title color
	case 3: {
		[1] spawn life_fnc_titleColorMenu;
	};
};
