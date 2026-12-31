// File: fn_surrender.sqf
// Author: Alan
// Description: Player Surrender

if (player getVariable ["ga_escorting", false] || player getVariable ["ga_restrained", false]) exitWith {};
if (speed player > 1 || player getVariable ["ga_downed", false]) exitWith {};
if !(isNull objectParent player) exitWith {};
if (player getVariable ["ga_surrendered", false]) then {player setVariable ["ga_surrendered", false, true]} else {player setVariable ["ga_surrendered", true, true];};

waitUntil {
	player playMove "AmovPercMstpSnonWnonDnon_AmovPercMstpSsurWnonDnon";

	if (player getVariable ["ga_downed", false] || !(alive player)) exitWith {
		player setVariable ["ga_surrendered", false, true];
		true;
	};

	!(player getVariable ["ga_surrendered", false]);
};

player playMoveNow "AmovPercMstpSsurWnonDnon_AmovPercMstpSnonWnonDnon";
