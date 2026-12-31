// File: fn_domGetVirtualInv.sqf
// Author: Mr. Slick
// Desc: Returns virtual items that are whitelisted to be saved to a loadout

params [
	["_type", [""], [""]]
];

if (_type isEqualTo "") exitWith {[]};

private _buyableItems = switch (_type) do {
	case ("rebel"): {((["rebel"] call life_fnc_virt_shops) param [1, []]) + ((["hospital"] call life_fnc_virt_shops) param [1, []]) + ((["meditemshop"] call life_fnc_virt_shops) param [1, []]) + ((["medicaldispensary"] call life_fnc_virt_shops) param [1, []])};
	case ("cop"): {((["cop"] call life_fnc_virt_shops) param [1, []]) + ((["hospital"] call life_fnc_virt_shops) param [1, []]) + ((["meditemshop"] call life_fnc_virt_shops) param [1, []]) + ((["medicaldispensary"] call life_fnc_virt_shops) param [1, []])};
	default {[]};
};

private _buyableItems = _buyableItems arrayIntersect _buyableItems;
private _inventoryArray = [];

{
	private _val = missionNameSpace getVariable format ["life_inv_%1", _x];
	if (_val > 0 && (_x in _buyableItems)) then {
		_inventoryArray pushBack [_x, _val];
	};
} forEach ([2] call life_fnc_virtItemCfg);

_inventoryArray
