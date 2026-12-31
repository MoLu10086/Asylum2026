#include "..\..\macro.h"
if (scriptAvailable(5)) exitWith {["Wait a few seconds before trying to repair/refuel another vehicle!","basic"] spawn life_fnc_handleMessage;};
// File: fn_gangGarageRepairRefuel.sqf
// Author: Mr. Slick
// Description: Starts the process of repairing/refueling a vehicle in players garage

if ((lbCurSel 10301) isEqualTo -1) exitWith {["You did not select a vehicle to repair from your garage!","basic"] spawn life_fnc_handleMessage; };

params ["_selectedVehicleData"];

_selectedVehicleData params [
	"_classname",
	"_plate",
	"_color",
	"_insured",
	"_mods",
	"_vehWear",
	"_customPlate"
];

_vehWear params ["_currentVehDamage", "_currentVehFuelPercent", "_currentVehArmour"];

if (_currentVehFuelPercent > 0.9 && _currentVehDamage < 0.75) exitWith {["You can't repair/refuel vehicles that have more than 90% tank capacity full and have less than 75% damage!", "basic"] spawn life_fnc_handleMessage; };

// Init
private _vehInfo = [_classname] call life_fnc_fetchVehInfo;
private _maxFuelCapacity = _vehInfo select 12;
private _litersNeeded = (_maxFuelCapacity * _currentVehFuelPercent);
private _repairPrice = round ((_litersNeeded * 6) + 150); // ($6 per liter * amount needed) + $150 repair fee

if (life_atmcash < _repairPrice) exitWith {["You can't afford to repair/refuel your vehicle!", "basic"] spawn life_fnc_handleMessage;};

private _action = [
  format ["Would you like to repair/refuel your gang's %1 for $%2?", getText(configFile >> "CfgVehicles" >> _className >> "displayName"), [_repairPrice] call life_fnc_numberText],
  "Repair & Refuel Gang Vehicle",
  "Yes",
  "No"
] call BIS_fnc_guiMessage;
if !(_action) exitWith {["You chose not to repair/refuel your gang's vehicle!", "basic"] spawn life_fnc_handleMessage;};

life_atmcash = life_atmcash - _repairPrice;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClupdatePartial;

// Send to server
[[_plate, getPlayerUID player, getText(configFile >> "CfgVehicles" >> _className >> "displayName"), [_repairPrice] call life_fnc_numberText, true, (life_gang_data param [0, -1])], "TON_fnc_vehicleRepairSRV", 2] spawn life_fnc_MP;
closeDialog 0;
