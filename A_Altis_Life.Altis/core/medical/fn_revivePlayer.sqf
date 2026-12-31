#include "..\..\macro.h"
if (scriptAvailable(3)) exitWith {["Wait a bit before attempting to revive again!", "basic"] spawn life_fnc_handleMessage;};

// File: fn_revivePlayer.sqf
// Author: Tonic
// Description: Starts the revive process on the player.

if ([] call life_fnc_checkIntegrity) exitWith {};

private _target = cursorObject;
if (isNull _target || !(_target isKindOf "CAManBase") || life_action_in_use) exitWith {};

private _revivable = _target getVariable ["ga_revivable", false] || ((_target getVariable ["ga_group", grpNull] isEqualTo group player) && !(isNull (_target getVariable ["ga_group", grpNull])));
if !(_revivable) exitWith {};
if (_target getVariable ["ga_reviving", player] != player) exitWith {["Someone else is already reviving this person", "basic"] spawn life_fnc_handleMessage;};
if (player distance _target > 5 || !(isNull objectParent player)) exitWith {};
if (isWeaponDeployed player) then {player playMove "";};
if (time < (player getVariable ["ga_next_revive", -1000])) exitWith {[format ["You cannot revive someone so soon after being revived yourself. You must wait %1 seconds.", round ((player getVariable ["ga_next_revive", -1000]) - time)], "basic"] spawn life_fnc_handleMessage;};

if (playerSide isEqualTo civilian && (serverTime < (profileNamespace getVariable ["ga_recent_revive", [0,0]] select 1))) exitWith {
	[format ["You have recently revived someone! Your defibrillators need time to recharge! They should be ready in %1 seconds.", round ((profileNamespace getVariable ["ga_recent_revive", [0,0]] select 1) - serverTime)], "basic"] spawn life_fnc_handleMessage;
};

if (time < (_target getVariable ["ga_next_revive", -1000]) && !(call life_medicLevel >= 5 || (call life_copLevel >= 4 && life_coprole in ["all", "medic"] && 22 in life_cop_talents))) exitWith {
	[format ["The victim was recently revived and cannot be revived again for %1 seconds.", (_target getVariable ["ga_next_revive", -1000]) - time], "basic"] spawn life_fnc_handleMessage;
};

// Fetch their name so we can shout it.
private _targetName = _target getVariable ["ga_name", "Unknown"];
private _text = format ["Reviving %1", _targetName];
life_action_in_use = true;
_target setVariable ["ga_reviving", player, true];

disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

