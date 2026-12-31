// File: fn_chopShopCalcPrice.sqf
// Author: WitZ
// Description: Calculates sell and claim price in one place.
params [
	["_vehicle", objNull, [objNull]]
];

private _return = [-1, -1]; // [sell price, claim price]
if (isNull _vehicle) exitWith {_return};

private _className = typeOf _vehicle;
private _sellPrice = 0;
private _claimPrice = 0;

// Purchase Price
private _playercut = 0.6; //Base Chop rate

private _vehRow = ["getVehicleRow", "", _className] call life_fnc_vehicleConfig;
private _side = switch (_vehicle getVariable ["ga_side", -1]) do {
  case "civ": {0};
  case "cop": {1};
  case "med": {2};
  default {0};
};

private _purchaseElement = _vehRow select 7;
private _purchasePrice = if (_purchaseElement isEqualType []) then {_purchaseElement select _side} else {_purchaseElement};

_sellPrice = _purchasePrice * _playercut;
_claimPrice = _purchasePrice * _playercut;

// Sell
private _infamyModifier = switch (true) do {
	case (!license_civ_rebel): {0};
	case (29 in life_infamy_talents): {0.09};
	case (28 in life_infamy_talents): {0.05};
	default {0};
};

private _infamyIncrease = _infamyModifier * _sellPrice;
_sellPrice = _sellPrice + _infamyIncrease;

_return set [0, _sellPrice];


// Claim
private _ownedTurfs = [] call life_fnc_getOwnedTurfs;
if ("zaros" in _ownedTurfs) then {
	_claimPrice = _claimPrice * 0.70; // 30% off claim for Zaros
};

private _infamyMultiplier = switch (true) do {
	case (!license_civ_rebel): {0};
	case (31 in life_infamy_talents): {0.09};
	case (30 in life_infamy_talents): {0.05};
	default {0};
};

private _infamyReduction = _claimPrice * _infamyMultiplier;
_claimPrice = _claimPrice - _infamyReduction;

_return set [1, _claimPrice];

_return;