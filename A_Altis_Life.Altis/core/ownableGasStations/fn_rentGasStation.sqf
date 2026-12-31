// File: fn_rentGasStation.sqf
// Author: ObiWoki
// Description: rent the gas station

private _data = switch (true) do {
	case ((player distance (getMarkerPos "owngas_athira")) < 30): {[SRV_ownableGasStation_athira, "SRV_ownableGasStation_athira"]};
	case ((player distance (getMarkerPos "owngas_pyrgos")) < 30): {[SRV_ownableGasStation_pyrgos, "SRV_ownableGasStation_pyrgos"]};
	case ((player distance (getMarkerPos "owngas_kavala")) < 30): {[SRV_ownableGasStation_kavala, "SRV_ownableGasStation_kavala"]};
	default {[]};
};

private _count = count allPlayers;

private _rentCost = switch (true) do {
	case (_count <= 30): {12500};
	case (_count <= 50): {25000};
	case (_count > 50): {30000};
	default {999999};
};

private _dialogQuestion = [
	format ["Do you wish to rent this gas station for the mere price of $%1 for the entire restart (or until someone else steals possession)?", _rentCost],
	"Ownable Gas Station",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if !(_dialogQuestion) exitWith {};

private _exit = false;
{
	if ((getPlayerUID player) == (_x select 2)) exitWith {_exit = true};
} forEach [SRV_ownableGasStation_athira, SRV_ownableGasStation_pyrgos, SRV_ownableGasStation_kavala];
if (_exit) exitWith {["You already own a gas station, leave some for the rest of Asylum", "basic"] spawn life_fnc_handleMessage;};
if (count _data == 0) exitWith {["Something went wrong, contact a developer!", "basic"] spawn life_fnc_handleMessage;};
if (((_data select 0) select 0) == -1) exitWith {["The shopowner is still getting settled, give him a minute before trying to rent it!", "basic"] spawn life_fnc_handleMessage;};
if (((_data select 0) select 2) != "") exitWith {["You can't rent something that's already being rented!", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_downed",false]) exitWith {["Do you really think you can do this whilst being downed?", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_surrendered",false]) exitWith {["Try putting your hands down first", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_restrained",false]) exitWith {["Woah buddy shake off the heat", "basic"] spawn life_fnc_handleMessage;};
if !(alive player) exitWith {["You are as dead as a doornail, try being alive first", "basic"] spawn life_fnc_handleMessage;};
if (life_action_in_use) exitWith {["You are already using something else", "basic"] spawn life_fnc_handleMessage;};
if (life_atmcash < _rentCost) exitWith {["You do not have sufficient funds!", "basic"] spawn life_fnc_handleMessage;};
if (playerside isNotEqualTo civilian) exitWith {["You can't rent this unless you're a civilian.", "basic"] spawn life_fnc_handleMessage;};
// if (_count < 15) exitWith {["You cannot rent a gas station with less than 15 players online", "basic"] spawn life_fnc_handleMessage;};

uiSleep (random 3);

if (((_data select 0) select 2) != "") exitWith {["You can't rent something that's already being rented!", "basic"] spawn life_fnc_handleMessage;};
(_data select 0) set [2, getPlayerUID player];
(_data select 0) set [0, serverTime];
publicVariable (_data select 1);

life_atmcash = life_atmcash - _rentCost;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClUpdatePartial;

["Look at that, you are now the proud owner of your own personal gas station. Make sure to look out back once in a while to redeem the cash from your vault", "basic"] spawn life_fnc_handleMessage;

[["-OWNABLEBUSINESS-", player, (profileName), format ["(%1) has just rented the business %2", (getPlayerUID player), (_data select 1)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;