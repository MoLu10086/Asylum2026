// Description: Remove all charges for the player

A_stats_crimes = createHashMap;

[] call life_fnc_updateWantedAmount;
[8] call life_fnc_ClupdatePartial;
[] call life_fnc_hudUpdate;

// Remove bounty from server
[[getPlayerUID player], "TON_fnc_wantedRemove", 2] spawn life_fnc_MP;

private _bountyHunters = allPlayers select {!(((_x getVariable ["ga_myBounties", []]) findIf {(getPlayerUID player) in _x}) isEqualTo -1)};

// Notify bounty hunters
if !(_bountyHunters isEqualTo []) then {
	[getPlayerUID player, false] remoteExec ["life_fnc_removeBounty", _bountyHunters];
};

// Clear APB
if (life_allPointsBulletin param [1, "hehe"] isEqualTo (getPlayerUID player)) then {
	life_allPointsBulletin = [];
	publicVariable "life_allPointsBulletin";
};