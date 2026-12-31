// File: fn_bountyReceive.sqf
// Author: Tonic
// Description: Notifies the player he has received a bounty and gives him the cash.

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_val", 0, [0]],
	["_total", 0, [0]],
	["_arrester" ,objNull, [objNull]],
	["_original", 0, [0]]
];

private _bonus = 0;

if (_val <= 0) exitWith {};

private _originalValue = _val;

if (playerSide isEqualTo civilian && player isEqualTo _arrester) then {
	life_honor_exp = life_honor_exp + (_original / 50);
	["action", "honor", life_honor_exp] spawn life_fnc_handleQuest;
	["action", "bountyarrest", 1] spawn life_fnc_handleQuest;

	[14] call life_fnc_ClupdatePartial;

	systemChat format ["You've received %1 honor for an arrest", [round (_original / 50)] call life_fnc_numberText];

	if (count units player > 1) then {
		[["life_honor_exp", _original / 100], "life_fnc_netSetVar", units group player - [player]] spawn life_fnc_MP;
	};

	// Give skiptracer bonus, was originally in life_fnc_pris0n
	private _isSkiptracer = ({player distance2D getMarkerPos _x < 20} count ["marker_607", "marker_608", "marker_611"] > 0 && 11 in life_honor_talents);

	if (_isSkiptracer) then {
		private _value = selectMin [_val, life_arrest_cap];
		_bonus = round (_value * 0.3);
		if (_bonus > 50000) then { _bonus = 50000; };
	 systemChat format ["You've received $%1 bonus for being a Master Crusader", _bonus];
	};
};

private _multiplier = switch (true) do {
	case (playerSide isEqualTo civilian): {1};
	default {0.90}; //Cop Default
};

private _arrestCap = if (side _arrester isEqualTo west) then {1000000} else {life_arrest_cap};

_val = selectMin [_val * _multiplier, _arrestCap];
_total = selectMin [_total * _multiplier, _arrestCap];

if (playerSide isEqualTo west) then {

	[floor (_val / 50)] spawn life_fnc_earnPrestige;
	[[player, _val],"TON_fnc_copSplit", 2] spawn life_fnc_MP;

	if (_val isEqualTo _total) then {
		titleText ["You and your fellow officers have been rewarded for this arrest.","PLAIN DOWN"];
	} else {
		titleText ["You and your fellow officers have been rewarded for killing this criminal, if you had arrested him you would have received much more.","PLAIN DOWN"];
	};

	if (_originalValue > 5000) then {
		if !(16 in life_achievements) then {[16] call life_fnc_achievementGrant};
		[6, 1] call life_fnc_updateRemoteStat;
	};

	if (_originalValue > 75000 && !(17 in life_achievements)) then {[17] call life_fnc_achievementGrant};
	if (_originalValue > 250000 && !(18 in life_achievements)) then {[18] call life_fnc_achievementGrant};
} else {
	life_atmcash = life_atmcash + _val + _bonus;
	life_uatmcashCacheC = ((life_atmcash / 2) + 8);
	[1] call life_fnc_CLupdatePartial;
	if (_originalValue > 5000) then {
		[7, 1] call life_fnc_updateRemoteStat;
	};
	systemChat format ["You've been awarded $%1 for your part in an arrest. Good work.", [_val] call life_fnc_numberText];
};
