// File: fn_getLoadoutPrice.sqf
// Author: Jesse "tkcjesse"

params [
	["_type", "", [""]],
	["_loadout", [], [[]]],
	["_virtualLoadout", [], [[]]],
	["_msg", false, [false]],
	["_itemsOverride", [], [[]]]
];

if (_type isEqualTo "" || _loadout isEqualTo []) exitWith {
	["An error has occurred. Please try again.", "weppurchase"] spawn life_fnc_handleMessage;
	-1
};

_loadout params [
	["_primary", [], [[]]],
	["_secondary", [], [[]]],
	["_hgun", [], [[]]],
	["_uniform", [], [[]]],
	["_vest", [], [[]]],
	["_backpack", [], [[]]],
	["_helmet", "", [""]],
	["_facewear", "", [""]],
	["_binos", [], [[]]],
	["_assignedItems", [], [[]]]
];

// _items = [<classname>, <count>]
private _items = [];

// Primary Weapon Calculation
{
	if !(_x isEqualTo []) then {
		_items pushBack [_x select 0, 1];
		if !((_x select 1) isEqualTo "") then {_items pushBack [_x select 1, 1];};
		if !((_x select 2) isEqualTo "") then {_items pushBack [_x select 2, 1];};
		if !((_x select 3) isEqualTo "") then {_items pushBack [_x select 3, 1];};
		if !((_x select 4) isEqualTo []) then {_items pushBack [(_x select 4) select 0, 1];};
		if !((_x select 5) isEqualTo []) then {_items pushBack [(_x select 5) select 0, 1];};
		if !((_x select 6) isEqualTo "") then {_items pushBack [_x select 6, 1];};
	};
} forEach [_primary, _secondary, _hgun];

// Container Items
{
	if !(_x isEqualTo []) then {
		_items pushBack [_x select 0, 1];
		if !((_x select 1) isEqualTo []) then {
			{
				_x params ["_item", "_itemCount"];

				if (_item isEqualType []) then {
					{
						if (_x isEqualType "" && {_x != ""}) then {
							private _count = if (_forEachIndex isEqualTo 0) then {_itemCount} else {1};
							_items pushBack [_x, _count];
						};

						if (_x isEqualType [] && {!(_x isEqualTo [])}) then {
							_items pushBack [_x select 0, 1];
						};
					} forEach _item;
				} else {
					_items pushBack [_item, _itemCount];
				}
			} forEach (_x select 1);
		};
	};
} forEach [_uniform, _backpack, _vest];

if !(_helmet isEqualTo "") then {_items pushBack [_helmet, 1];};
if !(_facewear isEqualTo "") then {_items pushBack [_facewear, 1];};
if !(_binos isEqualTo []) then {_items pushBack [_binos select 0, 1];};
if !(_assignedItems isEqualTo []) then {
	if !((_assignedItems select 1) isEqualTo "") then {_items pushBack [_assignedItems select 0, 1];};
	if !((_assignedItems select 5) isEqualTo "") then {_items pushBack [_assignedItems select 5, 1];};
};

// Topping a player up only bills for the pieces actually being handed over. The caller works that
// list out with life_fnc_loadoutDiff; it is always a subset of the full loadout above, so a top-up
// can never cost more than buying the loadout outright.
if !(_itemsOverride isEqualTo []) then {_items = _itemsOverride};

