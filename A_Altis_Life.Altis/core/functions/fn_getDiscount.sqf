// File: fn_getDiscount.sqf
// Author: Jesse "tkcjesse"
// Descript: Returns 1 if no discount, otherwise a decimal value to discount a price by..
// So you would do in your scripts:    _price = (_price * [<params>] call life_fnc_getDiscount);

params [
	["_shop", "", [""]],
	["_purchase", false, [false]],
	["_item", "", [""]]
];

if (_shop isEqualTo "questBuffs") exitWith {
	private _discount = switch (true) do {
		// New Player Buffs
		case ((_item in ["apple","peach","oyster","oysterfry","dogp","copper_r","iron_r","goatp","diamondc","diamondf","heroinp","marijuana","glass"]) && (A_stats_civTime < 180)): {0.15};
		default {0};
	};

	_discount;
};

private _discount = 1;
_shop = toLower(_shop);

// The pawn shop fences anything, at a 25% haircut versus the shop that actually wants it.
// Returns before the 0.8 floor at the bottom, which would otherwise clamp this back to 20%.
if (!_purchase && {_shop isEqualTo "pawn"}) exitWith {0.75};

if (_purchase) then {
	if (playerSide isEqualTo civilian) then {
		if (_shop isEqualTo "rebelwep" && {[life_gang_data select 0, arms_flag] call life_fnc_doesGangGetCartelBenefits}) then {_discount = _discount - 0.15;};
		if (_shop isEqualTo "rebel" && {1 in life_gang_talents}) then {_discount = _discount - 0.10;}; //gang groupon (market name is "rebel")
		if (_shop isEqualTo "rebcloth" && {2 in life_gang_talents}) then {_discount = _discount - 0.05;}; //gang clothing discount at rebel
		if (_shop isEqualTo "rebelwep" && {3 in life_gang_talents}) then {_discount = _discount - 0.05;}; //gang wep discount

		_discount = selectMax [_discount, 0.8];
	};
	if (playerSide isEqualTo west) then {
		if (_shop in ["cop", "police_weapons", "police_equipment"] && {SRV_communityEvent select 1}) then {_discount = 0.5}; // Community Event
		_discount = selectMax [_discount, 0.5];
	};
	if (playerSide isEqualTo independent) then {
		_discount;
	};

	// Make 20% discount max on all sales & add global
	//if (_shop in ["rebelwep","turf","gun","civ","kart","rebcloth","dive"]) then {
	//	_discount = _discount - 0.00; //community goals global discount
	//};
} else {
	if (playerSide isEqualTo civilian) then {
		if (_shop in ["wongs","heroin"] && {4 in life_gang_talents}) then {_discount = _discount + 0.05;}; // wongs & drug talent
		if (_shop isEqualTo "heroin" && {5 in life_gang_talents}) then {_discount = _discount + 0.02;}; // just drug gang talent
		if (_shop isEqualTo "wongs" && {6 in life_gang_talents}) then {_discount = _discount + 0.02;}; // just wongs gang talent
		if (SRV_bustBonusActive && _shop in ["rebel","wongs","heroin","fishmarket","diamond","salt","commod","blackmarket","market","turf"]) then {_discount = _discount + 0.05;};
		if (_shop isEqualTo "union" && {license_civ_union}) then {_discount = _discount + 0.05;};
	};
	if (playerSide isEqualTo west) then {
		_discount;
	};
	if (playerSide isEqualTo independent) then {
		_discount;
	};

	_discount = selectMax [_discount, 0.8];
};

_discount;
