// File: fn_setUpInventory.sqf
// Desc: Sets up house inventory once a player join the server

params [
    ["_house", objNull, [objNull]]
];

if (isNull _house) exitWith {};

private _timeLimit = serverTime + 120;

waitUntil {uiSleep 3; SRV_housesSetup && ((_house getVariable ["ga_activeTrunk", objNull] isEqualTo objNull) || serverTime > _timeLimit)};

private _houseID = _house getVariable ["ga_houseID", -1];
private _numOfDoors = getNumber (configFile >> "CfgVehicles" >> typeOf _house >> "numberOfDoors");

for "_i" from 1 to _numOfDoors do {
    if (typeOf _house in ["Land_i_Shop_01_V1_F", "Land_i_Shop_01_V2_F", "Land_i_Shop_01_V3_F"]) then {
        if (_i != 1 && _i != 3) then {
            _house setVariable [format["bis_disabled_Door_%1",_i],1,true];
        };
    } else {
        _house setVariable [format["bis_disabled_Door_%1",_i],1,true];
    };
};

if (_houseID isEqualTo -1 || (_house getVariable ["ga_houseAged", false]) || serverTime > _timeLimit) exitWith {};

private _ageVirtualItems = {
    params [
        ["_vInv", [], [[]]],
        ["_house", objNull, [objNull]]
    ];

    // Note: scotch/barrel aging is handled by the hourly TON_fnc_ageHouseBarrelsSRV job, not here.
    private _hasGreenhouseUnaged = _house getVariable ["ga_greenhouse", false];
    private _agingItems = [];
    private _agingItemsArray = [
        ["cannas_0", "cannas_1", "cannai_0", "cannai_1"]
    ];

    if (_hasGreenhouseUnaged) then {{_agingItems pushBack _x} forEach (_agingItemsArray select 0)};
    private _hasItemToAge = !(_vInv findIf {(_x select 0) in _agingItems} isEqualTo -1);

    if (_hasItemToAge) then {
        _house setVariable ["ga_trunkLock", true, true];
        _house setVariable ["ga_greenhouse_aged", true];
        private _toAge = _vInv select {(_x select 0) in _agingItems};
        _toAge sort true;
        reverse _toAge;

        {
            _x params ["_item", "_amount"];

            private _itemNameWithoutStage = _item select [0, count _item - 1];
            private _stage = parseNumber (_item select [count _item - 1, count _item - 1]);
            private _nextStage = _stage + 1;
            private _amountToAge = switch (true) do {
                case ("canna" in _item): {selectMin [_amount, 25]};
                default {_amount};
            };
            private _itemNameForNextStage = format ["%1%2", _itemNameWithoutStage, _nextStage];
            private _hasItemOfNextStage = !(_vInv findIf {(_x select 0) == _itemNameForNextStage} isEqualTo -1);
            private _currentStageItemIndex = _vInv findIf {(_x select 0) == _item};

            if (_hasItemOfNextStage) then {
                private _nextStageItemIndex = (_vInv findIf {(_x select 0) == _itemNameForNextStage});
                private _amountOfNextStageItems = (_vInv select _nextStageItemIndex) select 1;
                (_vInv select _nextStageItemIndex) set [1, _amountOfNextStageItems + _amountToAge];
                (_vInv select _currentStageItemIndex) set [1, selectMax [0, _amount - _amountToAge]];
            } else {
                _vInv pushBack [_itemNameForNextStage, _amountToAge];
                (_vInv select _currentStageItemIndex) set [1, selectMax [0, _amount - _amountToAge]];
            };
        } forEach _toAge;
        _vInv = _vInv select {(_x select 1) != 0};
    };

    _vInv
};

private _removeBlacklistedItems = {
    params [
        ["_vInv", [], [[]]]
    ];
    // Add items to array for them to be removed from houses on initialization
    private _blacklistedItemsArray = [
        "cryptoCase", "cryptoCooler", "cryptoRam", "cryptoMotherboard", "cryptoStorage", "cryptoPSU", "cryptoGPU", "cryptoCPU", "cryptoConsole",
        "whiskeyc_0", "whiskeyc_1", "whiskeyc_2", "whiskeyc_3",
        "whiskeyr_0", "whiskeyr_1", "whiskeyr_2", "whiskeyr_3"
    ];

    // Check if we even need to clean their items
    private _hasItemToCheck = !(_vInv findIf {(_x select 0) in _blacklistedItemsArray} isEqualTo -1);

    if (_hasItemToCheck) then {
        private _toCheck = _vInv select {(_x select 0) in _blacklistedItemsArray};
        private _wipedItems = [];

        // If item is blacklisted set amount to 0 (items with 0 amount are not returned)
        {
            _x params ["_item", "_amount"];
            private _itemIndex = _vInv findIf {(_x select 0) == _item};
            (_vInv select _itemIndex) set [1, 0];
            _wipedItems pushBack format ["item: %1:%2", _item, _amount];
        } forEach _toCheck;
        _vInv = _vInv select {(_x select 1) != 0};

        format ["-BLACKLISTEDITEMS- removed blacklisted items from house id: %1 removed items: %2", _houseID, _wipedItems] call A3Log;
    };

    _vInv
};

if (isNil {_house getVariable "ga_vinv"}) then {
    private _query = format ["SELECT virt_inv FROM %1 WHERE owned='1' AND id='%2'", SRV_houseTable, _houseID];
    private _queryResult = [_query, 2] call RDB_fnc_asyncCall;

    if (_queryResult isEqualTo []) exitWith {};

    private _vInv = [_queryResult select 0] call RDB_fnc_mresToArray;
    if (_vInv isEqualType "") then {_vInv = parseSimpleArray _vInv};
    if (_vInv isEqualTo [[], 0]) exitWith {};

    private _newInv = [[_vInv select 0, _house] call _ageVirtualItems, _vInv select 1];
    //_newInv = [[_newInv select 0] call _removeBlacklistedItems, _vInv select 1];
    _newInv = [_newInv] call RDB_fnc_mresArray;
    private _query = format ["UPDATE %1 SET virt_inv='%2' WHERE id='%3'", SRV_houseTable, _newInv, _houseID];
    [_query, 1] call RDB_fnc_asyncCall;
} else {
    private _vInv = _house getVariable ["ga_vinv", [[], 0]];
    if (_vInv isEqualTo [[], 0]) exitWith {};

    private _newInv = [[_vInv select 0, _house] call _ageVirtualItems, _vInv select 1];
    //_newInv = [[_newInv select 0] call _removeBlacklistedItems, _vInv select 1];
    _house setVariable ["ga_vinv", _newInv, true];

    _newInv = [_newInv] call RDB_fnc_mresArray;
    private _query = format ["UPDATE %1 SET virt_inv='%2' WHERE id='%3'", SRV_houseTable, _newInv, _houseID];
    [_query, 1] call RDB_fnc_asyncCall;
};

_house setVariable ["ga_houseAged", true];
if (_house getVariable ["ga_trunkLock", false]) then {_house setVariable ["ga_trunkLock", false, true]};
