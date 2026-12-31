// Description: Calculate wanted amount based on charges

params [
	["_charges", createHashMap, [createHashMap]]
];

if (_charges isEqualTo createHashMap) exitWith {0};

private _wantedAmount = 0;

{
	private _chargeId = _x;
	private _chargeAmount = _y;

	if (_chargeAmount > 0) then {
		private _chargeValue = ["getChargeValue", _chargeId] call life_fnc_wantedChargesConfig;

		if (_chargeValue > 0) then {
			_wantedAmount = _wantedAmount + (_chargeValue * _chargeAmount);
		};
	};
} forEach _charges;

_wantedAmount;