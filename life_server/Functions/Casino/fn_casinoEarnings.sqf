// File: fn_casinoEarnings.sqf
// Author: WitZ
// Description: Check, add casino earnings for restart session.
params [
	["_type", "", [""]],
	["_playerUID", "", [""]],
	["_amount", 0, [0]]
];

private _maxEarningsPerResart = 5000000;
private _return = false;

if (_type isEqualTo "" || _playerUID isEqualTo "") exitWith {_return};

private _currentValue = life_casino_session_winnings getOrDefault [_playerUID, 0];

switch (_type) do {
	case "add": {
        life_casino_session_winnings set [_playerUID, _currentValue + _amount];
	};

	case "remove": {
        life_casino_session_winnings set [_playerUID, _currentValue - _amount];
	};

	case "check": {
		if (_currentValue >= _maxEarningsPerResart) then {
			_return = true;
		};
	};

	default {};	
};

_return;


