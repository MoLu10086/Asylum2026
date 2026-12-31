
/*
    File: fn_markIllegalAreasMenu.sqf
    Author: Pizza Man

    Description: An app that lets police mark fields as "all clear" since they have been recently searched.
*/

// ...
disableSerialization;

// Create display
createDialog "phone_marked_areas";
waitUntil {!isNull (findDisplay 27400)};
private _asy_display = findDisplay 27400;

// Status bar
[_asy_display] spawn life_fnc_p_updateMenu;

// Controls
private _details = _asy_display displayCtrl 2301;
private _filter_list = _asy_display displayCtrl 2302;
private _areas_list = _asy_display displayCtrl 2303;
private _button_control_group = _asy_display displayCtrl 2304;

// [name, marker, ellipse, condition]
private _illegal_areas =
[
	["Weed Field",						"weed_1",				"", 						{!(SRV_governorData select 3)}],
	["Weed Processing",					"process_area_weed",	"weed_pro_area", 			{true}],
	["Heroin Field", 					"illegal_marker_1_0", 	"illegal_area_1_0",			{true}],
	["Heroin Processing", 				"illegal_marker_1_1", 	"illegal_area_1_1",			{true}],
	["Cocaine Field",					"illegal_marker_2_0",	"illegal_area_2_0",			{true}],
	["Cocaine Processing",				"illegal_marker_2_1",	"illegal_area_2_1",			{true}],
	["Uranium Mine",					"illegal_marker_4_0",	"illegal_area_4_0",			{true}],
	["Nuclear Power Plant",				"illegal_marker_4_1",	"illegal_area_4_1",			{true}],
	["Ephedra Field",					"illegal_marker_3_0",	"illegal_area_3_0",			{true}],
	["Meth Lab",						"illegal_marker_3_1",	"illegal_area_3_1",			{true}],
	["Kavala Drug Dealer",				"Dealer_1",				"illegal_area_4_10",		{true}],
	["Athira Drug Dealer",				"Dealer_1_1",			"illegal_area_4_2",			{true}],
	["Sofia Drug Dealer",				"Dealer_1_3",			"illegal_area_4_3",			{true}],
	["Pyrgos Drug Dealer",				"Dealer_1_4",			"illegal_area_4_6",			{true}],
	["Drug Runner Airfield 1",			"drugrunner_marker_1",	"drug_marker_1",			{true}],
	["Drug Runner Airfield 2",			"drugrunner_marker_2",	"drug_marker_2",			{true}],
	["Drug Runner Airfield 3",			"drugrunner_marker_3",	"drug_marker_3",			{true}],
	["Drug Runner Airfield 4",			"drugrunner_marker_4",	"drug_marker_4",			{true}],
	["Drug Runner Airfield 5",			"drugrunner_marker_5",	"drug_marker_5",			{true}],
	["Drug Runner Airfield 6",			"drugrunner_marker_6",	"drug_marker_6",			{true}],
	["Pyrgos Sea Turtles",				"turtle_label_1_1",		"turtle_1",					{true}],
	["Kavala Sea Turtles",				"turtle_label_1",		"turtle_2",					{true}],
	["Athira Sea Turtles",				"turtle_label_1_2",		"turtle_3",					{true}],
	["Kavala Wong's Food and Liquor",	"wong_1",				"illegal_area_4_11",		{true}],
	["Athira Wong's Food and Liquor",	"wong_1_1",				"illegal_area_4_4",			{true}],
	["Pyrgos Wong's Food and Liquor",	"wong_2",				"illegal_area_4_9",			{true}],
	["Sofia Wong's Food and Liquor",	"wong_3",				"illegal_area_4_12",		{true}],
	["Spirit Distillery",				"liquor",				"spirit_distillery_area",	{true}],
	["Arms Rebel Outpost",				"Rebelop_1",			"",							{true}],
	["Pyrgos Rebel Outpost",			"Rebelop_2",			"",							{true}],
	["Athira Rebel Outpost",			"Rebelop_3",			"",							{true}],
	["Arms Zaros Rebel Outpost",		"Rebelop_8",			"",							{true}],
	["Sofia Rebel Outpost",				"Rebelop_5",			"",							{true}],
	["Zaros Rebel Outpost",				"Rebelop_6",			"",							{true}],
	["Rebel Ship South",				"Rebelop_12",			"",							{true}],
	["Rebel Ship Kavala",				"Rebelop_7",			"",							{true}],
	["Kavala Chop Shop",				"chop_shop_1",			"chop_shop_area_1",			{true}],
	["Athira Chop Shop",				"chop_shop_2",			"chop_shop_area",			{true}],
	["Sofia Chop Shop",					"chop_shop_3",			"chop_shop_area_3",			{true}],
	["Zaros Chop Shop",					"chop_shop_4",			"chop_shop_area_4",			{true}],
	["Athira Black Market Production",	"factory_3",			"chop_shop_area_2",			{true}],
	["Kavala Black Market Production",	"factory_4",			"chop_shop_area_4",			{true}],
	["Pyrgos Black Market Production",	"factory_3_1",			"chop_shop_area_3",			{true}],
	["Kavala Bomb Range",				"bomb_field_1",			"illegal_area_2_3",			{true}],
	["Pyrgos Bomb Range",				"bomb_field_2",			"illegal_area_2_4",			{true}]
];

