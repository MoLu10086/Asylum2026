#include "..\..\macro.h"
// File: fn_lottoTix
// Author: Jesse "tkcjesse"

params [
	["_mode",-1,[0]],
	"_amount"
];

if ([] call life_fnc_checkIntegrity) exitWith {};

if (_mode isEqualTo -1) exitWith {};

private _lottoTixPrice = 2000;
if (_mode isEqualTo 1 && {life_atmcash < _lottoTixPrice}) exitWith {["Your bank balance is too low to play the lottery!", "basic"] spawn life_fnc_handleMessage;};

private _exit = false;

switch (_mode) do {
	case 0:	{
		//Get Lottery Value
		[format["<t color='#00BFFF'><t size='1'>Lottery Value</t></t><br/>The lottery is currently up to $%1. Play today to try your chance at winning!",[(life_lotteryVal * 1000)] call life_fnc_numberText], "lottoinfo"] spawn life_fnc_handleMessage;
	};

	case 1: {
		if (scriptAvailable(4)) exitWith {["You cannot rapidly buy lottery tickets!", "basic"] spawn life_fnc_handleMessage;};

		// Prompt to purchase.
		//if ((call life_adminLevel) >= 2) exitWith {["Please don't fill the lottery with admin funds. Thank you.", "basic"] spawn life_fnc_handleMessage; _exit = true;};
		private _action = [
			format["Would you like to buy a lottery ticket for $%1? The jackpot is currently $%2.", [_lottoTixPrice] call life_fnc_numberText, [(life_lotteryVal * 1000)] call life_fnc_numberText],
			"Asylum Lottery Commission",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if (_action) then {
			[[player],"TON_fnc_add2Lotto",2] call life_fnc_MP;
			systemChat format ["You purchased a lottery ticket for $%1.", [_lottoTixPrice] call life_fnc_numberText];
			life_atmcash = life_atmcash - _lottoTixPrice;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			[1] call life_fnc_ClUpdatePartial;
			["lottoloss", _lottoTixPrice] call life_fnc_statArrUpdate;
		};
	};

	case 2: {
		if ([] call life_fnc_checkSender) exitWith {};

		// Player Won.
		[format ["<t color='#00BFFF'><t size='1'><t align='center'>Lottery Won!</t></t></t><br/>Congratulations! You won the $%1 lottery jackpot! The funds have been added to your bank account.",[_amount] call life_fnc_numberText], "lottoinfo"] spawn life_fnc_handleMessage;
		life_atmcash = life_atmcash + _amount;
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[1] call life_fnc_ClUpdatePartial;
		["lottowin", _amount] call life_fnc_statArrUpdate;
	};

	default {
		//An error occured...
		["Bad values passed... Try again please...", "basic"] spawn life_fnc_handleMessage;
	};
};

if (_exit) exitWith {};
