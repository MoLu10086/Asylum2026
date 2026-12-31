// File: fn_endConvoyRobbery.sqf
// Author: Solarmender
// Description: End convoy robbery on server

params ["_vehicle", "_caller", "_modifier", "_dropPosition"];

if (isNull _vehicle || isNull _caller) exitWith {};
if (_modifier > 1.0 || _modifier < 0.0) exitWith {};

SRV_convoy_status set [0, false];
private _newCopsRequiredNumber = SRV_convoy_status select 3;
if ((SRV_convoy_status select 3) < 3) then {
	_newCopsRequiredNumber = _newCopsRequiredNumber + 1;
};
SRV_convoy_status set [3, _newCopsRequiredNumber];
publicVariable "SRV_convoy_status";

private _basePayout = switch (SRV_convoy_status select 2) do {
	case 0: {150000};
	case 1: {350000};
	case 2: {500000};
};

private _payout = _basePayout * _modifier;

// Give Money
[[1, _payout, "endConvoyRobbery"], "life_fnc_adjustMoney", _caller] spawn life_fnc_MP;
[[0,1], format ["You have successfully sold the stolen vehicle. You have received $%1 in cash.", [_payout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _caller];

// Count robbers and cops
private _robberPIDS = (allPlayers select {alive _x && _x distance _dropPosition <= 300 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
private _robbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && _x distance _dropPosition <= 300 && side _x isEqualTo civilian};

["convoysdone", 1] remoteExec ["life_fnc_statArrUpdate", _robbers];
["convoymoneyearned", _payout] remoteExec ["life_fnc_statArrUpdate", _robbers];

// Log robbery
format ["-FEDEVENT- -LOGGED(%1)- Convoy Robbery finished successfully. Level: %2, Location: %3, Payout: %4 Cops: %5, Robbers: %6", ASY_Server, SRV_convoy_status select 2, _dropPosition, [_payout] call life_fnc_numberText, _copPIDs, _robberPIDs] call A3Log;