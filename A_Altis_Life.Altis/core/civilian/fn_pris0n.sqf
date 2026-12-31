// File: fn_pris0n.sqf
// Author: Tonic & Paratus
// Description: Starts the initial process of jailing.

params [
	["_sender", objNull, [objNull]],
	["_adminJail", false, [false]],
	["_isSkiptracer", false, [false]],
	["_isInterrogate", false, [false]],
	["_onLogin", false, [false]]
];

if ((life_is_arrested select 0) isEqualTo 1 && !(_onLogin)) exitWith {};
if ((call life_adminLevel) isEqualTo 0) then {(findDisplay 49) closeDisplay 1;};

player setVariable ["ga_restrained", nil, true];
player setVariable ["ga_escorting", nil, true];
player setVariable ["ga_transporting", nil, true];

if (_isSkiptracer) then {
	//if (isNull _sender) exitWith {};
	//private _value = selectMin [life_wantedAmount, life_arrest_cap];
	//private _bonus = round (_value * 0.2);
	//if (_bonus > 25000) then { _bonus = 25000; };
	//[[_bonus, _bonus], "life_fnc_bountyReceive", _sender] spawn life_fnc_MP;
} else {
	if (_isInterrogate) then {
		private _weaponHolder = createVehicle ["WeaponHolderSimulated", getPosATL player, [], 0, "CAN_COLLIDE"];
		{_weaponHolder addItemCargoGlobal [_x, 1]} forEach (primaryWeaponItems player + [primaryWeapon player] + secondaryWeaponItems player + [secondaryWeapon player] + handgunItems player + [handgunWeapon player] + uniformItems player + vestItems player + backPackitems player + [uniform player] + [vest player] + [backpack player]);
		removeAllContainers player;
	};
};

if (_adminJail) then {
	titleText [format ["The admin %1 has jailed you as punishment. Consider reading the rules at https://my.asylum-redux.com/.", name _sender], "PLAIN DOWN"];
} else {
	titleText ["You have been arrested! You can wait your time out or pay your full bail.", "PLAIN DOWN"];
};

private _jailSpawn = "jail_marker2";
private _jailRelease = "jail_release2";
private _jailPos = getMarkerPos _jailSpawn;

if (isWeaponDeployed player) then {player playMove "";};
player setPosATL _jailPos;

if (license_civ_bounty) then {
	player setVariable ["ga_isBountyHunter", false, true];
	license_civ_bounty = false;
};

if (license_civ_gun) then {
	["You have lost your Firearms License.", "basic"] spawn life_fnc_handleMessage;
	license_civ_gun = false;
	[7] call life_fnc_ClUpdatePartial;
};

if !(isNull life_escort) then {[] call life_fnc_stopEscorting};

player setVariable ["ga_arrested", true, true];
profileNameSpace setVariable ["ga_requestedTrial", false];
removeAllWeapons player;
{player removeMagazine _x} forEach (magazines player);
if (getNumber (missionConfigFile >> "CfgWeights" >> uniform player  >> "illegal") isEqualTo 1) then {removeUniform player};
if (vest player in ["V_HarnessOGL_brn", "V_TacVest_blk_POLICE", "V_HarnessOGL_gry","V_HarnessOGL_ghex_F"]) then {removeVest player;};
if (headgear player in ["H_CrewHelmetHeli_B", "H_Cap_police"]) then {removeHeadgear player;};

// Remove blindfold, add old goggles and map. blindFoldclient does this already but is sometimes too slow.
if (player getVariable ["ga_blinded", false]) then {
	if ((goggles player) in ["G_blindfold_01_black_F", "G_blindfold_01_white_F"]) then {
		removeGoggles player;
	};

	if (life_old_goggles != "") then {
		player addGoggles life_old_goggles;
		life_old_goggles = nil;
	};

	player linkItem 'ItemMap';
	if (player getVariable ["hadGPS", false]) then {
		player linkItem 'ItemGPS';
		player setVariable ["hadGPS", nil];
	};
};

// Save right after doing the gear stuff
[true] call life_fnc_saveGear;

//private _side = if (_adminJail) then {"ADMIN"} else {side _sender};

if !(isNull _sender) then {
	private _val = life_wantedAmount;

	if (_adminJail) then {
		[["-ADMINACTION-", _sender, (name _sender), format ["admin jailed %1 (%2) with a bounty of %3.", (profileName), (getPlayerUID player), [_val] call life_fnc_numberText]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	} else {
		if (_sender != player) then {
			[["-ARRESTED-", _sender, (name _sender), format ["(%1) arrested %2 (%3) (%4) with a bounty of %5.", side _sender, (profileName), (getPlayerUID player), side player, [_val] call life_fnc_numberText]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		} else {
			[["-TURNEDIN-", _sender, (name _sender), format ["%2 (%1) (%3) has sent himself to jail with a bounty of %4.", side _sender, (profileName), (getPlayerUID player), [_val] call life_fnc_numberText]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};
	};
};

private _uid = getPlayerUID player;

private _bountyHunters = allPlayers select {!(((_x getVariable ["ga_myBounties", []]) findIf {_uid in _x}) isEqualTo -1)};
if !(_bountyHunters isEqualTo []) then {
	[_uid, false] remoteExec ["life_fnc_removeBounty", _bountyHunters];
};

[[player, _jailSpawn, _jailRelease], "TON_fnc_prisonSys", 2, false, false] spawn life_fnc_MP;
