// File: fn_ageHouseBarrelsSRV.sqf
// Author: Jesse "tkcjesse"
// Desc: Ages scotch/barrel virtual inventory for every owned house with an aging barrel installed.
// Runs immediately on server start and then every _agingIntervalMinutes thereafter.

if !(ASY_Server isEqualTo 1) exitWith {}; // -- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)

waitUntil {uiSleep 3; SRV_HousesSetup};

private _agingIntervalMinutes = 60;
private _lockAheadMinutes = 2;
private _agingItems = ["scotch_0", "scotch_1", "scotch_2"];

// Ages a house's item array in place, moving up to 15 units per stage of scotch_0 -> scotch_1 -> scotch_2 -> scotch_3.
private _ageBarrelItems = {
    params ["_items"];

    private _hasItemToAge = !(_items findIf {(_x select 0) in _agingItems} isEqualTo -1);

    if (_hasItemToAge) then {
        private _toAge = _items select {(_x select 0) in _agingItems};
        _toAge sort true;
        reverse _toAge;

        {
            _x params ["_item", "_amount"];

            private _itemNameWithoutStage = _item select [0, count _item - 1];
            private _stage = parseNumber (_item select [count _item - 1, count _item - 1]);
            private _nextStage = _stage + 1;
            private _amountToAge = selectMin [_amount, 15];
            private _itemNameForNextStage = format ["%1%2", _itemNameWithoutStage, _nextStage];
            private _hasItemOfNextStage = !(_items findIf {(_x select 0) == _itemNameForNextStage} isEqualTo -1);
            private _currentStageItemIndex = _items findIf {(_x select 0) == _item};

            if (_hasItemOfNextStage) then {
                private _nextStageItemIndex = _items findIf {(_x select 0) == _itemNameForNextStage};
                private _amountOfNextStageItems = (_items select _nextStageItemIndex) select 1;
                (_items select _nextStageItemIndex) set [1, _amountOfNextStageItems + _amountToAge];
                (_items select _currentStageItemIndex) set [1, selectMax [0, _amount - _amountToAge]];
            } else {
                _items pushBack [_itemNameForNextStage, _amountToAge];
                (_items select _currentStageItemIndex) set [1, selectMax [0, _amount - _amountToAge]];
            };
        } forEach _toAge;

        _items = _items select {(_x select 1) != 0};
    };

    [_items, _hasItemToAge]
};


private _lockBarrelHouses = {
    private _lockedHouses = [];
    private _tableCount = (([format ["SELECT COUNT(*) FROM %1 WHERE owned='1' AND scotch='1'", SRV_houseTable], 2] call RDB_fnc_asyncCall) select 0);

    if (_tableCount isEqualTo 0) exitWith {_lockedHouses};

    for "_i" from 0 to _tableCount step 30 do {
        private _query = format ["SELECT id, pos FROM %1 WHERE owned='1' AND scotch='1' LIMIT %2,30", SRV_houseTable, _i];
        private _queryResult = [_query, 2, true] call RDB_fnc_asyncCall;

        {
            _x params ["_houseID", "_pos"];

            private _housePos = parseSimpleArray _pos;
            diag_log format ["-BARRELAGING- Locking house %1 at %2 for aging pass.", _houseID, _housePos];

            private _house = [_housePos] call life_fnc_getHouseAtPosition;
            if !(isNull _house) then {
                _house setVariable ["ga_aging", true, true];
                _lockedHouses pushBack _house;
            };
        } forEach _queryResult;

        uiSleep 0.1;
    };

    _lockedHouses
};

// Pages through every owned house with a barrel installed and ages its scotch
private _processBarrelHouses = {
    private _housesAged = 0;
    private _tableCount = (([format ["SELECT COUNT(*) FROM %1 WHERE owned='1' AND scotch='1'", SRV_houseTable], 2] call RDB_fnc_asyncCall) select 0);

    if (_tableCount isEqualTo 0) exitWith {_housesAged};

    for "_i" from 0 to _tableCount step 30 do {
        private _query = format ["SELECT id, pos, virt_inv FROM %1 WHERE owned='1' AND scotch='1' LIMIT %2,30", SRV_houseTable, _i];
        private _queryResult = [_query, 2, true] call RDB_fnc_asyncCall;

        {
            _x params ["_houseID", "_pos", "_dbVirtInv"];

            private _housePos = parseSimpleArray _pos;
            private _house = [_housePos] call life_fnc_getHouseAtPosition;

            if !(isNull _house) then {
                if ((_house getVariable ["ga_activeTrunk", objNull]) isEqualTo objNull) then {
                    private _isCached = !(isNil {_house getVariable "ga_vinv"});
                    private _vInv = if (_isCached) then {
                        _house getVariable ["ga_vinv", [[], 0]]
                    } else {
                        private _parsed = [_dbVirtInv] call RDB_fnc_mresToArray;
                        if (_parsed isEqualType "") then {_parsed = parseSimpleArray _parsed};
                        _parsed
                    };

                    if !(_vInv isEqualTo [[], 0]) then {
                        ([_vInv select 0] call _ageBarrelItems) params ["_agedItems", "_hasItemToAge"];

                        if (_hasItemToAge) then {
                            private _newInv = [_agedItems, _vInv select 1];

                            if (_isCached) then {
                                _house setVariable ["ga_vinv", _newInv, true];
                            };

                            private _dbInv = [_newInv] call RDB_fnc_mresArray;
                            private _updateQuery = format ["UPDATE %1 SET virt_inv='%2' WHERE id='%3'", SRV_houseTable, _dbInv, _houseID];
                            [_updateQuery, 1] call RDB_fnc_asyncCall;

                            _housesAged = _housesAged + 1;
                        };
                    };
                };
            };
        } forEach _queryResult;

        uiSleep 0.1;
    };

    _housesAged
};

private _timesRan = 0;
private _lockedHouses = [] call _lockBarrelHouses;

while {true} do {
    "-BARRELAGING- Aging process started" call A3Log;
    private _housesAged = [] call _processBarrelHouses;
    format ["-BARRELAGING- Aged %1 house(s) with scotch barrels.", _housesAged] call A3Log;

    // Unlock exactly the houses we locked, even if one no longer matches owned/scotch
    {
        if !(isNull _x) then {
            _x setVariable ["ga_aging", false, true];
        };
    } forEach _lockedHouses;

    _timesRan = _timesRan + 1;
    if (_timesRan isEqualTo 4) exitWith {
        format ["-BARRELAGING- Last aging pass just occured: #%1.", _timesRan] call A3Log;
    };

    uiSleep ((_agingIntervalMinutes - _lockAheadMinutes) * 60);
    _lockedHouses = [] call _lockBarrelHouses;

    uiSleep (_lockAheadMinutes * 60);
};