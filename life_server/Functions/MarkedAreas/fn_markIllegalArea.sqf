
/*
    File: fn_markIllegalArea.sqf
    Author: Pizza Man

    Description: Mark an illegal area as recently searched by the police.
*/

// ..
if !(params [["_marker", ""]]) exitWith {};

// ..
private _MARKED_TIMER_MIN = 20;

// Find the marker in the marked illegal areas
private _marker_index = (SRV_marked_illegal_areas findIf {_marker isEqualTo (_x select 0)});
private _marker_data = if (_marker_index isEqualTo -1) then [{[]}, {SRV_marked_illegal_areas select _marker_index}];

// Check if the marker is already marked
if (_marker_data isEqualTo []) then
{

	// Update the SRV_marked_illegal_areas array with the new marker.
	SRV_marked_illegal_areas pushBack [_marker, serverTime + (_MARKED_TIMER_MIN * 60)];

}
else
{

	// Update the timer for the marker.
	_marker_data set [1, serverTime + (_MARKED_TIMER_MIN * 60)];
	SRV_marked_illegal_areas set [_marker_index, _marker_data];

};

// Public variable for the client to update the map.
publicVariable "SRV_marked_illegal_areas";
