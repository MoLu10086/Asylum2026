// File: fn_queryRequest.sqf
// Author: Tonic
// Description: Handles the incoming request and sends an asynchronous query request to the database.
// Return:
// ARRAY - If array has 0 elements it should be handled as an error in client-side files.
// STRING - The request had invalid handles or an unknown error and is logged to the RPT.

params [
	["_playerObj", objNull, [objNull]],
	["_side", sideUnknown, [civilian]]
];

if (isNull _playerObj) exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};

private _uid = getPlayerUID _playerObj;
if (_uid isEqualTo "") exitWith {};

if ([_playerObj, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

// Fetch the data from the DB stored procedure - see it for the index list.
private _tickTime = diag_tickTime;

private _query = switch (_side) do {
	case civilian: {
		["civ", _uid] call RDB_fnc_getPlayerQuery;
	};
	case west: {
		if (str _playerObj in ["cop_detective_1", "cop_detective_2", "cop_detective_3"]) then {
			["undercover", _uid] call RDB_fnc_getPlayerQuery;
		} else {
			["cop", _uid] call RDB_fnc_getPlayerQuery;
		};
	};
	case independent: {
		["medic", _uid] call RDB_fnc_getPlayerQuery;
	};
};

if (_query isEqualTo "") exitWith {};

private _queryResult = [_query, 2] call RDB_fnc_asyncCall;

diag_log "------------- Client Query Request -------------";
diag_log format ["QUERY: %1", _query];
diag_log format ["Time to complete: %1 (in seconds)", diag_tickTime - _tickTime];
diag_log format ["Result: %1", _queryResult];
diag_log "------------------------------------------------";

if (remoteExecutedOwner isEqualTo 0) exitWith {};
if (_queryResult isEqualType "" || count _queryResult isEqualTo 0) exitWith {[[],"life_fnc_insertPlayerInfo",remoteExecutedOwner,false,true] spawn life_fnc_MP;};

[_uid] call TON_fnc_updateHouseActivity;

private _sideString = [_side] call life_fnc_sideString;

// Gear
private _new = switch (true) do {
	case ((ASY_Server isEqualTo 2) && (_side isEqualTo west)): {[([format ["SELECT srt_gear FROM players WHERE playerid='%1'", _uid], 2] call RDB_fnc_asyncCall select 0)] call RDB_fnc_mresToArray};
	case ((ASY_Server isEqualTo 2) && (_side isEqualTo civilian)): {[([format ["SELECT dom_gear FROM players WHERE playerid='%1'", _uid], 2] call RDB_fnc_asyncCall select 0)] call RDB_fnc_mresToArray};
	default {[_queryResult select 6] call RDB_fnc_mresToArray};
};

// 0 - player id

// 1 - cash

// 2 - bank

// 3 - Admin level

// 4 - Event Coordinator Level

// 5 - Donator Level

// 6 - Gear
if (_new isEqualType "") then {_new = parseSimpleArray _new};
_queryResult set [6, _new];

// 7 - Licenses
_new = [_queryResult select 7] call RDB_fnc_mresToArray;
if (_new isEqualType "") then {_new = parseSimpleArray _new};
_queryResult set [7, _new];

// Convert Licenses int to bool
private _old = _queryResult select 7;
for "_i" from 0 to (count _old) -1 do {
	_data = _old select _i;
	_old set [_i, [_data select 0, [_data select 1, 1] call RDB_fnc_bool]];
};

_queryResult set [7, _old];

// 8 - life_side_xp

// 9 - Talents
_new = [_queryResult select 9] call RDB_fnc_mresToArray;
if (_new isEqualType "") then {_new = parseSimpleArray _new};
_queryResult set [9, _new];

// 10 - ga_prefix

// 11 - Achievements
_new = [_queryResult select 11] call RDB_fnc_mresToArray;
if (_new isEqualType "") then {_new = parseSimpleArray _new};
_queryResult set [11, _new];

// 12 - LootRewards
_new = [_queryResult select 12] call RDB_fnc_mresToArray;
if (_new isEqualType "") then {_new = parseSimpleArray _new};
_queryResult set [12, _new];

// 13 - LootKeys
_new = [_queryResult select 13] call RDB_fnc_mresToArray;
if (_new isEqualType "") then {_new = parseSimpleArray _new};
_queryResult set [13, _new];

// 14 - Global Stats
_new = [_queryResult select 14] call RDB_fnc_mresToArray;
if (_new isEqualType "") then {_new = parseSimpleArray _new};
_queryResult set [14, _new];

// First part of vehicle keys
private _keyArr = missionNamespace getVariable [format ["%1_KEYS_%2", _uid, _side], []];

switch (_side) do {
	case civilian: {
		private _casinoBannedRaw = _queryResult select 31;   // casino_banned is the last raw column in the civ SELECT (fn_getPlayerQuery.sqf) -- capture it before the remaps below reuse index 31
		private _moneySinkRaw = _queryResult select 32;      // money_sink_tier, likewise captured before the money prestige remap below writes to index 32
		// 15 - Arrested Status
		_new = [_queryResult select 15] call RDB_fnc_mresToArray;
		if (_new isEqualType "") then {_new = parseSimpleArray _new};
		_new = if (ASY_Server isEqualTo 2) then {[0,0,0]} else {_new};
		_queryResult set [15, _new];

		// 16 - Wanted Array
		_new = [_queryResult select 16] call RDB_fnc_mresToArray;
		if (_new isEqualType "") then {_new = parseSimpleArray _new};
		_queryResult set [16, _new];

		// 17 - Last Sync'd Pos
		_new = [_queryResult select 17] call RDB_fnc_mresToArray;
		if (_new isEqualType "") then {_new = parseSimpleArray _new};
		_queryResult set [17, _new];

		// 18 - last updated

		// 19 - infamyxp

		// 20 - Infamy Talents
		_new = [_queryResult select 20] call RDB_fnc_mresToArray;
		if (_new isEqualType "") then {_new = parseSimpleArray _new};
		_queryResult set [20, _new];

		// 21 - honorxp

		// 22 - Honor Talents
		_new = [_queryResult select 22] call RDB_fnc_mresToArray;
		if (_new isEqualType "") then {_new = parseSimpleArray _new};
		_queryResult set [22, _new];

		// 23 - bloodmoney

		// 24 - subscriber

		// 25 - civtitle

		// 26 & 27 - Seasonal quests progress and completed - Put together in one id 26
		_new = [parseSimpleArray ([_queryResult select 26] call RDB_fnc_mresToArray), parseSimpleArray ([_queryResult select 27] call RDB_fnc_mresToArray)];
		_queryResult set [26, _new];

		// 27 - Houses - Always leave last index - Set to 27
		private _houses = [_playerObj, _uid] spawn TON_fnc_fetchPlayerHouses;
		waitUntil {scriptDone _houses};
		private _houseArray = missionNamespace getVariable [format ["houses_%1", _uid], []];
		_queryResult set [27, _houseArray];

		// 30 - Money prestige - Set to 32
		_queryResult set [32, _queryResult select 30];

		// 28 - Gov data - But set to 30
		_new = [_queryResult select 28] call RDB_fnc_mresToArray;
		if (_new isEqualType "") then {_new = parseSimpleArray _new};
		_queryResult set [30, _new];

		// Gang Data - set to 28
		private _gangData = _uid spawn TON_fnc_fetchPlayerGang;
		waitUntil {scriptDone _gangData};
		private _gangArr = missionNamespace getVariable [format ["gang_%1", _uid], []];
		_queryResult set [28, _gangArr];

		// 29 - new player - Set to 31
		_queryResult set [31, _queryResult select 29];

		// 2nd part of vehicle query - Set to 29
		_queryResult set [29, _keyArr];

		// Set gang wars
		if !(_gangArr isEqualTo []) then {
			[_gangArr select 0, _playerObj] spawn {
				private _sql = [format ["SELECT `gang1`,`gang2` FROM gangwars WHERE gang1 = '%1' OR gang2 = '%1'", _this select 0], 2, true] call RDB_fnc_asyncCall;

				if !(_sql isEqualTo []) then {
					private _wars = [];
					{
						private _war = _x select 0;
						if ((_this select 0) isEqualTo _war) then {_war = _x select 1};
						_wars pushBackUnique _war;
					} forEach _sql;

					life_gang_wars = _wars;
					(owner (_this select 1)) publicVariableClient "life_gang_wars";
				};
			};
		};

		// Fetch restart quests
		[0, [_uid, _playerObj]] spawn TON_fnc_syncRestartQuests;

		// Misc stats
		[_uid, _playerObj] spawn TON_fnc_initMiscPlayerStats;

		if (ASY_Server isEqualTo 1) then {
			// Fetch login bonus
			["fetchPlayerData", [_uid, _playerObj]] spawn TON_fnc_loginBonusSRV;
			["fetchPlayerData", [_uid, _playerObj]] spawn TON_fnc_xmasTreeAndPresentsSRV;
			["fetchLocker", [_uid, _playerObj, "civ"]] spawn TON_fnc_storageLockerSRV;

			// Fetch house shared keys
			private _sharedHouses = SRV_houseShareKeysMap getOrDefault [_uid, []];
			if (_sharedHouses isNotEqualTo []) then {
				if (remoteExecutedOwner isEqualTo 0) exitWith {};
				[[1, [_uid, _sharedHouses]], "life_fnc_sharedHouseMarkers", remoteExecutedOwner, false] spawn life_fnc_MP;
			};

			// Grab forumid status
			private _forumsQuery = [format ["SELECT forumsid FROM players WHERE playerid=%1", _uid], 2] call RDB_fnc_asyncCall;
			life_forumsConnected = false;

			if (_forumsQuery isNotEqualTo "") then {
				life_forumsConnected = true;
				(owner _playerObj) publicVariableClient "life_forumsConnected";
			};
		};

		// Wanted charges
		private _chargeIdentifiers = ["getChargeIdentifiers"] call life_fnc_wantedChargesConfig;
		private _commaSeparatedIdentifiers = _chargeIdentifiers joinString ", ";
		private _wantedChargesQuery = format ["SELECT %1 FROM `player_charges` WHERE playerid = '%2' AND side = '%3'", _commaSeparatedIdentifiers, _uid, _sideString];
		private _wantedChargesResult = [_wantedChargesQuery, 2] call RDB_fnc_asyncCall;

		if (_wantedChargesResult isEqualTo []) then {
			private _insertChargesQuery = format ["INSERT INTO `player_charges` (playerid, side) VALUES ('%1', '%2');", _uid, _sideString];
			[_insertChargesQuery, 1] call RDB_fnc_asyncCall;
		};

		private _chargesHashMap = createHashMap;

		{
			private _chargeCount = _x;
			private _chargeId = _chargeIdentifiers select _forEachIndex;

			if (_chargeCount > 0) then {
				_chargesHashMap set [_chargeId, _chargeCount];
			};
		} forEach _wantedChargesResult;

		[_chargesHashMap] remoteExecCall ["life_fnc_setClientCharges", _playerObj];

		_queryResult set [33, _casinoBannedRaw];   // client-facing slot for the casino self-exclusion flag (read in fn_requestReceived.sqf)
		_queryResult set [34, _moneySinkRaw];      // client-facing slot for the money sink tier (read in fn_requestReceived.sqf)
	};

	case west: {
		private _moneySinkRaw = _queryResult select 26;   // money_sink_tier is the last raw column in both the cop and undercover SELECTs

		// 15 - Cop Level
		if ((_queryResult select 15) > 0) then {
			if !(_uid in SRV_copList) then {
				SRV_copList pushBackUnique _uid;
			};
		};

		// 16 - Prestige

		// 17 - Prestige Talents
		_new = [_queryResult select 17] call RDB_fnc_mresToArray;
		if (_new isEqualType "") then {_new = parseSimpleArray _new};
		_queryResult set [17, _new];

		// 18 - Last updated (unused) V

		// Keys set to 18
		_queryResult set [18, _keyArr];

		// 19 - Subscriber

		// 20 - SWAT Level

		// 21 - Cop Title

		// Fetch restart quests
		[0, [_uid, _playerObj]] spawn TON_fnc_syncRestartQuests;

		// 22 & 23 Seasonal quests progress and completed - Put together in one id 22
		_new = [parseSimpleArray ([_queryResult select 22] call RDB_fnc_mresToArray), parseSimpleArray ([_queryResult select 23] call RDB_fnc_mresToArray)];
		_queryResult set [22, _new];

		// 24 - copRetired

		// 25 - Money prestige - Set to 32
		_queryResult set [32, _queryResult select 25];

		// 26 - Money sink tier - Set to 34
		_queryResult set [34, _moneySinkRaw];


		// Misc stats
		[_uid, _playerObj] spawn TON_fnc_initMiscPlayerStats;

		["fetchLocker", [_uid, _playerObj, "cop"]] spawn TON_fnc_storageLockerSRV;
	};

	case independent: {
		private _medicBlacklistRaw = _queryResult select 23;   // blacklist is the second to last raw column in the medic SELECT
		private _moneySinkRaw = _queryResult select 24;        // money_sink_tier is the last raw column in the medic SELECT

		// 15 - Medic Level

		// 16 - Last updated (unused)

		// Keys set to 16
		_queryResult set [16, _keyArr];

		// 17 - Subscriber

		// 18 - Medic Title

		// 19 & 20 Seasonal quests progress and completed - Put together in one id 19
		_new = [parseSimpleArray ([_queryResult select 19] call RDB_fnc_mresToArray), parseSimpleArray ([_queryResult select 20] call RDB_fnc_mresToArray)];
		_queryResult set [19, _new];

		// 21 - Firefighter

		// 22 - Money prestige - Set to 32
		_queryResult set [32, _queryResult select 22];

		// 23 - Blacklist - client-facing slot for the medic blacklist flag (read in fn_requestReceived.sqf)
		_queryResult set [33, _medicBlacklistRaw];

		// 24 - Money sink tier - Set to 34
		_queryResult set [34, _moneySinkRaw];

		// Fetch restart quests
		[0, [_uid, _playerObj]] spawn TON_fnc_syncRestartQuests;
	};
};


if (remoteExecutedOwner isEqualTo 0) exitWith {};
_queryResult remoteExec ["life_fnc_requestReceived", remoteExecutedOwner];

if (call life_fnc_isDominationActive) then {_playerObj setVariable ["ga_domPing", (((getUserInfo (getPlayerID _playerObj)) param [9, []]) param [0, 0]), true]};
