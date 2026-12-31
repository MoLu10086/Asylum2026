// File: fn_fedRobbery.sqf
// Author: Paratus & Pizza Man
// Description: Player was detected within the reserve compound

// Error checks
if !(canSuspend) exitWith {_this spawn TON_fnc_fedRobbery};
if ([] call life_fnc_activeFederalEvent) exitWith {};
if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {};

// Robbery now in progress
life_fed_robbed set [0, true];
publicVariable "life_fed_robbed";

[objNull, 1] spawn TON_fnc_requestSwat;

// Community Event
["activate"] spawn TON_fnc_communityEvent;

// Charge all the robbers with federal reserve robbery
private _robbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && _x distance (getMarkerPos "fed_reserve") <= 300 && side _x isEqualTo civilian};
{
	["fed_reserve_robbery", _x] spawn TON_fnc_wantedAdd;
} forEach _robbers;

// Send out dispatch request
[[[0, 1, 2], "The alarm at the Federal Reserve has been activated!"], "life_fnc_broadcast", west] spawn life_fnc_MP;

// Inform police of suspects identity
private _names = "Identified reserve suspects: ";
{_names = if (_forEachIndex isEqualTo (count _robbers - 1)) then {format ["%1%2.", _names, name _x]} else {format ["%1%2, ", _names, name _x]}} forEach _robbers;
[[0, _names],"life_fnc_broadcast", west] spawn life_fnc_MP;

// Create federal reserve alarm
private _alarm = createSoundSource ["Sound_Alarm", position fed_alarm, [], 0];

// Create federal robbery marker
if !((getMarkerColor "fed_robbery_marker") isEqualTo "") then {deleteMarker "fed_robbery_marker"};
createMarkerLocal ["fed_robbery_marker", position fed_alarm];
"fed_robbery_marker" setMarkerTextLocal "Robbery in Progress";
"fed_robbery_marker" setMarkerColorLocal "ColorRed";
"fed_robbery_marker" setMarkerTypeLocal "mil_dot";
"fed_robbery_marker" setMarkerShape "ICON";

// Initialise Federal Reserve objects
private _fedVaults = nearestObjects [[16085, 16999, 0], ["Land_Dome_Big_F"], 250];
private _fedVaultsSmall = nearestObjects [[16085, 16999, 0], ["Land_Dome_Small_F"], 250];
_fedVaults append _fedVaultsSmall;
private _fedSafes = nearestObjects [[16085, 16999, 0], ["Land_Research_house_V1_F"], 250];
private _fedSafesSmall = nearestObjects [[16085, 16999, 0], ["Land_Research_HQ_F"], 250];
_fedSafes append _fedSafesSmall;
private _fedGates = nearestObjects [[16085, 16999, 0], ["Land_BarGate_F"], 250];

// Count gold, robbers, cops
private _goldCount = count ((nearestObjects [getMarkerPos "fed_reserve", ["Land_Suitcase_F"], 200, true]) select {((_x getVariable ["ga_droppedItems", []]) select 0 select 0) isEqualTo "goldbar"});
private _robberPIDs = [];
{
	_robberPIDs pushBack (getPlayerUID _x);
} forEach _robbers;

private _copPIDs = [];
{
	_copPIDs pushBack (getPlayerUID _x);
} forEach (allPlayers select {side _x isEqualTo west});

// Log robbery
format ["-FEDEVENT- -LOGGED(%1)- Federal Reserve Robbery started. Gold Count: %2, Cops: %3, Robbers: %4 ", ASY_Server, _goldCount, _copPIDs, _robberPIDs] call A3Log;

