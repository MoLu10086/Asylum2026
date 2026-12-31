// File: fn_marketDemandCfg.sqf
// Author: friedrice
// Description: Restart market demand. One illegal and one legal item sell for 20% more for the life of a restart; TON_fnc_marketDemand picks the pair and broadcasts it as SRV_marketDemand.

params [
	["_mode", "", [""]],
	["_toFind", "", [""]]
];

if (_mode isEqualTo "") exitWith {[]};

// Both pools are hand-picked, not read from fn_virt_shops: the item must be player-made (gathered/mined/cooked/processed), no weapons/gear/vehicles/robbery/event loot, within the shop's buy-price cap, and in one of the _marketShops sell lists below.
private _illegal = [
	"cocainep", "heroinp", "meth", "crankp", "marijuana", "marijuanam",
	"moonshine", "moonshinep", "scotch_1", "scotch_2", "scotch_3",
	"manflesh", "manfleshp",
	"uraniump", "cigars", "ppixied", "salvage"
];

private _legal = [
	"goldnugget", "treasure", "diamond", "diamondc", "diamondf",
	"ruby", "pearl",
	"iron_r", "copper_r", "glass", "oilp", "salt_r", "hydro", "phos",
	"timber", "timberl", "timberh", "plank", "plankl", "plankh",
	"cotton", "tobaccoD", "cigs",
	"oysterp", "oysterfry"
];

// Every key fn_virt_shops answers to, and the subset the Market screens list. Keep in step with fn_mark1et and fn_asylumPhoneItems.
private _shopKeys = [
	"rebel", "turf", "gas", "market", "redburger", "hospital", "wongs", "heroin",
	"oil", "fishmarket", "glass", "diamond", "salt", "cop", "commod", "vig",
	"skiptracer", "blackmarket", "delivery", "meditemshop", "hunting",
	"medicaldispensary", "pizza", "medicairdrop", "union", "africanwarlord"
];

private _marketShops = ["heroin", "wongs", "rebel", "market", "oil", "fishmarket", "diamond", "salt", "commod", "blackmarket", "union"];

// Read defensively: a client that beats the server's publicVariable sees no demand rather than an undefined variable.
private _demand = missionNamespace getVariable ["SRV_marketDemand", ["", ""]];
private _isDemandItem = !(_toFind isEqualTo "") && {_toFind in _demand};

private _return = switch (_mode) do {

	// [illegal pool, legal pool] -- TON_fnc_marketDemand picks one from each.
	case "getPools": {[_illegal, _legal]};

	case "getShopKeys": {_shopKeys};
	case "getMarketShops": {_marketShops};

	// Worst case sell-side multiplier stack, used to reject a candidate that could out-earn its counter.
	// Gang talents (1.12) x new player quest (1.15) x Syrta alcohol (1.15) x Rodo drug (1.05).
	case "getMaxSellStack": {1.12 * 1.15 * 1.15 * 1.05};

	// [illegal item, legal item] for this restart, ["", ""] before it is picked.
	case "getItems": {_demand};

	case "isInDemand": {_isDemandItem};

	// The one definition of the 20%. TON_fnc_marketDemand reads it too.
	case "getBonus": {1.20};

	// fn_virtualShopManage caps the result at the shop's buy price after every bonus.
	case "getMultiplier": {if (_isDemandItem) then {1.20} else {1}};

	default {[]};
};

_return;
