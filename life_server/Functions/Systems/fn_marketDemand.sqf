// File: fn_marketDemand.sqf
// Author: friedrice
// Description: Picks this restart's two in-demand market items, one illegal and one legal, and broadcasts them as SRV_marketDemand. Pools and the bonus live in core\config\fn_marketDemandCfg.sqf.
//
//   Neither item may repeat the previous restart's pick, so the pair is kept in the server profile.
//   saveProfileNamespace is called here because an unflushed profile would quietly cost the no-repeat guarantee.
//
//   Calling life_fnc_virt_shops here is safe on a dedicated server: a null player answers 1e10 to distance2D, so the turf trim never fires.

(["getPools"] call life_fnc_marketDemandCfg) params [["_illegal", []], ["_legal", []]];
if (_illegal isEqualTo [] || _legal isEqualTo []) exitWith {
	diag_log "!!! -- MARKET DEMAND: a pool in fn_marketDemandCfg is empty, no item is in demand this restart -- !!!";
};

private _shopKeys = ["getShopKeys"] call life_fnc_marketDemandCfg;
private _marketShops = ["getMarketShops"] call life_fnc_marketDemandCfg;
private _maxStack = ["getMaxSellStack"] call life_fnc_marketDemandCfg;
private _bonus = ["getBonus"] call life_fnc_marketDemandCfg;

// The cheapest anyone can buy _item for at any counter on the map, or -1 when no shop sells one. The
// rebel gang groupon is the only buy-side discount fn_getDiscount hands a virtual shop.
private _buyFloor = {
	params ["_item"];
	private _base = ["getBasePrice", _item] call life_fnc_virtItemCfg;
	if (_base <= 0) exitWith {-1};

	private _floor = -1;
	{
		([_x] call life_fnc_virt_shops) params ["", ["_buys", []]];
		if (_item in _buys) then {
			private _price = _base * (if (_x isEqualTo "rebel") then {0.9} else {1});
			if (_floor < 0 || {_price < _floor}) then {_floor = _price};
		};
	} forEach _shopKeys;

	_floor
};

// The best any market counter pays for one at a given demand bonus and stack of the other sell-side
// multipliers, after fn_virtualShopManage's cap. The resale test asks at _maxStack, because safety has to
// hold for the best equipped player; the benefit test asks at a stack of 1, or fully stacked items look unchanged.
private _sellCeiling = {
	params ["_item", "_atBonus", "_atStack"];
	private _sell = ["getLowestPrice", _item] call life_fnc_virtItemCfg;
	private _base = ["getBasePrice", _item] call life_fnc_virtItemCfg;

	private _best = 0;
	{
		([_x] call life_fnc_virt_shops) params ["", ["_buys", []], ["_sells", []]];
		if (_item in _sells) then {
			private _payout = _sell * _atBonus * _atStack;
			if (_item in _buys) then {_payout = selectMin [_payout, _base]};
			_best = selectMax [_best, _payout];
		};
	} forEach _marketShops;

	_best
};

private _unsafe = [];
private _pointless = [];
private _keepGood = {
	params ["_pool"];
	_pool select {
		private _item = _x;

		// An item nobody sells cannot be bought and resold, so it needs no headroom. Anything else has to pay out less than its cheapest counter, for the best equipped player on the server.
		private _floor = [_item] call _buyFloor;
		if (_floor >= 0 && {([_item, _bonus, _maxStack] call _sellCeiling) > _floor}) exitWith {
			_unsafe pushBack _item;
			false
		};

		// Every shop selling it already caps it below its own sell price, so winning this restart would hand the
		// player nothing. Rubber sat here: it sells for 1250 against a 1050 oil trader counter, so it paid 1050 either way.
		private _raise = ([_item, _bonus, 1] call _sellCeiling) - ([_item, 1, 1] call _sellCeiling);
		if (_raise < 1) exitWith {_pointless pushBack _item; false};

		true
	}
};

_illegal = [_illegal] call _keepGood;
_legal   = [_legal] call _keepGood;

if !(_unsafe isEqualTo []) then {
	diag_log format [
		"!!! -- MARKET DEMAND: dropped %1 from the pools. In demand these pay more than they can be bought for somewhere on the map, which is a money printer. Fix the prices in fn_virtItemCfg or drop them from fn_marketDemandCfg. -- !!!",
		_unsafe
	];
};

if !(_pointless isEqualTo []) then {
	diag_log format [
		"-- MARKET DEMAND: dropped %1 from the pools. Their sell price already sits above what a shop pays, so the counter-price cap swallows the bonus whole and a restart on one would change nothing. --",
		_pointless
	];
};

if (_illegal isEqualTo [] || _legal isEqualTo []) exitWith {
	diag_log "!!! -- MARKET DEMAND: nothing left in a pool after the resale check, no item is in demand this restart -- !!!";
};

private _last = profileNamespace getVariable ["asy_marketDemand", ["", ""]];

// Dropping the last pick can only ever empty a pool of one, and a pool of one
// has nothing to rotate to, so fall back to the full pool in that case.
private _pickFrom = {
	params ["_pool", "_exclude"];
	private _left = _pool - [_exclude];
	if (_left isEqualTo []) then {_pool} else {_left};
};

SRV_marketDemand = [
	selectRandom ([_illegal, _last param [0, ""]] call _pickFrom),
	selectRandom ([_legal, _last param [1, ""]] call _pickFrom)
];
publicVariable "SRV_marketDemand";

profileNamespace setVariable ["asy_marketDemand", SRV_marketDemand];
saveProfileNamespace;

diag_log format ["Market demand this restart: %1 (last restart: %2)", SRV_marketDemand, _last];
