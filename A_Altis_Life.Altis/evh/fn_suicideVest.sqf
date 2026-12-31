// File: fn_suicideVest.sqf
// Author: Gnashes
// Description: Voluntarily (or involuntarily) detonates a player's suicide vest.

params [
	["_type", "self", [""]],
	["_source", nil, [objNull, nil]],
	["_unit", player, [objNull]]
];

if ((vehicle player isKindOf "Steerable_Parachute_F") || !(vest player in ["V_HarnessOGL_brn", "V_HarnessOGL_gry","V_HarnessOGL_ghex_F"])) exitWith {};
if ((player getVariable ["ga_surrendered", false]) && {_type isEqualTo "self"}) exitWith {["The detonator isn't up in the air bro.", "basic"] spawn life_fnc_handleMessage;};
if ((player getVariable ["ga_restrained", false]) && {_type isEqualTo "self"}) exitWith {["You can't reach the detonator to join Allah!", "basic"] spawn life_fnc_handleMessage;};
if ((_type isEqualTo "self") && {!(isNull objectParent player)}) exitWith {["You cannot detonate your vest from within a vehicle.", "basic"] spawn life_fnc_handleMessage;};
if (!((animationState player find "halofreefall") isEqualTo -1) && (_type isEqualTo "self")) exitWith {["You cannot reach the detonator if you're free falling!", "basic"] spawn life_fnc_handleMessage;};
if ((SRV_dominationEvent select 0) && (player inPolygon life_polygonDomination)) exitWith {["You cannot detonate this in the domination zone!", "basic"] spawn life_fnc_handleMessage;};
if ((player getVariable ["ga_arrested", false])) exitWith {["How did you smuggle this in here?", "basic"] spawn life_fnc_handleMessage;};
if (position _unit inPolygon life_athiraCasino) exitWith  {["You cannot detonate this in the casino!", "basic"] spawn life_fnc_handleMessage;};

private _pos = if (surfaceIsWater (getPosATL player)) then {getPosASL player} else {getPosATL player};

if (_type isEqualTo "self" && {_pos select 2 > 25 || (getPos player) select 2 > 4}) exitWith {["You cannot detonate your vest when not on the ground.", "basic"] spawn life_fnc_handleMessage;};

if (_type isEqualTo "shot" && {(getPosATL player) select 2 > 20}) exitWith {
	private _asy_dmg = vehicle player;
	_asy_dmg setDamage 1;
	[[0, format ["%1 was shot by %2 causing their suicide vest to explode!", profileName, name _source]], "life_fnc_broadcast", -2, false, false] spawn life_fnc_MP;
	life_dead_gear set [5, ""];
};

removeVest player;
private _bomb = "Bo_Mk82";
private _vest = vest player;

if ((_type isEqualTo "shot") && !(isNull objectParent player)) then {_unit = vehicle player};
private _test = _bomb createVehicle [0, 0, 9999];
private _asy_pos = getPosATL _unit;
_test setPosATL _asy_pos;

private _asy_velocity = if (isNull objectParent player) then {[10, 0, 0]} else {[100, 0, 0]};
_test setVelocity _asy_velocity;

private _damageRadius = 10;
private _nearVehicles = nearestObjects [_unit, ["Car", "Truck", "Air", "Ship"], _damageRadius];
{ _x setDamage 1;} forEach _nearVehicles;

private _asy_dmg = player;
if (alive player) then {_asy_dmg setDamage 1;};
life_dead_gear set [5, ""];

if (_type isEqualTo "self") then {
	[["suicide_bomber", player], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP;
	[[0, format ["%1 has detonated their suicide vest.", profileName]], "life_fnc_broadcast", -2, false, false] spawn life_fnc_MP;
};

if (_type isEqualTo "shot") then {
	[[0, format ["%1 was shot by %2 causing their suicide vest to explode!", profileName, name _source]], "life_fnc_broadcast", -2, false, false] spawn life_fnc_MP;
	if (group player isEqualTo group _source) then {
		[["explosive_terrorism", player], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP;
	};
};

private _copCount = count (allPlayers select {side _x isEqualTo west && ((_x distance _unit) < 15)});
if (_copCount > 0) then {
	["civ_cops_vested", _copCount] call life_fnc_statArrUpdate;
};

["sui_vests", 1] call life_fnc_statArrUpdate;

player setVariable ["ga_suicideVestDeath", true, true];

[["-SUICIDEVEST-", _unit, (name _unit), format ["detonated their suicide vest (%1), POS: %2.", _type, (getPos _unit)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;