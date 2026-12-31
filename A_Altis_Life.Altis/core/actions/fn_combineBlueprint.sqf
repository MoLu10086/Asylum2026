// File: fn_combineBlueprint.sqf
// Author: Jesse "tkcjesse"
// Description: Combines blueprint fragments into a completed blueprint at the Blueprint Workshop NPC.

params [
	["_complete", "", [""]]
];

// [completed blueprint, [[fragment, count], ...]] -- add a line here to make another blueprint combinable.
private _recipes = [
	["bp_huronC", [["bp_huronF1", 1], ["bp_huronF2", 1], ["bp_huronF3", 1]]]
];

private _recipe = _recipes param [_recipes findIf {(_x select 0) isEqualTo _complete}, []];
if (_recipe isEqualTo []) exitWith {};
_recipe params ["", "_fragments"];

if !(playerSide isEqualTo civilian) exitWith {["Only civilians can combine blueprints.", "basic"] spawn life_fnc_handleMessage;};
if !(isNull objectParent player) exitWith {["You cannot do this from within a vehicle.", "basic"] spawn life_fnc_handleMessage;};
if (life_action_in_use) exitWith {};

private _completeName = ["getName", _complete] call life_fnc_blueprintCfg;
private _maxHeld = ["getMaxHeld", _complete] call life_fnc_blueprintCfg;

private _fnc_held = {missionNamespace getVariable [format ["life_inv_%1", _this], 0]};

// Names the pieces you are short of, rather than just refusing
private _fnc_missing = {
	_fragments select {(_x select 0) call _fnc_held < (_x select 1)}
		apply {format ["%1x %2", (_x select 1) - ((_x select 0) call _fnc_held), ["getName", _x select 0] call life_fnc_blueprintCfg]}
};

private _missing = [] call _fnc_missing;
if !(_missing isEqualTo []) exitWith {
	[format ["You are still missing %1.", _missing joinString ", "], "basic"] spawn life_fnc_handleMessage;
};

if ((_complete call _fnc_held) >= _maxHeld) exitWith {
	[format ["You cannot carry any more than %1x %2.", _maxHeld, _completeName], "basic"] spawn life_fnc_handleMessage;
};

private _summary = (_fragments apply {format ["%1x %2", _x select 1, ["getName", _x select 0] call life_fnc_blueprintCfg]}) joinString ", ";

private _action = [
	format ["Combine %1 into a %2? The fragments are consumed.", _summary, _completeName],
	"Combine Blueprint Fragments",
	"Combine",
	"Cancel"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};

// Re-check, the dialog is not instant and nothing above held a lock
_missing = [] call _fnc_missing;
if !(_missing isEqualTo []) exitWith {[format ["You are no longer holding %1.", _missing joinString ", "], "basic"] spawn life_fnc_handleMessage;};
if ((_complete call _fnc_held) >= _maxHeld) exitWith {[format ["You cannot carry any more than %1x %2.", _maxHeld, _completeName], "basic"] spawn life_fnc_handleMessage;};

// Award first, so a failed add cannot eat the fragments
if !([true, _complete, 1] call life_fnc_handleInv) exitWith {["You do not have room for the completed blueprint.", "basic"] spawn life_fnc_handleMessage;};
{[false, _x select 0, _x select 1] call life_fnc_handleInv;} forEach _fragments;

[format ["You pieced together a %1. The black market can build from it.", _completeName], "basic"] spawn life_fnc_handleMessage;

[["-BLUEPRINT-", player, (profileName), format ["combined %1 into 1x %2.", _fragments, _complete]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
