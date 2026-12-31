// File: fn_dominationClient.sqf
// Author: Mr. Slick
// Description: Starts domination clientside

waitUntil {uiSleep 1; isNull (findDisplay 38500)};

if !(call life_fnc_isDominationActive) exitWith {};
if (player getVariable ["ga_inDomination", false]) exitWith {};

player setVariable ["ga_inDomination", true];

(["getLocationData", SRV_dominationID] call life_fnc_dominationCfg) params [
	"", // Location ID
	["_dominationPossibleFlagLocations", [], [[]]],
	["_dominationMarkersArray", [], [[]]],
	["_dominationSafezones", [], [[]]],
	["_dominationPoly", [], [[]]]
];

if (ASY_Server isEqualTo 2) then {
	setTerrainGrid 50;
	player enableFatigue false;
};

// Rebel safezones
private _safezoneTriggers = [];
if (_dominationSafezones isNotEqualTo []) then {
	{
		private _xRebelSafeZone = createTrigger ["EmptyDetector", getMarkerPos _x, false];
		_xRebelSafeZone setTriggerArea [350, 350, 0, false];
		_xRebelSafeZone setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		_xRebelSafeZone setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "['You have entered the domination rebel safezone. You are invulnerable until you leave the safezone circle!', 'basic'] spawn life_fnc_handleMessage;", "['You have left the domination rebel safezone. You are now vulnerable to damage!', 'basic'] spawn life_fnc_handleMessage;"];
		_xRebelSafeZone setTriggerInterval 2;
		_safezoneTriggers pushBack _xRebelSafeZone;
	} forEach _dominationSafezones;
};

[] call life_fnc_initDomHUD;

private _potHandle = [
	{
		if (life_dominationPotCache isNotEqualTo 0) then {
			if (playerSide isEqualTo west) then {
				[["addToPrizePool", life_dominationPotCache, [getPlayerUID player, profileName, "SRT", (life_gang_data param [0, -1])]], "TON_fnc_dominationSRV", 2] spawn life_fnc_MP;
			} else {
				[["addToPrizePool", life_dominationPotCache, [getPlayerUID player, profileName, (life_gang_data param [1, "No Gang"]), (life_gang_data param [0, -1])]], "TON_fnc_dominationSRV", 2] spawn life_fnc_MP;
			};
			life_dominationPotCache = 0;
		};

		// Lottery's share of those same purchases (see loadouts\fn_domEquipLoadout.sqf).
		if (life_dominationLottoCache isNotEqualTo 0) then {
			[[life_dominationLottoCache], "TON_fnc_addLottoFunds", 2] spawn life_fnc_MP;
			life_dominationLottoCache = 0;
		};
	},
	[],
	45
] call life_fnc_addPerFrameHandler;

private _statsHandle = [
	{
		if (life_dominationStatCache isNotEqualTo []) then {
			[[life_dominationStatCache], "TON_fnc_dominationStats", 2] spawn life_fnc_MP;
			life_dominationStatCache = [];
		};
	},
	[],
	15
] call life_fnc_addPerFrameHandler;

// Wait until domination has started to make zones capable
// waitUntil {uiSleep 3.5; (((SRV_dominationData param [0, []]) param [0, "notReady"]) isEqualTo "isReady") };

waitUntil {uiSleep 5; !(call life_fnc_isDominationActive)};

// Cleanup
{ deleteVehicle _x } forEach _safezoneTriggers;

if ((SRV_dominationID isEqualTo 1) && (ASY_Server isEqualTo 1)) then {
	"Rebelop_1" setMarkerAlphaLocal 1;
	"marker_23132" setMarkerAlphaLocal 1;
	"arms_cartel" setMarkerAlphaLocal 1;
	"arms_area" setMarkerAlphaLocal 1;
};

player setVariable ["ga_inDomination", false];

[_potHandle] call life_fnc_removePerFrameHandler;

// Banks only the lottery's share of the final stretch before the handler dies; the prize pool is about to be paid out and reset, so a late addToPrizePool would be wiped.
if (life_dominationLottoCache isNotEqualTo 0) then {
	[[life_dominationLottoCache], "TON_fnc_addLottoFunds", 2] spawn life_fnc_MP;
	life_dominationLottoCache = 0;
};
// [_statsHandle] call life_fnc_removePerFrameHandler;
[] call life_fnc_closeDomHUD;
