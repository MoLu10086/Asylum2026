params [
	["_basePrice", 0, [0]], 
	["_shopType", "", [""]] 
];

if (_basePrice <= 0) exitWith {};

private _purchasePrice = _basePrice;

private _fortressData = gang_fortress_flag getVariable ["ga_gang_fortress_data", [-2, "Unknown", false]];
private _fortressOwner = _fortressData param [0, -2];
private _isFortressOwner = _fortressOwner isEqualTo (life_gang_data param [0, -1]);
private _isWithinFortress = [["gang_fortress_marker"], 400, player] call life_fnc_inZone;
private _hasFortressDiscount = _isWithinFortress && _isFortressOwner;

if (_hasFortressDiscount) then {
	private _fortressReduction = _purchasePrice * 0.15;
	_purchasePrice = _purchasePrice - _fortressReduction;
};

private _isRebelShop = _shopType in ["reb_car", "blood_car"];

private _infamyDiscount = switch (true) do {
	case (!license_civ_rebel): {0};
	case (10 in life_infamy_talents && _isRebelShop): {0.08};
	case (9 in life_infamy_talents && _isRebelShop): {0.05};
	case (8 in life_infamy_talents && _isRebelShop): {0.03};
	default {0};
};

private _infamyReduction = _purchasePrice * _infamyDiscount;
_purchasePrice = _purchasePrice - _infamyReduction;

private _otherDiscountsMultiplier = ["vehshop", true] call life_fnc_getDiscount;
_purchasePrice = _purchasePrice * _otherDiscountsMultiplier;

private _govTax = call life_fnc_getGovTax;
private _tax = if (_isRebelShop) then {0} else {_purchasePrice * _govTax};
_purchasePrice = _purchasePrice + _tax;

[ceil _purchasePrice, ceil _tax];