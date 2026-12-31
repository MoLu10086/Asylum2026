// File: fn_createEventRebelCrate.sqf
// Description: Creates a free rebel crate for admin-run events
params [
	["_playerObject", objNull, [objNull]],
	["_cratePos", [0,0,0], [[]]]
];

if (isNull _playerObject) exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};
if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if ([_playerObject] call TON_fnc_isAdmin) exitWith {};
if (_cratePos isEqualTo [0,0,0]) exitWith {};

private _crate = "B_supplyCrate_F" createVehicle _cratePos;
waitUntil {uiSleep 0.5; !isNil "_crate" && {!isNull _crate}};

_crate allowDamage false;
clearWeaponCargoGlobal _crate;
clearMagazineCargoGlobal _crate;
clearBackpackCargoGlobal _crate;
clearItemCargoGlobal _crate;
_crate enableRopeAttach false;

// Tagged so DELETE (1KM) on the Vehicles tab can clean it up, and so the
// scroll menu only shows the event shops on crates spawned this way.
_crate setVariable ["ga_adminVehicle", true, true];
_crate setVariable ["ga_eventRebelCrate", true, true];

["Event Rebel Crate spawned. Delete it with DELETE (1KM) on the Vehicles tab when the event is over.", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner, false];
