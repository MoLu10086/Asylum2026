#include "..\..\macro.h"
if (scriptAvailable(5)) exitWith {["Please wait a few seconds before trying to send money again!", "basic"] spawn life_fnc_handleMessage;};
// File: fn_gangBankTransfer.sqf
// Author: Tonic & Mr. Slick
// Description: Wire transfers money to another client.

if ((lbCurSel 3306) isEqualTo -1) exitWith {["You need to select a gang member to transfer the money to.", "basic"] spawn life_fnc_handleMessage; ctrlEnable [3705,true];};
if (life_gang_funds isEqualTo -1) exitWith {closeDialog 0;};
life_gang_data params [
	["_gangID",-1,[0]],
	["_gangName","",[""]],
	["_rank",5,[0]]
];

if (_gangID isEqualTo -1) exitWith {closeDialog 0;};
if (_rank > 2) exitWith {["You must be a rank 2 or above to transfer gang funds!","basic"] spawn life_fnc_handleMessage; ctrlEnable [3307,false];};

if ([] call life_fnc_checkIntegrity) exitWith {};

private _transferAmount = parseNumber (ctrlText 3305);
if !([str _transferAmount] call life_fnc_isNumber) exitWith {["Invalid number.","basic"] spawn life_fnc_handleMessage;};
if (_transferAmount > 999999) exitWith {["You can't transfer more than $999,999 at a time.", "basic"] spawn life_fnc_handleMessage; ctrlEnable [2705,true];};
if (_transferAmount < 1000) exitWith {["You cannot transfer less than $1000."] spawn life_fnc_handleMessage; ctrlEnable [2705,true];};

private _tax = ceil (_transferAmount * 0.01);
private _transferAmountWithTax = _transferAmount + _tax;

if (_transferAmountWithTax > life_gang_funds) exitWith {["There is not enough gang funds in the account!","basic"] spawn life_fnc_handleMessage; ctrlEnable [3302,true];};

(parseSimpleArray (lbData [3306, lbCurSel 3306])) params ["_playerUID", "_playerName"];

private _action = [
	format ["Are you sure you want to send $%1 to %2? The gang will be charged a $%3 fee by the bank.", [_transferAmount] call life_fnc_numberText, _playerName, [_tax] call life_fnc_numberText],
	"Approve Gang Funds Transfer",
	"Send Money",
	"Cancel"
] call BIS_fnc_guiMessage;

if (_action) then {

	[[4, [_gangID, player, _transferAmount, 0, 0, "", _playerUID, _tax]], "TON_fnc_gangBank", false, false] spawn life_fnc_MP;

	ctrlEnable [3302,false];
	ctrlEnable [3303,false];
	ctrlEnable [3304,false];
	ctrlEnable [3307,false];

	life_gfunds_active = true;
	life_gangfund_ready = false;
	life_gang_funds = -1;

	disableSerialization;
	private _display = findDisplay 3300;
	private _text = _display displayCtrl 3301;
	_text ctrlSetStructuredText parseText format ["<img size='1.7' image='icons\bank.paa'/> %1<br/><img size='1.6' image='icons\money.paa'/> $%2","Processing Txn...",[life_cash] call life_fnc_numberText];

	[] spawn{
		waitUntil{!life_gfunds_active};
		if (isNull (findDisplay 3300)) exitWith {};
		[[0, [life_gang_data select 0, player]], "TON_fnc_gangBank", false, false] spawn life_fnc_MP;

		waitUntil {uiSleep 0.3; life_gangfund_ready};
		uiSleep 0.5;

		[6] call life_fnc_ClupdatePartial;
		disableSerialization;
		private _display = findDisplay 3300;
		private _text = _display displayCtrl 3301;
		_text ctrlSetStructuredText parseText format["<img size='1.7' image='icons\bank.paa'/> $%1<br/><img size='1.6' image='icons\money.paa'/> $%2",[life_gang_funds] call life_fnc_numberText,[life_cash] call life_fnc_numberText];

		if ((life_gang_funds >= 1) && ((life_gang_data select 2) <= 2)) then {
			ctrlEnable [3302,true];
		};
		ctrlEnable [3303,true];
		ctrlEnable [3304,true];
		ctrlEnable [3307,true];
	};

	// Find all the atms within radius
	private _nearATMs = (nearestObjects [player, [], 10]) select {

		// Init
		private _object = _x;
		private _hasAction = ((((actionIDs _object) findIf {(((_object actionParams _x) select 1) find "life_fnc_atmMenu") >= 0}) >= 0) && !(_object in allPlayers));
		private _alwaysATM = ((typeOf _object) in ["Land_Atm_01_F", "Land_Atm_02_F", "Land_ATM_01_malden_F", "Land_ATM_02_malden_F"]) || (((str _object) find "atm_0") >= 0);
		_hasAction = if (!isNil "_hasAction") then {_hasAction} else {false};

		// Exit
		(_hasAction || _alwaysATM);
	};

	[format ["Attempting to transfer $%1 to %2.", [_transferAmount] call life_fnc_numberText, _playerName], "basic"] spawn life_fnc_handleMessage;
	[["-GANGBANKTRANSFER-", player, profileName, format ["attemped to wiretransfer gang funds, $%1 to %2 (%3).", [_transferAmount] call life_fnc_numberText, _playerName, _playerUID]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

	if (playerSide isEqualTo civilian && {A_stats_civTime < 300 && _transferAmount >= 74999}) then {
		[["-MONEYWARNING-", player, profileName, format ["wiretransferred gang funds, %1 to %2 (%3). Civ time: %4 minutes | Bank: $%5 | Cash: $%6 | Position: %7 | Experience: %8.", [_transferAmount] call life_fnc_numberText, _playerName, _playerUID, A_stats_civTime, [life_atmCash] call life_fnc_numberText, [life_cash] call life_fnc_numberText, getPosATL player, [life_side_exp] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};
} else {
	["You have decided to cancel the gang funds transfer at this time...", "basic"] spawn life_fnc_handleMessage;
};

ctrlEnable [3705, true];
