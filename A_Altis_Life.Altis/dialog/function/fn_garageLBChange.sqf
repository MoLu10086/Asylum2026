#include "..\..\macro.h"
// File: fn_garageLBChange.sqf
// Author: Tonic
// Description: Can't be bothered to answer it.. Already deleted it by accident..
disableSerialization;
params [
	"_control",
	"_index"
];

// Fetch some information.
private _dataArr = parseSimpleArray (_control lbData _index);
private _className = _dataArr select 0;
private _vehicleColor = [_className,_dataArr select 1] call life_fnc_vehicleColorStr;
private _vehicleInfo = [_className] call life_fnc_fetchVehInfo;
private _trunkSpace = [_className] call life_fnc_vehicleConfig;
private _retrievePrice = [_className, call life_garage_prices] call life_fnc_index;
private _sellPrice = [_className, call life_garage_sell] call life_fnc_index;

_retrievePrice = if (_retrievePrice isEqualTo -1) then {1000} else {(call (life_garage_prices) select _retrievePrice) select 1;};
_sellPrice = if (_sellPrice isEqualTo -1) then {1000} else {(call(life_garage_sell) select _sellPrice) select 1;};

(getControl(2800,2803)) ctrlSetStructuredText parseText format [
	("Retrieval Price:")+ " <t color='#8cff9b'>$%1</t><br/>
	" +("Sell Price:")+ " <t color='#8cff9b'>$%2</t><br/>
	" +("Color:")+ " %8<br/>
	" +("Max Speed:")+ " %3 km/h<br/>
	" +("Horse Power:")+ " %4<br/>
	" +("Passenger Seats:")+ " %5<br/>
	" +("Trunk Capacity:")+ " %6<br/>
	" +("Fuel Capacity:")+ " %7
	",
	[_retrievePrice] call life_fnc_numberText,
	[_sellPrice] call life_fnc_numberText,
	_vehicleInfo select 8,
	_vehicleInfo select 11,
	_vehicleInfo select 10,
	if (_trunkSpace isEqualTo -1) then {"None"} else {_trunkSpace},
	_vehicleInfo select 12,
	_vehicleColor
];
