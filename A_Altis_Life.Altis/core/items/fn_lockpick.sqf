// File: fn_lockpick.sqf
// Author: Tonic
// Modified by: Skalicon & Paratus & Pizza Man
// Description: Main functionality for lockpicking a car or restrained player.

// Parameters (sweet spot param not ideal but for recursion)
params [["_unit", objNull, [objNull]], ["_is_boltcutting", false, [false]], ["_sweet_spot", (random 180) - 90, [0]]];

// Exit conditions
if !(playerSide isEqualTo civilian) exitWith {["You must be a civilian.", "basic"] spawn life_fnc_handleMessage;};
if (life_passiveModeJIP) exitWith {["You cannot lockpick a vehicle while in passive mode! You can disable it on your phone (Y).", "basic"] spawn life_fnc_handleMessage;};
if ((typeOf _unit) isEqualTo "O_Truck_03_covered_F") exitWith {["The locks on this vehicle are too advanced to lockpick!", "basic"] spawn life_fnc_handleMessage;};
if !(isNull objectParent player) exitWith {["You cannot lockpick while inside a vehicle.", "basic"] spawn life_fnc_handleMessage;};
if ((player distance (getMarkerPos "courtroom") < 75) || life_action_in_use) exitWith {};
if !((_unit isKindOf "LandVehicle") || (_unit isKindOf "Air") || (_unit isKindOf "Ship") || (_unit getVariable ["ga_restrained",false])) exitWith {["You cannot lockpick this unit.", "basic"] spawn life_fnc_handleMessage;};
if ((player distance _unit) > 7) exitWith {["You need to be within 7 meters!", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_surrendered", false]) exitWith {["You probably need your hands free to lockpick this!", "basic"] spawn life_fnc_handleMessage;};
if ((_unit getVariable ["ga_side", ""]) isEqualTo "med") exitWith {["Medical vehicles are unable to be stolen!", "basic"] spawn life_fnc_handleMessage;};
if (_unit in life_vehicles) exitWith {["This vehicle is already in your keychain.", "basic"] spawn life_fnc_handleMessage;};
if (_is_boltcutting && ((_unit isKindOf "LandVehicle") || (_unit isKindOf "Air") || (_unit isKindOf "Ship"))) exitWith {};
if ((player getVariable ["ga_adminRestrain", false]) || (player getVariable ["ga_restrained", false])) exitWith {["You cannot do that while restrained!", "basic"] spawn life_fnc_handleMessage;};
if (_unit getVariable ["ga_cantLockpick", false]) exitWith {["This vehicle cannot be lockpicked", "basic"] spawn life_fnc_handleMessage;};
if (_unit getVariable ["ga_disableVehicle", false]) exitWith {["This vehicle cannot be lockpicked", "basic"] spawn life_fnc_handleMessage;};

// Check if the player has the required items
if (_is_boltcutting && (life_inv_boltCutter isEqualTo 0)) exitWith {};
if (!_is_boltcutting && (life_inv_lockpick isEqualTo 0)) exitWith {};

// Close all open dialogs
while {dialog} do {closeDialog 0};

private _vehicle_owners = _unit getVariable ["ga_vehOwners", []];
private _alarm_sound = if !(_unit isKindOf "Air") then {"airalarm"} else {"caralarm"};
private _vehicle_mods = _unit getVariable ["ga_mods", [0, 0, 0, 0, 0, 0, 0, 0, 0]];

// Vehicle identity used for logging (empty when the target is a player)
(_unit getVariable ["ga_dbInfo", []]) params [["_vehicle_owner_pid", "Unknown"], ["_vehicle_plate", "Unknown"]];

// Which lockpicking method the player is using, for logging
private _lockpick_mode = if (life_enableInteractiveLockpicking) then {"interactive"} else {"basic"};

// Get the vehicles's harden lock level (0 = no lock, 1 = basic lock, 2 = medium lock, 3 = advanced lock)
private _hardened_lock_level = _vehicle_mods select 7;

// Check if the unit is not a player
if !(_unit isKindOf "CAManBase") then {
	// Check if vehicle has an alarm
	if ((_vehicle_mods select 0) isEqualTo 1) then {
		// Play alarm sound for all nearby players
		private _to_send = (allPlayers - allDeadMen) select {(_x distance player) <= 50};
		[[_unit, _alarm_sound], "life_fnc_playSound", _to_send] spawn life_fnc_MP;

		// Notify the owner of the vehicle
		if ((_unit getVariable ["ga_alarm_notify", false]) && (serverTime - (_unit getVariable ["ga_alarm_cooldown", -60]) > 60)) then {
			// Update the alarm cooldown
			_unit setVariable ["ga_alarm_cooldown", serverTime, true];

			// Find the owner of the vehicle
			private _all_players = allPlayers;
			private _vehicle_owner_uid = (_vehicle_owners select 0) select 0;
			private _vehicle_owner_index = _all_players findIf {(getPlayerUID _x) isEqualTo _vehicle_owner_uid};

			// Check if the owner is online
			if (_vehicle_owner_index != -1) then {
				// Send a message to the owner that their vehicle alarm is going off
				private _vehicle_name = getText (configFile >> "CfgVehicles" >> (typeOf _unit) >> "displayName");
				[[format ["The alarm of your %1 is going off!", _vehicle_name], "basic"], "life_fnc_handleMessage", (_all_players select _vehicle_owner_index)] spawn life_fnc_MP;
			};
		};
	};
};

// Bolt cutting and lockpicking share this function - boltcutting only ever applies to restrained players (see exit condition above)
switch (_is_boltcutting) do {

	// Boltcutting
	case true: {
		// User began boltcutting
		["AinvPknlMstpSnonWnonDnon_medic_1", 1.5] spawn life_fnc_handleAnim;
		life_action_in_use = true;

		disableSerialization;

		// Init progress bar information
		private _progress_bar_duration = 15; // Seconds

		// Time info
		private _start_time = time;
		private _end_time = _start_time + _progress_bar_duration;

		// Create the progress bar
		private _control_group = [] call life_fnc_createProgressBar;
		private _progress_bar = _control_group controlsGroupCtrl 100;
		private _progress_bar_text = _control_group controlsGroupCtrl 200;
		private _boltcutting_success = false;

		// Perform action
		while {true} do {
			// Failure exit conditions
			if (!life_action_in_use) exitWith {};
			if ((player distance _unit) > 10) exitWith {};
			if (isWeaponDeployed player) exitWith {};
			if ((!alive player ) || (player getVariable ["ga_downed", false])) exitWith {};
			if ((animationState player) isEqualTo "unconscious") exitWith {};
			if ((player getVariable ["ga_adminRestrain", false]) || (player getVariable ["ga_restrained", false]) || (player getVariable ["ga_surrendered",false])) exitWith {};

			private _progress = ((time - _start_time) / _progress_bar_duration) min 1;

			// Update progress bar
			_progress_bar_text ctrlSetText format ["Boltcutting (%1%2)...", round (_progress * 100), "%"];
			_progress_bar progressSetPosition _progress;

			// Success exit conditions
			if (time >= _end_time) exitWith {_boltcutting_success = true};

			uiSleep 0.01;
		};

		// Close progress bar
		[_control_group] call life_fnc_deleteProgressBar;

		// User stopped boltcutting
		[] spawn life_fnc_handleAnim;
		life_action_in_use = false;

		// Check if the boltcutting was successful
		if (_boltcutting_success) then {
			// Take the player's boltcutter
			[false, "boltCutter", 1] call life_fnc_handleInv;

			// Unrestrain the target
			titleText ["You have unrestrained this player.", "PLAIN DOWN"];
			[_unit] spawn life_fnc_unrestrain;

			// Add wanted level to the player for boltcutting someone free
			[["aiding_escape", player], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP;

			// Add experience to the player
			life_side_exp = life_side_exp + 30;

			// Update the player's statistics
			["boltcutted", 1] call life_fnc_statArrUpdate;

			// Log the action
			[["-BOLTCUT-", player, (profileName), format ["successfully boltcut player %1 (%2) free at POS: %3", name _unit, getPlayerUID _unit, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};
	};

	// Lockpicking
	case false: {
		private _lockpick_success = false;
		private _lockpick_interrupted = true;
		private _lockpick_duration = 6; // Seconds
		private _lockpick_chance = 0.2; // 20% chance of success

		call {
			// Vehicle lock level
			if !(_unit isKindOf "CAManBase") then {
				private _added_duration = switch (_hardened_lock_level) do {
					case 3: {3.0}; // Advanced Locks
					case 2: {5.0}; // Medium Locks
					case 1: {7.5}; // Basic Locks
					default {0.0}; // Stock Locks
				};

				// Reduce duration based on highest honor talent
				_lockpick_duration = _lockpick_duration + _added_duration;
			};

			// Bounty hunter (Honor)
			if (license_civ_bounty) then {
				private _reduction = switch (true) do {
					case (14 in life_honor_talents): {0.30}; // Hotwire apprentice
					case (13 in life_honor_talents): {0.15}; // Slim Jim
					default {0};
				};

				// Reduce duration based on highest honor talent
				_lockpick_duration = _lockpick_duration * (1 - _reduction);
			};

			// Rebel (Infamy)
			if (license_civ_rebel) then {
				private _reduction = switch (true) do {
					case (5 in life_infamy_talents): {0.25}; // Phantom Hands
					case (4 in life_infamy_talents): {0.20}; // Nimble Fingers
					case (3 in life_infamy_talents): {0.15}; // Agile Cracker
					case (2 in life_infamy_talents): {0.10}; // Swift Tumbler
					case (1 in life_infamy_talents): {0.05}; // Skilled Fingers
					default {0};
				};

				// Reduce duration based on highest infamy talent
				_lockpick_duration = _lockpick_duration * (1 - _reduction);
			};
		};

		call {
			// Check if the player is lockpicking a military vehicle
			private _is_military_vehicle = (typeOf _unit) in ["O_MRAP_02_F", "B_MRAP_01_F", "I_MRAP_03_F", "I_APC_Wheeled_03_cannon_F"];

			// Check if player's gang owns the gang fortress
			private _my_gang_id = life_gang_data param [0, -1];
			private _gang_fortress_data = gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]];
			private _does_player_own_gang_fortress = !(_gang_fortress_data param [2, false]) && ((_gang_fortress_data param [0, -1]) isEqualTo _my_gang_id);

			// Adjust starting success percentage based on the vehicle type
			if (_is_military_vehicle) then {_lockpick_chance = 0.05};
			if (_unit isKindOf "Air") then {_lockpick_chance = 0.10};

			// Adjust for lifetime quests
			if ((_unit isKindOf "CAManBase") && (454 in life_completedLifetimeQuests)) then {_lockpick_chance = _lockpick_chance + 0.10};
			if (((_unit getVariable ["ga_side", ""]) isEqualTo "cop") && (459 in life_completedLifetimeQuests)) then {_lockpick_chance = _lockpick_chance + 0.10};

			// Adjust for gang fortress ownership
			if (_does_player_own_gang_fortress) then {_lockpick_chance = _lockpick_chance + 0.10};

			// The Twocker talent used to give +10% for vehicles (just give everyone +10%, talents are gone)
			if !(_unit isKindOf "CAManBase") then {_lockpick_chance = _lockpick_chance + 0.10};

			// Rebel (infamy)
			if (license_civ_rebel) then {
				private _added_chance = switch (true) do {
					case (7 in life_infamy_talents): {0.10}; // Precision Picker II
					case (6 in life_infamy_talents): {0.05}; // Precision Picker I
					default {0};
				};

				// Increase success chance based on highest infamy talent
				_lockpick_chance = _lockpick_chance + _added_chance;
			};

			// Bounty hunter (Honor)
			if (license_civ_bounty) then {
				private _added_chance = switch (true) do {
					case (15 in life_honor_talents): {0.10}; // Lockpick and a Dream
					default {0};
				};

				// Increase success chance based on highest infamy talent
				_lockpick_chance = _lockpick_chance + _added_chance;
			};

			// Zaros Turf
			private _zaros_turfs = [] call life_fnc_getOwnedTurfs;
			if ("zaros" in _zaros_turfs) then {
				_lockpick_chance = _lockpick_chance + 0.05;
			};
		};

		// User began lockpicking
		["AinvPknlMstpSnonWnonDnon_medic_1", 1.5] spawn life_fnc_handleAnim;
		life_action_in_use = true;

		// Check which type of lockpicking is being performed
		switch (life_enableInteractiveLockpicking) do {

			// Interactive lockpicking
			case true: {
				[_unit] spawn {
					params [["_unit", objNull]];
					private _failure = false;

					while {true} do {
						// Failure exit conditions
						if (!life_action_in_use) then {_failure = true};
						if ((player distance _unit) > 10) then {_failure = true};
						if (isWeaponDeployed player) then {_failure = true};
						if ((animationState player) isEqualTo "unconscious") exitWith {_failure = true};
						if ((!alive player ) || (player getVariable ["ga_downed", false])) then {_failure = true};
						if ((player getVariable ["ga_adminRestrain", false]) || (player getVariable ["ga_restrained", false]) || (player getVariable ["ga_surrendered",false])) then {_failure = true};

						// Check if lockpicking complete to stop the loop
						if (_failure) exitWith {"pizza_lockpick" cutRsc ["Default", "plain"]};

						uiSleep 0.01;
					};
				};

				// Determine difficulty of lockpicking
				private _difficulty_level = if (_unit isKindOf "CAManBase") then {1} else {_hardened_lock_level};

				private _interactive_lockpick_return = [_difficulty_level, [_lockpick_chance, _lockpick_duration], _sweet_spot] call life_fnc_interactiveLockpicking;
				_interactive_lockpick_return params ["_interactive_lockpick_success", "_interactive_lockpick_interrupted"];

				_lockpick_success = _interactive_lockpick_success;
				_lockpick_interrupted = _interactive_lockpick_interrupted;
			};

			// Basic lockpicking
			case false: {
				disableSerialization;

				// Time info
				private _start_time = time;
				private _end_time = _start_time + _lockpick_duration;

				// Create the progress bar
				private _control_group = [] call life_fnc_createProgressBar;
				private _progress_bar = _control_group controlsGroupCtrl 100;
				private _progress_bar_text = _control_group controlsGroupCtrl 200;

				// Perform action
				while {true} do {
					// Failure exit conditions
					if (!life_action_in_use) exitWith {};
					if ((player distance _unit) > 10) exitWith {};
					if (isWeaponDeployed player) exitWith {};
					if ((animationState player) isEqualTo "unconscious") exitWith {};
					if ((!alive player) || (player getVariable ["ga_downed", false])) exitWith {};
					if ((player getVariable ["ga_adminRestrain", false]) || (player getVariable ["ga_restrained", false]) || (player getVariable ["ga_surrendered",false])) exitWith {};

					private _progress = ((time - _start_time) / _lockpick_duration) min 1;

					// Update progress bar
					_progress_bar_text ctrlSetText format ["Lockpicking (%1%2)...", round (_progress * 100), "%"];
					_progress_bar progressSetPosition _progress;

					// Success exit conditions
					if (time >= _end_time) exitWith {_lockpick_interrupted = false};

					uiSleep 0.01;
				};

				// Close progress bar
				[_control_group] call life_fnc_deleteProgressBar;

				// Check if the player finished lockpicking
				if (!_lockpick_interrupted) then {
					if ((random 1) <= _lockpick_chance) then {_lockpick_success = true};
				};
			};
		};

		// User stopped lockpicking
		[] spawn life_fnc_handleAnim;
		life_action_in_use = false;

		// Exit if the lockpicking was interrupted
		if (_lockpick_interrupted) exitWith {};

		// Take player's lockpick
		[false, "lockpick", 1] call life_fnc_handleInv;

		// Check if the lockpicking was successful
		if (_unit isKindOf "CAManBase") then {
			if (_lockpick_success) then {
				// Inform the player that the lockpicking was successful
				titleText ["You have unrestrained this player.", "PLAIN DOWN"];

				// Unrestrain the target
				[_unit] spawn life_fnc_unrestrain;

				// Add wanted level to the player for lockpicking someone free
				[["aiding_escape", player], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP;

				// Add experience to the player
				life_side_exp = life_side_exp + 30;

				// Update the player's statistics
				["lockpick_suc", 1] call life_fnc_statArrUpdate;

				// HandleQuestActions (Search me to find all handlers)
				["action", "lockpickplayer", 1] call life_fnc_handleQuest;

				// Log the action
				[["-LOCKPICKED-", player, (profileName), format ["successfully lockpicked player %1 (%2) free at POS: %3 - Mode: %4", name _unit, getPlayerUID _unit, getPosATL player, _lockpick_mode]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
			} else {
				// Inform the player that the lockpicking failed
				titleText ["The lockpick broke.", "PLAIN DOWN"];

				// Update the player's statistics
				["lockpick_fail", 1] call life_fnc_statArrUpdate;

				// Log the failed attempt (diag log only - not stored in the database)
				[["-LOCKPICKFAILED-", player, (profileName), format ["failed to lockpick player %1 (%2) at POS: %3 - Mode: %4", name _unit, getPlayerUID _unit, getPosATL player, _lockpick_mode]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
			};
		} else {
			if (_lockpick_success) then {
				// Capture the vehicle's state before it is modified below (used for logging)
				private _previous_keychain = _vehicle_owners apply {_x param [0, "Unknown"]};

				// Inform the player that the lockpicking was successful
				titleText ["You now have keys to this vehicle.", "PLAIN DOWN"];

				// Add the vehicle to the player's keychain
				_vehicle_owners pushBack [getPlayerUID player, profileName];
				_unit setVariable ["ga_vehOwners", _vehicle_owners, true];
				life_vehicles pushBack _unit;

				if (_unit getVariable ["ga_SRTconvoy", false]) then {_unit setVariable ["ga_SRTconvoy", false, true]};

				// Update the player's statistics
				["lockpick_suc", 1] call life_fnc_statArrUpdate;

				// Bank delivery mission
				if ((_unit getVariable ["ga_bankdriving", false]) && (life_bank_stage isEqualTo 0)) then {
					titleText ["You have stolen $15,000 from the vehicle", "PLAIN DOWN"];
					[true, "bank_money", 15000] call life_fnc_handleInv;
					_unit setVariable ["ga_bankdriving", false, true];

					// Log the theft
					[["-LOCKPICKED-", player, (profileName), format ["stole $15,000 of bank money from lockpicked bank delivery vehicle %1 (Plate: %2) at POS: %3", typeOf _unit, _vehicle_plate, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
				};

				// Illegal bank delivery mission
				if ((_unit getVariable ["ga_bankIllegal", false]) && (life_bank_stage isEqualTo 0)) then {
					[true, "bank_money", 20000] call life_fnc_handleInv;
					_unit setVariable ["ga_bankIllegal", false, true];

					// Log the theft
					[["-LOCKPICKED-", player, (profileName), format ["stole $20,000 of bank money from lockpicked illegal bank delivery vehicle %1 (Plate: %2) at POS: %3", typeOf _unit, _vehicle_plate, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
				};

				if (_unit getVariable ["ga_unionOwned", false]) then {
					_unit setVariable ["ga_unionStolen", true, true];
					[[true, _unit], "TON_fnc_trackUnionCars", 2] spawn life_fnc_MP;
					["You have lockpicked a union vehicle, the police have been notified and the lowjack is now active!", "basic"] spawn life_fnc_handleMessage;
					[[format ["A Union vehicle has been stolen, the lowjack has been activated and its location is marked on your map"], "basic"], "life_fnc_handleMessage", west] spawn life_fnc_MP;
				};

				// Add experience to the player
				life_side_exp = life_side_exp + 40;

				// Add infamy to the player for lockpicking
				[12, true] call life_fnc_addInfamy;

				// HandleQuestActions (Search me to find all handlers)
				["action", "lockpickvehicle", 1] call life_fnc_handleQuest;
				if ((_unit getVariable ["ga_side", ""]) isEqualTo "cop") then {["action", "lockpickcopvehicle", 1] call life_fnc_handleQuest};

				// Bounty hunter (Honor)
				if !(playerSide isEqualTo west) then {
					// Start with zero chance
					private _avoid_charge_chance = 0;

					// Get the vehicle owner's uid
					private _owner_uid = (_vehicle_owners select 0) select 0;

					// Check if the vehicle owner is one of the player's bounties
					if ((life_bounty_list findIf {_owner_uid in _x}) >= 0) then {
						_avoid_charge_chance = switch (true) do {
							case (21 in life_honor_talents): {0.30};
							case (20 in life_honor_talents): {0.20};
							case (19 in life_honor_talents): {0.10};
							default {_avoid_charge_chance};
						};
					};

					// Give player the charge if they fail the chance
					if ((random 1) > _avoid_charge_chance) then {[["grand_theft", player], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP};
				};

				// Log the action
				[["-LOCKPICKED-", player, (profileName), format ["successfully lockpicked vehicle %1 at POS: %2 - Plate: %3 - OwnerUID: %4 - Keychain: %5 - LockLevel: %6 - Mode: %7", typeOf _unit, getPosATL player, _vehicle_plate, _vehicle_owner_pid, _previous_keychain, _hardened_lock_level, _lockpick_mode]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
			} else {
				// Inform the player that the lockpicking failed
				titleText ["The lockpick broke.", "PLAIN DOWN"];

				// Update the player's statistics
				["lockpick_fail", 1] call life_fnc_statArrUpdate;

				// Add wanted level to the player for failing to lockpick the vehicle
				if !(playerSide isEqualTo west) then {[["attempted_auto_theft", player], "TON_fnc_wantedAdd", false, false] spawn life_fnc_MP};

				// Log the failed attempt (diag log only - not stored in the database)
				[["-LOCKPICKFAILED-", player, (profileName), format ["failed to lockpick vehicle %1 at POS: %2 - Plate: %3 - OwnerUID: %4 - Keychain: %5 - LockLevel: %6 - Mode: %7", typeOf _unit, getPosATL player, _vehicle_plate, _vehicle_owner_pid, (_vehicle_owners apply {_x param [0, "Unknown"]}), _hardened_lock_level, _lockpick_mode]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
			};

			// Update vehicle's idle timer
			[_unit, 900] call life_fnc_setVehicleIdle;
		};

		// Run the script again if player is using interactive lockpicking
		if ((life_enableInteractiveLockpicking) && {!_lockpick_success}) then {
			if ((!isNull _unit) && {alive _unit} && {(player distance _unit) <= 5} && {life_inv_lockpick > 0} && {(speed _unit) < 2} && {(_unit isKindOf "Car") || (_unit isKindOf "Air") || (_unit isKindOf "Ship")} && {!(_unit in life_vehicles)} && {isNull (objectParent player)}) then {
				// Recursive call
				[_unit, false, _sweet_spot] spawn life_fnc_lockpick;
			};
		};
	};
};
