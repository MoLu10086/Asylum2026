// File: fn_initFed.sqf
// Author: Henry
// Description: Initialise Federal Reserve objects

private _fedVaults = nearestObjects [[16085,16999,0],["Land_Dome_Big_F"],250];
private _fedVaultsSmall = nearestObjects [[16085,16999,0],["Land_Dome_Small_F"],250];
_fedVaults append _fedVaultsSmall;
private _fedSafes = nearestObjects [[16085,16999,0],["Land_Research_house_V1_F"],250];
private _fedSafesSmall = nearestObjects [[16085,16999,0],["Land_Research_HQ_F"],250];
_fedSafes append _fedSafesSmall;
private _fedGates = nearestObjects [[16085,16999,0],["Land_BarGate_F"],250];

{
	// Find and lock all the doors of the dome
	private _doorCount = getNumber(configFile >> "CfgVehicles" >> (typeOf _x) >> "numberOfDoors");

	for "_i" from 1 to _doorCount do {
		_x setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
		_x animate [format ["Door_%1_rot", _i], 0];
	};

	_x setVariable ["ga_vaultlocked", 1, true];
	_x allowDamage false;
} forEach _fedVaults;

{
	// Find and lock all the doors of the vault
	private _doorCount = getNumber(configFile >> "CfgVehicles" >> (typeOf _x) >> "numberOfDoors");

	for "_i" from 1 to _doorCount do {
		_x setVariable [format["bis_disabled_Door_%1",_i],1,true];
		_x animate [format["Door_%1_rot",_i],0];
	};

	_x setVariable ["ga_vaultlocked", 1, true];
	_x allowDamage false;
} forEach _fedSafes;

{
	// Lock all federal reserve gates
	_x setVariable ["gate_max", 0, true];
	_x animate ["door_1_rot", _x getVariable ["gate_max", 0], true];
	_x setVariable ["bis_disabled_Door_1",1,true];
	_x allowDamage false;
} forEach _fedGates;

// Hide extra fed walls
{_x hideObjectGlobal true} forEach [fed_wall_3, fed_wall_4, fed_wall_5];

// [robbery in progress, last robbed time, cops needed to start ]
life_fed_robbed = [false,-1800, 5];
publicVariable "life_fed_robbed";

// Lock gate loop
[_fedGates] spawn{

params ["_fedGates"];

	// Wait for life_fed_gates
	waitUntil {uiSleep 1; !isNil "_fedGates"};

	// Run until session complete
	while {true} do {
		uiSleep 0.75;
		{
			private _gate = _x;
			// Animate gate closed
			if ((_gate animationSourcePhase "door_1_sound_source") > (_gate getVariable ["gate_max", 0])) then {
				_gate animateSource ["door_1_sound_source", _gate getVariable ["gate_max", 0],3];
			};

			// Check if vehicle is too close
			if ((_gate getVariable ["gate_max", 0]) isEqualTo 0) then {
				private _vehicles = _gate nearEntities ["Car", 10];
				{
					if ((_x distance2D _gate) <= 5) then {
						// Spike player's vehicle
						[_x] remoteExec ["life_fnc_spikeStripEffect", _x];
					};
				} forEach _vehicles;
			};
		} forEach _fedGates;
	};
};

// Goldbars
[] spawn {

	// Log to server
	diag_log format ["Gold bar spawning is initialized."];

	// Start off with 'x' goldbars
	for "_i" from 1 to round(random [5, 6, 10]) do {[] call TON_fnc_spawnGoldBar};

	// Figure how much gold there should be
	//private _maxGoldBars = switch (life_configuration select 12) do {
	// case 1: {22};
	// case 2: {24};
	// case 3: {26};
	// case 4: {28};
	// default {20};
	// };

	private _maxGoldBars = 24;

	// Run until mission end
	for "_i" from 0 to 1 step 0 do {

		// Figure gold count
		private _totalGoldCount = count ((nearestObjects [getMarkerPos "fed_reserve", ["Land_Suitcase_F"], 200, true]) select {
			private _briefcaseInventory = _x getVariable ["ga_droppedItems", []];
			(_briefcaseInventory findIf {"goldbar" in _x}) isNotEqualTo -1
		});

		// Check if current gold exceeds max
		if (_totalGoldCount < _maxGoldBars) then {

			// Check if robbery is in progress
			if (life_fed_robbed select 0) then {waitUntil {uiSleep 15; !(life_fed_robbed select 0)}};

			// Wait some time
			uiSleep ((2 + (random 2)) * 60);
			private _goldCount = if ((ceil (random 5)) isEqualTo 1) then {2} else {1};
			[_goldCount] call TON_fnc_spawnGoldBar;
		} else {

			// Wait
			uiSleep (3 * 60);
		};
	};
};
