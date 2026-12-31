// File: fn_virtItemCfg.sqf
// Author: Jesse "tkcjesse"

/*
    Item table lives in core\config\CfgVirtualItems.hpp - one named class per item. Edit items THERE.

    This flattens that config into the row shape the rest of the mission expects, and caches it.

    Row format, unchanged (the .hpp header explains what each field means):
        IDX 0  STRING  Shortname -- the config CLASS NAME. Stored in db/checks/etc.
        IDX 1  STRING  Display name for menus/shops                  displayName
        IDX 2  SCALAR  Weight of item                                weight
        IDX 3  SCALAR  Market grouping flag -- dead, always -1
        IDX 4  SCALAR  Illegal value, -1 if legal                    illegalValue
        IDX 5  SCALAR  Market reduction, 1 on / -1 off               marketReduction
        IDX 6  SCALAR  Max price                                     maxPrice
        IDX 7  SCALAR  Base/buy price                                buyPrice
        IDX 8  SCALAR  Lowest/sell price                             sellPrice
        IDX 9  SCALAR  Demand number -- dead, always -1
        IDX 10 STRING  Path to icon image                            icon
        IDX 11 STRING  One-line purpose, for tooltips and shops     description

    IDX 3 and IDX 9 are dead (-1 for every item), filled in here only to keep the row width callers expect.
*/

params [
	["_mode", "", ["", 0]],
	"_toFind"
];

if (_mode isEqualTo "") exitWith {};

private _itemArray = missionNamespace getVariable ["life_virtItemCfgCache", []];

if (_itemArray isEqualTo []) then {
	private _root = missionConfigFile >> "CfgVirtualItems";

	// Read defensively so an item that omits a property gets the documented default, not the 0 getNumber returns.
	private _fnc_num = {
		params ["_entry", "_prop", "_default"];
		if (isNumber (_entry >> _prop)) then {getNumber (_entry >> _prop)} else {_default};
	};

	private _fnc_txt = {
		params ["_entry", "_prop", "_default"];
		if (isText (_entry >> _prop)) then {getText (_entry >> _prop)} else {_default};
	};

	for "_i" from 0 to ((count _root) - 1) do {
		private _entry = _root select _i;

		if (isClass _entry) then {
			private _buy  = [_entry, "buyPrice",  -1] call _fnc_num;
			private _sell = [_entry, "sellPrice", -1] call _fnc_num;

			// Authored as a plain on/off flag; the row still carries the 1 / -1 the callers expect.
			private _redu = if (([_entry, "marketReduction", 0] call _fnc_num) > 0) then {1} else {-1};

			// An ABSENT maxPrice means "same cap as buyPrice". An explicit -1 stays -1 - arsonistkit and element115 rely on that.
			private _max = if (isNumber (_entry >> "maxPrice")) then {
				getNumber (_entry >> "maxPrice")
			} else {
				_buy
			};

			_itemArray pushBack [
				configName _entry,
				[_entry, "displayName", ""] call _fnc_txt,
				[_entry, "weight", 0] call _fnc_num,
				-1,
				[_entry, "illegalValue", -1] call _fnc_num,
				_redu,
				_max,
				_buy,
				_sell,
				-1,
				[_entry, "icon", ""] call _fnc_txt,
				[_entry, "description", ""] call _fnc_txt
			];
		};
	};

	if (_itemArray isEqualTo []) then {
		// Left uncached so the next call retries rather than baking in an empty table.
		diag_log "[VIRTITEM] CfgVirtualItems missing or empty -- is the #include still in description.ext?";
	} else {
		// Blueprints come from CfgBlueprints.hpp and are baked in here, once, while the cache is built.
		_itemArray append (["getVirtItems"] call life_fnc_blueprintCfg);
		missionNamespace setVariable ["life_virtItemCfgCache", _itemArray];
	};
};

private "_return";
switch (_mode) do {
	// '+' because the table is cached - without it callers get a live reference and can poison every later lookup.
	case "getCfg": {_return = +_itemArray;};
	case "getItemRow": {
		_return = +(_itemArray param [_itemArray findIf {_toFind == (_x select 0)}, []]);
	};

	case "getItemWeight": {
		_return = (_itemArray param [_itemArray findIf {_toFind == (_x select 0)}, 0]) param [2, 0];
	};

	case "getShortName": {
		_return = (_itemArray param [_itemArray findIf {_toFind == format ["life_inv_%1", _x select 0]}, ""]) param [0, ""];
	};

	case "getMaxPrice": {
		{
			if (_toFind == (_x select 0)) exitWith {
				_return = (_x select 6);
				if (_return isEqualTo -1) then {
					_return = (_x select 7);
				};
			};
		} forEach _itemArray;
	};

	case "getBasePrice": {
		{
			if (_toFind == (_x select 0)) exitWith {_return = (_x select 7);};
		} forEach _itemArray;
	};

	case "getLowestPrice": {
		{
			if (_toFind == (_x select 0)) exitWith {
				_return = (_x select 8);
				if (_return isEqualTo -1) then {
					_return = (_x select 7);
				};
			};
		} forEach _itemArray;
	};

	case "getIllegalPrice": {
		_return = (_itemArray param [_itemArray findIf {_toFind == (_x select 0)}, 0]) param [4, 0];
	};

	case "getIllegalItems": {
		_return = (_itemArray) select {(_x select 4) != -1} apply {[_x select 0, _x select 4]};
	};

	case "getIcon": {
		_return = (_itemArray param [_itemArray findIf {_toFind == (_x select 0)}, ""]) param [10, ""];
	};

	case "getName": {
		_return = (_itemArray param [_itemArray findIf {(_toFind == (_x select 0)) || (_toFind == format ["life_inv_%1", _x select 0])}, ""]) param [1, ""];
	};

	// Accepts the short name or the life_inv_ form, same as getName. Empty string = no tooltip.
	case "getDescription": {
		_return = (_itemArray param [_itemArray findIf {(_toFind == (_x select 0)) || (_toFind == format ["life_inv_%1", _x select 0])}, []]) param [11, ""];
	};

	// Composed hover text for inventory lists: name, weight, then the description on its own line.
	case "getTooltip": {
		private _row = _itemArray param [_itemArray findIf {(_toFind == (_x select 0)) || (_toFind == format ["life_inv_%1", _x select 0])}, []];
		private _desc = _row param [11, ""];
		
		_return = if (_row isEqualTo []) then {""} else {
			format [
				"%1 (weight %2)%3",
				_row param [1, ""],
				_row param [2, 0],
				if (_desc isEqualTo "") then {""} else {format ["%1%2", endl, _desc]}
			];
		};
	};

	case 0: {
		// Sets all virtual items up in namespace
		{
			missionNamespace setVariable [format ["life_inv_%1", _x select 0], 0];
		} forEach _itemArray;
		_return = true;
	};

	case 1: {
		// Fetches all long names of all possible items
		_return = _itemArray apply {format ["life_inv_%1", _x select 0]};
	};

	case 2: {
		// Fetches all short names of all possible items
		_return = _itemArray apply {_x select 0};
	};

	case 3: {
		// Fetches all long names of all items for inventory monitoring
		{
			if !((_x select 2) isEqualTo 0) then {
				life_invMonVars pushBackUnique format ["life_inv_%1", _x select 0];
			};
		} forEach _itemArray;
		_return = true;
	};
};

_return;