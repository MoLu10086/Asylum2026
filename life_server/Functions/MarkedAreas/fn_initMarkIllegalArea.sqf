
/*
    File: fn_initMarkIllegalArea.sqf
    Author: Pizza Man

    Description: Initialize the global variable and update the list based on server time.
*/

// Globals
SRV_marked_illegal_areas = []; // [marker, time]
publicVariable "SRV_marked_illegal_areas";

while {true} do
{

	{

		// ...
		_x params ["_marker", "_end_time"];

		// Check if the marker is still valid
		if !((markerType _marker) isEqualTo "") then
		{

			// Check if the marker exceeded its lifetime
			if (_end_time <= serverTime) then
			{

				// Unmark the area
				[_marker] call TON_fnc_unmarkIllegalArea;

			};

		};

	} forEach SRV_marked_illegal_areas;

	// ...
	uiSleep 1;

};
