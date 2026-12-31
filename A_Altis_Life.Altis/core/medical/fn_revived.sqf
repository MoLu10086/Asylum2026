// File: fn_revived.sqf
// Author: Paratus

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_medic", objNull, [objNull]],
	["_hospital", false, [false]],
	["_admin", false, [false]],
	["_copMedic", false, [false]],
	["_nextRevive", -1000, [0]]
];

if !(life_isDead) exitWith {};

life_respawned = true;
private _gear = if (playerSide isEqualTo west && {life_activeSWAT || life_eviSpawn || life_activeEnhancedResponse}) then [{life_deadcop_gear}, {life_dead_gear}];
[_gear] call life_fnc_loadDeadGear;

// Check if we need sidechat on
if (life_sidechat && (playerSide isEqualTo civilian) && !(player in ((radioChannelInfo life_radio_civ) param [3, []]))) then {
	[life_sidechat] call life_fnc_manageSidechat;
};

if (_hospital) then {
	cutText ["You wake up at a hospital, feeling much better.", "BLACK FADED"];
	0 cutFadeOut 6;
	private _hospitalLocations = if (SRV_dominationEvent select 0 && life_corpse inPolygon life_polygonDomination) then {["gangf_rebel_c_0", "gangf_rebel_c_1"]} else {["revive", "revive_1", "revive_2", "revive_3", "revive_4"]};

	// Free fire peninsula check, prevent players from spawning in Pyrgos instead of Therisa when fighting cartels
	private _isOnPeninsula = false;
	{
        if (life_corpse distance2D (getMarkerPos _x) <= 500) then {
			_isOnPeninsula = true;
            break;
        };
    } forEach ["reb_g_20", "reb_g_13", "reb_g_14"];

	private _nearestHospital = "";
	if (_isOnPeninsula) then {
		_nearestHospital = "revive_2";
	} else {
		_nearestHospital = [_hospitalLocations, life_corpse] call BIS_fnc_nearestPosition;
	};

	player setPos (markerPos _nearestHospital);
	player setDir (markerDir _nearestHospital);

	[["-REVIVE-", player, profileName, format ["respawned at the hospital, POS: %1", getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
} else {
	player setDir (getDir life_corpse);
	player setPosASL (visiblePositionASL life_corpse);
	if (_admin) then {
		titleText [format ["The admin %1 has revived you.", [name _medic] call life_fnc_cleanName],"PLAIN DOWN"];
		if !(isNull (findDisplay 7300)) then {(findDisplay 7300) closeDisplay 0;};
	} else {
		if (playerSide isEqualTo civilian && {player getVariable ["ga_lowtime", false]}) then {
			[format ["Due to being a newer player, you'll not be charged for these services. In the future, you will have to pay $%1 for these same services.", [call (life_revive_fee)] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
		} else {
			[format ["%1 has revived you and a fee of $%2 was taken from your bank account for their services.", [name _medic] call life_fnc_cleanName, [call (life_revive_fee)] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
		};

		// Takes fee from player for revival service
		// Only takes fee if they are not a new player
		if !(player getVariable ["ga_lowtime", false]) then {
			private _cost = if ((side _medic) in [independent,west]) then {call life_revive_fee} else {(call life_revive_fee) + 1000};

			if (life_atmcash > _cost) then {
				life_atmcash = life_atmcash - _cost;
				life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			} else {
				life_atmcash = 0;
				life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			};

			[1] call life_fnc_ClUpdatePartial;
		};

	};

	[["-REVIVE-", player, profileName, format ["was revived by %1 (%2), POS: %3", name _medic, getPlayerUID _medic, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};

closeDialog 0;
life_deathCamera cameraEffect ["TERMINATE","BACK"];
camDestroy life_deathCamera;

if !(isNull _medic) then {
	// HandleQuestActions (Search me to find all handlers)
	["revived", "bymedic", 1] spawn life_fnc_handleQuest;

	private _toSend = (allPlayers - [allDeadMen] - [player]) select {(side _x isEqualTo west && _x getVariable ["ga_copRole", ""] in ["medic", "all"]) || side _x isEqualTo independent};
	[[player, _medic], "life_fnc_medicRespondDone", _toSend] spawn life_fnc_MP;
};

if (!isNull _medic && playerSide != independent && !_hospital) then {
	if (!_admin && (side _medic isEqualTo civilian || (side _medic isEqualTo west && !(_copMedic)))) then {
	 	[] spawn{
			player setVariable ["ga_can_revive", (player getVariable ["ga_can_revive", time]) + 600, true];
			private _asy_dmg = player;
			_asy_dmg setDamage 0.25;

			if (17 in life_infamy_talents && license_civ_rebel && (random 10) < 1.5) exitWith {systemChat "You have been revived by an unprofessional. But you do not feel weakened.";};

			life_revive_fatigue = time + 40;
			systemChat "You have been revived by an unprofessional. You feel weakened.";
			player forceWalk true;
			while {alive player && (time < life_revive_fatigue)} do {
				if (getFatigue player < 0.9) then {player setFatigue 1;};
				uiSleep 1.5;
			};
			if (alive player) then {systemChat "You feel a bit better now.";};
			player setFatigue 0.5;
			life_revive_fatigue = 0;
			player forceWalk false;
		};
	};
};

if !(isNil "life_suicide") then {life_suicide = nil};

{
	if !(isNil {player getVariable _x}) then {
		player setVariable [_x, nil, true];
	};
} forEach ["ga_revivable", "ga_reviving", "ga_executing"];

if (life_coprole in ["all", "medic"] && {20 in life_cop_talents}) then {_nextRevive = time + 120};
if (40 in life_infamy_talents && license_civ_rebel) then {_nextRevive = time + 220}; //INFAMY
if (41 in life_infamy_talents && license_civ_rebel) then {_nextRevive = time + 204}; //INFAMY
player setVariable ["ga_next_revive", _nextRevive, true];

life_isDead = false;
[] call life_fnc_hudUpdate;

player switchMove "amovppnemstpsnonwnondnon";

if (call life_fnc_isDominationActive) then {
	player enableFatigue false;
};

[] spawn{
	uiSleep 3;
	[] call life_fnc_ClUpdateRequest;
};
