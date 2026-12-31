// File: fn_revokeLicenseAction.sqf
// Description: Handles the removal of any license

params [
	["_cop", objNull, [objNull]],
	["_type", "", [""]],
	["_bool", false, [true]]
];

if (isNull _cop) exitWith {};

switch (_type) do {
	case "driver": {
		license_civ_driver = false;
		[format ["Your Drivers License was revoked by %1.", [name _cop] call life_fnc_cleanName], "basic"] spawn life_fnc_handleMessage;
		systemChat format ["Your Drivers License was revoked by %1.", name _cop];
	};

	case "bounty": {
		license_civ_bounty = false;

		if (_bool) then {
			[format ["Your Bounty Hunter License was revoked for the remaining duration of the server cycle by %1.", [name _cop] call life_fnc_cleanName], "basic"] spawn life_fnc_handleMessage;
			systemChat format ["Your Bounty Hunter License was revoked for the remaining duration of the server cycle by %1.", name _cop];
		} else {
			[format ["Your Bounty Hunter License was revoked by %1.", [name _cop] call life_fnc_cleanName], "basic"] spawn life_fnc_handleMessage;
			systemChat format ["Your Bounty Hunter License was revoked by %1.", name _cop];
		};

		player setVariable ["ga_isBountyHunter", false, true];
	};

	case "union": {
		license_civ_union = false;
		[format ["Your Union Membership was revoked by %1.", [name _cop] call life_fnc_cleanName], "basic"] spawn life_fnc_handleMessage;
		systemChat format ["Your Union Membership was revoked by %1.", name _cop];
		player setVariable ["ga_isUnionMember", false, true];
	};
};

[2] call life_fnc_ClupdatePartial;