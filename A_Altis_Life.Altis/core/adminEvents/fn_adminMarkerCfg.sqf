// File: fn_adminMarkerCfg.sqf
// Author: Fitz
// Description: Shared marker color and icon lists for the admin circle and admin spawn points, plus the dropdown picker both use.
// Classes come from CfgMarkerColors and CfgMarkers: https://community.bistudio.com/wiki/Arma_3:_CfgMarkerColors and https://community.bistudio.com/wiki/Arma_3:_CfgMarkers

params [
	["_mode", "", [""]]
];

private _colors = [
	["Red", "ColorRed"],
	["Green", "ColorGreen"],
	["Blue", "ColorBlue"],
	["Yellow", "ColorYellow"],
	["Orange", "ColorOrange"],
	["Pink", "ColorPink"],
	["White", "ColorWhite"],
	["Black", "ColorBlack"],
	["Grey", "ColorGrey"],
	["Brown", "ColorBrown"],
	["Khaki", "ColorKhaki"]
];

private _types = [
	["Dot", "Contact_dot1"],
	["Objective", "hd_objective"],
	["Warning", "hd_warning"],
	["Destroy", "hd_destroy"],
	["Flag", "hd_flag"],
	["Pickup", "hd_pickup"],
	["Start", "hd_start"],
	["End", "hd_end"],
	["Military Objective", "mil_objective"],
	["Military Warning", "mil_warning"],
	["Military Dot", "mil_dot"]
];

// Dropdown picker, returns the class name or "" if nothing was picked
private _pick = {
	params ["_list", "_label"];

	[format ["<t align='center'>Choose a %1.</t>", _label], _label, _list, "Submit"] call life_fnc_selectMenu;

	private _picked = life_input_response;
	life_input_response = "";

	_picked
};

private _return = switch (_mode) do {
	case ("colors"): {_colors};
	case ("types"): {_types};
	case ("pickColor"): {[_colors, "Marker Color"] call _pick};
	case ("pickType"): {[_types, "Marker Icon"] call _pick};
	default {[]};
};

_return
