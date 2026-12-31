// File: fn_s_onSliderChange.sqf
// Author: Tonic
// Description: Called when the slider is changed for any field and updates the view distance for it.

params[["_mode", -1], ["_value", -1], ["_color", []], ["_marker", ""]];
if ((_mode isEqualTo -1) || (_value isEqualTo -1)) exitWith {};
disableSerialization;

switch (_mode) do {

	case 0: {
		tawvd_foot = round(_value);
		ctrlSetText[1001, format["%1m", [round(_value)] call life_fnc_numberText]];
		[] call life_fnc_updateViewDistance;
	};

	case 1: {
		tawvd_car = round(_value);
		ctrlSetText[1003, format["%1m", [round(_value)] call life_fnc_numberText]];
		[] call life_fnc_updateViewDistance;
	};

	case 2: {
		tawvd_air = round(_value);
		ctrlSetText[1040, format["%1m", [round(_value)] call life_fnc_numberText]];
		[] call life_fnc_updateViewDistance;
	};

	/*
	// Sales
	case 3: {
		life_configuration set [3, round(_value)];
		ctrlSetText[1902, format["%1%2", round(_value),"%"]];
	};

	// land
	case 4: {
		life_configuration set [5, round(_value) * 1000];
		ctrlSetText[1912, format["$%1k/day", round(_value)]];
	};

	// Gang
	case 5: {
		life_configuration set [6, round(_value) * 1000];
		ctrlSetText[1922, format["$%1k/d/m", round(_value)]];
	};

	// Gas
	case 6: {
		life_configuration set [7, round(_value)];
		ctrlSetText[1905, format["%1%2", round(_value),"%"]];
	};
	*/

	case 7: {
		life_volume = _value;
		[] spawn{0 fadeSound life_volume};
		ctrlSetText[1007, format["[%1%2]", round(_value * 100),"%"]];
	};

	case 8: {
		missionNamespace setVariable [_marker, _value];
		[_color, _value, ("Marker_PlayerHouse" in _marker)] spawn life_fnc_updateMarkers;

		private _markerNames = ["Marker_Town","Marker_Cop","Marker_Race","Marker_Illegal","Marker_Reb","Marker_DMV","Marker_Gas","Marker_Legal","Marker_DPs","Marker_Turfs","Marker_Garage","Marker_PlayerHouse","Marker_Misc"];
		private _idx = _markerNames findIf {_marker == _x};
		if (_idx isEqualTo -1) exitWith {};

		private _markers = profileNamespace getVariable ['AsylumMarkerSettings', life_markerDefaultSettings];
		_markers set [_idx, _value];
		profileNamespace setVariable ["AsylumMarkerSettings", _markers];
	};

	case 9: {
		life_nightBrightness = _value;
		["update"] call life_fnc_brightNight;
		ctrlSetText[1042, format["[%1%2]", round(_value * 100),"%"]];
	};

};
