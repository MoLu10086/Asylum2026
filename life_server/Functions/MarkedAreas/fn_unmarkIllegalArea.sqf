
/*
    File: fn_unmarkIllegalArea.sqf
    Author: Pizza Man

    Description: Unmark an illegal area as recently searched by the police.
*/

// ..
if !(params [["_marker", ""]]) exitWith {};

// Find the marker in the marked illegal areas
private _marker_index = (SRV_marked_illegal_areas findIf {_marker isEqualTo (_x select 0)});
private _marker_data = if (_marker_index isEqualTo -1) then [{[]}, {SRV_marked_illegal_areas select _marker_index}];

// Check if the marker is already unmarked
if (_marker_data isEqualTo []) exitWith {};

// Unmark the area
SRV_marked_illegal_areas deleteAt _marker_index;

// Public variable for the client to update the map.
publicVariable "SRV_marked_illegal_areas";
