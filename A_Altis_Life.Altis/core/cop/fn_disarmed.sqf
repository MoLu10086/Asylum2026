// File: fn_disarmed.sqf
// Author: Paratus
// Description: Disarmed by a police officer.

// Init
params [
  ["_policeMan", objNull],
  ["_vehicle", objNull]
];

if (isNull _policeMan) exitWith {};
player setVariable ["ga_disarmed", true, true];

// Find dead gear info before removing
life_dead_gear params ["_primary", "_launcher", "_handgun", "_magazines", "_uniform", "_vest"];
private _weaponAccessories = [life_dead_gear select 8, life_dead_gear select 9];

// Remove items from player
{life_dead_gear set [_x select 0, _x select 1]} forEach [[0, ""], [1, ""], [2, ""], [3, []], [8, []], [9, []]];

// Check for suicide vest
if (_vest in ["V_HarnessOGL_brn", "V_HarnessOGL_gry","V_HarnessOGL_ghex_F"]) then {life_dead_gear set [5, ""]};

// Check for vehicle or police station
if (_vehicle isEqualType objNull) then {
	if (!isNull _vehicle) then {

		// Add items to police vehicle after they are removed from player
		{_vehicle addItemCargoGlobal [_x, 1]} forEach [_primary, _launcher, _handgun];
		{_vehicle addMagazineAmmoCargo [_x select 0, 1, _x select 1]} forEach _magazines;
		if (_vest in ["V_HarnessOGL_brn", "V_HarnessOGL_gry","V_HarnessOGL_ghex_F"]) then {_vehicle addItemCargoGlobal [_vest, 1]};
		{{_vehicle addItemCargoGlobal [_x, 1]} forEach _x} forEach _weaponAccessories;
	};
};

// Inform player
[[0,1,2], format ["Your weapons have been removed by officer %1.", name _policeMan]] call life_fnc_broadcast;
