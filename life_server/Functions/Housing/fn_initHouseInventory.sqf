// File: fn_initHouseInventory.sqf

params [
    ["_house", objNull, [objNull]],
    ["_houseID", -1, [0]]
];

if (isNull _house || _houseID isEqualTo -1) exitWith {};
if !(isNil {_house getVariable "ga_vinv"}) exitWith {};

private _query = format ["SELECT virt_inv, phys_inv FROM %1 WHERE owned='1' AND id='%2'", SRV_houseTable, _houseID];
private _queryResult = [_query, 2] call RDB_fnc_asyncCall;

if (_queryResult isEqualTo []) exitWith {};

private _vInv = [_queryResult select 0] call RDB_fnc_mresToArray;
private _pInv = [_queryResult select 1] call RDB_fnc_mresToArray;
if (_vInv isEqualType "") then {_vInv = parseSimpleArray _vInv};
if (_pInv isEqualType "") then {_pInv = parseSimpleArray _pInv};

private _totalWeight = 0;
private _itemWeight = 0;

if !(_vInv isEqualTo ([[], 0])) then {
    // Clean out nils
    private _cleanItemArray = [];
    _vInv params ["_itemArray", "_totalItemCount"];

    { if (!isNil "_x") then { _cleanItemArray pushBack _x }; } forEach _itemArray;
    _vInv set [0, _cleanItemArray];

    // Verify House virtual inventory weight
    {
        _x params ["_item", "_amount"];
        _itemWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
        _totalWeight = _totalWeight + (_itemWeight * _amount);
    } forEach (_vInv select 0);

    if !(_totalWeight isEqualTo (_vInv select 1)) then {
        _vInv set [1, _totalWeight];
    };
};

_totalWeight = 0;
_itemWeight = 0;

// Verify House physical inventory weight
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
        format ["-HouseWeightAdjustment- House ID %1 POS: %4 owned by %2 had it's weight adjusted to: %3.", _houseID, _house getVariable ["ga_homeOwner", ""], _totalWeight, getPosATL _house] call A3Log;
    };
};

_house setVariable ["ga_vinv", _vInv, true];
_house setVariable ["ga_pinv", _pInv, true];
