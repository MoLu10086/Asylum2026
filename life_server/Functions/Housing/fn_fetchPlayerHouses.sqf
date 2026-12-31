// Author: Tonic
// Description: Fetches all the players houses and sets them up.
params [
	["_playerObject", objNull, [objNull]],
	["_playerUID", "", [""]]
];

if (_playerUID isEqualTo "") exitWith {};
if !(ASY_Server isEqualTo 1) exitWith {}; // -- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)

private _selectLimit = 5;
if (_playerUID in SRV_devList) then {
	_selectLimit = 100;
};

private _query = format ["SELECT pid, pos, id FROM %1 WHERE pid='%2' AND owned='1' LIMIT %3", SRV_houseTable, _playerUID, _selectLimit];
private _houses = [_query, 2, true] call RDB_fnc_asyncCall;

private _return = [];
private _houseIDS = [];
private _physicalHouses = [];

{
	private _pos = parseSimpleArray (_x select 1);

	private _house = [_pos] call life_fnc_getHouseAtPosition;

	if !(isNull _house) then {
		_return pushBack [_x select 1, [], _x select 2];
		_houseIDS pushBack (_x select 2);

		[_house] spawn TON_fnc_setUpInventory;
		_physicalHouses pushBack _house;
	};
} forEach _houses;

["initHouseTax", [_playerObject, _physicalHouses]] spawn TON_fnc_houseTaxSRV;

missionNamespace setVariable [format ["houses_%1", _playerUID], _return];
missionNamespace setVariable [format ["houseIDS_%1", _playerUID], _houseIDS];
