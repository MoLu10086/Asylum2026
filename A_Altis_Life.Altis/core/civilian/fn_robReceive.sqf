// File: fn_robReceive.sqf
// Author: Tonic

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_cash",0,[0]],
	["_victim",objNull,[objNull]],
	["_isBH",false,[false]]
];

if (_cash isEqualTo 0) then {
	titleText ["They didn't have any cash...", "PLAIN DOWN"]
} else {
	[[1, format ["%1 has robbed %2 for $%3", profileName, name _victim, [_cash] call life_fnc_numberText]], "life_fnc_broadcast", -2] spawn life_fnc_MP;
	life_cash = life_cash + _cash;
	life_ucashCacheC = ((life_cash / 2) + 5);
	[0] call life_fnc_ClupdatePartial;
	titleText [format ["You stole $%1", [_cash] call life_fnc_numberText], "PLAIN DOWN"];
};

if (_cash isEqualTo 0 && !(_isBH)) exitWith {};

private _chance = 0;

if (license_civ_bounty) then {
	private _idx = life_bounty_list findIf {(getPlayerUID _victim) in _x};
	if !(_idx isEqualTo -1) then {
		_chance = switch (true) do {
			case (21 in life_honor_talents): {30};
			case (20 in life_honor_talents): {20};
			case (19 in life_honor_talents): {10};
			default {0};
		};
	};
};

if (((random 100) > _chance) && !(_victim in (units group player)) && _cash > 0) then {
	[["robbery", player], "TON_fnc_wantedAdd", 2] spawn life_fnc_MP;
};
