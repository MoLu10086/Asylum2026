// File: fn_restrainAction.sqf
// Author: Skalicon
// Description: Restrains the client.

params [
	["_enforcer", objNull, [objNull]],
	["_target", objNull, [objNull]],
	["_isTrial", false, [false]]
];

if (_target distance2D _enforcer > 50 && {!((getPlayerUID _enforcer) in SRV_adminList)}) exitWith {
	[player, [152, name _enforcer, getPlayerUID _enforcer, (_target distance2D _enforcer)]] remoteExec ["TON_fnc_wacClient", 2];
};

if ((_enforcer isEqualTo _target) && !(_isTrial)) exitWith {};
if ((_target getVariable ["ga_arrested", false]) && !(_isTrial)) exitWith {};

// Make sure we aren't in surrender mode
if (_target getVariable ["ga_surrendered", false]) then {_target setVariable ["ga_surrendered", nil, true];};
detach _target;

private _copEnforcer = (side _enforcer) isEqualTo west;

if (isNull _enforcer || isNull _target) exitWith {};
if (_copEnforcer && side _target isEqualTo west) exitWith {};

// HandleQuestActions (Search me to find all handlers)
[["action", "restrain", 1], "life_fnc_handleQuest", _enforcer] spawn life_fnc_MP;

_target setVariable ["ga_restrained", true, true];
closeDialog 0;
["restrainedEndCall"] spawn life_fnc_phoneCallClient;

private _enforcerString = if (_isTrial) then {"the Judge"} else {_enforcer getVariable ["ga_name", [name _enforcer] call life_fnc_cleanName]};
[format ["You've been restrained by %1", _enforcerString], "basic"] spawn life_fnc_handleMessage;

if (side player isEqualTo west) then {
	[["civ_cops_restrained", 1], "life_fnc_statArrUpdate", _enforcer] spawn life_fnc_MP;
};

if (_copEnforcer) then {
	life_old_group = group player;

	// Join null group and create marker for group members
	if !((units group player) isEqualTo []) then {
		[player] join grpNull;

		if ("ItemGPS" in (assignedItems player)) then {
			[[false, player], "life_fnc_setGroupRestrainMarker", units life_old_group] spawn life_fnc_MP;
		};
	};
} else {
	_target setVariable ["ga_civRestrained", true, true];
	["Civilian restraints break after 10 minutes.", "civ_restraints", {player getVariable ["ga_civRestrained", false];}] spawn life_fnc_handleMessage;
};

if (_target getVariable ["ga_downed", false] && !(_copEnforcer)) then {waitUntil {uiSleep 0.25; !(_target getVariable ["ga_downed",false])}};
_target playMoveNow "AmovPercMstpSnonWnonDnon";

disableUserInput false;
private _startTime = time;
private _maxRestrainTime = 10 * 60;

private _timeUp = false;
private _continue = true;
private _timerMessage = false;

while {_continue} do {
	if (isNull objectParent player) then {_target playMove "AmovPercMstpSnonWnonDnon_Ease"};
	waitUntil {
		_noNearbyCops = ({side _x isEqualTo west && player distance _x < 500} count allPlayers isEqualTo 0);
		_timePassed = time - _startTime > _maxRestrainTime;
		_timeUp = (!_copEnforcer || (isNull objectParent player && _copEnforcer && _noNearbyCops)) && _timePassed && !(_target getVariable ["ga_escorting",false]) && !(_target getVariable ["ga_transporting",false]);
		if (_timeUp || !(_target getVariable ["ga_restrained",false]) || !alive _target) then { _continue = false; };
		if !(isNull objectParent player) then {
			if (driver (vehicle player) isEqualTo player) then {
				player action ["Eject", vehicle player];
			};
		};
		if (!_copEnforcer && {!_timerMessage && {_timePassed}}) then { _timerMessage = true; _target setVariable ["ga_restrained", nil, true]; _target setVariable ["ga_civRestrained", nil, true]; ["You have been restrained for 10 minutes now!", "warning"] spawn life_fnc_handleMessage };
		!_continue || animationState _target != "AmovPercMstpSnonWnonDnon_Ease";
	};
};

_target playMoveNow "AmovPercMstpSnonWnonDnon";

if (_copEnforcer && life_old_group != group player) then {
	[player] joinSilent life_old_group;
	life_old_group = grpNull;
};

_target allowDamage true;
_target setVariable ["ga_restrained", nil, true];
_target setVariable ["ga_civRestrained", nil, true];

if (life_isDowned) then {player setUnconscious true};

if (player getVariable ["ga_blinded", false]) then {
	[2, player] call life_fnc_blindfoldAction;
};
