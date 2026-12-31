// Description: Set client charges & wanted amount on initialization

params [
	["_charges", createHashMap, [createHashMap]]
];

// Should always be remoteExecuted from the server
if !(isRemoteExecuted) exitWith {};

// Calculate your current wanted amount based on your charges
private _wantedAmount = [_charges] call life_fnc_getWantedAmount;

// Set variables
A_stats_crimes = _charges;
life_wantedAmount = _wantedAmount;

// Update HUD
[] call life_fnc_hudUpdate;

// Update wanted data on the server
[[getPlayerUID player, profileName, A_stats_crimes], "TON_fnc_bulkAdd", 2] spawn life_fnc_MP;

// Broadcast wanted amount to other players
if !(call life_fnc_isDominationActive) then {
	[] spawn{
		uiSleep 20;
		waitUntil {alive player};
		player setVariable ["ga_wantedAmt", life_wantedAmount, true];
	};
};