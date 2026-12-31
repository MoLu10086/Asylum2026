// File: fn_blueprintRoll.sqf
// Author: Jesse "tkcjesse"
// Description: Rolls the blueprint drop table for an activity and awards at most one
//              blueprint. Safe to call on every successful action tick - it exits
//              cheaply when the source is disabled or the player is on cooldown.
//
// Usage: ["gather_mine"] call life_fnc_blueprintRoll;
//        ["searchwreck", 2] call life_fnc_blueprintRoll;   // double odds this tick
//
// Returns: the blueprint awarded, or "" if nothing dropped.

params [
	["_source", "", [""]],
	["_multiplier", 1, [0]]
];

if (_source isEqualTo "" || _multiplier <= 0) exitWith {""};
if (isNull player || !alive player) exitWith {""};

// No arrested check. Nothing rolls from a jail activity any more, so add one here if that
// ever matters; otherwise switch a whole activity off with enabled = 0 in the config.

if (isNil "life_blueprintLastDrop") then {life_blueprintLastDrop = -1e6};

private _cooldown = ["getDropCooldown"] call life_fnc_blueprintCfg;
if ((diag_tickTime - life_blueprintLastDrop) < _cooldown) exitWith {""};

private _dropTable = ["getDropTable", _source] call life_fnc_blueprintCfg;
if (_dropTable isEqualTo []) exitWith {""};

// Rolls every blueprint that can drop here independently, then awards one of the winners.
private _winners = [];

{
	_x params ["_blueprint", "_chance"];

	if (random 100 < (_chance * _multiplier)) then {
		private _held = missionNamespace getVariable [format ["life_inv_%1", _blueprint], 0];

		if (_held < (["getMaxHeld", _blueprint] call life_fnc_blueprintCfg)) then {
			_winners pushBack _blueprint;
		};
	};
} forEach _dropTable;

if (_winners isEqualTo []) exitWith {""};

private _blueprint = selectRandom _winners;

// Blueprints weigh 1, so a full Y inventory genuinely fails here. Say so rather than
// losing a rare find silently. The cooldown is not stamped, so a later tick can still land.
if !([true, _blueprint, 1] call life_fnc_handleInv) exitWith {
	[format ["You found a %1 but had no room to carry it.", ["getName", _blueprint] call life_fnc_blueprintCfg], "basic"] spawn life_fnc_handleMessage;
	""
};

life_blueprintLastDrop = diag_tickTime;

private _name = ["getName", _blueprint] call life_fnc_blueprintCfg;
private _sourceName = ["getSourceName", _source] call life_fnc_blueprintCfg;

[format ["You found a %1 while working the %2. It weighs nothing - hold on to it, the factory will want it.", _name, _sourceName], "basic"] spawn life_fnc_handleMessage;

// TODO: track finds via life_fnc_statArrUpdate once a "blueprints_found" stat column
// exists - statArrUpdate silently drops anything not in fn_statsConfig's list.

_blueprint
