// File: fn_blueprintCfg.sqf
// Author: Jesse "tkcjesse"
// Description: Accessor for CfgBlueprints. Nothing outside this file should read
//              the blueprint config directly.

params [
	["_mode", "", [""]],
	["_toFind", "", [""]]
];

if (_mode isEqualTo "") exitWith {nil};

private _config = missionConfigFile >> "CfgBlueprints";
private _blueprintCfg = _config >> "Blueprints";
private _sourceCfg = _config >> "Sources";

// Callers pass either the short name ("bp_armorPlating") or the inventory variable
// ("life_inv_bp_armorPlating"), matching how life_fnc_virtItemCfg accepts both.
private _shortName = {
	if ((_this select [0, 9]) isEqualTo "life_inv_") then {_this select [9]} else {_this};
};

private _return = nil;

switch (_mode) do {
	// Every blueprint class name, e.g. ["bp_armorPlating", ...]
	case "getBlueprints": {
		_return = ("true" configClasses _blueprintCfg) apply {configName _x};
	};

	case "getName": {
		private _class = _toFind call _shortName;
		_return = getText (_blueprintCfg >> _class >> "displayName");
	};

	case "getIcon": {
		private _class = _toFind call _shortName;
		_return = getText (_blueprintCfg >> _class >> "icon");
	};

	case "getRarity": {
		private _class = _toFind call _shortName;
		private _rarity = getText (_blueprintCfg >> _class >> "rarity");
		_return = [_rarity, "common"] select (_rarity isEqualTo "");
	};

	case "getMaxHeld": {
		private _class = _toFind call _shortName;
		private _max = getNumber (_blueprintCfg >> _class >> "maxHeld");
		// An unset or nonsense maxHeld would silently cap the blueprint at zero.
		_return = [_max, 10] select (_max <= 0);
	};

	case "isBlueprint": {
		private _class = _toFind call _shortName;
		_return = isClass (_blueprintCfg >> _class);
	};

	// {source id, raw chance} for one blueprint, before any multipliers.
	case "getSources": {
		private _class = _toFind call _shortName;
		_return = getArray (_blueprintCfg >> _class >> "sources");
	};

	case "isSourceEnabled": {
		_return = (isClass (_sourceCfg >> _toFind)) && {(getNumber (_sourceCfg >> _toFind >> "enabled")) isEqualTo 1};
	};

	case "getSourceName": {
		_return = getText (_sourceCfg >> _toFind >> "displayName");
	};

	/*
		The drop table for a source: [[blueprint, effective % chance], ...] with the
		source and global multipliers already folded in. Returns [] when the source
		is unknown or switched off, so callers can roll the result unconditionally.
	*/
	case "getDropTable": {
		if !(["isSourceEnabled", _toFind] call life_fnc_blueprintCfg) exitWith {_return = []};

		private _sourceMultiplier = getNumber (_sourceCfg >> _toFind >> "multiplier");
		if (_sourceMultiplier <= 0) then {_sourceMultiplier = 1};

		private _globalMultiplier = getNumber (_config >> "dropChanceMultiplier");
		if (_globalMultiplier < 0) then {_globalMultiplier = 1};

		private _table = [];

		{
			private _class = configName _x;

			{
				_x params [["_source", "", [""]], ["_chance", 0, [0]]];

				if (_source isEqualTo _toFind && _chance > 0) exitWith {
					_table pushBack [_class, _chance * _sourceMultiplier * _globalMultiplier];
				};
			} forEach (getArray (_x >> "sources"));
		} forEach ("true" configClasses _blueprintCfg);

		_return = _table;
	};

	case "getDropCooldown": {
		private _cooldown = getNumber (_config >> "dropCooldown");
		_return = [_cooldown, 0] select (_cooldown < 0);
	};

	/*
		Blueprints as virtual item rows for life_fnc_virtItemCfg, so the item list has
		a single source of truth. Weight defaults to 1, so unlike the original design they
		do cost carry space and do appear in life_invMonVars (see virtItemCfg case 3).

		buyPrice (index 7) is the only price a blueprint can carry, so a shop in
		CfgVirtualShops can stock one. It defaults to -1, which is unbuyable. Sell,
		market and exchange prices stay -1 always, so blueprints can never be cashed out.
	*/
	case "getVirtItems": {
		_return = ("true" configClasses _blueprintCfg) apply {
			private _buy = if (isNumber (_x >> "buyPrice")) then {getNumber (_x >> "buyPrice")} else {-1};
			private _weight = if (isNumber (_x >> "weight")) then {getNumber (_x >> "weight")} else {1};

			[
				configName _x,
				getText (_x >> "displayName"),
				_weight,
				-1,
				-1,
				-1,
				-1,
				_buy,
				-1,
				-1,
				getText (_x >> "icon")
			]
		};
	};
};

_return
