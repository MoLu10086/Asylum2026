//  File: fn_bldgUpdateKeys
//	Author: Jesse "tkcjesse"
//	Based on Poseidons housing key system from Olympus Entertainment
params [
	["_mode", 0, [0]],
	["_bldg", objNull, [objNull]],
	["_keyPlayers", [], [[]]],
	["_player", objNull, [objNull]],
	["_targetUID", "", [""]]
];

if (isNull _player) exitWith {};

if ([_player, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

if (isNull _bldg) exitWith {if !(remoteExecutedOwner isEqualTo 0) then {[["The server could not process your keys request properly. (error occurred)", "basic"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;};};

private _failed = false;
private _uid = getPlayerUID _player;
private _bldgID = _bldg getVariable ["ga_houseID", -1];

if (_bldgID isEqualTo -1) then {
	private _bldgPos = getPosATL _bldg;
	private _queryResult = [format ["SELECT id FROM %1 WHERE pos='%2' AND owned='1' AND pid='%3'", SRV_houseTable, _bldgPos, _uid], 2] call RDB_fnc_asyncCall;

	if !(_queryResult isEqualTo []) then {
		_bldgID = (_queryResult select 0);
	} else {
		_failed = true;
	};
};

if (_failed) exitWith {if !(remoteExecutedOwner isEqualTo 0) then {[["The server could not process your keys request properly. (error occurred)", "basic"], "life_fnc_handleMessage", remoteExecutedOwner] spawn life_fnc_MP;};};

_bldg setVariable ["ga_house_keys", _keyPlayers, true];
_keyPlayers = [_keyPlayers] call RDB_fnc_mresArray;

[format ["UPDATE %1 SET player_keys='%2' WHERE id='%3' AND pid='%4'", SRV_houseTable, _keyPlayers, _bldgID, _uid], 1] call RDB_fnc_asyncCall;

if (_mode in [1,3]) then {
	if (_targetUID isEqualTo "") exitWith {};

	private _buildingPos = getPosATL _bldg;
	private _sharedHouses = SRV_houseShareKeysMap getOrDefault [_targetUID, []];

	if (_mode isEqualTo 3) then {
		// delete house
		private _findHouse = _sharedHouses findIf {(_x distance2D _buildingPos) < 2};

		_sharedHouses deleteAt _findHouse;
	} else {
		_sharedHouses pushBack _buildingPos;
	};

	SRV_houseShareKeysMap set [_targetUID, _sharedHouses];

	// Find player if online
	private _playerList = allPlayers;
	private _findPlayer = _playerList findIf {(getPlayerUID _x) isEqualTo _targetUID};

	if (_findPlayer != -1) then {
		private _playerObject = _playerList select _findPlayer;
		if (isNull _playerObject) exitWith {};
	
		[[1, [_targetUID, _sharedHouses]], "life_fnc_sharedHouseMarkers", _playerObject, false] spawn life_fnc_MP;
	};
};