// File: fn_slingParachute.sqf
// Author: Henry
// Description: Create safety parachute for slingloaded objects. Fired from the RopeBreak handler on the helicopter's owner, which may not own the cargo.

params ["_vehicle", "_rope", "_cargo"];

if ((isNull _cargo) || (isNull _vehicle) || (!alive _cargo) || (!alive _vehicle)) exitWith {};

// Hand off to the machine simulating the cargo before touching its physics
if !(local _cargo) exitWith {_this remoteExec ["life_fnc_slingParachute", _cargo]};

// Safety margin
waitUntil {uiSleep 0.5; ((_vehicle distance _cargo) >= 20);};
uiSleep (random 2);

if (((getPosATL _vehicle) select 2) < 100) exitWith {};

// Everything can change during those sleeps
if ((isNull _cargo) || (!alive _cargo)) exitWith {};

// Create exactly 1 parachute
if !(isNull (attachedTo _cargo)) exitWith {};
if !((attachedObjects _cargo) isEqualTo []) exitWith {};
if !(nearestObjects [_cargo, ["B_Parachute_02_F"], 30] isEqualTo []) exitWith {};

// CAN_COLLIDE keeps the engine from shuffling it to a "free" spot on the way in
private _parachute = createVehicle ["B_Parachute_02_F", getPosATL _cargo, [], 0, "CAN_COLLIDE"];
_parachute setPosATL (getPosATL _cargo);
_parachute setVelocity (velocity _cargo);

// Half the cargo's own height, so it hangs just under the canopy rather than through it.
// boundingBoxReal's third element is the bounding SPHERE DIAMETER, not the height - using it hung big vehicles metres up inside the canopy.
(boundingBoxReal _cargo) params ["_bbMin", "_bbMax"];
private _cargoHeight = (_bbMax select 2) - (_bbMin select 2);

_cargo attachTo [_parachute, [0, 0, (_cargoHeight / 2) - 0.25]];

// Cut it loose on landing, or the cargo stays welded to a canopy the engine eventually cleans up.
[_cargo, _parachute] spawn {
	params ["_cargo", "_parachute"];

	waitUntil {
		uiSleep 0.5;
		(isNull _cargo) || (isNull _parachute) || (!alive _cargo) || (((getPosATL _cargo) select 2) < 2)
	};

	if (!isNull _cargo && {!isNull (attachedTo _cargo)}) then {
		detach _cargo;
	};

	if !(isNull _parachute) then {
		[[_parachute, 60], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;
	};
};
