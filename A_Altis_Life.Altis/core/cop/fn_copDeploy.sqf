// File: fn_copDeploy.sqf
// Author: Henry
// Description: Deploys cops to robberies

params [
	["_mode", 0, [0]]
];

// Guard duty config
private _robbery = switch (_mode) do {
	case 1: {
		["Evidence Lockup Robbery", getMarkerPos "armory_spawn"];
	};

	default {
		["Error please report to a developer!", [0,0,0]];
	};
};

// Error Checks
waitUntil {uiSleep 1; isNull objectParent player};
if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false] || !(alive player) || player distance (getMarkerPos "Respawn_west") < 300) exitWith {};

// Confirmation
private _confirm = [
	format["<t align='center'>Redeploy to %1?</t>", _robbery select 0],
	"Guard Duty!",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

// Exploit checks
if (_robbery isEqualTo 1 && !(SRV_evidence_status select 1)) exitWith {};

// Stagered teleport
if (_confirm) then {
	private _asy_pos = [[[_robbery select 1, 10]],[]] call BIS_fnc_randomPos;
	uiSleep ((random 3) + 2);
	player setPos _asy_pos;
};
