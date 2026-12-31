// File: fn_domFetchLoadouts.sqf
// Description: Reads a player's saved domination loadouts and slot count out of the database.
// Author: Jesse "tkcjesse"

params [
	["_playerObj", objNull, [objNull]],
	["_playerSide", sideUnknown, [civilian]]
];

if (isNull _playerObj || _playerSide isEqualTo sideUnknown) exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		["life_domLoadoutHolder", []] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
		["life_domLoadoutRequested", true] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
	};
};

private _query = format ["SELECT uid, type, name, physical_loadout, virtual_loadout, skins FROM dominationloadouts WHERE pid='%1' AND side='%2'", getPlayerUID _playerObj, _playerSide];
private _queryResult = [_query, 2, true] call RDB_fnc_asyncCall;

if (_queryResult isEqualTo []) then {
	_queryResult = [[], [], [], [], [], []];
} else {
	{
		private _loadout = [_x select 3] call RDB_fnc_mresToArray;
		private _virtual = [_x select 4] call RDB_fnc_mresToArray;
		private _skins = [_x select 5] call RDB_fnc_mresToArray;
		if (_loadout isEqualType "") then {_loadout = parseSimpleArray _loadout;};
		if (_skins isEqualType "") then {_skins = parseSimpleArray _skins;};
		if (_virtual isEqualType "") then {_virtual = parseSimpleArray _virtual;};
		_x set [3, _loadout];
		_x set [4, _virtual];
		_x set [5, _skins];
	} forEach _queryResult;
};

// Paid loadout slots are global, so they raise the domination slot count too. Falls back
// to 0 if it can't be read, which just leaves the player on the original slot count.
private _slotQuery = [format ["SELECT loadout_slots FROM players WHERE playerid='%1'", getPlayerUID _playerObj], 2] call RDB_fnc_asyncCall;
private _extraSlots = if (_slotQuery isEqualType []) then {_slotQuery param [0, 0]} else {0};
if !(_extraSlots isEqualType 0) then {_extraSlots = 0};

if !(remoteExecutedOwner isEqualTo 0) then {
	["life_domLoadoutHolder", _queryResult] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
	["life_loadoutExtraSlots", _extraSlots] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
	["life_domLoadoutRequested", true] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
};
