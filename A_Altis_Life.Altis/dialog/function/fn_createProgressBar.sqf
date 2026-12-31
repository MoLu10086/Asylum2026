
/*
    File: fn_createProgressBar.sqf
    Author: Pizza Man

    Description: Create a progress bar and add it to the progress bar stack.
*/

// ..
disableSerialization;

// Check if the display already exists
private _asy_display = uiNamespace getVariable ["life_progress", displayNull];

// ..
if (isNull _asy_display) then
{

	// Create the display
	90 cutRsc ["life_progress", "PLAIN"];
	_asy_display = uiNamespace getVariable ["life_progress", displayNull];
	{ctrlDelete _x} forEach (allControls _asy_display);

};

// Error check
if (isNull _asy_display) exitWith {};

// Constants
private _PROGRESS_BAR_START_POSITION_X = safezoneX + (0.35 * safeZoneW);
private _PROGRESS_BAR_START_POSITION_Y = safezoneY + (0.05 * safeZoneH);
private _PROGRESS_BAR_WIDTH = safeZoneW * 0.3;
private _PROGRESS_BAR_HEIGHT = 0.0600;
private _PROGRESS_BAR_MARGIN = 0.0075;
private _CONTROL_GROUP_MARGIN = 0.0100;

// Create the control group to hold progress bar, background, and text
private _controls_group = _asy_display ctrlCreate ["Life_RscControlsGroup", -1];

// Set the position and size of the control group
_controls_group ctrlSetPosition [_PROGRESS_BAR_START_POSITION_X, _PROGRESS_BAR_START_POSITION_Y, _PROGRESS_BAR_WIDTH, _PROGRESS_BAR_HEIGHT];
_controls_group ctrlCommit 0;

// Control group position/size
(ctrlPosition _controls_group) params ["_", "_", "_control_group_w", "_control_group_h"];

// Create background of control group
private _background = _asy_display ctrlCreate ["Life_RscText", -1, _controls_group];
_background ctrlSetPosition [0, 0, _control_group_w, _control_group_h];
_background ctrlSetBackgroundColor [0, 0, 0, 0.6];
_background ctrlCommit 0;

// Get progress bar color from profile config
private _progress_bar_color =
[
	profileNamespace getVariable ["IGUI_TEXT_RGB_R", 1],
	profileNamespace getVariable ["IGUI_TEXT_RGB_G", 1],
	profileNamespace getVariable ["IGUI_TEXT_RGB_B", 1],
	profileNamespace getVariable ["IGUI_TEXT_RGB_A", 0.5]
];

// Calculate progress bar position
private _progress_bar_position =
[
	_PROGRESS_BAR_MARGIN + 0.001,
	_PROGRESS_BAR_MARGIN + 0.001,
	_control_group_w - (2 * _PROGRESS_BAR_MARGIN) - 0.001,
	_control_group_h - (2 * _PROGRESS_BAR_MARGIN) - 0.001
];

// Create background of progress bar
private _background = _asy_display ctrlCreate ["Life_RscText", -1, _controls_group];
_background ctrlSetPosition _progress_bar_position;
_background ctrlSetBackgroundColor [1, 1, 1, 0.1];
_background ctrlCommit 0;

// Create progress bar
private _progress_bar = _asy_display ctrlCreate ["Life_RscProgress", 100, _controls_group];
_progress_bar ctrlSetTextColor [_progress_bar_color select 0, _progress_bar_color select 1, _progress_bar_color select 2, 0.8];
_progress_bar ctrlSetPosition _progress_bar_position;
_background ctrlCommit 0;

// Set progress bar progress
_progress_bar progressSetPosition 0.75;
_progress_bar ctrlCommit 0;

// Create text
private _text = _asy_display ctrlCreate ["Life_RscStructuredText", 200, _controls_group];
_text ctrlSetStructuredText (parseText "<t size='0.925'>Progress Bar Text</t>");
_text ctrlSetPosition _progress_bar_position;
_text ctrlSetBackgroundColor [0, 0, 0, 0];
_text ctrlSetTextColor [1, 1, 1, 0.8];
_text ctrlCommit 0;

// Find the control group within list
private _control_groups = (allControls (uiNamespace getVariable ["life_progress", displayNull])) select {(ctrlClassName _x) isEqualTo "Life_RscControlsGroup"};

// Move control group 'life_progress_bars' number of positions
_controls_group ctrlSetPositionY (_PROGRESS_BAR_START_POSITION_Y + (((count _control_groups) - 1) * (_PROGRESS_BAR_HEIGHT + _CONTROL_GROUP_MARGIN)));
_controls_group ctrlCommit 0;

// Return the control group
_controls_group;
