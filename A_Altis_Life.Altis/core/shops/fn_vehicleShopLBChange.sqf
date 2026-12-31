#include "..\..\macro.h"
// File: fn_vehicleShopLBChange.sqf
// Author: Tonic
// Description: Called when a new selection is made in the list box and displays various bits of information about the vehicle.
params [
	"_control",
	"_index"
];

disableSerialization;

life_veh_shop params [
	"_shopVar",
	"_spawnPoints",
	"_shopFlag",
	""
];

private _classname = _control lbData _index;
// Figure out vehicle cfg information
private _vehCfgRow = ["getVehicleRowParsed","",_classname] call life_fnc_vehicleConfig;
private _basePurchasePrice = _vehCfgRow select 7;
private _vehBasePrice = _vehCfgRow select 7;
private _vehSellPrice = _vehCfgRow select 8;
private _vehGarageFee = _vehCfgRow select 9;
private _vehTrunkSpace = _vehCfgRow select 10;


([_basePurchasePrice, _shopVar] call life_fnc_getVehicleBuyPrice) params [
	["_price", 0, [0]]
];

private _vehicleInfo = [_classname] call life_fnc_fetchVehInfo;

// Controls
private _display = findDisplay 100100;
private _vehicleTitle = _display displayCtrl 100104;
private _detailsText = _display displayCtrl 100103;
private _skinsList = _display displayCtrl 100105;
private _purchaseButton = _display displayCtrl 100107;

// Toggle purchase button
_purchaseButton ctrlEnable !(_index isEqualTo -1);
private _talentRequired = ["talentCheck", "", _classname] call life_fnc_vehicleConfig;
if (_talentRequired isEqualTo "") then {
	_purchaseButton buttonSetAction "[] spawn life_fnc_vehicleShopBuy;";
} else {
	_purchaseButton buttonSetAction (format ['["You require the %1 talent before being able to purchase this vehicle.","basic"] spawn life_fnc_handleMessage',_talentRequired]);
};

// Update vehicle title
private _message = parseText format ["<t size='0.40'>&#160;</t><br/><img image='%2' size='1.15'/> | %1", _vehicleInfo select 3, _vehicleInfo select 2];
_vehicleTitle ctrlSetStructuredText _message;

// Vehicle QTY (avail on market)
private _quantity = -1;
private _available = switch (_quantity) do {
	case -1: {"<t color='#00ff00'>Unlimited</t>"};
	case 0: {"<t color='#ff0000'>HIGH DEMAND</t>"};
	default {format["<t color='#ffe100'>%1 remaining</t>", _quantity]};
};

// Vehicle details
private _asyVehdetails = "";
{
	_x params ["_title", "_value"];
	_asyVehdetails = _asyVehdetails + format["%1: %2<br/><t size='0.25'>&#160;</t><br/>", _title, _value];
} forEach [
	["Purchase Price", format ["<t color='#8cff9b'>$%1</t>", [_price] call life_fnc_numberText]],
	["Quantity Available", _available],
	["Sellback Price", format ["$%1",[_vehSellPrice] call life_fnc_numberText]],
	["Garage Fee", format ["$%1",[_vehGarageFee] call life_fnc_numberText]],
	["Max Speed", format ["%1 km/h",_vehicleInfo select 8]],
	["Passenger Seats", (([_classname, true] call BIS_fnc_crewCount)-1)],
	["Trunk Capacity", if (_vehTrunkSpace >= 1) then {format["%1",[_vehTrunkSpace] call life_fnc_numberText]} else {"None"}],
	["Fuel Capacity", format ["%1 litres",[_vehicleInfo select 12] call life_fnc_numberText]],
	["Armor Rating", _vehicleInfo select 9]
];

_detailsText ctrlSetStructuredText parseText format ["<t size='0.90'>%1</t>",_asyVehdetails];

lbClear _skinsList;

private _textures = ["ownedTextures", _className] call life_fnc_vehicleTextures;
private _index = -1;

{
	_index = lbAdd [100105, _x select 1];
	lbSetValue [100105, _index, _x select 0];
} forEach _textures;

// Toggle vehicle skins list
_skinsList ctrlEnable ((lbSize _skinsList) >= 1);
_skinsList lbSetCurSel 0;
