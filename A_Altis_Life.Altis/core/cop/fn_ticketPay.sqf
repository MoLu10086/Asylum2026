// File: fn_ticketPay.sqf
// Author: Tonic
// Description: Pays the ticket.

if ([] call life_fnc_checkIntegrity) exitWith {};

if (isNil {life_ticket_val} || isNil {life_ticket_cop}) exitWith {};
if ((life_is_arrested select 0) isEqualTo 1) exitWith {};

life_ticket_attempted = true; // mark that the player tried to pay the ticket

private _copPaidAmount = life_ticket_val; // was 0.5
private _arrestCap = 1000000;

if ((call life_adminLevel) >= 2) then {
	if (_copPaidAmount > _arrestCap) then {
		_copPaidAmount = _arrestCap;
	};
};

// Where is the money coming from?
if (life_atmcash < life_ticket_val) exitWith {
	["You don't have enough money in your bank account or on you to pay the ticket.", "basic"] spawn life_fnc_handleMessage;
	[[1, format ["%1 couldn't pay the ticket due to not having enough money.",[profileName] call life_fnc_cleanName]],"life_fnc_broadcast",life_ticket_cop,false,false] spawn life_fnc_MP;
	closeDialog 0;
};

if (life_ticket_val < 0) exitWith {
	//[["-HACKLOG-", player, profileName, format ["tried to pay a ticket with a negative value (life_ticket_val): %1", life_ticket_val]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	[player, [70, str life_ticket_val]] remoteExec ["TON_fnc_wacClient", 2];
	closeDialog 0;
};

life_ticket_paid = true;
[format["You have paid the ticket of $%1",[life_ticket_val] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

life_atmcash = (round(life_atmcash - life_ticket_val)) max 0;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClupdatePartial;

[[0, format ["%1 paid the ticket of $%2",profileName,[life_ticket_val] call life_fnc_numberText]],"life_fnc_broadcast",west,false,false] spawn life_fnc_MP;
[[life_ticket_cop, _copPaidAmount],"TON_fnc_copSplit", 2] spawn life_fnc_MP;
[[2, format ["$%1 has been spread amongst the active police force for a ticket paid by %2",[_copPaidAmount] call life_fnc_numberText,[profileName] call life_fnc_cleanName]],"life_fnc_broadcast",life_ticket_cop,false,false] spawn life_fnc_MP;

[] call life_fnc_clearBounty;
[3] call life_fnc_ClupdatePartial;

[["-TICKET-", player, (profileName), format ["paid a ticket of %1 at POS: %2", life_ticket_val, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

closeDialog 0;

if (life_ticket_val > 250) then {
	[life_ticket_val * 0.0012] remoteExec ["life_fnc_addExperience", life_ticket_cop];
	[floor (life_ticket_val / 25)] remoteExec ["life_fnc_earnPrestige", life_ticket_cop];
};

["ticketspaidamount", life_ticket_val] call life_fnc_statArrUpdate;
["ticketspaid", 1] call life_fnc_statArrUpdate;
