// File: fn_initCiv.sqf
// Author: Tonic

["waitForPlay"] call life_fnc_welcomeUI;

civ_spawn_1 = nearestObjects [getMarkerPos  "civ_spawn_1", ["Land_i_Shop_01_V1_F","Land_i_Shop_02_V1_F","Land_i_Shop_01_V1_dam_F","Land_i_Shop_02_V1_dam_F","Land_i_Barracks_V1_F","Land_i_Barracks_V2_dam_F","Land_i_Barracks_V2_F","Land_i_Garage_V1_F"],100];
civ_spawn_2 = nearestObjects [getMarkerPos  "civ_spawn_2", ["Land_i_Shop_01_V1_F","Land_i_Shop_02_V1_F","Land_i_Shop_01_V1_dam_F","Land_i_Shop_02_V1_dam_F","Land_i_Barracks_V1_F","Land_i_Barracks_V2_dam_F","Land_i_Barracks_V2_F","Land_i_Garage_V1_F"],100];
civ_spawn_3 = nearestObjects [getMarkerPos  "civ_spawn_3", ["Land_i_Shop_01_V1_F","Land_i_Shop_02_V1_F","Land_i_Shop_01_V1_dam_F","Land_i_Shop_02_V1_dam_F","Land_i_Barracks_V1_F","Land_i_Barracks_V2_dam_F","Land_i_Barracks_V2_F","Land_i_Garage_V1_F"],100];
civ_spawn_4 = nearestObjects [getMarkerPos  "civ_spawn_4", ["Land_i_Shop_01_V1_F","Land_i_Shop_02_V1_F","Land_i_Shop_01_V1_dam_F","Land_i_Shop_02_V1_dam_F","Land_i_Barracks_V1_F","Land_i_Barracks_V2_dam_F","Land_i_Barracks_V2_F","Land_i_Garage_V1_F"],100];
donor_town =  nearestObjects [getMarkerPos  "donor_town",  ["Land_i_Shop_01_V1_F","Land_i_Shop_02_V1_F","Land_i_Shop_01_V1_dam_F","Land_i_Shop_02_V1_dam_F","Land_i_Barracks_V1_F","Land_i_Barracks_V2_dam_F","Land_i_Barracks_V2_F","Land_i_Garage_V1_F"],150];

waitUntil {!(isNull (findDisplay 46))};

if ((life_is_arrested select 0) isEqualTo 1) then {
	//life_is_arrested set [0, 0];
	[player, false, false, false, true] spawn life_fnc_pris0n;
} else {
	if ((count life_ses_last_pos > 2) && (ASY_Server isEqualTo 1)) then {
		private _asy_dmg = player;
		asyv_thirst = profileNamespace getVariable ["ga_thirst",100];
		asyv_hunger = profileNamespace getVariable ["ga_hunger",100];
		player setDir (profileNamespace getVariable ["ga_playerDir",0]);
		_asy_dmg setDamage (profileNamespace getVariable ["ga_playerDamage",0]);

		if (life_ses_last_pos distance [0,0,0] > 500) then {
			if ((life_ses_last_pos select 2) > 50) then {
				life_ses_last_pos set [2, 0];
			};

			private _rebelMarkers = ["Rebelop_1","Rebelop_2","Rebelop_3","Rebelop_8","Rebelop_5","Rebelop_6", "Rebelop_12", "Rebelop_7"];
			private _markerIndex = _rebelMarkers findIf {life_ses_last_pos distance (getMarkerPos _x) <= 150};

			if !(_markerIndex isEqualTo -1) then {
				private _marker = _rebelMarkers select _markerIndex;
				private _toSend = (allPlayers select {isPlayer _x && _x distance (getMarkerPos _marker) <= 150 && !(life_gang_data param [0, -33] isEqualTo (_x getVariable ["gang_data", [-22]] select 0))}) - [player];
				if (_toSend isEqualTo []) exitWith {};
				[[[0, 1, 2], "A potentially hostile player has entered the world nearby!"], "life_fnc_broadcast", _toSend] spawn life_fnc_MP;
			};

			// Load dynamic map around players saved pos, then complete init
            private _zone = dynamicMap_zoneLocations param [dynamicMap_zoneLocations findIf {((life_ses_last_pos distance2D (_x select 0)) < _x select 1)}, []];
            waitUntil {missionNamespace getVariable [format ["dynamicMap_%1_status", _zone param [2, -1]], "active"] isEqualTo "active"};
			if (surfaceIsWater life_ses_last_pos) then {player setPosASL life_ses_last_pos} else {player setPosATL life_ses_last_pos};
		} else {
			[] call life_fnc_spawnMenu;
			waitUntil {!isNull (findDisplay 38500)};
			waitUntil {isNull (findDisplay 38500)};
		};
	} else {
		[] call life_fnc_spawnMenu;
		waitUntil {!isNull (findDisplay 38500)};
		waitUntil {isNull (findDisplay 38500)};
	};
};

