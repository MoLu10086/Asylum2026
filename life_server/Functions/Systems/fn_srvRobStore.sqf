/*
	File: fn_robStore.sqf
	Author: Paratus

	Description:
	Rob the targeted NPC
*/

params [
	["_robber",objNull,[objNull]],
	["_unit",objNull,[objNull]]
];

if (isNull _robber || isNull _unit) exitWith {};

private _r = round (random 500);
private _marker = createMarkerLocal [format ["robMarker%1", _r], position _unit];
_marker setMarkerShapeLocal "ICON";
_marker setMarkerTypeLocal "mil_dot";
_marker setMarkerColorLocal "ColorRed";
_marker setMarkerText format ["Robbery %1", name _robber];

for "_i" from 1 to 100 step 1 do {
  if (_i >= 100) exitWith {};
  if !(alive _robber) exitWith {};
  if !(isNull objectParent _robber) exitWith {};
  if (_robber getVariable ["ga_restrained", false]) exitWith {};
  if ((_robber distance _unit) > 15) exitWith {};
	uiSleep 3;
};

deleteMarker _marker;
