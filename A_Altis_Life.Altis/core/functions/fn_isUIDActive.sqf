// File: fn_isUIDActive.sqf
// Author: Tonic
// Description: Sees if the UID passed to it is in the server.
// Returns: True if there was a match, false if not in server.


params [
	["_uid","",[""]]
];

if (_uid isEqualTo "") exitWith {false};

!(playableUnits findIf {(getPlayerUID _x) isEqualTo _uid} isEqualTo -1);
