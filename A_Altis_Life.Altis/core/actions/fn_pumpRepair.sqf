// File: fn_pumpRepair.sqf
// Description: Quick simple action that is only temp.

if ([] call life_fnc_checkIntegrity) exitWith {};

private "_method";

if (life_cash < 500) then {
	if (life_atmcash < 500) exitWith {_method = 0;};
	_method = 2;
} else {
	_method = 1;
};

private _asy_dmg = vehicle player;

switch (_method) do {
	case 0: {["You do not have $500 in cash or in your bank account.", "basic"] spawn life_fnc_handleMessage;};
	case 1: {
		_asy_dmg setDamage 0;
		life_cash = life_cash - 500;
		life_ucashCacheC = ((life_cash / 2) + 5);
		["You have repaired your vehicle for $500", "basic"] spawn life_fnc_handleMessage;
	};
	case 2: {
		_asy_dmg setDamage 0;
		life_atmcash = life_atmcash - 500;
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		["You have repaired your vehicle for $500", "basic"] spawn life_fnc_handleMessage;
	};
};
