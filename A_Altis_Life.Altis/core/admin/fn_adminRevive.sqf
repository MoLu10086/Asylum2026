// File: fn_adminRevive.sqf

params [
	["_mode",0,[0]]
];

if ((call life_adminLevel) <= 1) exitWith {closeDialog 0;};
if !(_mode in [1,2,3]) exitWith {closeDialog 0;};


switch (_mode) do {

	// Target
	case 1: {
		if ((lbCurSel 12901) isEqualTo -1) exitWith {["You did not select a player.", "basic"] spawn life_fnc_handleMessage;};
		private _unit = lbData [12901, lbCurSel 12901];
		_unit = missionNamespace getVariable _unit;

		if (isNil "_unit" || {isNull _unit}) exitWith {};
		
		[[player, false, true, false], "life_fnc_revived", _unit] spawn life_fnc_MP;

		// this is the only case where a civ could get bugged with the medic request button therefor we place this in the admin script and not in life_fnc_revived
		// if someone exploits they deserve to feel the pain of not being able to request
		_unit setVariable ["ga_suicideVestDeath", false, true];

		[["-ADMINACTION-", player, profileName, format ["admin revived %1.", name _unit]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};
	// All
	case 2: {

		private _action = [
			"Are you sure you want to revive everyone?",
			"Admin Revive All",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;

		if !(_action) exitWith {};

		[[player, false, true, false], "life_fnc_revived", allPlayers] spawn life_fnc_MP;
		[["-ADMINACTION-", player, profileName, "admin revived all players."], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};

	case 3: {

	private _action = [
		"Are you sure you want to revive everyone within a range around you?",
		"Admin Revive All within range?",
		"Yes",
		"No"
	] call BIS_fnc_guiMessage;

	 if (_action) then {
	["<t align='center'>Enter the circle size.</t>", "Admin Revive Size", "Submit"] call life_fnc_inputMenu;
	if (life_input_response isEqualTo "") exitWith {["You failed to enter a size.",""] spawn life_fnc_handleMessage;};
	_reviveSize = parseNumber life_input_response;
	if (_reviveSize <= 1 || _reviveSize >= 500) exitWith {["Your circle needs to be between 1 and 500M in size",""] spawn life_fnc_handleMessage;};
	life_input_response = "";

	private _revivePlayers = allDeadMen select {_x distance player <= _reviveSize};

	[[player, false, true, false], "life_fnc_revived", _revivePlayers] spawn life_fnc_MP;
	titleText [format ["You revived %1 players within a %2 radius", count _revivePlayers, _reviveSize], "PLAIN DOWN"];
	[["-ADMINACTION-", player, profileName, "admin revived all players within a %1 radius.",_reviveSize], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};
};

	default {};
};
