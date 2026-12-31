// File: fn_wantedFetch.sqf
// Author: Tonic"
// Description: Displays wanted list information sent from the server.

if (remoteExecutedOwner isEqualTo 0) exitWith {};

private _wantedUids = keys life_wanted_list;
private _activeUids = _wantedUids select {[_x] call life_fnc_isUIDActive};

private _list = _activeUids apply {
	life_wanted_list getOrDefault [_x, []]
};

if !(remoteExecutedOwner isEqualTo 0) then {
	[_list] remoteExec ["life_fnc_wantedList", remoteExecutedOwner];
};
