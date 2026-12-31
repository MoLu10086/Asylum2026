//    File: fn_updateMarkedIllegalAreas.sqf
//    Author: Pizza Man
//    Description: Update the local map markers for illegal areas based on if they were marked or not.

// Only for police!
if !(playerSide isEqualTo west) exitWith {};

// Wait until the hud is fully loaded
waitUntil {!isNull (findDisplay 46)};
// Wait until the necessary variables are defined
waitUntil {(!isNil "SRV_marked_illegal_areas") && (!isNil "SRV_governorData")};

// [name, marker, ellipse, radius, condition]
private _illegal_areas =
[
	["Weed Field",						"weed_1",				"", 						300,	{!(SRV_governorData select 3)}],
	["Weed Processing",					"process_area_weed",	"weed_pro_area", 			300,	{!(SRV_governorData select 3)}],
	["Heroin Field", 					"illegal_marker_1_0", 	"illegal_area_1_0",			300,	{true}],
	["Heroin Processing", 				"illegal_marker_1_1", 	"illegal_area_1_1",			300,	{true}],
	["Cocaine Field",					"illegal_marker_2_0",	"illegal_area_2_0",			300,	{true}],
	["Cocaine Processing",				"illegal_marker_2_1",	"illegal_area_2_1",			300,	{true}],
	["Uranium Mine",					"illegal_marker_4_0",	"illegal_area_4_0",			300,	{true}],
	["Nuclear Power Plant",				"illegal_marker_4_1",	"illegal_area_4_1",			300,	{true}],
	["Ephedra Field",					"illegal_marker_3_0",	"illegal_area_3_0",			300,	{true}],
	["Meth Lab",						"illegal_marker_3_1",	"illegal_area_3_1",			300,	{true}],
	["Kavala Drug Dealer",				"Dealer_1",				"illegal_area_4_10",		30,		{true}],
	["Athira Drug Dealer",				"Dealer_1_1",			"illegal_area_4_2",			30,		{true}],
	["Sofia Drug Dealer",				"Dealer_1_3",			"illegal_area_4_3",			30,		{true}],
	["Pyrgos Drug Dealer",				"Dealer_1_4",			"illegal_area_4_6",			30,		{true}],
	["Drug Runner Airfield 1",			"drugrunner_marker_1",	"drug_marker_1",			50,		{true}],
	["Drug Runner Airfield 2",			"drugrunner_marker_2",	"drug_marker_2",			50,		{true}],
	["Drug Runner Airfield 3",			"drugrunner_marker_3",	"drug_marker_3",			50,		{true}],
	["Drug Runner Airfield 4",			"drugrunner_marker_4",	"drug_marker_4",			50,		{true}],
	["Drug Runner Airfield 5",			"drugrunner_marker_5",	"drug_marker_5",			50,		{true}],
	["Drug Runner Airfield 6",			"drugrunner_marker_6",	"drug_marker_6",			50,		{true}],
	["Pyrgos Sea Turtles",				"turtle_label_1_1",		"turtle_1",					300,	{true}],
	["Kavala Sea Turtles",				"turtle_label_1",		"turtle_2",					300,	{true}],
	["Athira Sea Turtles",				"turtle_label_1_2",		"turtle_3",					300,	{true}],
	["Kavala Wong's Food and Liquor",	"wong_1",				"illegal_area_4_11",		30,		{true}],
	["Athira Wong's Food and Liquor",	"wong_1_1",				"illegal_area_4_4",			30,		{true}],
	["Pyrgos Wong's Food and Liquor",	"wong_2",				"illegal_area_4_9",			30,		{true}],
	["Sofia Wong's Food and Liquor",	"wong_3",				"illegal_area_4_12",		30,		{true}],
	["Spirit Distillery",				"liquor",				"spirit_distillery_area",	30,		{true}],
	["Arms Rebel Outpost",				"Rebelop_1",			"",							300,	{true}],
	["Pyrgos Rebel Outpost",			"Rebelop_2",			"",							300,	{true}],
	["Athira Rebel Outpost",			"Rebelop_3",			"",							300,	{true}],
	["Arms Zaros Rebel Outpost",		"Rebelop_8",			"",							300,	{true}],
	["Sofia Rebel Outpost",				"Rebelop_5",			"",							300,	{true}],
	["Zaros Rebel Outpost",				"Rebelop_6",			"",							300,	{true}],
	["Rebel Ship South",				"Rebelop_12",			"",							300,	{true}],
	["Rebel Ship Kavala",				"Rebelop_7",			"",							300,	{true}],
	["Kavala Chop Shop",				"chop_shop_1",			"chop_shop_area_1",			300,	{true}],
	["Athira Chop Shop",				"chop_shop_2",			"chop_shop_area",			300,	{true}],
	["Sofia Chop Shop",					"chop_shop_3",			"chop_shop_area_3",			300,	{true}],
	["Zaros Chop Shop",					"chop_shop_4",			"chop_shop_area_4",			300,	{true}],
	["Athira Black Market Production",	"factory_3",			"chop_shop_area_2",			300,	{true}],
	["Kavala Black Market Production",	"factory_4",			"chop_shop_area_4",			300,	{true}],
	["Pyrgos Black Market Production",	"factory_3_1",			"chop_shop_area_3",			300,	{true}],
	["Kavala Bomb Range",				"bomb_field_1",			"illegal_area_2_3",			300,	{true}],
	["Pyrgos Bomb Range",				"bomb_field_2",			"illegal_area_2_4",			300,	{true}]

];

