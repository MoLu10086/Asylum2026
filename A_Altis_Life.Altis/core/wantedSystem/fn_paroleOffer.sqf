// File: fn_paroleOffer.sqf
// Description: Prompts a civilian that an officer has offered them parole. Only ever sent by the server, which has already recorded the pending offer.

if (isDedicated) exitWith {};
if ((isNil "_thisScript") || {!(canSuspend)}) exitWith {_this spawn life_fnc_paroleOffer};

params [
	["_copName", "", [""]]
];

if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if !(playerSide isEqualTo civilian) exitWith {};
if (life_parole_end > serverTime) exitWith {};
if (life_parole_prompt) exitWith {};

private _violationBounty = ["violationBounty"] call life_fnc_paroleCfg;

life_parole_prompt = true;

private _accepted = [
	format ["You have been offered parole, if you choose to accept you may not commit any crimes that brings your bounty above %1k for an hour. If you do so, you will violate your parole and your tracking bracelet will go live.", round (_violationBounty / 1000)],
	format ["Parole Offered by %1", [_copName] call life_fnc_cleanName],
	"Accept",
	"Decline"
] call BIS_fnc_guiMessage;

life_parole_prompt = false;

if (_accepted) then {
	["accept"] remoteExec ["TON_fnc_paroleSRV", 2];
} else {
	["decline"] remoteExec ["TON_fnc_paroleSRV", 2];
	["You declined the offer of parole.", "basic"] spawn life_fnc_handleMessage;
};