// Run until robbery complete
for "_i" from 0 to 1 step 0 do {

	// Check to exit
	if !(life_fed_robbed select 0) exitWith {};
	uiSleep 15;

	// Find current federal reserve robbers
	private _activeRobbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && ((position _x) inPolygon fedWalls) && side _x isEqualTo civilian && !(vehicle _x isKindOf "Air")};

	// Check if anyone is still robbing the fed
	if (_activeRobbers isEqualTo []) then {

		// Complete dispatch request and call it a success if all robbers were detained
		[[[0, 2], "The federal reserve security is no longer tracking unauthorized persons."], "life_fnc_broadcast", west] spawn life_fnc_MP;

		// Robbery complete
		private _newCopsRequiredNumber = life_fed_robbed select 2;
		if ((life_fed_robbed select 2) < 8) then {
			_newCopsRequiredNumber = _newCopsRequiredNumber + 1;
		};

		if (random 3 < 1) then {
			[] spawn TON_fnc_randomHotzone;
		};
		life_fed_robbed = [false, serverTime, _newCopsRequiredNumber];
		publicVariable "life_fed_robbed";
		SRV_lastRobbery = serverTime;
		publicVariable "SRV_lastRobbery";
		deleteVehicle _alarm;

		// Handle
		[] spawn {

			// Set marker to elevated security
			"fed_robbery_marker" setMarkerText "Elevated Security";
			"fed_robbery_marker" setMarkerColor "ColorOrange";
			"fed_robbery_marker" setMarkerAlpha 1;

			// Wait until security is lowered
			waitUntil {uiSleep 3; (serverTime - (life_fed_robbed select 1)) >= (60 * 60)};
			deleteMarker "fed_robbery_marker";
		};

		{

			// Close and lock reserve gates
			_x setVariable ["gate_max", 0, true];
			if ((_x animationPhase "door_1_rot") > (_x getVariable ["gate_max", 0])) then {_x animate ["door_1_rot", 0]};
		} forEach _fedGates;

		{

			// Wait until vault empty
			[_x, _forEachIndex] spawn {

				// Init
				if !(params ["_vault", "_index"]) exitWith {};
				_vault setVariable ["ga_vaultlocked", 1, true];

				// Check if people are inside vault still
				waitUntil {uiSleep (random[5, 6, 7]); ({((_x distance _vault) - ((sizeOf (typeOf _vault)) / 2)) <= -3} count allPlayers) isEqualTo 0};

				// Find and lock all the doors of the vault
				private _doorCount = getNumber (configFile >> "CfgVehicles" >> typeOf _vault >> "numberOfDoors");
				for "_i" from 1 to _doorCount do {_vault setVariable [format ["bis_disabled_door_%1", _i], 1, true]};

				// Close all the doors of the vault
				{_vault animate [_x, 0]} forEach ((animationNames _vault) select {(_x find "locked") isEqualTo -1});
			};
		} forEach _fedVaults;

		{

			// Wait until safe empty
			[_x, _forEachIndex] spawn {

				// Init
				if !(params ["_safe", "_index"]) exitWith {};
				_safe setVariable ["ga_vaultlocked", 1, true];

				// Check if people are inside safe still
				waitUntil {uiSleep (random[5, 6, 7]); ({((_x distance _safe) - ((sizeOf (typeOf _safe)) / 2)) <= -3} count allPlayers) isEqualTo 0};

				// Find and lock all the doors of the safe
				private _doorCount = getNumber (configFile >> "CfgVehicles" >> typeOf _safe >> "numberOfDoors");
				for "_i" from 1 to _doorCount do {_safe setVariable [format ["bis_disabled_door_%1", _i], 1, true]};

				// Close the doors of the safes
				{_safe animate [_x, 0]} forEach ((animationNames _safe) select {(_x find "locked") isEqualTo -1});
			};
		} forEach _fedSafes;


		// Count gold, robbers, cops
		private _goldCount = count ((nearestObjects [getMarkerPos "fed_reserve", ["Land_Suitcase_F"], 200, true]) select {((_x getVariable ["ga_droppedItems", []]) select 0 select 0) isEqualTo "goldbar"});
		private _robbers = allPlayers select {alive _x && _x distance (getMarkerPos "fed_reserve") <= 200 && side _x isEqualTo civilian};

		private _robberPIDs = _robbers apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Federal Reserve Robbery ended. Gold Count: %2, Cops: %3, Robbers: %4 ", ASY_Server, _goldCount, _copPIDs, _robberPIDs] call A3Log;
	} else {

		// Init
		private _newRobbers = _activeRobbers select {(_robbers find _x) isEqualTo -1};

		// Check for any new robbers
		if ((count _newRobbers) >= 1) then {

			{

				// Charge and add new robbers
				["fed_reserve_robbery", _x] spawn TON_fnc_wantedAdd;
				_robbers pushBackUnique _x;
			} forEach _newRobbers;

			// Inform police of suspects identity
			private _names = "Newly identified reserve suspects: ";
			{_names = if (_forEachIndex isEqualTo (count _robbers - 1)) then {format ["%1%2.", _names, name _x]} else {format ["%1%2, ", _names, name _x]}} forEach _newRobbers;
			[[0, _names], "life_fnc_broadcast", west] spawn life_fnc_MP;
		};
	};
};
