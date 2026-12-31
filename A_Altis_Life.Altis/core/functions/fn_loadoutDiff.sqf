// File: fn_loadoutDiff.sqf
// Author: Asylum
// Description: Tops a player up to a loadout instead of stripping them - only what they are missing is added, anything the loadout does not name is left alone.
// Magazines go by type: spent spares of those types are binned, and the chambered mag is refilled rather than counted as missing.
// Params:
//   0: ARRAY  - loadout to reconcile toward
//   1: STRING - "unit" for a getUnitLoadout array, "dead" for a life_fnc_fetchDeadGear array
//   2: ARRAY  - target virtual inventory, [[shortname, count], ...]
//   3: STRING - "topup" only fills gaps in the Y inventory (cop regear), "exact" gives loadout items first claim on the weight limit and bins the cheapest extras to fit (loadout shops)
// Returns: [_plan, _priceItems, _virtualGive, _virtualRemove]
//   _plan          - hand to life_fnc_applyLoadoutDiff (topup mode only)
//   _priceItems    - [[classname, count], ...], what the player is short of, for pricing
//   _virtualGive   - [[shortname, count], ...], what will fit in the Y inventory
//   _virtualRemove - [[shortname, count], ...], extras to bin first; empty in topup mode

params [
	["_target", [], [[]]],
	["_format", "unit", [""]],
	["_virtualTarget", [], [[]]],
	["_mode", "topup", [""]]
];

if (_target isEqualTo []) exitWith {[[], [], [], []]};

private _fnc_bump = {
	params ["_arr", "_class", "_count"];
	if (!(_class isEqualType "") || {_class isEqualTo ""} || {_count <= 0}) exitWith {};

	private _idx = _arr findIf {(_x select 0) isEqualTo _class};
	if (_idx isEqualTo -1) then {
		_arr pushBack [_class, _count];
	} else {
		(_arr select _idx) set [1, ((_arr select _idx) select 1) + _count];
	};
};

private _fnc_magSize = {
	params ["_class"];
	private _size = getNumber (configFile >> "CfgMagazines" >> _class >> "count");
	if (_size <= 0) then {_size = 1};
	_size
};

// What the loadout should end up holding, flattened to [[classname, count], ...]. Reuses life_fnc_getLoadoutItems so a top-up prices in the same class space as the full-price path.
private _wanted = [];
private _endBackpack = "";

switch (_format) do {
	case "dead": {
		_target params [
			["_primary", "", [""]],
			["_launcher", "", [""]],
			["_handgun", "", [""]],
			["_magazines", [], [[]]],
			["_uniform", "", [""]],
			["_vest", "", [""]],
			["_backpack", "", [""]],
			["_assigned", [], [[]]],
			["_primaryItems", [], [[]]],
			["_launcherItems", [], [[]]],
			["_handgunItems", [], [[]]],
			["_uniformItems", [], [[]]],
			["_vestItems", [], [[]]],
			["_backpackItems", [], [[]]],
			["_headgear", "", [""]],
			["_goggles", "", [""]]
		];

		{[_wanted, _x, 1] call _fnc_bump} forEach [_primary, _launcher, _handgun, _uniform, _vest, _backpack, _headgear, _goggles];
		{[_wanted, _x, 1] call _fnc_bump} forEach (_assigned + _primaryItems + _launcherItems + _handgunItems + _uniformItems + _vestItems + _backpackItems);

		// fetchDeadGear mixes magazinesAmmo pairs with bare classnames for the launcher round.
		{
			[_wanted, (if (_x isEqualType []) then {_x param [0, ""]} else {_x}), 1] call _fnc_bump;
		} forEach _magazines;

		_endBackpack = _backpack;
	};

	default {
		_wanted = [_target] call life_fnc_getLoadoutItems;
		_endBackpack = (_target param [5, []]) param [0, ""];
	};
};

if (_wanted isEqualTo [] && {_virtualTarget isEqualTo []}) exitWith {[[], [], []]};

private _wantedClasses = _wanted apply {_x select 0};

// What the player is already carrying, counted in that same space.
private _have = [];

{[_have, _x, 1] call _fnc_bump} forEach [
	primaryWeapon player, secondaryWeapon player, handgunWeapon player,
	uniform player, vest player, backpack player, headgear player, goggles player
];

// Binoculars come back inside assignedItems, so they are not listed above.
{[_have, _x, 1] call _fnc_bump} forEach ((primaryWeaponItems player) + (secondaryWeaponItems player) + (handgunItems player) + (assignedItems player));

// Container contents, magazines excluded - counted below so a spent one cannot pass for a full one.
{
	if !(isClass (configFile >> "CfgMagazines" >> _x)) then {[_have, _x, 1] call _fnc_bump};
} forEach ((uniformItems player) + (vestItems player) + (backpackItems player));

private _magRemove = [];
private _magRefill = [];

{
	_x params ["_magClass", "_magAmmo", "_magLoaded"];
	private _isFull = _magAmmo >= ([_magClass] call _fnc_magSize);

	if (_magLoaded) then {
		if (_mode isEqualTo "exact") then {
			// The whole kit is replaced, chambered mag included, so a spent one is a real shortfall - charge for the fresh one.
			if (_isFull) then {[_have, _magClass, 1] call _fnc_bump};
		} else {
			// Topping up cannot swap the chambered mag, so it counts as held and gets refilled instead of billed for.
			[_have, _magClass, 1] call _fnc_bump;
			if (!_isFull && {_magClass in _wantedClasses}) then {_magRefill pushBackUnique _magClass};
		};
	} else {
		if (_isFull) then {
			[_have, _magClass, 1] call _fnc_bump;
		} else {
			// A spent spare of a type this loadout carries - bin it and let the top-up replace it.
			if (_magClass in _wantedClasses) then {_magRemove pushBack [_magClass, _magAmmo]};
		};
	};
} forEach (magazinesAmmoFull player);