_pgText ctrlSetText format ["%2 (1%1)...","%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;
private _success = false;

private _sleep = switch (true) do {
	case ((call life_medicLevel) >= 4): {0.1};
	case (playerSide isEqualTo independent): {0.15};
	case (life_coprole in ["all", "medic"] && {18 in life_cop_talents}): {0.15};
	case (life_coprole in ["all", "detective"] && {33 in life_cop_talents}): {0.15};
	default {0.2};
};

if (playerSide isEqualTo civilian && 458 in life_completedLifetimeQuests) then {_sleep = _sleep * 0.85;};

// INFAMY
private _infamyModifier = switch (true) do {
	case (!license_civ_rebel): {0};
	case (19 in life_infamy_talents): {0.12};
	case (18 in life_infamy_talents): {0.07};
	default {0};
};

private _infamyReduction = _sleep * _infamyModifier;
_sleep = _sleep - _infamyReduction;

["AinvPknlMstpSnonWnonDr_medic0", 9] spawn life_fnc_handleAnim;

for "_i" from 0 to 1 step 0 do {
	uiSleep _sleep;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	_revivable = _target getVariable ["ga_revivable", false] || ((_target getVariable ["ga_group", grpNull] isEqualTo group player) && !(isNull (_target getVariable ["ga_group", grpNull])));
	if (life_isDowned || !(alive player) || !(life_action_in_use) || isWeaponDeployed player) exitWith {};
	if (player getVariable ["ga_restrained", false]) exitWith {};
	if (player distance _target > 4 || isNull _target) exitWith {};
	if !(_revivable) exitWith {};
	if (isNull (_target getVariable ["ga_reviving", objNull])) exitWith {["This person can no longer be saved", "basic"] spawn life_fnc_handleMessage;};
	if (_target getVariable ["ga_reviving", objNull] != player) exitWith {["Someone else is already reviving this person.", "basic"] spawn life_fnc_handleMessage;};
	if (_cP >= 1) exitWith {_success = true;};
};

[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
_target setVariable ["ga_reviving", nil, true];

if !(_success) exitWith {
	private _anim = switch (true) do {
		case (currentWeapon player isEqualTo ""): {"amovpknlmstpsnonwnondnon"};
		case (currentWeapon player isKindOf ["Rifle", configFile >> "CfgWeapons"]): {"amovpknlmstpsraswrfldnon"};
		default {"amovpknlmstpsraswpstdnon"};
	};

	player switchMove _anim;
	player setVariable ["ga_inAnim", false];
};

[] spawn life_fnc_handleAnim;


private _nextRevive = if (playerSide isEqualTo independent) then {time + 60} else {time + 240};
private _defibChargeTime = switch (true) do {
	case (playerSide isEqualTo independent): {300};
	case (life_coprole in ["all", "medic"] && {19 in life_cop_talents}): {240};
	case (42 in life_infamy_talents && license_civ_rebel): {240}; //INFAMY
	default {360};
};

profileNameSpace setVariable ["ga_recent_revive", [ASY_instance_id, serverTime + _defibChargeTime]];

if (isNull (life_medicAcceptedCorpse param [1, objNull])) then {

	private _reviveReward = if ((_target getVariable ["ga_faction", civilian] isEqualTo independent) && playerSide isEqualTo independent) then {(call life_revive_fee)} else {(call life_revive_fee) + 1000};
	if (playerSide isEqualTo west) then {_reviveReward = (call life_revive_fee);};

	if (playerSide isNotEqualTo independent) then {
		life_atmcash = life_atmcash + _reviveReward;
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		titleText [format ["You have revived %1 and received $%2 for rendering aid.", _targetName, [_reviveReward] call life_fnc_numberText], "PLAIN DOWN"];
	} else {
		private _partners = [];
		if !(life_medPartners isEqualTo []) then {
			_partners = [7, objNull] call life_fnc_medicPartners;
		};

		if (_partners isEqualTo []) then {
			// player has no partners - pay full
			life_atmcash = life_atmcash + _reviveReward;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			titleText [format ["You have revived %1 and received $%2 for rendering aid.", _targetName, [_reviveReward] call life_fnc_numberText], "PLAIN DOWN"];
		} else {
			// pay to partners
			_reviveReward = round(_reviveReward / ((count _partners) + 1));
			life_atmcash = life_atmcash + _reviveReward;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			titleText [format ["You have revived %1 and received $%2 for rendering aid.", _targetName, [_reviveReward] call life_fnc_numberText], "PLAIN DOWN"];
			[[_partners, _reviveReward], "TON_fnc_medicSplit", 2] spawn life_fnc_MP;
			[[format ["You have received %1 for a revive performed by %2.", [_reviveReward] call life_fnc_numberText, profileName]],"life_fnc_handleMessage", _partners] call life_fnc_MP;
		};

		// Medical airdop
		if ((floor (random 3)) isEqualTo 0 && playerSide isEqualTo independent) then {[[player], "TON_fnc_airDropMedic", 2] call life_fnc_MP;};
	};

	private _xpReward = if (playerSide isEqualTo independent) then {50} else {30};
	life_side_exp = life_side_exp + _xpReward;
	[1] call life_fnc_ClupdatePartial;
};

[[player, false, false, false, _nextRevive], "life_fnc_revived", _target] spawn life_fnc_MP;
if (_target getVariable ["ga_lowtime", false]) then {
	life_newPlyrRev = life_newPlyrRev + 1;
};
uiSleep 0.6;
player reveal _target;

_target setVariable ["ga_requestAcceptor", [objNull, ""], true];

if (playerSide isEqualTo west && life_coprole in ["all", "medic", "detective"]) then {[500] spawn life_fnc_earnPrestige};
["defib", 1] call life_fnc_statArrUpdate;

switch (playerSide) do {
	case civilian: {
		A_stats_civRevives = A_stats_civRevives + 1;
		["civ_revives", 1] call life_fnc_statArrUpdate;
	};

	case independent: {
		A_stats_medRevives = A_stats_medRevives + 1;
		["medic_revives", 1] call life_fnc_statArrUpdate;
	};

	case west: {
		["cop_revives", 1] call life_fnc_statArrUpdate;
	};

	default {};
};

// HandleQuestActions (Search me to find all handlers)
// handleQuests does its own playerside check, so this can be set for every reviver
["revived", "player", 1] spawn life_fnc_handleQuest;

if (side _target == west) then {
	["revived", "cop", 1] spawn life_fnc_handleQuest;
};

if (side _target == civilian) then {
	["revived", "civilian", 1] spawn life_fnc_handleQuest;
};