// [idc, name, function]
private _buttons =
[
	[
		100,
		"Reset",
		{
			[((findDisplay 27400) displayCtrl 2303) lbData (lbCurSel ((findDisplay 27400) displayCtrl 2303))] remoteExec ["TON_fnc_unmarkIllegalArea", 2];
			((findDisplay 27400) displayCtrl 2303) lbSetCurSel -1;
		}
	],
	[
		200,
		"Mark",
		{
			[((findDisplay 27400) displayCtrl 2303) lbData (lbCurSel ((findDisplay 27400) displayCtrl 2303))] remoteExec ["TON_fnc_markIllegalArea", 2];
			((findDisplay 27400) displayCtrl 2303) lbSetCurSel -1;
		}
	]
];

// ...
private _button_count = count _buttons;
(ctrlPosition _button_control_group) params ["_", "_", "_control_group_w", "_control_group_h"];
private _button_width = _control_group_w / _button_count;

{

	// ..
	_x params ["_idc", "_name", "_function"];

	// Create the button
	private _button = _asy_display ctrlCreate ["Life_RscButtonMenu", _idc, _button_control_group];

	// ...
	_button ctrlSetPosition [_forEachIndex * _button_width, 0, _button_width, _control_group_h];
	_button ctrlSetStructuredText (parseText format ["<t size='0.90' valign='middle' align='center'>%1</t>", _name]);
	_button ctrlCommit 0;

	// Event handler
	_button ctrlAddEventHandler ["ButtonClick", _function];

	// Disable the button by default
	_button ctrlEnable false;

} forEach _buttons;

// Reset controls
_details ctrlSetStructuredText (parseText "<t size='0.90' valign='middle' align='center'>Select an illegal location</t>");
lbClear _filter_list;
lbClear _areas_list;

{

	// Init
	_x params ["_name", "_marker", "_ellipse", "_condition"];

	// Skip if condition is not met
	if (call _condition) then
	{

		// Populate list
		private _index = _areas_list lbAdd format["%1", _name];
		_areas_list lbSetValue [_index, player distance (getMarkerPos _marker)];
		_areas_list lbSetData [_index, _marker];

		// ...
		_areas_list lbSetColor [_index, [1, 1, 1, 1]];
		_areas_list lbSetColorRight [_index, [1, 1, 1, 1]];
		_areas_list lbSetPictureRightColor [_index, [1, 1, 1, 1]];

	};

} forEach _illegal_areas;

// ...
private _filter_list_items = [["Alphabetically", "TEXT"], ["Distance", "VALUE"]];

{

	// Init
	_x params [["_title", ""], ["_type", ""]];

	// Populate filter list
	private _index = _filter_list lbAdd _title;
	_filter_list lbSetData [_index, _type];

} forEach _filter_list_items;

