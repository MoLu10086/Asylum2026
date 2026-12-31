#include "..\..\macro.h"
// File: fn_gangBankHist.sqf
// Author: Jesse "tkcjesse"
// Description: Populates the gang bank history for withdrawals/deposits.

["gangBankHistory"] call life_fnc_createDialog;

life_gangBank_History = [];
life_gangHistory_Ready = false;
[[(life_gang_data select 0),player],"TON_fnc_gangBHistory",false,false] spawn life_fnc_MP;

disableSerialization;

[] spawn{
	waitUntil {life_gangHistory_Ready || !(alive player)};
	if !(alive player) exitWith {};
	if (life_gangBank_History isEqualTo []) exitWith {
		["Failed to fetch gang history.", "basic"] spawn life_fnc_handleMessage;
		life_gangHistory_Ready = false;
	};

	uiSleep 0.1;
	disableSerialization;
	private "_type";
	private _display = findDisplay 100300;
	private _list = _display displayCtrl 100302;
	_list lnbAddColumn 0;
	_list lnbSetColumnsPos [0.002,0.65,0.8];

	{
		_type = switch (_x select 2) do {
			case 1: {"Deposited"};
			case 2: {"Withdrew"};
			case 3: {"Transferred"};
			default {""};
		};

		_list lnbAddRow [format ["%1 (%2)", _x select 0, _x select 1], _type, format["$%1", [_x select 3] call life_fnc_numberText]];
	} forEach life_gangBank_History;

	life_gangBank_History = [];
	life_gangHistory_Ready = false;
};
