// File: fn_wantedTicket.sqf
// Author: Tonic
// Description: Checks the price of the ticket against the bounty, if => then bounty remove them from the wanted list.
params [
	["_uid","",[""]],
	["_price",0,[0]]
];

if (_uid isEqualTo "" || _price isEqualTo 0) exitWith {};

life_wanted_list deleteAt _uid;