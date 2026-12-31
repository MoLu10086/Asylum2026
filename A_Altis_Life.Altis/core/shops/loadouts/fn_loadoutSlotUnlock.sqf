#include "..\..\..\macro.h"
if (scriptAvailable(5)) exitWith {["You spam this action...", "basic"] spawn life_fnc_handleMessage;};
// File: fn_loadoutSlotUnlock.sqf
// Description: Buys the next extra loadout slot. The charge and the unlock are done server side in TON_fnc_handleLoadouts; this only confirms and asks.

params [
	["_type", "", [""]]
];

private _asy_display = findDisplay 39400;
if (isNull _asy_display) exitWith {};

private _price = [life_loadoutExtraSlots] call life_fnc_loadoutSlotPrice;
if (_price isEqualTo -1) exitWith {["You have already unlocked every loadout slot.", "basic"] spawn life_fnc_handleMessage;};

if (life_atmcash < _price) exitWith {
	[format ["You need $%1 in your bank account to unlock this loadout slot.", [_price] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
};

private _action = [
	format ["Unlock loadout slot %1 for $%2? This will be taken from your bank account and cannot be refunded.", life_loadoutExtraSlots + 6, [_price] call life_fnc_numberText],
	"Unlock Loadout Slot",
	"Unlock",
	"Cancel"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};

[[4, getPlayerUID player, 0, playerSide, "", "", [], [], [], player], "TON_fnc_handleLoadouts", 2] call life_fnc_MP;

// Wait for the server to confirm before redrawing, or the menu repopulates with the old slot count.
private _previous = life_loadoutExtraSlots;
private _timeout = diag_tickTime + 10;
waitUntil {uiSleep 0.25; (life_loadoutExtraSlots isNotEqualTo _previous) || (diag_tickTime > _timeout)};

closeDialog 0;
waitUntil {!dialog};
[nil, nil, nil, _type] spawn life_fnc_loadoutMenu;
