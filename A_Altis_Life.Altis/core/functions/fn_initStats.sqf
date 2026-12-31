// File: fn_initStats;

[
	{
		// Sync the stats every 5 minutes
		[9] call life_fnc_ClupdatePartial;

		if (life_newPlyrRev > 4) then {
			[[1, player, "Potential Revive Exploit", format ["This player has done %1 revives in the last 5 minutes and could be exploiting revive fees.", life_newPlyrRev]], "TON_fnc_discordEmbed", 2] call life_fnc_MP;
		};

		life_newPlyrRev = 0;

		// Sync non-seasonal quest data
		[1] call life_fnc_questSync;

		// Sync seasonal quest data
		private _syncQuest = false;
		if (!(life_LifetimeProgressQuests isEqualTo []) && !(life_lastSynced_LifetimeProgressQuests isEqualTo life_LifetimeProgressQuests)) then {_syncQuest = true};
		if !(life_lastSynced_completedLifetimeQuests isEqualTo life_completedLifetimeQuests) then {_syncQuest = true};
		if (_syncQuest) then {[20] call life_fnc_ClupdatePartial};
	},
	[],
	300
] call life_fnc_addPerFrameHandler;

[
	{
		params [
			["_args", [0], [[]]],
			["_handle", -1, [0]]
		];

		_args params [["_civTime", 0, [0]]];

		// Nothing counts until the player is actually in the world. Before that they sit at the
		// pre-spawn holding area next to Respawn_west with the loading screen and spawn menu up, and
		// for cops any of the fn_initCop endMission checks (whitelist, slot limits, DLC) can still
		// boot them.
		//
		// This tests the condition rather than latching at a spawn site, because two initial-join
		// paths never reach fn_spawnConfirm: a civ restored to life_ses_last_pos (fn_initCiv) and a
		// player reconnecting while arrested (fn_initCiv -> life_fnc_pris0n). Latching at call sites
		// would cost those players their entire session. ">1000m from Respawn_west" is the same test
		// the codebase already uses for "in the world" (fn_ClupdatePartial, fn_ClupdateRequest).
		// Nearest real spawn is civ_spawn_3 at ~8.5km, jail ~14.2km; the only thing inside the radius
		// is respawn_civilian at ~585m, which is the civ half of the same holding area.
		//
		// One-way, matching the waitUntil this replaced: a later death parks the player back at
		// Respawn_west, and that must not stop the clock.
		if (!life_playtimeStarted && {(player distance2D (getMarkerPos "Respawn_west")) > 1000}) then {
			life_playtimeStarted = true;
		};

		if (life_playtimeStarted) then {
			if (playerSide isEqualTo civilian && (SRV_dominationEvent select 0) && ((getPlayerUID player) in SRV_dominationPlayers)) then {
				private _timeOn = profileNameSpace getVariable ["ga_lastdom_minutesOnline", [ASY_instance_id, 0]] param [1, 0];
				private _timeOn = _timeOn + 1;

				profileNameSpace setVariable ["ga_lastdom_minutesOnline", [ASY_instance_id, _timeOn]];

				if (_timeOn isEqualTo 30) then {
					[[getPlayerUID player, profileName, "addToPaycheck"], "TON_fnc_dominationStats", 2] spawn life_fnc_MP;
				};

				A_stats_civTime = A_stats_civTime + 1;
				["civ_playtime", 1] call life_fnc_statArrUpdate;
			} else {
				switch (playerSide) do {
					case west: {
						A_stats_copTime = A_stats_copTime + 1;
						life_houseTimer = life_houseTimer + 1;

						["cop_playtime", 1] call life_fnc_statArrUpdate;
					};

					case civilian: {
						A_stats_civTime = A_stats_civTime + 1;

						["civ_playtime", 1] call life_fnc_statArrUpdate;

						if !(life_houses isEqualTo []) then {
							life_houseTimer = life_houseTimer + 1;
						};
					};

					case independent: {
						A_stats_medTime = A_stats_medTime + 1;
						life_houseTimer = life_houseTimer + 1;

						["medic_playtime", 1] call life_fnc_statArrUpdate;
					};
				};

				if (life_houseTimer >= 10) then {
					life_houseTimer = 0;
					[["updateHouseTime", [player]], "TON_fnc_houseTaxSRV", 2] spawn life_fnc_MP;
				};
			};
		};

		// Flags a client that edited A_stats_civTime directly rather than letting it tick up normally.
		if (playerSide isEqualTo civilian && {!isNil "A_stats_civTime"}) then {
			if ((A_stats_civTime - _civTime) > 10) then {
				[player, [71, _civTime, str A_stats_civTime]] remoteExec ["TON_fnc_wacClient", 2];
			};
		};

		_args set [0, A_stats_civTime];

		life_mpCalls = [];
	},
	[A_stats_civTime],
	60
] call life_fnc_addPerFrameHandler;
