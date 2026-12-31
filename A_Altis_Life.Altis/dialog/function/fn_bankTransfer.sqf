#include "..\..\macro.h"
if (scriptAvailable(5)) exitWith {["Please wait a few seconds before trying to send money again!", "basic"] spawn life_fnc_handleMessage; uiSleep 5; ctrlEnable [2705, true];};
// File: fn_bankTransfer.sqf
// Author: Tonic
// Description: Wire transfers money to another client.

if ((lbCurSel 2703) isEqualTo -1) exitWith {["You need to select someone to transfer the money to.", "basic"] spawn life_fnc_handleMessage; ctrlEnable [2705,true];};

private _unit = allPlayers param [allPlayers findIf {(lbData [2703, lbCurSel 2703]) isEqualTo (_x getVariable ["ga_steamid", getPlayerUID _x])}, objNull];
if (isNull _unit) exitWith {ctrlEnable [2705, true];};
if (isNil "_unit") exitWith {["The player selected doesn't seem to exist?", "basic"] spawn life_fnc_handleMessage; ctrlEnable [2705,true];};
if ((_unit distance (getMarkerPos "Respawn_west") < 1000) || !(alive _unit)) exitWith {["This player is dead. Try again soon.","basic"] spawn life_fnc_handleMessage;};

if ([] call life_fnc_checkIntegrity) exitWith {};

private _display = findDisplay 2700;
private _transferAmount = parseNumber (ctrlText 2702);

if !([str _transferAmount] call life_fnc_isNumber) exitWith {["Invalid number.","basic"] spawn life_fnc_handleMessage;};
if (_transferAmount > 999999) exitWith {["You can't transfer more than $999,999 at a time.", "basic"] spawn life_fnc_handleMessage; ctrlEnable [2705,true];};
if (_transferAmount < 100) exitWith {["You cannot transfer less than $100."] spawn life_fnc_handleMessage; ctrlEnable [2705,true];};

private _tax = ceil (_transferAmount * 0.01);
private _transferAmountWithTax = _transferAmount + _tax;

if (_transferAmountWithTax > life_atmcash) exitWith {[format ["You do not have enough money in your bank account to transfer $%1.", _transferAmount], "basic"] spawn life_fnc_handleMessage; ctrlEnable [2705, true];};

private _action = [
	format ["Are you sure you want to send $%1 to the player %2? You will be charged a $%3 fee by the bank.", [_transferAmount] call life_fnc_numberText, name _unit, [_tax] call life_fnc_numberText],
	"Approve Funds Transfer",
	"Send Money",
	"Cancel"
] call BIS_fnc_guiMessage;

if ((player distance (getMarkerPos "Respawn_west") < 1000) || !(alive player)) exitWith {["You cannot conduct wiretransfers while dead. Please try again.","basic"] spawn life_fnc_handleMessage;};

private _exit = false;

if (_action) then {
	private _preBalance = life_atmcash;
	// life_atmcash = (round(life_atmcash - _transferAmountWithTax)) max 0;
	// life_uatmcashCacheC = ((life_atmcash / 2) + 8);
	[1] call life_fnc_ClupdatePartial;

	// Find all the atms within radius
	private _nearATMs = ((nearestObjects [player, [], 10]) + (nearestTerrainObjects [player, [], 10])) select {

		// Init
		private _object = _x;
		private _alwaysATM = ((typeOf _object) in ["Land_Atm_01_F", "Land_Atm_02_F", "Land_ATM_01_malden_F", "Land_ATM_02_malden_F", "Land_Laptop_Intel_01_F"]) || (((str _object) find "atm_0") >= 0);
		private _hasAction = ((((actionIDs _object) findIf {
			"life_fnc_atmMenu" in ((_object actionParams _x) select 1);
		}) >= 0) && !(_object in allPlayers));

		_hasAction = if (!isNil "_hasAction") then {_hasAction} else {false};

		// Exit
		(_hasAction || _alwaysATM);
	};

	[[_transferAmount, player, _unit, _preBalance, _nearATMs, false], "TON_fnc_handleWireTransfer", 2, false, false] spawn life_fnc_MP;

	[] call life_fnc_atmMenu;

	[["-BANKTRANSFER-", player, profileName, format ["wiretransfered $%1 to %2 (%3).", [_transferAmount] call life_fnc_numberText, name _unit, getPlayerUID _unit]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

	if (playerSide isEqualTo civilian && {A_stats_civTime < 1440 && _transferAmount >= 74999}) then {
		[["-MONEYWARNING-", player, profileName, format ["wiretransferred $%1 to %2 (%3). Civ time: %4 minutes | Bank: $%5 | Cash: $%6 | Position: %7 | Experience: %8.", [_transferAmount] call life_fnc_numberText, _unit getVariable ["ga_name", name _unit], getPlayerUID _unit, A_stats_civTime, [life_atmCash] call life_fnc_numberText, [life_cash] call life_fnc_numberText, getPosATL player, [life_side_exp] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};

	["wiretransfer_send", _transferAmount] call life_fnc_statArrUpdate;

	[format ["You have transferred $%1 to %2.", [_transferAmount] call life_fnc_numberText,_unit getVariable ["ga_name", name _unit]], "basic"] spawn life_fnc_handleMessage;
	_display closeDisplay 0;
	_exit = true;
} else {
	["You have decided to cancel the funds transfer at this time...", "basic"] spawn life_fnc_handleMessage;
};

if (_exit) exitWith {};
ctrlEnable [2705, true];
