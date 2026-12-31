// File: fn_chopShopSelection.sqf
// Author: Tonic
// Description: Displays the pricing for the currently selected vehicle.

disableSerialization;
params [
    ["_control",controlNull,[controlNull]],
    ["_selection",-1,[0]]
];

//Error checks
if (isNull _control || _selection isEqualTo -1) exitWith {};

private _vehicle = _control lbData _selection;
_vehicle = objectFromNetId _vehicle;
if (isNull _vehicle) exitWith {};

private _className = typeOf _vehicle;

private _priceArray = [_vehicle] call life_fnc_chopShopCalcPrice;

_priceArray params [
    ["_sellPrice", 0, [0]],
    ["_claimPrice", 0, [0]]
];

private _asy_display = findDisplay 39400;
if (isNull _asy_display) exitWith {};

private _priceTag = _asy_display displayCtrl 39401;
private _vehicleInfo = _asy_display displayCtrl 39403;
_priceTag ctrlSetStructuredText parseText format ["<t size='0.8'>Claim Price: <t color='#8cff9b'>$%1</t> <t align='right'>Sell Price: <t color='#8cff9b'>$%2</t></t></t>", [_claimPrice] call life_fnc_numberText, [_sellPrice] call life_fnc_numberText];

private _mods = _vehicle getVariable ["ga_mods", [0,0,0,0,0,0,0,0,0]];

// Older vehicles may have been saved with fewer mod slots than the current schema - pad so nothing below reads undefined.
if (count _mods < 9) then {
    private _toAdd = 9 - (count _mods);
    for [{_i = 1}, {_i <= _toAdd}, {_i = _i + 1}] do {
        _mods pushBack 0;
    };
};

_mods params [
    "_vehAlarm",
    "_trunkMod",
    "_handlingMod",
    "_hornMod",
    "_nitrousMod",
    "_trackerMod",
    "_pStorageMod",
    "_lockpickMod",
    "_doorsMod"
];

private _vehicleModConfig = ["getConfig", [_className]] call life_fnc_vehicleModConfig;
//private _vehicleColor = _vehicle getVariable ["ga_vehicleColor", -1];
//private _curSkin = ["colorname", _className, _vehicleColor] call life_fnc_vehicleTextures;
private _fullHornCfg = [0] call life_fnc_hornCfg;
private _hornRow = _fullHornCfg param [_fullHornCfg findIf {(_x select 0) isEqualTo _hornMod}, ["", "Stock Horn"]];
private _curHorn = _hornRow param [1, "Stock Horn"];

private _formatString = format ["<t size='0.8'>Horn: %1<br/>", _curHorn];

{
    _x params ["_index", "_name", "_modArray"];

    if (_index isEqualTo 3) then { continue }; // skip horn thing weird shit.
    if (_index isEqualTo 8 && {!(_className in ["O_T_LSV_02_unarmed_F", "B_T_LSV_01_unarmed_F", "B_G_Offroad_01_armed_F", "B_G_Offroad_01_armed_F"])}) then {continue};

    private _currMod = _modArray param [(_mods select _forEachIndex), ["Error"]];

    private _currModText = ((_currMod select 0) splitString "-") select 0;

    _formatString = _formatString + format ["%1: %2<br/>", _name, _currModText];
} forEach _vehicleModConfig;

_formatString = _formatString + "</t>";

_vehicleInfo ctrlSetStructuredText parseText _formatString


 
