//	File: fn_garageBuyMods
//	Author: Jesse "tkcjesse"

life_modShopVehicle params [
	["_classname", "", [""]],
	["_plate", -2, [0]]
];
// Mod Array [alarm, vStorage, handling, hornID, nitrous, tracker, storage, lockpickResistance, qilin doors, skin, plate]
// last two do not belong in the mod array

private _startMods = life_modShopMods;
private _endMods = life_modShopChanges;
private _modCosts = life_modShopCosts;
private _updateMods = +_endMods;

_updateMods resize 9;

private _customPlate = _endMods select 10;
if (_customPlate isEqualTo "" && !(_startMods select 10 isEqualTo "")) then {_customPlate = _startMods select 10;};

if !(call life_subscribed) then {_customPlate = "";};

if (_classname isEqualTo "" || _plate isEqualTo -2) exitWith {};
if (_startMods isEqualTo [] || _endMods isEqualTo [] || _modCosts isEqualTo []) exitWith {};
if (_modCosts isEqualTo [0,0,0,0,0,0,0,0,0,0,0]) exitWith {};
if (_startMods isEqualTo _endMods) exitWith {};

// Process Purchase
private _cost = 0;
{_cost = _cost + _x;} forEach _modCosts;
if !([_cost] call life_fnc_debitCard) exitWith {};
if (_cost >= 3500) then {[6] call life_fnc_ClupdatePartial;};

// Update Cache Data
private _idx = life_garageData findIf {_plate in _x};
(life_garageData select _idx) set [10, _updateMods];

(life_garageData select _idx) set [8, _endMods select 9]; // Skin
(life_garageData select _idx) set [12, _endMods select 10]; // Custom Plate

[[getPlayerUID player, _classname, _plate, _updateMods, _endMods select 9, _customPlate, life_modShopIsGang, life_modShopGangID], "TON_fnc_updateVehicleMods", 2] call life_fnc_MP;

life_modShopIsGang = nil;
life_modShopGangID = nil;

closeDialog 0;