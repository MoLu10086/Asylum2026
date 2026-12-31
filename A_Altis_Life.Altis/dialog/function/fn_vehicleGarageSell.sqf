#include "..\..\macro.h"
if (scriptAvailable(5)) exitWith {["Wait a few seconds before attempting to sell another vehicle.","basic"] spawn life_fnc_handleMessage;};
// File: fn_vehicleGarageSell
// Author: Jesse "tkcjesse"

disableSerialization;

if ((lbCurSel 100151) isEqualTo -1) exitWith {["You did not select a vehicle to sell from your garage!","basic"] spawn life_fnc_handleMessage; closeDialog 0;};
private _vehicle = lbData [100151, lbCurSel 100151];
_vehicle = parseSimpleArray _vehicle;
_vehicle params ["_classname", "_plate"];

private _vehCfgRow = ["getVehicleRowParsed","",_className] call life_fnc_vehicleConfig;
if (_vehCfgRow isEqualTo []) exitWith {};

private _sellPrice = round (_vehCfgRow select 8);
private _action = [
  format ["Are you sure you want to sell this vehicle for $%1?", [_sellPrice] call life_fnc_numberText],
  "Sell Vehicle",
  "Yes",
  "No"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};

private _playerUID = getPlayerUID player;
[[_playerUID, _plate, _sellPrice],"TON_fnc_srvSellVehicle", 2] spawn life_fnc_MP;
[["-VEHICLESOLD-", player, (profileName), format ["sold a %1 for $%2.", getText(configFile >> "CfgVehicles" >> _className >> "displayName"), [_sellPrice] call life_fnc_numberText]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

lbDelete [100151, lbCurSel 100151];
[format["You sold this vehicle for $%1", [_sellPrice] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
