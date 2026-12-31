// File: fn_adminInvis.sqf

if ((call life_adminLevel) <= 1) exitWith {closeDialog 0;};
private _isInvis = player getVariable ["ga_invisOn", false];

if !(_isInvis) then {
	player setVariable ["ga_invisOn", true, true];
	["You are now invisible.", "basic"] spawn life_fnc_handleMessage;
	[[player, true, call life_adminLevel],"TON_fnc_visible",2] spawn life_fnc_MP;
	[["-ADMINACTION-", player, (profileName), format ["went invisible."]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

	// Pull ourselves off the APD wanted list and drop any active bounty trackers so
	// cops/bounty hunters aren't stuck chasing a target they can no longer see or catch.
	[[getPlayerUID player], "TON_fnc_wantedRemove", 2] spawn life_fnc_MP;

	private _bountyHunters = allPlayers select {!(((_x getVariable ["ga_myBounties", []]) findIf {(getPlayerUID player) in _x}) isEqualTo -1)};
	if !(_bountyHunters isEqualTo []) then {
		[getPlayerUID player, false] remoteExec ["life_fnc_removeBounty", _bountyHunters];
	};
} else {
	player setVariable ["ga_invisOn", false, true];
	["You are now visible.", "basic"] spawn life_fnc_handleMessage;
	[[player, false, call life_adminLevel],"TON_fnc_visible",2] spawn life_fnc_MP;
	[["-ADMINACTION-", player, (profileName), format ["removed invisibility."]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};
