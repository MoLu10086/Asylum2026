#include "..\..\macro.h"
// File: fn_atmMenu.sqf
// Author: Tonic
// Description: Opens and manages the bank menu.

params [
	["_target", objNull, [objNull]],
	["_caller", objNull, [objNull]],
	["_actionId", -1, [-1]],
	["_arguments", "", [""]],
	["_bankMode", 0, [0]]
];

if !(life_use_atm) exitWith {["Because you robbed a store you can't use the ATM for 5 minutes.", "basic"] spawn life_fnc_handleMessage;};
if !(dialog) then {["atmV2Menu"] call life_fnc_createDialog;};
if (player getVariable ["ga_restrained", false]) exitWith {};
if (player getVariable ["ga_surrendered", false]) exitWith {};

disableSerialization;

private _display = findDisplay 2700;
private _text = _display displayCtrl 2701;
private _units = _display displayCtrl 2703;
private _withButton = _display displayCtrl 2706;
private _depButton = _display displayCtrl 2707;
private _depAllButton = _display displayCtrl 2708;
private _gangBankMenu = _display displayCtrl 2711;

if !(playerSide isEqualTo civilian) then {ctrlEnable [2711, false]; ctrlShow [2711, false];};
if (life_inv_debitcard > 0) then {ctrlEnable [2710, false];};
if !(life_gfunds_active) then {
	_withButton ctrlEnable true;
	_depButton ctrlEnable true;
	_depAllButton ctrlEnable true;
} else {
	["You currently are performing another banking action, please reopen the menu when done.", "basic"] spawn life_fnc_handleMessage;
};

_text ctrlSetStructuredText parseText format ["<img size='1.7' image='icons\bank.paa'/> $%1<br/><img size='1.6' image='icons\money.paa'/> $%2", [life_atmcash] call life_fnc_numberText, [life_cash] call life_fnc_numberText];

// Money Sink button label. PARKED - the buttons it labels are commented out of bank.hpp.
// [] call life_fnc_moneySinkRefresh;

lbClear _units;

{
	if ((alive _x) && !(_x distance2D (getMarkerPos "respawn_west") <= 1000)) then {
		private _type = switch (side _x) do {
			case civilian: {"Civ"};
			case west: {"Cop"};
			case independent: {"EMS"};
		};

		private _playerData = [_x getVariable ["ga_name", name _x], _x getVariable ["ga_playerid", getPlayerUID _x]];
		private _idx = _units lbAdd format ["%1 (%2)", _playerData param [0, "Error Name"], _type];
		_units lbSetData [_idx, _playerData param [1, "Error UID"]];
	};
} forEach (playableUnits - [player]);

lbSort _units;
lbSetCurSel [2703, 0];

if ((life_wantedAmount > 1000) && ((time - life_last_wanted) > 240) && !(call life_fnc_isDominationActive)) then {
	life_last_wanted = time;
	private _toSend = allPlayers - [allDeadMen] select {(
		(side _x isEqualTo civilian && !(((_x getVariable ["ga_myBounties", []]) findIf {getPlayerUID player in _x}) isEqualTo -1))
		|| side _x isEqualTo west
	)};
	if !(_toSend isEqualTo []) then {
		[[9, profileName, str life_wantedAmount, player], "life_fnc_clientMessage", _toSend] spawn life_fnc_MP;
	};
};

[6] call life_fnc_ClupdatePartial;