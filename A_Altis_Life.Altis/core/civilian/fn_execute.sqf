// File: fn_execute.sqf
// Author: Paratus
// Description: Execute an Unconscious player.

params [
	["_unit", objNull, [objNull]],
	["_harvest", false]
];

if (isNull _unit || !(playerSide isEqualTo civilian) || !(_unit isKindOf "CAManBase") || alive _unit) exitWith {};
if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"] && !_harvest) exitWith {};
if (player distance _unit > 2.5) exitWith {};
if (((player distance (getMarkerPos "city") < 1000) || (player distance (getMarkerPos "civ_spawn_3") < 500) || (player distance (getMarkerPos "civ_spawn_4") < 500) || (player distance (getMarkerPos "civ_spawn_2") < 500)) && !((player distance (getMarkerPos "execute_exempt_01") < 4) || (player distance (getMarkerPos "execute_exempt_02") < 5) || (player distance (getMarkerPos "execute_exempt_03") < 4) || (player distance (getMarkerPos "execute_exempt_04") < 3) || (player distance (getMarkerPos "bankMarker") < 250))) exitWith {["You cannot execute someone so close to a populated area.", "basic"] spawn life_fnc_handleMessage;};
if (_harvest && !(life_inv_skinningknife >= 1)) exitWith {["You need a skinning knife to harvest organs.", "basic"] spawn life_fnc_handleMessage;};
if (_harvest && (serverTime < (profileNamespace getVariable ["ga_recent_organ", [0, 0]] select 1))) exitWith {
	[format ["You can only harvest organs every 15 minutes! %1 minutes remaining.", ceil (((profileNamespace getVariable ["ga_recent_organ", [0, 0]] select 1) - serverTime) / 60)], "basic"] spawn life_fnc_handleMessage;
};
if (_unit getVariable ["ga_executing", player] != player) exitWith {["Someone else is already executing this person!", "basic"] spawn life_fnc_handleMessage;};

private _checkDebugPlayer = allPlayers param [allPlayers findIf {(_unit getVariable ["ga_steamid", ""]) isEqualTo (getPlayerUID _x)}, objNull];
if (!(_checkDebugPlayer distance (getMarkerPos "respawn_west") < 1000) || (isNull _checkDebugPlayer)) exitWith {};

private _targetName = _unit getVariable ["ga_name", "Unknown"];
_unit setVariable ["ga_executing", player, true];

disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;
private _text = if (_harvest) then {format ["Harvesting %1's organs", _targetName]} else {format ["Executing %1", _targetName]};
_pgText ctrlSetText format ["%2 (1%1)...", "%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

private _success = false;
life_action_in_use = true;
player playMoveNow "AinvPknlMstpSnonWnonDnon_medic1";
systemChat _text;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.038;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if (isNull _unit) exitWith {};
	if (alive _unit) exitWith {};
	if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {};
	if !(isNull (_unit getVariable ["ga_reviving", objNull])) exitWith {};
	if (isWeaponDeployed player) exitWith {};
	if (player distance _unit > 3) exitWith {};
	if (!life_action_in_use) exitWith {};
	if (isNull (_unit getVariable ["ga_executing", objNull])) exitWith {["This person can no longer be executed", "basic"] spawn life_fnc_handleMessage;};
	if (_unit getVariable ["ga_executing", objNull] != player) exitWith {["Someone else is already executing this person.", "basic"] spawn life_fnc_handleMessage;};
	if (_cP >= 1) exitWith {_success = true;};
};

[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
player switchMove "";
_unit setVariable ["ga_executing", nil, true];
if (isNull _unit || !(_success)) exitWith {};

if (_harvest) then {
	[["organ_theft", player], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP;
	["manflesh", 1] call life_fnc_statArrUpdate;
	if !([true, "manflesh", 1] call life_fnc_handleInv) exitWith {["You had no room for the organs.", "basic"] spawn life_fnc_handleMessage;};
	[format ["You harvested %1's organs", _targetName], "basic"] spawn life_fnc_handleMessage;
	profileNameSpace setVariable ["ga_recent_organ", [ASY_instance_id, serverTime + 900]];

	[["-EXECUTE-", player, profileName, format ["harvested the organs of %1 (%2), POS: %3", _targetName, _unit getVariable ["ga_steamid", ""], getPosATL _unit]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
} else {
	[["second_degree_murder", player], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP;
	[format ["You executed %1", _targetName], "basic"] spawn life_fnc_handleMessage;

	// HandleQuestActions (Search me to find all handlers)
	["action", "execute", 1] call life_fnc_handleQuest;

	[["-EXECUTE-", player, profileName, format ["excecuted %1 (%2), POS: %3", _targetName, _unit getVariable ["ga_steamid", ""], getPosATL _unit]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};

[[], "life_fnc_doRespawn", _unit] spawn life_fnc_MP;

A_stats_civExecutes = A_stats_civExecutes + 1;
["executes", 1] call life_fnc_statArrUpdate;
