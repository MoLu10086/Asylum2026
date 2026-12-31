// File: fn_speedBomb.sqf
// Author: Paratus
// Description: Attaches a speed bomb to a vehicle.

private _vehicle = cursorObject;

if !(_vehicle isKindOf "LandVehicle") exitWith {["You cannot add a speed bomb to this.", "basic"] spawn life_fnc_handleMessage;};
if ([player] call life_fnc_inDomSafezone) exitWith {["You cannot attach a speed bomb inside the domination safezone!", "basic"] spawn life_fnc_handleMessage;};
if (player distance _vehicle > 7) exitWith {["You need to be within 7 meters!", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_surrendered",false]) exitWith {["How do you expect to arm a bomb with your hands up there!?", "basic"] spawn life_fnc_handleMessage;};
if (_vehicle getVariable ["ga_Speedbombed",false]) exitWith {["This vehicle already has a speedbomb on it. More would be overkill!", "basic"] spawn life_fnc_handleMessage;};
if !(playerSide isEqualTo civilian) exitWith {};
if !([false,"speedbomb",1] call life_fnc_handleInv) exitWith {};

closeDialog 0;

life_action_in_use = true;
player playMoveNow "AinvPknlMstpSnonWnonDnon_medic_1";
life_action_in_use = false;

if (player distance _vehicle > 7) exitWith {
	titleText["The vehicle moved too far away to arm the speedbomb!","PLAIN DOWN"];
	[true,"speedbomb",1] call life_fnc_handleInv;
};

uiSleep 3.5;
titleText ["You have attached an armed speed bomb to this vehicle.","PLAIN DOWN"];
life_side_exp = life_side_exp + 25;

(_vehicle getVariable ["ga_dbInfo", []]) params [
	["_vehOwner", "", [""]],
	["_plate", -1, [0]]
];

[["-SPEEDBOMB-", player, profileName, format ["attached a speedbomb to a %1, Plate: %2, belonging to %3, POS: %4.", (getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")), _plate, _vehOwner, getPosATL _vehicle]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

private _damageRadius = 10;

[_vehicle, _damageRadius] spawn{
	params ["_vehicle", "_damageRadius"];
	_vehicle setVariable ["ga_Speedbombed", true, true];

	waitUntil {(speed _vehicle) > 70};

	private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 10};
	[[_vehicle, "caralarm"], "life_fnc_playSound", _toSend] spawn life_fnc_MP;

	["A speed bomb you planted on a vehicle has just become active!", "basic"] spawn life_fnc_handleMessage;
	[[2, "A speed bomb has been activated on this vehicle and will detonate when your speed drops below 50km/h!"], "life_fnc_broadcast", crew _vehicle] spawn life_fnc_MP;

	waitUntil {(speed _vehicle) < 50};

	[["explosive_terrorism", player], "TON_fnc_wantedAdd", 2] spawn life_fnc_MP;

	(_vehicle getVariable ["ga_dbInfo", []]) params [
		["_vehOwner", "", [""]],
		["_plate", -1, [0]]
	];

	[["-SPEEDBOMB-", player, profileName, format ["detonated their speedbomb attached to a %1, Plate: %2, belonging to %3, POS: %4.", (getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")), _plate, _vehOwner, getPosATL _vehicle]], "TON_fnc_logIt", 2, false, false] call life_fnc_MP;

	private _bomb = "Bo_Mk82" createVehicle [0,0,9999];
	private _asy_pos = getPosATL _vehicle;
	_bomb setPosATL _asy_pos;
	_bomb setVelocity [100,0,0];

	private _nearVehicles = nearestObjects [_vehicle, ["Car", "Truck", "Air", "Ship"], _damageRadius];
	{
		private _asy_dmg = _x;
		_asy_dmg setDamage 1;
	} forEach _nearVehicles;

	private _copCount = count (allPlayers select {side _x isEqualTo west && ((_x distance _vehicle) < 15)});
	if (_copCount > 0) then {
		["civ_cops_speedbombed", _copCount] call life_fnc_statArrUpdate;
	};

	["A speed bomb you planted on a vehicle has DETONATED!", "basic"] spawn life_fnc_handleMessage;
	[[0, format ["A speed bomb planted by %1 has detonated!", profileName]], "life_fnc_broadcast", -2] spawn life_fnc_MP;
	["speedbomb", 1] call life_fnc_statArrUpdate;
};