private _priceArr = [];
switch (_type) do {
	case "rebel": {
		_priceArr = [5] call life_fnc_clothing_reb;
		_priceArr append (["rebelwep"] call life_fnc_weaponAddons);
		_priceArr append ((["rebelwep"] call life_fnc_weaponShopCfg) select 1);
		// Civ clothing
		_priceArr append ([5] call life_fnc_clothing_civ);
	};

	case "turf": {
		_priceArr = [5] call life_fnc_clothing_reb;
		_priceArr append (["turf"] call life_fnc_weaponAddons);
		_priceArr append ((["turf"] call life_fnc_weaponShopCfg) select 1);
		// Civ clothing
		_priceArr append ([5] call life_fnc_clothing_civ);
	};

	case "union": {
		_priceArr = [5] call life_fnc_clothing_reb;
		_priceArr append (["union"] call life_fnc_weaponAddons);
		_priceArr append ((["union"] call life_fnc_weaponShopCfg) select 1);
		// Civ clothing
		_priceArr append ([5] call life_fnc_clothing_civ);
	};

	case "cop": {
		_priceArr = [5] call life_fnc_clothing_cop;
		_priceArr append (["police_weapons"] call life_fnc_weaponAddons);
		_priceArr append ((["police_weapons"] call life_fnc_weaponShopCfg) select 1);
		_priceArr append ((["police_equipment"] call life_fnc_weaponShopCfg) select 1);
	};

	case "skiptracer": {
		_priceArr = [5] call life_fnc_clothing_reb;
		_priceArr append (["skiptracer"] call life_fnc_weaponAddons);
		_priceArr append ((["skiptracer"] call life_fnc_weaponShopCfg) select 1);
	};

	case "medic": {
		_priceArr = [5] call life_fnc_clothing_med;
		_priceArr append (["med_basic"] call life_fnc_weaponAddons);
		_priceArr append ((["med_basic"] call life_fnc_weaponShopCfg) select 1);
	};
};

private _virtualPrice = 0;
private _shopType = if (playerSide isEqualTo civilian) then {"rebel"} else {"cop"};
if (_virtualLoadout isNotEqualTo []) then {
	{
		_x params [["_virtName", ""], ["_virtQty", 0]]; // virtname is the life_inv_etc
		private _basePrice = ["getBasePrice", _virtName] call life_fnc_virtItemCfg;
		private _price = _basePrice * ([_shopType, true] call life_fnc_getDiscount);
		private _shortName = ["getShortName", _virtName] call life_fnc_virtItemCfg;

		_price = switch (true) do {
			case ((_virtName isEqualTo "vammo") && (7 in life_achievements)): {0}; // vehicle ammo achievement = free (Warlord)
			default {_price};
		};

		_price = if (_shopType in ["rebel", "turf"]) then {_price} else {_price + (_price * (call life_fnc_getGovTax))};
		_virtualPrice = _virtualPrice + (_price * _virtQty);
	} forEach _virtualLoadout;
};

//Error checks
// A top-up can legitimately have nothing physical left to hand over and still owe for Y inventory,
// so an empty item list is only an error when there is no virtual side either.
if (_priceArr isEqualTo []) exitWith {-1};
if (_items isEqualTo [] && {_virtualLoadout isEqualTo []}) exitWith {-1};

private _noPrice = false;
private _loadoutCost = 0;
private _unavailItems = "";
{
	_x params ["_classname", "_count"];
	private _index = _priceArr findIf {_classname == (_x select 0)};
	if (_count isEqualType true) then {_count = 1};
	if !(_index isEqualTo -1) then {
		_loadoutCost = _loadoutCost + (((_priceArr select _index) select 2) * _count);
	} else {
		_noPrice = true;
		_unavailItems = _unavailItems + format ["%1<br/>", (([_classname] call life_fnc_fetchCfgDetails) select 1)];
	};
} forEach _items;

if (_noPrice) exitWith {
	if (_msg) then {
		[format ["The following items are unavailable at this shop location and will not allow saving or purchasing of this loadout.<br/><t color='#FF0000'>%1</t>", _unavailItems], "weppurchase"] spawn life_fnc_handleMessage;
		};
	-1
};

// Virtual price has getDiscount function
_loadoutCost = if (playerSide isEqualTo west && {SRV_communityEvent select 1}) then {_loadoutCost - (_loadoutCost * 0.5)} else {_loadoutCost};

_loadoutCost = _loadoutCost + _virtualPrice;

// Final prices
if (_type isNotEqualTo "rebel") then { _loadoutCost = _loadoutCost + (_loadoutCost * (call life_fnc_getGovTax))};
private _ownAndInFortress = ([["gang_fortress_marker"], 400, player] call life_fnc_inZone) && (((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [0, -1]) isEqualTo (life_gang_data param [0, -1]));
_loadoutCost = if (_ownAndInFortress) then {_loadoutCost - (_loadoutCost * 0.15)} else {_loadoutCost};
_loadoutCost = if (SRV_dominationCheapWeapons && (call life_fnc_isDominationActive)) then {_loadoutCost - (_loadoutCost * 0.45)} else {_loadoutCost};

_loadoutCost;
