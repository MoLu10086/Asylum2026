// File: fn_initHouses.sqf
// Author: Jesse "tkcjesse"

private _thread = [] spawn TON_fnc_replaceBuildings;
waitUntil {uiSleep 0.1; scriptDone _thread};

private ["_query", "_queryResult", "_pos", "_house", "_playerKeys", "_vInv", "_pInv"];
private _tableCount = (([format ["SELECT COUNT(*) FROM %1 WHERE owned='1'", SRV_houseTable], 2] call RDB_fnc_asyncCall) select 0);
private _startTime = diag_tickTime;

// IDX 0: house id
// IDX 1: playerid of owner
// IDX 2: classname of bldg
// IDX 3: position of bldg
// IDX 4: virtual inventory items
// IDX 5: physical inventory items
// IDX 6: virtual capacity
// IDX 7: physical capacity
// IDX 8: player key array (pids)
// IDX 9: sell price if for sale by owner
// IDX 10: days since last active
// IDX 11: 1 or 0 of being a gang house
// IDX 12: 1 or 0 of having aging barrel
// IDX 13: 1 or 0 of having greenhouse
// IDX 14: 1 or 0 of having lead container

for "_x" from 0 to _tableCount step 30 do {
	_query = format ["SELECT id, pid, classname, pos, virt_inv, phys_inv, virt_cap, phys_cap, player_keys, sellprice, DATEDIFF(NOW(), last_active), gangid, scotch, greenhouse, leadcontainer, DATEDIFF(NOW(), taxLastPayed), key_cap FROM %1 WHERE owned='1' LIMIT %2,30", SRV_houseTable, _x];
	_queryResult = [_query, 2, true] call RDB_fnc_asyncCall;

	if (_queryResult isEqualTo []) exitWith {};

	{
		_pos = parseSimpleArray (_x select 3);

		private _house = [_pos] call life_fnc_getHouseAtPosition;

		if !(isNull _house) then {
			_house setVariable ["ga_houseID", _x select 0, true];
			_house setVariable ["ga_homeOwner", _x select 1, true];
			_house setVariable ["ga_locked", true, true];
			_house setVariable ["ga_keycap", _x select 15, true];

			_playerKeys = [_x select 8] call RDB_fnc_mresToArray;

			if (_playerKeys isEqualType "") then {_playerKeys = parseSimpleArray _playerKeys};

			if !(_playerKeys isEqualTo []) then {
				if (typeName (_playerKeys param [0, []]) isEqualTo "STRING") then {
					_house setVariable ["ga_house_keys", [], true];
				} else {
					_house setVariable ["ga_house_keys", _playerKeys, true];

					// Add every shared player to hashmap for markers
					{
						_x params ["_pid", "_level", "_name"];

						private _value = SRV_houseShareKeysMap getOrDefault [_pid, []];

						_value pushBack _pos;
						SRV_houseShareKeysMap set [_pid, _value];
					} forEach _playerKeys;
				};
			};

			/*
			_vInv = [_x select 4] call RDB_fnc_mresToArray;
			_pInv = [_x select 5] call RDB_fnc_mresToArray;
			if (_vInv isEqualType "") then {_vInv = parseSimpleArray _vInv};
			if (_pInv isEqualType "") then {_pInv = parseSimpleArray _pInv};

			private _totalWeight = 0;
			private _itemWeight = 0;

			//Verify House virtual inventory weight
			if !(_vInv isEqualTo ([[], 0])) then {
				{
					_x params ["_item", "_amount"];
					_itemWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
					_totalWeight = _totalWeight + (_itemWeight * _amount);
				} forEach (_vInv select 0);

				if !(_totalWeight isEqualTo (_vInv select 1)) then {
					_vInv set [1, _totalWeight];
				};
			};

			//Verify House physical inventory weight
			_totalWeight = 0;
			_itemWeight = 0;
			if !(_pInv isEqualTo ([[], 0])) then {
				{
					_x params ["_item", "_amount"];
					_itemWeight = getNumber (missionConfigFile >> "CfgWeights" >> _item  >> "weight");
					if (_itemWeight isEqualTo 0) then {
						format ["-ItemWeightNotSet- Item %1 has no weight value set.", _item] call A3Log;
					};
					_totalWeight = _totalWeight + (_itemWeight * _amount);
				} forEach (_pInv select 0);

				if !(_totalWeight isEqualTo (_pInv select 1)) then {
					_pInv set [1, _totalWeight];
					format ["-HouseWeightAdjustment- House id %1 POS: %4 owned by %2 had it's weight adjusted to: %3.", (_x select 0), (_x select 1), _totalWeight, getposATL _house] call A3Log;
				};
			};
			*/

			private _houseMapData = [[vectorDir _house, vectorUp _house], getPosATL _house, getDir _house];
			_house setVariable ["ga_house_info", _houseMapData];

			_house setVariable ["ga_vcap", _x select 6, true];
			_house setVariable ["ga_phys_cap", _x select 7, true];
			//_house setVariable ["ga_vinv", _vInv, true];
			//_house setVariable ["ga_pinv", _pInv, true];

			if !((_x select 9) isEqualTo -1) then {
				_house setVariable ["ga_house_price", _x select 9, true];
			};

			if !((_x select 11) isEqualTo -1) then {
				_house setVariable ["ga_house_gang", _x select 11, true];
			};

			if ((_x select 12) isEqualTo 1) then {
				_house setVariable ["ga_housebarrel", true, true];
			};

			if ((_x select 13) isEqualTo 1) then {
				_house setVariable ["ga_greenhouse", true, true];
			};

			if ((_x select 14) isEqualTo 1) then {
				_house setVariable ["ga_houseleadcontainer", true, true];
			};

			if (((count SRV_housesForFire) < 100) && (random 100 <= 15)) then {
				if ([["civ_spawn_1", "civ_spawn_2", "civ_spawn_3", "civ_spawn_4", "illegal_area_6_0"], 1500, _house] call life_fnc_inZone) then {
					if !(typeOf _house in ["Land_i_Garage_V1_F", "Land_i_Garage_V2_F", "Land_i_Garage_V1_dam_F", "Land_i_Garage_V2_dam_F"]) then {
						SRV_housesForFire pushBack _house;
					};
				};
			};

			private _houseExpire = 30 - (_x select 10);
			private _houseExpireTax = 35 - (_x select 15);

			if (_houseExpire <= 5 || _houseExpireTax <= 5) then {
				if (_houseExpire <= _houseExpireTax) then {
					format ["-HouseExpire- House id %1, POS: %5 owned by %2 will expire in %3 days on server %4.", (_x select 0), (_x select 1), _houseExpire, ASY_Server, getPosATL _house] call A3Log;
				} else {
					format ["-HouseExpireTax- House id %1, POS: %5 owned by %2 will expire in %3 days on server %4.", (_x select 0), (_x select 1), _houseExpireTax, ASY_Server, getPosATL _house] call A3Log;
				};
			};
		};
	} forEach _queryResult;
};

SRV_HousesSetup = true;
publicVariable "SRV_HousesSetup";

diag_log format ["House init time taken: %1 seconds.", diag_tickTime - _startTime];