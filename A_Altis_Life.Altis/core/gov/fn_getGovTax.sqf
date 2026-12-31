// File: fn_getGovTax.sqf

private _taxRate = SRV_governorData param [2, 0];

private _richTaxRate = switch (true) do {
	case (life_atmcash > 20000000): {20};
	case (life_atmcash > 10000000): {15};
	case (life_atmcash > 7500000): {12};
	case (life_atmcash > 5000000): {10};
	case (life_atmcash > 2500000): {8};
	case (life_atmcash > 1250000): {4};
	case (life_atmcash > 750000): {2};
	default {0};
};

private _inDomZone = (SRV_dominationEvent select 0) && (player inPolygon (SRV_dominationEvent select 4));

private _return = if (_inDomZone) then {
	// Flat capped rate in the zone - the governor's share plus the jackpot's, nothing else.
	([] call life_fnc_getDominationTaxRate) params ["_govRate", "_lottoRate"];
	_govRate + _lottoRate;
} else {
	(_taxRate + _richTaxRate) / 100;
};

if ((call life_adminLevel) >= 3) then {
	_return = 0;
};

_return
