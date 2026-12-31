#include "..\..\macro.h"
if (scriptAvailable(4)) exitWith {};
// File: fn_clientWireTransfer.sqf
// Author: Tonic
// Description: Receiving wire transfer from another player.
params [
	["_val", 0, [0]],
	["_from", objNull, [objNull]]
];

if ([] call life_fnc_checkIntegrity) exitWith {};
if ([] call life_fnc_checkSender) exitWith {};
if ((isNull _from) || !(_from in allPlayers)) exitWith {};
if (!alive player || player distance (getMarkerPos "Respawn_west") < 1000) exitWith {["You cannot conduct wiretransfers while dead. Please try again.","basic"] spawn life_fnc_handleMessage;};
if !([str _val] call life_fnc_isnumber) exitWith {};
if ((name _from) isEqualTo "") exitWith {};
if (_val <= 0) exitWith {};
if (_val > 999999) exitWith {};

life_atmcash = (round(life_atmcash + _val)) max 0;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);

[1] call life_fnc_ClupdatePartial;

[["-BANKRECEIVE-", player, (profileName), format ["was wiretransfered $%1 from %2 (%3).", [_val] call life_fnc_numberText, (name _from), (getPlayerUID _from)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

["wiretransfer_received", _val] call life_fnc_statArrUpdate;

[format ["%1 has wire transferred $%2 to you.", (name _from), [_val] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;