[
	{
		if (alive player) then {
			[10] call life_fnc_ClupdatePartial;
		};
	},
	[],
	240
] call life_fnc_addPerFrameHandler;

// Federal Reserve Cameras
[
	{
		if ((position player) inPolygon fedWalls) then {

			// If federal reserve can be robbed
			if (((time - (life_fed_robbed select 1)) >= (60 * 60)) && ([life_fed_robbed select 2, true, false] call life_fnc_policeRequired) && !(life_fed_robbed select 0)) then {

				// Init
				private _identityHidden = ((goggles player) in life_masks);
				private _chance = if (_identityHidden) then {10} else {4};
				private _robberyItems = [life_inv_drill, life_inv_goldbar, life_inv_boltCutter, life_inv_demoCharge];

				// Check if player was spotted by security cameras
				if (((ceil (random _chance)) isEqualTo 1) && ((_robberyItems findIf {_x >= 1}) >= 0)) then {

					// Check for additional federal events
					if (([] call life_fnc_activeFederalEvent) || (SRV_lastRobbery > (serverTime - (60 * 15)))) then {
						if ([] call life_fnc_activeFederalEvent) then {
							["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;
						};
						if (SRV_lastRobbery > (serverTime - (60 * 15))) then {
							[2, format ["Security is high due to a recent robbery and you cannot start the robbery. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast;
						};
					} else {
						// Trigger alarm
						[2, "You have been spotted by the Federal Reserve Security and set off a security alarm! You, and any who are with you, are now wanted for federal reserve robbery."] call life_fnc_broadcast;
						[[player], "TON_fnc_fedRobbery", 2] spawn life_fnc_MP;
					};
				};
			}
		}
	},
	[],
	30
] call life_fnc_addPerFrameHandler;

// Informants, etc.
[
	{
		if ((life_wantedAmount > 10000) && !(call life_fnc_isDominationActive)) then {
			private _toSend = (allPlayers - [allDeadMen] - [player]) select {side _x isEqualTo west || (side _x isEqualTo civilian && _x getVariable ["ga_isBountyHunter", false])};

			if ((round (random 1)) isEqualTo 0) then {
				private _nearTown = (player distance (getMarkerPos "city") < 250) || (player distance (getMarkerPos "donor_town") < 250) || (player distance (getMarkerPos "civ_spawn_2") < 250) || (player distance (getMarkerPos "civ_spawn_3") < 250) || (player distance (getMarkerPos "civ_spawn_4") < 250);

				if (_nearTown) then {
					[[7, profileName, "0", player], "life_fnc_clientMessage", _toSend] spawn life_fnc_MP;
				} else {
					private _marker = [allMapMarkers, player] call BIS_fnc_nearestPosition;

					if ((getMarkerColor _marker) in ["ColorRed", "ColorEast"]) then {
						if !("_USER_DEFINED" in _marker) then { // Prevent manually placed markers from setting this off.
							if ((player distance2D (getMarkerPos _marker) < 300)) then {
								[[7, profileName, "1", player], "life_fnc_clientMessage", _toSend] spawn life_fnc_MP;
							};
						};
					};
				};
			};
		};
	},
	[],
	300
] call life_fnc_addPerFrameHandler;

[
	{
		if (alive player && !(life_isDead)) then {
			private _currentWeapon = primaryWeapon player;
			private _removeWeapon = false;
			private _message = "The weapon slipped through your fingers cause you were not skilled enough to use it, learn the appropriate prestige tier to utilize this weapon!";
			switch (true) do {
				case ((!license_civ_bounty) && (_currentWeapon in ["arifle_MX_F","arifle_MXC_F","arifle_MX_khk_F"])): {_removeWeapon = true; _message = "You cannot carry an MX without a BH License and the Master Bounty Hunter Talent!"};
			};
			if (_removeWeapon) then {
				private _gwh = createVehicle ["GroundWeaponHolder", getPosATL player, [], 0, "CAN_COLLIDE"];
				private _gItems = primaryWeaponItems player;
				player removeWeapon (primaryWeapon player);
				_gwh addWeaponCargoGlobal [_prev, 1];
				{_gwh addItemCargoGlobal [_x, 1]} forEach _gItems;
				[_message, "basic"] spawn life_fnc_handleMessage;
			};
		};
	},
	[],
	15
] call life_fnc_addPerFrameHandler;

// Check for AFK
/*
[
	{
		if (((time - life_lastActiveInput) >= 600) && (count allPlayers >= 115)) then {
			[] spawn{
				[["-AFKKICKED-", player, (profileName), format ["was kicked for being afk, their last inputed keyboard action was %1 seconds ago.", (time - life_lastActiveInput)]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
				uiSleep 3;
				[[20, player], "TON_fnc_hackDetection", 2] call life_fnc_MP;
			};
		};
	},
	[],
	15
] call life_fnc_addPerFrameHandler;
*/

if ((license_civ_bounty) && !(call life_fnc_isDominationActive)) then {
	[[getPlayerUID player], "TON_fnc_srvPersistentBounties", 2] spawn life_fnc_MP;
	player setVariable ["ga_isBountyHunter", true, true];
};
player setVariable ["ga_eventSpawn", false, false];
life_maxTalents = 20;
[] call life_fnc_verifyTalents;

[] spawn life_fnc_trackMarkers;

if (SRV_ufoCrash select 0) then {
	uiSleep 5;
	[(SRV_ufoCrash select 3)] spawn life_fnc_ufoCrash;
};

/*[] spawn{
	uiSleep 5;
	[format ["<t color='#FF0000'><t size='1.5'><t align='center'>Important Notice<br/><br/></t></t></t>The server is currently running as Asylum Server #%1. This server will load different housing data depending on the weekday to mimic either Asylum Server 1 or 2.<br/><br/>The next restart will load housing data for Asylum Server #%2.<br/><br/>The schedule is as follows:<br/>Sunday - Server 2<br/>Monday - Server 1<br/>Tuesday - Server 2<br/>Wednesday - Server 2<br/>Thursday - Server 1<br/>Friday - Server 1<br/>Saturday - Server 1<br/><br/>For current server time and date visit the following link: https://time.is/UTC<br/><br/>More information regarding this can be found on the website: https://my.asylum-redux.com.",ASY_Server,nextServerProfile], "servernotice"] spawn life_fnc_handleMessage;
};*/

[] spawn life_fnc_serverInfoMessages;

// Start tutorial stuff - 3 hours or below
if (((profileNamespace getVariable ["ga_tutorialProgress", -1]) < 8) && A_stats_civTime < 360) then {
	player setVariable ["ga_tutorialEnabled", true, true];
	[] spawn{
		uiSleep 5;
		[] spawn life_fnc_tutorialNewPlayer;
	};
} else {
	if (A_stats_civTime >= 360 && A_stats_civTime <= 600) then {
		[format ["<t color='#FF0000'><t size='1.5'><t align='center'>Tutorials<br/><br/></t></t></t>We see that you have completed our tutorials but you are still a fairly new player, we'd like to give you a friendly reminder that you can always check out the tutorials in your phone by pressing Y and clicking on the tab tutorials (the app with the question mark!)"], "warning"] spawn life_fnc_handleMessage;
	};
	player setVariable ["ga_tutorialEnabled", false, true];
	profileNamespace setVariable ["ga_tutorialProgress", 8];
};

if !(call life_fnc_isDominationActive) then {
	// Passive mode
	if (call life_newplayer) then {
		[] spawn{
			uiSleep 7;
			["initMessage"] spawn life_fnc_passiveMode;
		};
	};
};



// Quest loot
[] spawn{
	uiSleep 7.5;
	if !((profileNamespace getVariable ["ga_questChestLootArray", []]) isEqualTo []) then {
		[["-QUESTLOOTEXPLOIT-", player, profileName, format ["%1", profileNamespace getVariable ["ga_questChestLootArray", []]]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		profileNamespace setVariable ["ga_questChestLootArray", []];
	};
};

// Login bonus reminder
[] spawn{
	uiSleep 30;
	life_loginBonusData params ["_playerUID", "_consecutiveDays", "_needsGift", "_wipeProgress"];
	if ((_needsGift) && !(call life_fnc_isDominationActive)) then {
		["You have a login bonus available for you! Type !loginbonus to retrieve it.", "login_bonus"] spawn life_fnc_handleMessage;
	};
};

// Christmas gift reminder
[] spawn{
	if (!("winter" in SRV_enabledSeasonalEvents)) exitWith {};
	uiSleep 30;
	life_christmasTreeGiftData params ["_playerUID", "_needsGift"];
	if ((_needsGift) && !(call life_fnc_isDominationActive)) then {
		["You have not opened your Christmas gift yet, go to the Christmas tree to open your gift.", "christmas_present"] spawn life_fnc_handleMessage;
	};
};

// JIP gang fort
[] spawn{
	uiSleep 10;
	["missedMessages"] spawn life_fnc_initGangFortClient;
	["missedMessages"] spawn life_fnc_initGangBoatClient;
	["missedMessages"] spawn life_fnc_initDominationEvent;
};
