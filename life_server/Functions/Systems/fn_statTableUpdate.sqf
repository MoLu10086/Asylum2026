// File: fn_statTableUpdate.sqf
// Author: Jesse "tkcjesse" & WitZ
// Description: Builds and dispatches the stats table upsert for a client's pending increments.
// (This used to hand off to the insertStatM stored procedure; it has built the query inline for a
// long time and insertStatM is now unreferenced.)
params [
	["_object", objNull, [objNull]],
	["_hashMap", createHashMap, [createHashMap]],
	["_seq", -1, [0]]
];

private _uid = getPlayerUID _object;

// TON_fnc_checkOwner has three silent rejection paths - null object, REO of 0, and owner of 0 - none
// of which log anything. A batch dying here used to leave no trace at all.
if ([_object, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {
	format ["-STATSYNC- Batch rejected (checkOwner) for %1 - owner: %2, REO: %3, seq: %4, keys: %5", _uid, owner _object, remoteExecutedOwner, _seq, count _hashMap] call TON_fnc_diagLog;
};

if (_uid isEqualTo "") exitWith {
	format ["-STATSYNC- Batch rejected (no uid) - REO: %1, seq: %2, keys: %3", remoteExecutedOwner, _seq, count _hashMap] call TON_fnc_diagLog;
};

// Transit check. The client bumps its counter on every send, so a jump here means one or more batches
// never arrived - distinct from the rejection paths above, which arrived and were discarded. Note a
// rejected batch does not advance the counter, so it will also surface as a gap on the following one;
// the rejection line above is what tells the two apart.
if (_seq > 0) then {
	if (isNil "GA_statSeq") then { GA_statSeq = createHashMap; };

	private _expected = (GA_statSeq getOrDefault [_uid, 0]) + 1;

	// seq 1 is a fresh client session, not a discontinuity.
	if (_seq isNotEqualTo 1 && {_seq isNotEqualTo _expected}) then {
		format ["-STATSYNC- Sequence gap for %1 - expected %2, received %3 (%4 batch(es) unaccounted for)", _uid, _expected, _seq, _seq - _expected] call TON_fnc_diagLog;
	};

	GA_statSeq set [_uid, _seq];
};

if ((count _hashMap) isEqualTo 0) exitWith {};

private _statList = ["getList"] call life_fnc_statsConfig;
private _buildArray = [];
private _rejected = [];

{
	if (_x in _statList) then {
		_buildArray pushBack [_x, _y];
	} else {
		_rejected pushBack _x;
	};
} forEach _hashMap;

// A name missing from statsConfig is dropped silently on both the client (fn_statArrUpdate) and here,
// so the stat simply never records anywhere. Log it so the missing config entry is findable.
if (_rejected isNotEqualTo []) then {
	format ["-STATSYNC- Dropped unknown stat names for %1: %2", _uid, _rejected] call TON_fnc_diagLog;
};

// Every key was rejected. Without this the query below degenerates to
// "INSERT INTO `stats` (playerid, ) VALUES ('uid', ) ON DUPLICATE KEY UPDATE ;" - a syntax error that
// asyncCall mode 1 would swallow silently.
if (_buildArray isEqualTo []) exitWith {};

private _toUpdate = _buildArray apply {
	_x params ["_name", "_value"];

	[[_value] call RDB_fnc_numberSafe, _name];
};

private _columns = (_toUpdate apply {_x select 1}) joinString ", ";
private _values = (_toUpdate apply {_x select 0}) joinString ", ";
// COALESCE so a NULL column cannot swallow the batch - in MySQL, NULL + n is NULL, not n.
private _updateString = (_toUpdate apply {format ["%1 = COALESCE(%1, 0) + %2", _x select 1, _x select 0]}) joinString ", ";

// UID is quoted here, matching every other query in the codebase. It previously went in bare.
private _query = format ["INSERT INTO `stats` (playerid, %1) VALUES ('%2', %3) ON DUPLICATE KEY UPDATE %4;", _columns, _uid, _values, _updateString];
[_query, 1] call RDB_fnc_asyncCall;