private _priceItems = [];
{
	_x params ["_class", "_want"];
	private _idx = _have findIf {(_x select 0) isEqualTo _class};
	private _has = if (_idx isEqualTo -1) then {0} else {(_have select _idx) select 1};

	if (_want > _has) then {_priceItems pushBack [_class, _want - _has]};
} forEach _wanted;

// Mirrors the civilian weight rules in core\fn_survival.sqf. Cops and medics run a fixed cap survival never recalculates, so their current value is already right.
private _fnc_maxWeightFor = {
	params ["_bp"];
	if !(playerSide isEqualTo civilian) exitWith {life_maxWeight};
	if (_bp isEqualTo "") exitWith {64};

	private _max = 64 + round ((getNumber (configFile >> "CfgVehicles" >> _bp >> "maximumload")) / 10);
	if ("Carryall" in _bp) then {_max = 96};
	if ("B_Bergen" in _bp && {"_F" in _bp}) then {_max = 120};
	_max
};

// Weight has to be judged against the backpack the player ends up in, not the one they start in.
if (_endBackpack isEqualTo "") then {_endBackpack = backpack player};
private _maxWeight = [_endBackpack] call _fnc_maxWeightFor;

private _virtualGive = [];
private _virtualRemove = [];
private _simWeight = life_carryWeight;

// In exact mode the loadout's own virtual items get first claim on the weight limit. Extras are only binned when the loadout would not otherwise fit - cheapest first, never more than the shortfall needs.
if (_mode isEqualTo "exact") then {
	private _targetNames = _virtualTarget apply {_x param [0, ""]};

	// The loadout defines the Y inventory too, so anything it carries is trimmed to exactly the amount specified - that surplus goes before anything the loadout does not mention is touched.
	{
		_x params [["_shortName", "", [""]], ["_want", 0, [0]]];
		private _has = missionNamespace getVariable [format ["life_inv_%1", _shortName], 0];

		if (_has > _want) then {
			private _surplus = _has - _want;
			_virtualRemove pushBack [_shortName, _surplus];
			_simWeight = _simWeight - (_surplus * (["getItemWeight", _shortName] call life_fnc_virtItemCfg));
		};
	} forEach _virtualTarget;

	// Whatever the loadout still needs once that surplus has gone.
	private _wantWeight = 0;
	{
		_x params [["_shortName", "", [""]], ["_want", 0, [0]]];
		private _has = missionNamespace getVariable [format ["life_inv_%1", _shortName], 0];
		if (_want > _has) then {
			_wantWeight = _wantWeight + ((_want - _has) * (["getItemWeight", _shortName] call life_fnc_virtItemCfg));
		};
	} forEach _virtualTarget;

	private _shortfall = _wantWeight - (_maxWeight - _simWeight);

	// Only if trimming the surplus was not enough, start on things the loadout never mentioned, cheapest first.
	if (_shortfall > 0) then {
		// [base price, shortname, held, unit weight] - price first so sort orders by value.
		private _extras = [];

		{
			// The debit card is handed straight back afterwards, so binning it only causes churn.
			if (!(_x in _targetNames) && {!(_x isEqualTo "debitcard")}) then {
				private _has = missionNamespace getVariable [format ["life_inv_%1", _x], 0];
				private _weight = ["getItemWeight", _x] call life_fnc_virtItemCfg;

				// Weightless items free no room, so dropping them would achieve nothing.
				if (_has > 0 && {_weight > 0}) then {
					_extras pushBack [["getBasePrice", _x] call life_fnc_virtItemCfg, _x, _has, _weight];
				};
			};
		} forEach ([2] call life_fnc_virtItemCfg);

		_extras sort true;

		{
			if (_shortfall <= 0) exitWith {};
			_x params ["", "_shortName", "_has", "_weight"];

			private _drop = (ceil (_shortfall / _weight)) min _has;
			if (_drop > 0) then {
				_virtualRemove pushBack [_shortName, _drop];
				_shortfall = _shortfall - (_drop * _weight);
				_simWeight = _simWeight - (_drop * _weight);
			};
		} forEach _extras;
	};
};

{
	_x params [["_shortName", "", [""]], ["_want", 0, [0]]];
	private _has = missionNamespace getVariable [format ["life_inv_%1", _shortName], 0];
	private _give = _want - _has;

	if (_give > 0) then {
		private _weight = ["getItemWeight", _shortName] call life_fnc_virtItemCfg;
		// Whatever will not fit is simply not handed over, and is not charged for either.
		if (_weight > 0) then {_give = _give min (floor ((_maxWeight - _simWeight) / _weight))};

		if (_give > 0) then {
			_virtualGive pushBack [_shortName, _give];
			_simWeight = _simWeight + (_give * _weight);
		};
	};
} forEach _virtualTarget;

[[_priceItems, _magRemove, _magRefill, _virtualGive], _priceItems, _virtualGive, _virtualRemove]
