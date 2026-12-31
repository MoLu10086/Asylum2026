// File: fn_isMarkerNull.sqf
// Author: Mr. Slick
// Description: Checks if a marker is null or not || don't forget locality issues! (depending on where this is called)

params [
    ["_markerName", "", [""]] // Marker name is var name (str) NOT marker text
];

((allMapMarkers findIf {_x isEqualTo _markerName}) isEqualTo -1)
