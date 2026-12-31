#include "..\..\macro.h"
if (scriptAvailable(5)) exitWith {["Wait a few seconds before insuring another vehicle!","basic"] spawn life_fnc_handleMessage;};
// File: fn_vehicleGarageInsure.sqf
// Author: friedrice
// Description: Buys insurance on a vehicle sitting in the player's garage. Cover costs what the vehicle sells for and pays out once - a destroyed vehicle comes back repaired and uninsured. Chopped or claimed vehicles never come back, see TON_fnc_clean1up.

if ((lbCurSel 100151) isEqualTo -1) exitWith {["You did not select a vehicle to insure!", "basic"] spawn life_fnc_handleMessage;};

params ["_selectedVehicleData"];

_selectedVehicleData params [
	"_classname",
	"_plate",
	"_color",
	"_insured",
	"_mods",
	"_vehWear",
	"_customPlate",
	"_alive"
];

if (_alive isEqualTo 0) exitWith {["This vehicle is destroyed and can no longer be insured.", "basic"] spawn life_fnc_handleMessage;};
if (_insured isEqualTo 1) exitWith {["This vehicle is already insured.", "basic"] spawn life_fnc_handleMessage;};

// Half the sale price, from the same config case the garage title quotes, so the number on screen is the number charged.
private _price = ["getInsurancePrice", "", _classname] call life_fnc_vehicleConfig;
if (_price <= 0) exitWith {["This vehicle cannot be insured.", "basic"] spawn life_fnc_handleMessage;};

private _displayName = getText (configFile >> "CfgVehicles" >> _classname >> "displayName");

if (life_atmcash < _price) exitWith {
	[format ["You need $%1 in the bank to insure your %2.", [_price] call life_fnc_numberText, _displayName], "basic"] spawn life_fnc_handleMessage;
};

// One sentence, no escapes - SQF strings have no newline escape, so the old text printed it literally.
private _action = [
	format ["Insure your %1 for $%2? If it is destroyed it returns to your garage fully repaired. Chopped or claimed vehicles are gone for good.", _displayName, [_price] call life_fnc_numberText],
	"Insure Vehicle",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {["You chose not to insure your vehicle.", "basic"] spawn life_fnc_handleMessage;};

// Kept so the server can put it back if it refuses the request - otherwise a rejected insure silently eats the money.
private _bankBefore = life_atmcash;

life_atmcash = life_atmcash - _price;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClupdatePartial;

[[player, _plate, _displayName, _price, _bankBefore], "TON_fnc_vehicleInsure", 2] spawn life_fnc_MP;
closeDialog 0;
