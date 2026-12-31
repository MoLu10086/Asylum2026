// File: fn_domHandleLoadouts.sqf
// Description: Server side of the domination loadout slots - saving and enforcing the slot cap.
// Author: Jesse "tkcjesse"

params [
	["_mode", -1, [0]],
	["_pid", "", [""]],
	["_id", -1, [0]],
	"_side",
	"_type",
	"_name",
	"_loadout",
	"_virtual",
	"_skinIDs"
];

if (_mode isEqualTo -1 || _pid isEqualTo "" || _id isEqualTo -1) exitWith {};

// Domination starts at 3 slots and gains any globally unlocked extras. The client UI
// hides locked slots, but nothing else stops a save from being sent for one.
if (_mode isEqualTo 2) then {
	private _countQuery = [format ["SELECT COUNT(*) FROM dominationloadouts WHERE pid='%1' AND side='%2'", _pid, _side], 2] call RDB_fnc_asyncCall;
	private _existing = if (_countQuery isEqualType []) then {_countQuery param [0, -1]} else {-1};

	// A failed read falls back to 0 extras, which just leaves the original 3 slot cap in place
	private _slotQuery = [format ["SELECT loadout_slots FROM players WHERE playerid='%1'", _pid], 2] call RDB_fnc_asyncCall;
	private _extraSlots = if (_slotQuery isEqualType []) then {_slotQuery param [0, 0]} else {0};
	if !(_extraSlots isEqualType 0) then {_extraSlots = 0};

	if (_existing isEqualType 0 && {_existing >= (3 + _extraSlots)}) then {_mode = -1};
};

if (_mode isEqualTo -1) exitWith {};

if !(isNil "_name") then {
	_name = [_name] call RDB_fnc_mresString;
};

private _query = switch (_mode) do {
	case 1: {format ["DELETE FROM dominationloadouts WHERE pid='%1' AND uid='%2' AND side='%3'", _pid, _id, _side]};
	case 2: {format ["INSERT INTO dominationloadouts (uid, pid, side, type, name, physical_loadout, virtual_loadout, skins) VALUES ('%1', '%2', '%3', '%4', '%5', '%6', '%7', '%8')", _id, _pid, _side, _type, _name, [_loadout] call RDB_fnc_mresArray, [_virtual] call RDB_fnc_mresArray, [_skinIDs] call RDB_fnc_mresArray]};
	case 3: {format ["UPDATE dominationloadouts SET physical_loadout='%1', type='%2', name='%3', skins='%4', virtual_loadout='%7' WHERE uid='%5' AND pid='%6'", [_loadout] call RDB_fnc_mresArray, _type, _name, [_skinIDs] call RDB_fnc_mresArray, _id, _pid, [_virtual] call RDB_fnc_mresArray]};
	default {""};
};

if (_query isEqualTo "") exitWith {};

[_query, 1] call RDB_fnc_asyncCall;