// Event handler
_filter_list ctrlAddEventHandler ["LBSelChanged", {

	// ...
	disableSerialization;

	// Check if error occured with arguments and exit
	if !(params["_control", "_index"]) exitWith {};

	// Find the display
	private _asy_display = ctrlParent _control;
	if (isNull _asy_display) exitWith {};

	// Controls
	private _areas_list = _asy_display displayCtrl 2303;

	// Get the selected item data
	private _type = _control lbData _index;

	// Sort the list by the selected type
	_areas_list lbSortBy [_type];

	// Reset the selection
	_areas_list lbSetCurSel -1;

	// Save the filter selection
	profileNamespace setVariable ["ga_phone_marked_areas_filter_index", _index];

}];

// Event handler
_areas_list ctrlAddEventHandler ["LBSelChanged", {

	// ...
	disableSerialization;

	// Check if error occured with arguments and exit
	if !(params["_control", "_index"]) exitWith {};

	// Find the display
	private _asy_display = ctrlParent _control;
	if (isNull _asy_display) exitWith {};

	// Controls
	private _details = _asy_display displayCtrl 2301;
	private _button_control_group = _asy_display displayCtrl 2304;
	private _reset_button = _button_control_group controlsGroupCtrl 100;
	private _mark_button = _button_control_group controlsGroupCtrl 200;

	// Check if the index is valid
	if (_index isEqualTo -1) exitWith
	{

		// Disable both buttons
		_reset_button ctrlEnable false;
		_mark_button ctrlEnable false;

	};

	// Get the selected item data
	private _text = _control lbText _index;
	private _marker = _control lbData _index;

	// Update the details text
	_details ctrlSetStructuredText (parseText format["<t size='0.90' valign='middle' align='center'>%1</t>", _text]);

	// Find the marker in the marked illegal areas
	private _marker_index = (SRV_marked_illegal_areas findIf {_marker isEqualTo (_x select 0)});

	// Check if the area has been marked
	if (_marker_index isEqualTo -1) then
	{

		// Disable the reset button
		_reset_button ctrlEnable false;

	}
	else
	{

		// Enable the reset button
		_reset_button ctrlEnable true;

	};

	// Enable the mark button
	_mark_button ctrlEnable true;

}];

// Get the users previously selected filter
private _filter_index = profileNamespace getVariable ["ga_phone_marked_areas_filter_index", 0];

// Data integrity check
if !(_filter_index isEqualType 0) then {_filter_index = 0};
if ((_filter_index >= (count _filter_list_items)) || (_filter_index < 0)) then {_filter_index = 0};

// Set default selection
_filter_list lbSetCurSel _filter_index;

// ...
_areas_list spawn
{

	// Loop until the display is closed
	while {!isNull _this} do
	{

		// Iterate through the list
		for "_index" from 0 to ((lbSize _this) - 1) do
		{

			// Get the index data
			private _marker = _this lbData _index;

			// Find the marker in the marked illegal areas
			private _marker_index = (SRV_marked_illegal_areas findIf {_marker isEqualTo (_x select 0)});
			private _marker_data = if (_marker_index isEqualTo -1) then [{[]}, {SRV_marked_illegal_areas select _marker_index}];

			// Check if the area has been marked
			if !(_marker_data isEqualTo []) then
			{

				// Calculate the time left
				private _time_left = (_marker_data select 1) - serverTime;
				if (_time_left <= 0) then {_time_left = 0};
				private _minutes = floor (_time_left / 60);
				private _seconds = floor (_time_left - (_minutes * 60));


				// Convert time to strings
				private _minutes_string = [_minutes, 2] call life_fnc_formatNumber;
				private _seconds_string = [_seconds, 2] call life_fnc_formatNumber;

				// Add the cooldown icon
				_this lbSetPictureRightColor [_index, [1, 1, 1, 1]];
				_this lbSetPictureRightColorSelected [_index, [1, 1, 1, 1]];
				_this lbSetPictureRight [_index, "icons\stopwatch.paa"];
				_this lbSetTextRight [_index, format ["[%1:%2]", _minutes_string, _seconds_string]];

			}
			else
			{

				// Remove the cooldown icon
				_this lbSetPictureRightColor [_index, [1, 1, 1, 0]]; // Can't remove the icon, so make it invisible (BUG)
				_this lbSetPictureRightColorSelected [_index, [1, 1, 1, 0]]; // ..
				_this lbSetPictureRight [_index, ""]; // DOES NOT WORK
				_this lbSetTextRight [_index, ""];

			};

		}

	};

};
