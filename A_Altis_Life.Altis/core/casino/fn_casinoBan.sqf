// File: fn_casinoBan.sqf
// Author: WitZ
// Description: Ban from the casino!
params [
	["_type", "", [""]]
];

if (_type isEqualTo "") exitWith {};

private _return = false;

switch (_type) do {
	case "check": {
		private _dataArray = profileNameSpace getVariable ["ga_casino_ban", [-1, false]];

		if (ASY_instance_id isEqualTo (_dataArray select 0) && (_dataArray select 1)) then {
			life_casino_banned = true;
			_return = true;
		} else {
			if ((_dataArray select 0) != -1) then {
				profileNameSpace setVariable ["ga_casino_ban", [-1, false]];
			};
		};
	};

	case "ban": {
		life_casino_banned = true;
		profileNameSpace setVariable ["ga_casino_ban", [ASY_instance_id, true]];

		["You were kicked from the table, the casino is not allowing you back for this restart!", "basic"] spawn life_fnc_handleMessage;
	};
};

_return;