{
	_x params ["_name", "_marker", "_ellipse", "_radius", "_condition"];

	// Find the marker in the marked illegal areas
	private _marker_index = (SRV_marked_illegal_areas findIf {_marker isEqualTo (_x select 0)});
	private _marker_data = if (_marker_index isEqualTo -1) then [{[]}, {SRV_marked_illegal_areas select _marker_index}];

	// Check if the condition is met
	if (call _condition) then {

		// Check if the marker is in the illegal areas
		if (_marker_data isEqualTo []) then {

			// Update the marker color
			_marker setMarkerColorLocal "ColorRed";
			// Check if the marker has an ellipse
			if !(_ellipse isEqualTo "") then {
				// Update the ellipse color
				_ellipse setMarkerColorLocal "ColorRed";
			};

			private _marked_area_marker = format ["%1_marked_area", _marker];
			// Check to remove marked area marker
			if (_marked_area_marker in allMapMarkers) then {
				// Remove the marked area marker
				deleteMarkerLocal _marked_area_marker;
			};

		} else {

			// Update the marker color
			_marker setMarkerColorLocal "ColorOrange";
			// Check if the marker has an ellipse
			if !(_ellipse isEqualTo "") then {
				// Update the ellipse color
				_ellipse setMarkerColorLocal "ColorOrange";

			};

			// Get the ellipse marker data
			private _marked_area_marker = format ["%1_marked_area", _marker];
			private _marked_area_marker_position = if !(_ellipse isEqualTo "") then [{getMarkerPos _ellipse}, {getMarkerPos _marker}];
			private _marked_area_marker_size = if !(_ellipse isEqualTo "") then [{getMarkerSize _ellipse}, {[_radius, _radius]}];

			// Create an ellipse to mark the zone
			_marked_area_marker = createMarkerLocal [_marked_area_marker, _marked_area_marker_position];

			// Update the marker
			_marked_area_marker setMarkerShapeLocal "ELLIPSE";
			_marked_area_marker setMarkerColorLocal "ColorOrange";
			_marked_area_marker setMarkerSizeLocal _marked_area_marker_size;
			_marked_area_marker setMarkerAlphaLocal 0.75;
		}
	}
} forEach _illegal_areas;