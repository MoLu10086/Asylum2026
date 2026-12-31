// File: fn_srvSpikeStrip.sqf
// Author: Tonic
// Description: This is the server-side part of it which constantly monitors the spike strip and vehicles near it.

params [
	["_spikeStrip",objNull,[objNull]]
];

if (isNull _spikeStrip) exitWith {};
private _nearVehicles = [];

waitUntil {
	uiSleep 0.2;
	_nearVehicles = _spikeStrip nearEntities [["Car"], 5];
	!(_nearVehicles isEqualTo []) || isNull _spikeStrip;
};

if (isNull _spikeStrip) exitWith {};
private _vehicle = _nearVehicles select 0;

if (isNil "_vehicle") exitWith {deleteVehicle _spikeStrip;};
[_vehicle] remoteExec ["life_fnc_spikeStripEffect", _vehicle];
deleteVehicle _spikeStrip;
