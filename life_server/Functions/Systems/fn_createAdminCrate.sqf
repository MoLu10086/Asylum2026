// File: fn_createAdminCrate.sqf
// Author: WitZ
// Description: Create an admin crate
params [
	["_playerObject", objNull, [objNull]],
	["_cratePos", [0,0,0], [[]]],
	["_lootArray", [], [[]]]
];

if (isNull _playerObject) exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};
if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if ([_playerObject] call TON_fnc_isAdmin) exitWith {};
if (_lootArray isEqualTo [] || _cratePos isEqualTo [0,0,0]) exitWith {};

private _adminCrate = "I_E_CargoNet_01_ammo_F" createVehicle _cratePos;
waitUntil {uiSleep 0.5; !isNil "_adminCrate" && {!isNull _adminCrate}};

_adminCrate allowDammage false;
clearWeaponCargoGlobal _adminCrate;
clearMagazineCargoGlobal _adminCrate;
clearBackpackCargoGlobal _adminCrate;
clearItemCargoGlobal _adminCrate;
_adminCrate enableRopeAttach false;

_adminCrate setVariable ["ga_adminCrateSide", _lootArray select 1, true];

_adminCrate setObjectTextureGlobal [0, "#(argb,8,8,3)color(0,0,0,1)"];
_adminCrate setObjectTextureGlobal [2, "#(argb,8,8,3)color(0,0,0,1)"];

// Phys items
{
	_x params ["_classname", "_amount"];

	_adminCrate addItemCargoGlobal [_classname, _amount];
} forEach (_lootArray select 3);

// Virt items
_adminCrate setVariable ["ga_vinv", [(_lootArray select 4), 1000], true];