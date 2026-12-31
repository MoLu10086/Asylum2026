// File: fn_chopShopMenu.sqf
// Author: Tonic
// Description: Opens & initializes the chop shop menu.

private _playercut = 0.6; //Base Chop rate

if (life_action_in_use) exitWith {["An action is already being processed...", "basic"] spawn life_fnc_handleMessage};
if (player getVariable ["ga_restrained",false]) exitWith {};
if (player getVariable ["ga_surrendered",false]) exitWith {};
disableSerialization;

private _nearVehicles = nearestObjects [getMarkerPos (_this select 3),["Car","Truck","Air","Ship"],25];
if (_nearVehicles isEqualTo []) exitWith { titleText["There are no vehicles near to sell.","PLAIN DOWN"]; };
if (call life_fnc_isDominationActive) exitWith { titleText["You can't sell vehicles during domination!","PLAIN DOWN"]; };

["Chop_Shop"] call life_fnc_createDialog;
private _display = findDisplay 39400;
private _list = _display displayCtrl 39402;

{
	if (alive _x && crew _x isEqualTo []) then {
		private _className = typeOf _x;
		private _displayName = getText(configFile >> "CfgVehicles" >> _className >> "displayName");
		private _picture = getText(configFile >> "CfgVehicles" >> _className >> "picture");

		private _index = _list lbAdd _displayName;
		_list lbSetPicture [_index, _picture];
		_list lbSetData [_index, (netId _x)];
	};
} forEach _nearVehicles;
