// File: fn_copSplit.sqf
// Author: Paratus, optimized by Gnashes
// Description: Distributes income among all online and active police.

params [
	["_unit", objNull, [objNull]],
	["_amount", 0, [0]]
];

if (isNull _unit || _amount <= 0) exitWith {};

private _cops = allPlayers select {side _x isEqualTo west && (_x distance (getMarkerPos "Respawn_west") > 800) && ((_x distance _unit) < 2000)};

if !(_cops isEqualTo []) then {
	_amount = floor (_amount / (count _cops));
	[[2, _amount, "copSplit"], "life_fnc_adjustMoney", _cops] spawn life_fnc_MP;
	["moneyearnedcop", _amount] remoteExec ["life_fnc_statArrUpdate", _cops];
	[[0, format ["You have received $%1 for an action by %2.", [_amount] call life_fnc_numberText, name _unit]],"life_fnc_broadcast", _cops] spawn life_fnc_MP;
};
