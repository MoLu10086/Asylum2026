
/*
    File: fn_deleteProgressBar.sqf
    Author: Pizza Man

    Description: Delete a created progress bar from the progress bar stack.
*/

// ..
disableSerialization;

// Function parameters
params [["_control_group", controlNull]];
if (isNull _control_group) exitWith {};

// Check if the function can suspend for the animations
if (!canSuspend) exitWith {_this spawn life_fnc_deleteProgressBar};

// Check if the display already exists
private _asy_display = uiNamespace getVariable ["life_progress", displayNull];

// Error check
if (isNull _asy_display) exitWith {};

// Find the control group within list
private _control_groups = (allControls _asy_display) select {(ctrlClassName _x) isEqualTo "Life_RscControlsGroup"};

// Check if progress bar array is empty
if ((count _control_groups) isEqualTo 0) exitWith {};

// Constants
private _PROGRESS_BAR_HEIGHT = 0.0600;
private _CONTROL_GROUP_MARGIN = 0.0100;

// ..
private _index = _control_groups find _control_group;
private _control_groups_count = count _control_groups;

// Delete the control group
ctrlDelete _control_group;

// Check if the control group is the last one
if ((count allControls _asy_display) isEqualTo 0) exitWith
{

	// Close
	90 cutRsc ["Default", "PLAIN"];

};

// ..
private _animation_duration = 0.25;

// Wait until any other animations are finished
{waitUntil {uiSleep _animation_duration; ctrlCommitted _x}} forEach _control_groups;

for "_i" from _index to (_control_groups_count - 1) do
{

	// Get the control group
	private _ith_control_group = _control_groups select _i;

	// Get the control group position-y
	private _ith_control_group_position_y = (ctrlPosition _ith_control_group) select 1;

	// Move the control group up
	_ith_control_group ctrlSetPositionY (_ith_control_group_position_y - (_PROGRESS_BAR_HEIGHT + _CONTROL_GROUP_MARGIN));
	_ith_control_group ctrlCommit _animation_duration;

};
