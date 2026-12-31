params [
	["_basePrice", 0, [0]],
	["_shopType", "", [""]]
];

// A negative base price marks stock the shop displays but will not sell
if (_basePrice < 0) exitWith {[-1, 0, 0]};

private _purchasePrice = _basePrice;

private _isRebelShop = _shopType isEqualTo "rebelwep";
private _isTurfShop = _shopType isEqualTo "turf";
private _isTaxFree = _isRebelShop || _isTurfShop;
private _isAdmin = (call life_adminLevel) >= 2;
private _isUsingBloodMoney = life_bloodMoneyShop;

private _infamyDiscount = switch (true) do {
	case (!license_civ_rebel): {0};
	case (13 in life_infamy_talents && _isRebelShop): {0.1};
	case (12 in life_infamy_talents && _isRebelShop): {0.07};
	case (11 in life_infamy_talents && _isRebelShop): {0.04};
	default {0};
};

private _infamyReduction = _purchasePrice * _infamyDiscount;
_purchasePrice = _purchasePrice - _infamyReduction;

private _ownedTurfs = [] call life_fnc_getOwnedTurfs;

if ((_shopType isEqualTo "gun") && ("panagia" in _ownedTurfs)) then {
	private _panagiaDiscount = 0.50;
	private _panagiaReduction = _purchasePrice * _panagiaDiscount;
	_purchasePrice = _purchasePrice - _panagiaReduction;
};

// The pawn shop back room undercuts both counters it copies. Applied before tax, like every
// other discount here, so the tax is charged on the reduced price.
if (_shopType isEqualTo "pawnwep") then {
	private _pawnDiscount = 0.08;
	private _pawnReduction = _purchasePrice * _pawnDiscount;
	_purchasePrice = _purchasePrice - _pawnReduction;
};

if (count _ownedTurfs >= 2) then {
	private _multiTurfDiscount = 0.03;
	private _multiTurfReduction = _purchasePrice * _multiTurfDiscount;
	_purchasePrice = _purchasePrice - _multiTurfReduction;
};

private _myGangId = life_gang_data param [0, -2];
private _isArmsCartelOwner = [_myGangId, arms_flag] call life_fnc_doesGangGetCartelBenefits;
private _armsCut = 0;

if (_isRebelShop && !(_isUsingBloodMoney) && !(_isAdmin)) then {
	if (_isArmsCartelOwner) then {
		private _armsDiscount = 0.10;
		private _armsReduction = _purchasePrice * _armsDiscount;
		_purchasePrice = _purchasePrice - _armsReduction;
	} else {
		private _armsMarkup = 0.10;
		private _armsIncrease = _purchasePrice * _armsMarkup;
		_armsCut = _armsIncrease;
		_purchasePrice = _purchasePrice + _armsIncrease;
	};
};

private _tax = 0;

if (!_isRebelShop && !(_isAdmin)) then {
	private _govTax = call life_fnc_getGovTax;
	_tax = if (_isTaxFree) then {0} else {_purchasePrice * _govTax};
	_purchasePrice = _purchasePrice + _tax;
};

[ceil _purchasePrice, ceil _tax, ceil _armsCut];