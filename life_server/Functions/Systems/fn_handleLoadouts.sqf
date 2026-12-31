// File: fn_handleLoadouts.sqf
// Description: Server side of the loadout system - saving, fetching and buying extra slots.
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
	"_skinIDs",
	["_playerObj", objNull, [objNull]]
];

// Base slots everyone gets, plus the paid unlock ladder.
// These must stay in sync with life_fnc_loadoutSlotPrice on the client.
private _baseSlots = 5;
private _maxExtraSlots = 5;
private _basePrice = 200000;

// Purchase the next extra loadout slot. Server-authoritative: the current slot count and
// the bank balance both come from the database, never from the client.
if (_mode isEqualTo 4) exitWith {
	if (isNull _playerObj) exitWith {};
	if ([_playerObj, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

	private _uid = getPlayerUID _playerObj;
	if (_uid isEqualTo "") exitWith {};
	_uid = [_uid] call RDB_fnc_mresString;

	// Never charge unless the slot count could actually be read back - a failed read would take the money and silently drop the unlock.
	private _slotQuery = [format ["SELECT loadout_slots FROM players WHERE playerid='%1'", _uid], 2] call RDB_fnc_asyncCall;
	private _extraSlots = if (_slotQuery isEqualType []) then {_slotQuery param [0, ""]} else {""};
	if !(_extraSlots isEqualType 0) exitWith {
		["Loadout slot purchases are unavailable right now. Please let an admin know.", "basic"] remoteExec ["life_fnc_handleMessage", _playerObj];
		["-LOADOUTSLOT-", _playerObj, name _playerObj, "attempted to buy a loadout slot but loadout_slots could not be read - is the column missing?"] spawn TON_fnc_logIt;
	};

	if (_extraSlots >= _maxExtraSlots) exitWith {
		["You have already unlocked every loadout slot.", "basic"] remoteExec ["life_fnc_handleMessage", _playerObj];
	};

	private _price = _basePrice * (2 ^ _extraSlots);
	private _bank = ([format ["SELECT bankacc FROM players WHERE playerid='%1'", _uid], 2] call RDB_fnc_asyncCall) param [0, 0];
	if (_bank < _price) exitWith {
		[format ["You need $%1 in your bank account to unlock this loadout slot.", [_price] call life_fnc_numberText], "basic"] remoteExec ["life_fnc_handleMessage", _playerObj];
	};

	// Mode 1 is fire and forget, so the new value cannot be read back here. The read guard above is what keeps a broken schema from taking anyone's money.
	[format ["UPDATE players SET loadout_slots='%1' WHERE playerid='%2'", _extraSlots + 1, _uid], 1] call RDB_fnc_asyncCall;

	[2, (_price * -1), "loadoutSlotUnlock"] remoteExec ["life_fnc_adjustMoney", _playerObj];
	["life_loadoutExtraSlots", _extraSlots + 1] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];

	[format ["You have unlocked loadout slot %1 for $%2!", _baseSlots + _extraSlots + 1, [_price] call life_fnc_numberText], "basic"] remoteExec ["life_fnc_handleMessage", _playerObj];
	["-LOADOUTSLOT-", _playerObj, name _playerObj, format ["purchased extra loadout slot %1 (total %2) for $%3", _extraSlots + 1, _baseSlots + _extraSlots + 1, [_price] call life_fnc_numberText]] spawn TON_fnc_logIt;
};

if (_mode isEqualTo -1 || _pid isEqualTo "" || _id isEqualTo -1) exitWith {};

// Enforce the slot cap on new loadouts. The client UI hides locked slots, but nothing
// else stops a save from being sent for one.
if (_mode isEqualTo 2) then {
	private _countQuery = [format ["SELECT COUNT(*) FROM loadouts WHERE pid='%1' AND side='%2'", _pid, _side], 2] call RDB_fnc_asyncCall;
	private _existing = if (_countQuery isEqualType []) then {_countQuery param [0, -1]} else {-1};

	// A failed read falls back to 0 extras, which just leaves the original base cap in place
	private _slotQuery = [format ["SELECT loadout_slots FROM players WHERE playerid='%1'", _pid], 2] call RDB_fnc_asyncCall;
	private _extraSlots = if (_slotQuery isEqualType []) then {_slotQuery param [0, 0]} else {0};
	if !(_extraSlots isEqualType 0) then {_extraSlots = 0};

	if (_existing isEqualType 0 && {_existing >= (_baseSlots + _extraSlots)}) then {_mode = -1};
};

if (_mode isEqualTo -1) exitWith {};

if !(isNil "_name") then {
	_name = [_name] call RDB_fnc_mresString;
};

private _query = switch (_mode) do {
	case 1: {format ["DELETE FROM loadouts WHERE pid='%1' AND uid='%2' AND side='%3'", _pid, _id, _side]};
	case 2: {format ["INSERT INTO loadouts (uid, pid, side, type, loadout, virtual_loadout, name, skins) VALUES('%1', '%2', '%3', '%4', '%5', '%6', '%7', '%8')", _id, _pid, _side, _type, [_loadout] call RDB_fnc_mresArray, [_virtual] call RDB_fnc_mresArray, _name, [_skinIDs] call RDB_fnc_mresArray]};
	case 3: {format ["UPDATE loadouts SET loadout='%1', virtual_loadout='%2', type='%3', name='%4', skins='%5' WHERE uid='%6' AND pid='%7'", [_loadout] call RDB_fnc_mresArray, [_virtual] call RDB_fnc_mresArray, _type, _name, [_skinIDs] call RDB_fnc_mresArray, _id, _pid]};
	default {""};
};

if (_query isEqualTo "") exitWith {};

[_query, 1] call RDB_fnc_asyncCall;
