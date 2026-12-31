// File: fn_vehicleDelete.sqf
// Author: Tonic
// Description: Sets alive=0 rather than deleting, since the DB user has no delete access, so the vehicle never shows again.

params [
	["_plateID", -1, [0]],
	["_vehiclePID", "", [""]],
	["_isGangGarage", false, [false]]
];

if (_plateID isEqualTo -1 || _vehiclePID isEqualTo "") exitWith {};

// insured='0' rides along: this leaves the row in place rather than removing it, so a still-set cover
// flag on a "deleted" vehicle would let TON_fnc_clean1up bring it back alive if it were destroyed afterwards.
if (_isGangGarage) then {
	private _query = format ["UPDATE vehicles SET alive='0', insured='0' WHERE gangid='%1' AND plate='%2'", _vehiclePID, _plateID];
	[_query, 1] call RDB_fnc_asyncCall;
} else {
	private _query = format ["UPDATE vehicles SET alive='0', insured='0' WHERE pid='%1' AND plate='%2'", _vehiclePID, _plateID];
	[_query, 1] call RDB_fnc_asyncCall;
};
