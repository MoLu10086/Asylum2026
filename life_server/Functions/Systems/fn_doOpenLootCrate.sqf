/*
	File: fn_doOpenLootCrate.sqf
	Author: Paratus
	Description:
	Player has attempted to open a loot crate.
*/

params [
	["_unit",objNull,[objNull]],
	["_type",0,[0]]
];

if (isNull _unit || _type < 1) exitWith { diag_log format ["[doOpenLootCrate] BAD DATA"] };

// Rejects a duplicate open request for the same player while one is already processing, to avoid a race on the keys/rewards data below.
if (_unit getVariable ["ga_lootCrateBusy", false]) exitWith {
	diag_log format ["[doOpenLootCrate] %1 sent a crate-open request while one was already processing", getPlayerUID _unit];
	life_lootReturn = 912;
	["life_lootReturn", 912] remoteExec ["life_fnc_netSetVar", owner _unit, false];
};
_unit setVariable ["ga_lootCrateBusy", true];

private _reward = [_unit, _type] call {
	params ["_unit", "_type"];

	// First make sure they really have the needed key!
	private _query = format ["SELECT `keys`,`lootrewards` FROM `players` WHERE playerid='%1'", getPlayerUID _unit];
	private _ret = [_query, 2, false] call RDB_fnc_asyncCall;
	if (_ret isEqualTo []) exitWith { diag_log format ["[doOpenLootCrate] No global player for ID %1", getPlayerUID _unit]; -1 };

	// Get key and currently owned data
	private _keys = [_ret select 0] call RDB_fnc_mresToArray;
	if (_keys isEqualType "") then {_keys = parseSimpleArray _keys};
	private _owned = [_ret select 1] call RDB_fnc_mresToArray;
	if (_owned isEqualType "") then {_owned = parseSimpleArray _owned};

	// Check `keys` array for key corresponding to crate opened and cancel if not found.
	if (isNil {_keys select (_type - 1)}) exitWith {
		diag_log format ["%1 opened a crate without that key array element!", getPlayerUID _unit];
		for "_i" from 0 to (_type - 1) do {
			if (isNil {_keys select _i}) then {_keys set [_i, 0]};
		};
		_query = format ["UPDATE `players` SET `keys`='%2', `lootrewards`='%3' WHERE playerid='%1'", getPlayerUID _unit, _keys, _owned];
		_ret = [_query,1] call RDB_fnc_asyncCall;
		life_lootReturn = 911;
		life_lootKeys = _keys;
		["life_lootReturn", 911] remoteExec ["life_fnc_netSetVar", owner _unit, false];
		["life_lootKeys", _keys] remoteExec ["life_fnc_netSetVar", owner _unit, false];
		-1
	};

	// Catch the bad man
	if (_keys select (_type - 1) isEqualTo 0) exitWith {diag_log format ["%1 tried to open a crate without a key!", getPlayerUID _unit]; -1};
	_keys set [_type - 1, (_keys select (_type - 1)) - 1];

	// Decide what they can have
	private _tier = [_type] call life_fnc_lootCrateItems;

	private _quality = switch (true) do {
		case (random 35 < 1): { 2 }; // 1 in 35 LIMITED
		case (random 10 < 1): { 1 }; // 1 in 10 RARE
		default { 0 };
	};

	private _rolledReward = (selectRandom (_tier select _quality)) select 0;

	// Update the database accordingly
	if (_rolledReward in _owned) then {
		// Determine how much credit they get for a duplicate
		private _credit = switch (_quality) do {
			case 0: { 0.20 };
			case 1: { 0.75 };
			case 2: { 1.50 };
			default { 0 };
		};
		_query = format ["UPDATE `players` SET `keys`='%2', `credit`=`credit`+%3 WHERE playerid='%1'", getPlayerUID _unit, _keys, _credit];
		_ret = [_query, 1] call RDB_fnc_asyncCall;
		["-LOOTCRATE-", _unit, name _unit, format ["opened a %1 and unlocked the %2. Since they already own it they have been awarded credit: %3.", (["getName", (format ["lootcrate%1",_type])] call life_fnc_virtItemCfg), _rolledReward, _credit ]] spawn TON_fnc_logIt;
	} else {
		_owned pushBack _rolledReward;
		_query = format ["UPDATE `players` SET `keys`='%2', `lootrewards`='%3' WHERE playerid='%1'", getPlayerUID _unit, _keys, _owned];
		_ret = [_query,1] call RDB_fnc_asyncCall;
	};

	// Let them know what happened!
	life_lootReturn = _rolledReward;
	life_lootKeys = _keys;
	["life_lootReturn", _rolledReward] remoteExec ["life_fnc_netSetVar", owner _unit, false];
	["life_lootKeys", _keys] remoteExec ["life_fnc_netSetVar", owner _unit, false];

	["-LOOTCRATE-", _unit, name _unit, format ["%1 opened crate type %2 for reward %3.", name _unit, (["getName", (format ["lootcrate%1",_type])] call life_fnc_virtItemCfg), _rolledReward]] spawn TON_fnc_logIt;

	_rolledReward
};

// The DB read/compute/write section is done - release the lock now rather than holding it
// through the bust-bonus delay below, which doesn't touch `keys`/`lootrewards`/`credit`.
_unit setVariable ["ga_lootCrateBusy", false];

if (_reward > 0) then {
	uiSleep 15;
	private _bustItems = [41, 42, 43, 44, 10, 11, 12, 1, 2, 3, 4, 66, 67, 68, 69, 75, 76, 77, 78, 85, 86, 87, 88, 95, 96, 97, 98, 112, 113, 114, 115, 141,142,143,144,152,153,154,155];
	if (_reward in _bustItems) then {[] call TON_fnc_bustBonus;};
};