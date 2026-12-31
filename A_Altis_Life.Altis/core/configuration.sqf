#include "..\macro.h"
// Description: Master client configuration. Sets up the client's variables; other configuration files exist elsewhere in the system.

// Backend Variables

life_clothing_uniform = -1;
life_didServerRespond = false;
life_wongsCartel = [false,0,-1];
life_gangfund_ready = false;
life_radar_active = false;
life_garage_store = false;
// life_totalCrimes needs to always be # of crimes +1 due to first index of the crimes array being the bounty.
life_totalCrimes = 1 + (["getAmountOfCharges"] call life_fnc_wantedChargesConfig);
life_treasureSpot = nil;
life_lastSynced_gear = "";
life_cocaine_effect = [false, time];
life_prestige = 0;
life_disabled_spawns = [];
life_gang_data = [];
life_showCams = false;
life_session_completed = false;
life_honor_exp = 0;
life_lastCompCheck = time;
life_dead_gear = [];
life_deadcop_gear = [];
life_regeared = false; // Cops get one Gear Up rebuy per death; reset by the killed handlers.
life_arrestingBounty = false;
life_action_pickingUp = false;
life_holding_barrel = objNull;
life_corpse = objNull;
life_infamy_talents = [];
life_input_response = "";
medicAirDrop = objNull;
life_death_timer = 8;
life_kill_cache = [];
life_bounty_list = [];
life_movedItem = false;
life_action_gathering = false;
life_cocainePitRunning = nil;
life_bounty_uid = [];
life_jailPos = getMarkerPos "corrections";
life_gang_challenges = [];
life_is_arrested = [0,0,0];
life_lootKeys = [];
life_last_vdm = 0;
life_interrupted = false;
life_gangHistory_Ready = false;
asyv_statTotals = createHashMap;
life_lastGroup = grpNull;
life_gfunds_active = false;
life_session_tries = 0;
life_coprole = "";
life_isDetective = false;
life_side_exp = 0;
life_respawned = false;
life_scriptCooldowns = [];
life_pickMenuItems = [];
life_capturingCartel = false;
life_last_restrained = 0;
life_adminForce = false;
life_sideChatKickCount = 0;
life_houseTxn = false;
life_bail_paid = false;
life_trunk_vehicle = objNull;
life_lastPersistVar = ["",time];
life_escort = objNull;
life_gang_exp = 0;
life_lootRewards = [];
life_actualLootRewards = [];
life_medic_enroute = objNull;
life_track_radius = 300;
life_purchasedGear = [];
life_drugCartel = [false,0,-1];
life_is_virtual = true;
life_jailReleaseTime = 99999;
life_gang_funds = -1;
life_idleVehicleCache = [];
life_laser_inprogress = false;
life_last_broadcast = 0;
life_inventoryInteraction = false;
life_knockout = false;
life_holstered = false;
life_GWWinners = ["76561198990000010","76561198990000011","76561198990000012","76561198990000013","76561198990000014","76561198990000015","76561198990000016","76561198990000017","76561198990000018"];
life_CQWinners = [""]; // UIDs of players with at least one win
life_breakout = false;
life_old_group = grpNull;
life_hornCooldown = 0;
life_honor_talents = [];
life_siren_obj = objNull;
life_istagged = false;
life_impound_inuse = false;
life_garageData = [];
bounty_line = 100;
life_activeSWAT = false;
life_activeEnhancedResponse = false;
life_SWATActionAvail = false;
life_EnhancedResponseActionAvail = false;
life_redeploySWAT = false;
life_last_wanted = 0;
// life_armsCartel = [owner?,amount to send,gangid of owner]
life_armsCartel = [false,0,-1];
life_lastUpdateRequest = "";
life_respawn_timer = 0.6;
life_parole_end = -1; // serverTime the current parole runs out at, -1 when not on parole
life_parole_prompt = false; // A parole offer is on screen right now
life_rappelling = false; // Currently on a rope under a helicopter
life_last_shank = -200;
life_arrest_cap = 250000;
life_lastSoldHouse = objNull;
life_pumped_barrel = objNull;
life_clothingShop_skins = ["",""];
life_spikestrip = objNull;
life_gang_wars = [];
life_my_gang = objNull;
life_isSwat = false;
life_placing = objNull;
// AsylumClientSettings indices (keep in sync with fn_settingsInit.sqf / fn_settingsMenu.sqf when adding entries):
// 0: life_wallpaper, 1: tawvd_foot, 2: tawvd_car, 3: tawvd_air, 4: life_volume, 5: life_isRingEnabled,
// 6: life_envSounds, 7: life_scrollDisabled, 8: life_hexMode, 9: life_showTitle, 10: life_earplugsToggle,
// 11: life_incomingCallsIgnored, 12: life_gangInvitesIgnored, 13: life_ambientLifeEnabled, 14: life_isCustomHexesEnabled,
// 15: life_enableDomHUD, 16: life_enableDomHUDIcons, 17: life_enableFlagIcons, 18: life_enableAsylumPlusIcon,
// 19: life_enableKillNotifications, 20: life_nightBrightness, 21: life_enableGroupHud, 22: life_enableInteractiveLockpicking,
// 23: life_compassHudToggle, 24: life_vehicleChatSwitch, 25: life_civSpawnNvgBino
life_clientDefaultSettings = [1,2000,2000,2000,0.3,true,true,false,true,true,false,false,false,true,true,true,true,true,true,true,0.5,true,true,true,false,true];
life_markerDefaultSettings = [1,1,1,1,1,1,1,1,1,1,1,1,1];
life_adminMode = false;
life_protesting = false;
life_net_dropped = false;
life_garageCount = -1;
life_clothing_store = "";
//life_redgull_effect = [false, time]; <- in initspy
life_gang_talents = [];
life_targetGroup = [];
life_fed_cams = [];
life_deathCamera = objNull;
life_deathCameraEVH = -1;
life_mpCalls = [];
life_turf_list = [];
life_is_processing = false;
life_pain = 0;
life_bloodMoneyShop = false;
life_achievements = [];
life_houseListMarkers = [];
// life_uniformBackpack_skins = [-1, -1]; --- Handled in requestReceived
life_preRespawnUniformBackpackSkins = [-1, -1];
life_hit_explosive = false;
life_jailPoly = [[16809.9,13637.2,0],[16758.9,13691.2,0],[16690.1,13624,0],[16741.1,13572.2,0]];
// Polygons for seizing / sending people to jail
life_athira_hq_poly = [[13947.7,18921.7,0],[13913.4,18953.9,0],[13966.9,19005.4,0],[14012.6,18961,0]];
life_pyrgos_hq_poly = [[17554.9,13136.4,0],[17444.8,13036.2,0],[17304.2,13186.1,0],[17413.4,13287.3,0]];
life_air_hq_poly = [[15130.8,17339.8,0],[15182,17388,0],[15241.4,17322.8,0],[15193.5,17274.6,0]];
life_sofia_hq_poly = [[21437.6,17314.3,0],[21495.7,17249.9,0],[21448.4,17206.3,0],[21389.5,17269,0]];
life_kavala_hq_poly = [[3199.62,12933,0],[3248.51,12979.9,0],[3301.4,12977.6,0],[3305.03,12938.1,0],[3221.27,12918.6,0]];
life_hw_hq_poly = [[23308.3,19780.4,0], [23331,19749.8,0], [23277.1,19709.5,0], [23253.8,19739.6,0]];
life_police_hq_polys = [life_athira_hq_poly,life_pyrgos_hq_poly,life_air_hq_poly,life_sofia_hq_poly,life_kavala_hq_poly,life_hw_hq_poly];
life_governorLegalisableItems = ["cannabis", "marijuana", "marijuanam", "canna_bong", "canna_rig", "canna_prejoint", "canna_vape", "canna_papers", "canna_joint"];
life_allowMedic = false;
life_side_talents = [];
life_dropped_bounties = [];
life_autoRun = false;
life_gangBuilding = [objNull,[]];
life_prestigeSync = false;
life_cop_talents = [];
life_removeWanted = false;
life_revive_fatigue = 0;
life_inEvent = false;
life_infamy_exp = 0;
life_talentMenuSync = false;
life_gangBank_History = [];
//life_uniformBackpack_skins = [idx,idx]
life_messages = [];
life_clothing_filter = 0;
life_isDowned = false;
life_bloodMoney = 0;
life_bloodMoneyCacheB = 0;
life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);
life_houseTypes = ["getHouses"] call life_fnc_houseConfig;
life_eviFencePoly = [[20922.5,19147.1,0], [20937.5,19229.6,0], [20928.5,19257.1,0], [21017.3,19287.3,0], [21016,19298.5,0], [20910.1,19366.3,0],[20858.6,19279.7,0],[20814.6,19184.4,0], [20865.3,19165.4,0]];
// client copy -- this file only runs client-side; life_server\init.sqf carries its own copy for
// server-side inPolygon checks (casino/blackjack phone bet caps). Keep both in sync.
life_athiraCasino = [[21951.5,21074,0], [21921.6,21035.4,0], [21985.7,20975.5,0],[22016.2,21009.7,0]];
life_rigPoly = [[18320.9,18744.4,0],[18388.7,18806.4,0],[18479.4,18669.8,0],[18468.2,18606.7,0],[18312.5,18623.4,0]];
life_evidence_dome = nearestObject [[20898.6,19221.7,0.00143909], "Land_Dome_Big_F"];
life_evidence_spawns = 0;
life_completedLifetimeQuests = [];
life_completedQuests = [];
life_questAntiCheese = [];
life_eviSpawn = false;
life_inCombat = false;
life_inCombatTime = -1;
life_drug_level = 0;
life_alcohol_level = 0;
life_used_drug = [0,0,0,0,0];
life_smoking = false;
life_drug_withdrawl = false;
life_heroin_effect = 0;
life_meth_effect = 0;
life_crank_effect = 0;
life_addiction = [0,0,0,0,0];
life_pcp_effect = [false, 0];
life_missileActive = false;
life_newPlyrRev = 0;
life_gangBldgMark = "";
life_lastSyncedCash = -1;
life_lastSyncedBank = 0;
life_primaryWeaponOnDeath = [];
life_turfTax = [false,0,-1];
life_purchasedVItems = []; // For virtaul shop msg
life_soldVItems = []; // For virtaul shop msg
life_clientTrialData = [false, false, false, false]; // Players trial has begun, player has been invited to a trial, player has chosen a verdict, player is waiting for trial to start
life_juryVoteEnabled = false;
life_lastSynced_LifetimeProgressQuests = [];
life_lastSynced_completedLifetimeQuests = [];
life_lastSynced_restartQuest = [0, [], []];
life_distanceTraveledPlayer = [0, 0]; // Last time updated, meter count
life_tutorialActive = false;
life_tutorialQuestsActive = false;
life_forumsConnected = false;
life_dynamicMap_lastVehicle = objNull;
life_warzonePoly = [[10772.6,10818.9,0], [12893.3,10722.5,0], [15056,5870.79,0], [9772.3,5945.21,0], [7927.56,6585.31,0], [7956.71,8531.09,0], [9898.57,10474.9,0]];
life_drugPenPoly = [[11866.2,13315.3,0], [12624.8,13823.7,0], [14283.4,13472.8,0], [14561.8,12982,0], [14266.3,12646.4,0], [12494.8,12891.8,0]];
life_honeyPoly= [[7218.93,17816.7,0],[7204.5,17811.9,0],[7196.2,17837,0],[7210.39,17842.8,0]];
life_isFlashbanged = false;
life_canJump = true;
life_loginBonusData = ["", -1, false, false]; // Player uid, tier idx, needs gift, wiped progress (reset)
life_sittingChair = objNull;
life_isDancing = false;
life_incomingCallsIgnored = false;
life_enableKillNotifications = false;
life_enableGroupHud = false;
life_executioner = [];
life_sprayObject = objNull;
life_nextAlert = diag_tickTime;
life_drug_distanceTraveled = 0;
life_fisherWinners = ["76561198990000019"]; // Array of string PIDs
life_remoteExplosive = [objnull, -1]; // Vehicle attached to, plate id
life_engineKillSwitch = [objnull, -1]; // Vehicle attached to, plate id
life_IED = [objnull];
life_lastHexChange = 0;
life_jewelryEmporiumPoly = [[20696.3,16676.7,0], [20770.9,16628.7,0], [20720.3,16564,0], [20652.4,16624.2,0]];
life_jewerlyContainer = objNull;
life_lastActiveInput = 300;
life_loadingScreenStatus = "";
life_keyUpgradeCosts = [10000, 25000, 50000, 75000, 100000, 125000, 150000, 175000, 200000, 225000];
life_maxHouseKeys = 10; // Change fn_updateProperty too.
life_gangFortHudID = -1;
life_dominationEventHudID = -1;
life_medic_exp = 0;
life_medic_talents = [];
life_christmasTreeGiftData = ["", false, time]; // Player uid, needs gift, lastTimeOpened
life_gatheringDevice = false;
life_combineGathering = false;
life_passivemode = false;
life_passiveModeJIP = false;
life_pickingUpItems = false;
life_cashCache = 0;
life_ucashCacheB = 0;
life_atmcashCache = 0;
life_houseTimer = 0;
life_gang_war_timeout = -10;
life_gang_war_list = createHashMap;
life_eventMode = false;
life_casino_playing = false;
life_casino_banned = false;
life_casino_track = [0, 0];
life_sharedHouseMarkerArray = [];
life_storageLockerLoaded = false;
life_storageLockerData = [[[], 0], [[], 0], 100, 100];
life_storageLockerNPC = objNull;
life_gather_spawned = false;
life_gather_spawned_time = -1000;
life_isHealing = false;
life_warningMarkers = allMapMarkers select {("illegal_marker" in _x || "turtle" in _x || "chop_shop" in _x || "Rebelop" in _x || "factory_3" in _x || "spirit_distillery_area" in _x || "drugrunner" in _x || "Dealer" in _x || "turf_drug" in _x || "process_area_weed" in _x || "wong_" in _x || "gang_fortress" in _x || "bomb_field" in _x) && ((getMarkerSize _x) select 1) isEqualTo 1};
life_spawnedGatherObjects = [];
life_isMetalDetecting = false;
life_statUpdate = [false, diag_tickTime]; // [flush requested, last flush]. diag_tickTime to match the per-frame flush handler.
life_playtimeStarted = false; // Latched true by fn_initStats once the player is out of the pre-spawn holding area; gates all playtime accrual
life_wantedAmount = 0;
A_stats_crimes = createHashMap;
life_securingVehicle = false;

// Cartel event
life_cartelEventCapturingFlag = false;

// Tutorial state
life_activeTutorial = -1;
life_tutorialEventHandler = -1;
life_tutorialTask = -1;

// Domination
A_stats_dominationStats = [0, 0, 0, 0]; // Domination kills, deaths, captures, wins
A_stats_dominationStatsSRT = [0, 0, 0]; // Dom SRT kills, deaths, uncaps
life_dominationPotCache = 0;
life_dominationLottoCache = 0; // Lottery's cut of the same purchases, flushed on the same tick
life_dominatonCTF = [false, objNull, "", ""]; // Holding flag, flag obj, start flag name, end flag name
life_dominationCapturingFlag = false;
life_dominationGulagData = [[], [0, 0, 0], false];
life_lastKiller = "";
life_enableDomHUD = false;
life_enableDomHUDIcons = false;
life_enableFlagIcons = false;
life_domHudID = -1;
life_domKillFeed = [0, []];
life_domLoadoutHolder = [[], [], [], [], [], []]; // Unique ID, Side, Loadout Name, Physical, Virtual, Skins
life_domLoadoutRequested = false;
life_suspectInfo = [];
life_dominationStatCache = [];
life_dominationHandlesHUD = [];
life_polygonDomination = [];
life_gearCheckID = objNull;

// Medic respond system
life_medicAcceptedCorpse = [objNull, objNull, "", "", [0, 0, 0], -1800]; // Caller obj, corpse obj, corpse uid, corpse name, accepted position, accepted time
life_medicRequestedCorpses = [];
life_medicLastRequest = [objNull, "", "", ""]; // caller, corpse, deadplayerUID, Dead player name
life_medicLastRequestSent = ["", -25]; // Corpse UID, last time request sent to corpse

// AFD firefighter
life_isFirefighter = false; // Whitelist
life_isActiveFirefighter = false;
life_firehoseGallons = 0;
life_firehoseProgress = 0;
life_hoseObject = objNull;
life_axeObject = objNull;

asyv_tempStats = createHashMap;
asyv_statsSeq = 0; // Bumped per stat batch sent; server logs gaps to catch batches lost in transit (fn_statTableUpdate)

// Saved loadouts: [<uniqueid>, <type>, <loadoutname>, <unitloadout>, <unitvirtualloadout>, <skins>]
life_loadoutHolder = [[], [], [], [], [], []];
life_loadoutRequested = false;
life_loadoutExtraSlots = 0;

// Exchange
life_exchangeInput = false;
life_exchangeRequested = false;
life_exchangeStorageRequested = false;
life_exchangeSelectedResource = "";
life_exchangeSpecificedListing = [];
life_exchangePlayerOwnedListings = [];
life_exchangeAllListings = [];
life_exchangeFailedListings = [];
life_exchangeStorage = [];
life_exchangeMaxListings = [0, 0, 0]; // Virtual, Physical, and Vehicle
life_exchangeStorageMaxListings = [0, 0]; // Virtual and Physical

// Phone calls
life_phoneCallStatus = 0; // 0 - No phone call active, 1 - ringing, 2 - phone call active, 3 - phone call declined
life_phoneCallID = -1; // Established channel ID
life_phoneCallData = [objNull, "", objNull, "", ""]; // Caller Object, Caller Name, Reciever Object, Reciever Name, Call type

// Gov stuff
life_govCandidates = [];
life_govCandidatesRequested = false;
life_govClientData = [false, false, false, false, 12391021, "ASSADFT3", -2200]; // Is gov, is candidate, has voted, pardon handed out if gov, server session id, election id
life_govTax = [false, 0, 50000]; // [is owner, amount to send, gangid of owner]
life_killedByElectricChair = false;

// inventory, class, name, rotation, distance, damageable
life_placeable = [
	["roadCone", "RoadCone_F", "Road Cone", 0, 4, true],
	["roadConelight", "RoadCone_L_F", "Road Cone Light", 0, 4, true],
	["roadBarrierSmall", "RoadBarrier_small_F", "Road Barrier Small", 0, 4, true],
	["roadBarrier", "RoadBarrier_F", "Road Barrier", 0, 4, true],
	["cncBarrier", "Land_CncBarrierMedium_F", "Concrete Barrier", 0, 4, true],
	["cncBarrierL", "Land_CncBarrierMedium4_F", "Concrete Barrier Long", 0, 4, true],
	["barGate", "Land_BarGate_F", "Bar Gate", 0, 4, false],
	["ladder", "Land_Obstacle_Climb_F", "Ladder Bridge", 90, 5, false],
	["razorwire", "Land_Razorwire_F", "Razorwire Fence", 0, 4, true],
	["bagwallshort", "Land_BagFence_Short_F", "Short Bag Wall", 0, 2, true],
	["bagwalllong", "Land_BagFence_Long_F", "Long Bag Wall", 0, 2, true],
	["bagwallround", "Land_BagFence_Round_F", "Curved Bag Wall", 180, 2, true],
	["ied","Land_BatteryPack_01_closed_black_F", "Jerry-rigged IED", 0, 2, true]
];

__SETCONST__(life_maxGarageVeh,45);

//Revive constant variables.
__SETCONST__(life_revive_cops,true); //Set to false if you don't want cops to be able to revive downed players.
__SETCONST__(life_revive_fee,2500); //Fee for players to pay when revived.

// Respec fee
__SETCONST__(life_respec_fee,1500);

//House Limit
__SETCONST__(life_houseLimit,5); //Maximum amount of houses a player can buy
__SETCONST__(life_shedLimit,1); //Maximum amount of houses a player can buy

//Uniform price (0),Hat Price (1),Glasses Price (2),Vest Price (3),Backpack Price (4)
life_clothing_purchase = [0,0,0,0,0];

// Weight Variables

life_maxWeight = 120; //Identifies the max carrying weight (gets adjusted throughout game when wearing different types of clothing).
life_maxWeightT = 64; //Static variable representing the players max carrying weight on start.
life_carryWeight = 0; //Represents the players current inventory weight (MUST START AT 0).

// DP Mission Variables
life_dp_start = [0,0,0];
life_dp_end = objNull;
life_delivery_object = objNull;
life_delivery_inProg = false;
life_delivery_type = -1;
life_delivery_StartTime = -1;
life_delivery_EndTime = -1;
life_cur_task = taskNull;

// Life Variables

life_siren_active = false;
life_bank_fail = false;
life_use_atm = true;
life_do_prestige = true;
life_action_in_use = false;
life_domVendorsInited = false;
asyv_thirst = 100;
asyv_hunger = 100;
__SETCONST__(life_paycheck_period,5); //Five minutes
life_cash = 0;
life_ucashCacheC = ((life_cash / 2) + 5);
life_invRVar = 18412 + round(random(47512));
life_invMonitor = (life_invRVar);
life_invMonVars = [];
[3] call life_fnc_virtItemCfg;
__SETCONST__(life_impound_car,350);
__SETCONST__(life_impound_boat,250);
__SETCONST__(life_impound_air,850);
life_istazed = false;
life_drug_stage = 0;
life_show_actions = false;
life_shop_cam = objNull;
life_bank_stage = 0;
life_evidence_stage = 0;
life_contract_stage =0;

life_vehicles = [];
bank_robber = [];
switch (playerSide) do {
	case west: {
		life_atmcash = 25000; //Starting Bank Money
		life_paycheck = 350; //Paycheck Amount, Gets modified per rank in cop init
	};
	case civilian: {
		life_atmcash = 25000; //Starting Bank Money
		life_paycheck = 350; //Paycheck Amount
	};
	case independent: {
		life_atmcash = 25000;
		life_paycheck = 1700; //Also modified in medic init
	};
};
life_uatmcashCacheB = 0;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
life_moneyprestige = 0;
life_moneySinkTier = 0;
life_umoneyprestigeCacheB = 0;
life_umoneyprestigeCacheC= ((life_moneyprestige / 4) + 12);

// Setup virtual inventory variables.
[0] call life_fnc_virtItemCfg;

// Setup license namespace variables
[0] call life_fnc_licenseCfg;

// Setup life_licenses
[1] call life_fnc_licenseCfg;

if (playerSide isEqualTo west || playerSide isEqualTo independent) then {
	life_houses = [];
};

// PHONE
life_phone_buttons = [
	["Admin", "icons\phone_admin.paa", "createDialog ""life_admin_menu""", {(call life_adminLevel) >= 2}, "Access restricted administration menu"],
	["Camera", "icons\phone_camera.paa", "[] spawn life_fnc_adminCam;", {(call life_adminLevel) > 2}, "Open the admin camera"],
	//["Event", "icons\phone_ec.paa", "createDialog ""life_event_coordinator_menu""", {(call life_eventCoordinatorLevel) > 0}, "Event Coordinator"],
	["Casino", "icons\Casino.paa", "[] spawn life_fnc_casinoApp", {playerSide isEqualTo civilian && !(player getVariable ["ga_restrained", false]) && !(player getVariable ["ga_casinoBanned", false])&& (life_atmcash >= 1000000)}, "Play the phone casino"],
	["Group", "icons\phone_group.paa", "closeDialog 0; [] call life_fnc_groupMenu", {playerSide isEqualTo civilian}, "Join or create a temporary group"],
	["My Gang", "icons\phone_gang.paa", '[] spawn life_fnc_gangMenu', {playerSide isEqualTo civilian}, "Create, view and/or manage your current gang"],
	["Captures", "icons\phone_capture.paa", "[] spawn life_fnc_capt1ure", {playerSide in [civilian, west]}, "Live contents of capture containers"],
	["Perks", "icons\phone_gang.paa", "[] call life_fnc_calGangTalents; ['gang'] spawn life_fnc_talentMenu;", {playerSide isEqualTo civilian && (count life_gang_data > 0) }, "View and/or manage your gang perks"],
	["Infamy", "icons\phone_infamy.paa", "['rebel'] spawn life_fnc_prestigeMenu;", {playerSide isEqualTo civilian && license_civ_rebel}, "View your infamy specialities and assign points"],
	// ["Donation", "icons\phone_donate.paa", "createDialog ""life_donation_menu""", {life_adminLevel < 2}, "View your donor level and donation rewards"],
	["Keychain", "icons\phone_keychain.paa", "[] spawn life_fnc_keyMenu",  {true}, "View and trade your vehicle keys"],
	["Loot Crates", "icons\lootcrate_key.paa", "[1] call life_fnc_inspectLootCrate", {true}, "Open loot crates and see which rewards you already own"],
	["Vehicles", "icons\phone_vehicles.paa", "[] spawn life_fnc_vehiclesMenu", {playerSide isEqualTo civilian}, "View your vehicles"],
	["Licenses", "icons\phone_licenses.paa", "[] spawn life_fnc_licenses", {true}, "View your existing licenses"],
	["Settings", "icons\phone_settings.paa", "[] spawn life_fnc_settingsMenu;", {true}, "Modify game and system preferences"],
	["Wallpaper", "icons\phone_wallpaper.paa", "[] spawn life_fnc_wallpaper", {true}, "Change your phone's wallpaper"],
	["Wanted", "icons\phone_wanted.paa", "[] call life_fnc_wantedMenu", {playerSide isEqualTo west && !(call life_fnc_isDominationActive)}, "Index of criminals and warrants"],
	["All Clear", "icons\phone_mark_illegal_area.paa", "[] call life_fnc_markIllegalAreasMenu", {(playerSide isEqualTo west) && !(call life_fnc_isDominationActive)}, "Mark illegal fields as all clear after a search"],
	["Bounty", "icons\phone_wanted.paa", "[] call life_fnc_requestBounty", {playerSide isEqualTo civilian && license_civ_bounty}, "Request a new bounty"],
	// Same call the HQ clerk makes in npcs\fn_copGetBounty.sqf - cop prestige talent 43 saves the trip back to HQ.
	// Slot condition matches the clerk's so the phone can never do something the NPC would have refused.
	["Warrant", "icons\phone_wanted.paa", "[] call life_fnc_requestBounty", {playerSide isEqualTo west && life_coprole in ["warrant", "all"] && 43 in life_cop_talents}, "Request a new warrant without returning to the HQ"],
	["Prestige", "icons\phone_prestige.paa", " ['cop'] spawn life_fnc_prestigeMenu;", {playerSide isEqualTo west && (call life_copLevel > 2)}, "View your prestige specialities and assign points"],
	//["Prestige", "icons\phone_prestige.paa", " ['medic'] spawn life_fnc_prestigeMenu;", {playerSide isEqualTo independent && (call life_mediclevel > 2)}, "View your prestige specialities and assign points"],
	//["Talents", "icons\phone_talents.paa", " ['standard'] spawn life_fnc_talentMenu;", {true}, "View your talents and assign points"],
	["Achieve", "icons\phone_achieve.paa", "[] spawn life_fnc_achievementmenu", {true}, "View your achievements"],
	["Titles", "icons\phone_title.paa", "[true] spawn life_fnc_getMyStats", {true}, "View available titles"],
	["Market", "icons\phone_market.paa", "[] spawn life_fnc_mark1et", {!(playerSide isEqualTo independent) && !(call life_fnc_isDominationActive)}, "Prices of sellable items"],
	["Housing", "icons\phone_housing.paa", "['taxMenu'] spawn life_fnc_manageHouseTax", {playerSide isEqualTo civilian && life_houses isNotEqualTo [] && !(call life_fnc_isDominationActive)}, "Manage house taxes"],
	["Quests", "icons\phone_quest.paa", "[] spawn life_fnc_questMenu", {true}, "View available quests"],
	//["Responder", "icons\med_advemt.paa", "[] spawn life_fnc_medicRespondMenu", {(playerSide isEqualTo independent)}, "Accept medical requests"],
	//["Weather", "icons\phone_weather.paa", "[] spawn life_fnc_weather", {true}, "Current weather and future forecast"],
	["Honor", "icons\phone_wanted.paa", " ['bh'] spawn life_fnc_prestigeMenu;", {playerSide isEqualTo civilian && license_civ_bounty}, "View your bounty hunter specialties and assign points"],
	//["Inventory", "icons\phone_inventory.paa", "[true, true] spawn life_fnc_inventory", {true}, "View your virtual inventory"],
	["Phone", "icons\phone_phone.paa", "[] spawn life_fnc_cellphone_call", {true}, "Use your phone to call someone"],
	["Tutorial", "icons\tutorial.paa", "[] spawn life_fnc_tutorialMenu", {playerSide isEqualTo civilian && {A_stats_civTime < 1440 && !(call life_fnc_isDominationActive)}}, "View all tutorials and start one from here"],
	["Passive", "icons\phone_passivemode.paa", "['stopPhone'] spawn life_fnc_passiveMode", {playerSide isEqualTo civilian && {life_passiveModeJIP && !(call life_fnc_isDominationActive)}}, "Disable passive mode"]
];

// fav buttons var
life_phone_buttons_fav = [];

life_achievementInfo = [

	// DO NOT RE-USE COMMENTED ID'S, THIS WILL CAUSE THE ISSUE FOR SOME PEOPLE TO ALREADY HAVE THE ACHIEVEMENT

	// idx, side, title, condition, description, reward description, title, hidden
	[0, [civilian,west,independent], "Prestigious", {life_atmcash >= 500000}, "Obtained over $500,000.", [], "", false],
	[1, [civilian,west,independent], "Upper Class", {life_atmcash >= 1000000}, "Obtained over $1,000,000", [], "", false],
	[2, [civilian,west,independent], "Prominent", {life_atmcash >= 3000000}, "Obtained over $3,000,000.", ["Jury Corruption"], "%1 the Prominent", false],
	[3, [civilian,west,independent], "Tycoon", {life_atmcash >= 6000000}, "Obtained over $6,000,000.", [], "Tycoon %1", false],
	[4, [civilian,west,independent], "Eminent", {life_atmcash >= 10000000}, "Obtained over $10,000,000.", ["Purchasable Jet"], "%1 the Eminent", false],
	[81, [civilian,west,independent], "Investor", {life_atmcash >= 100000000}, "Obtained over $100,000,000.", [], "%1 the Investor", false],
	[82, [civilian,west,independent], "Billionaire", {life_atmcash >= 1000000000}, "Obtained over $1,000,000,000.", [], "%1 the Billionaire", false],

	[5, [civilian], "Thug", {A_stats_warKills >= 25}, "Killed 25 rival gang members", [], "Thug %1", false],
	[6, [civilian], "Enforcer", {A_stats_warKills >= 100}, "Killed 100 rival gang members", [], "Enforcer %1", false],
	[7, [civilian], "Warlord", {A_stats_warKills >= 250}, "Killed 250 rival gang members", ["Free Vehicle Reloads"], "Warlord %1", false],
	[8, [civilian], "Warmonger", {(A_stats_dominationStats select 0) >= 225}, "Obtain 225 Domination kills<br/>in Asylum's Domination Event", [], "Warmonger %1", false],
	[9, [civilian], "Crusader", {(A_stats_dominationStats select 0) >= 300 && (A_stats_dominationStats select 2) >= 100 && (A_stats_dominationStats select 3) >= 1}, "Obtain 300 Domination kills, <br/> 100 Flag caps, and win <br/> 1 Domination in Asylum's Domination Event", [], "%1 the Crusader", false],
	[10, [civilian], "God of War", {(A_stats_dominationStats select 0) >= 500 && (A_stats_dominationStats select 3) >= 5}, "Obtain 500 Domination kills and win <br/> 5 Dominations in Asylum's Domination Event", [], "%1 the God of War", false],
	[11, [civilian], "Freedom", {false}, "Freed from prison by a jury", [], "", false],
	[12, [civilian], "Rocket Man", {false}, "Purchased a luxury jet plane", [], "", false],
	[13, [civilian], "Fisherman", {false}, "Caught a 1 kg fish", [], "", false],
	[14, [civilian], "Angler", {false}, "Caught a 5 kg fish", [], "", false],
	[15, [civilian], "King Fisher", {false}, "Caught a 25 kg fish", [], "", false],
	[16, [west], "Rookie Blue", {false}, "Arrested criminal wanted for $5,000", [], "", false],
	[17, [west], "Baconator", {false}, "Arrested criminal wanted for $75,000", [], "", false],
	[18, [west], "Hardened Cop", {false}, "Arrested criminal wanted for $250,000", [], "", false],
	[19, [civilian], "Speed Racer", {false}, "Won a vehicle race", [], "", false],
	[20, [civilian,west,independent], "Wolf Pack", {life_atmcash > 8000000}, "Obtained over $8,000,000.", ["Access to Wolf Dew Sport Hatchback"], "", false],
	[21, [civilian], "Oppressor", {A_stats_warRating >= 200 || A_stats_warPoints >= 200}, "Achieved 200 gang war rating,<br/>across all seasons", [], "Oppressor %1", false],
	[22, [civilian], "The Punisher", {A_stats_warRating >= 750 || A_stats_warPoints >= 750}, "Achieved 750 gang war rating,<br/>across all seasons", [/*"Punisher Wallpaper"*/], "%1 the Punisher", false],
	[23, [west], "Blue Coat", {A_stats_copArrests >= 50}, "Arrested 50 criminals worth over $5,000", [], "", false],
	[24, [west], "The Heat", {A_stats_copArrests >= 200}, "Arrested 200 criminals worth over $5,000", [], "", false],
	[25, [west], "Hardened", {A_stats_copArrests >= 400}, "Arrested 400 criminals worth over $5,000", [], "%1 the Hardened", false],
	[26, [west], "Veteran", {A_stats_copArrests >= 800}, "Arrested 800 criminals worth over $5,000", [], "Veteran %1", false],
	[27, [civilian], "Bounty Hunter", {A_stats_civArrests >= 50}, "Arrested 50 criminals worth over<br/>$5,000 as bounty hunter", [], "", false],
	[28, [civilian], "Watchdog", {A_stats_civArrests >= 200}, "Arrested 200 criminals worth over<br/>$5,000 as bounty hunter", [], "Watchdog %1", false],
	[29, [civilian], "Evaded", {A_stats_apbEvades >= 1}, "Successfully evaded an APB", [], "", false],
	[30, [civilian], "Elusive", {A_stats_apbEvades >= 5}, "Successfully evaded 5 APBs", [], "Elusive %1", false],
	[31, [civilian], "The Invisible", {A_stats_apbEvades >= 10}, "Successfully evaded 10 APBs", [], "%1 the Invisible", false],
	[32, [civilian,west,independent], "Seasoned", {false}, "Played in first days of PvP seasons", ["US 6-Color Desert Camo"], "", true],
	[33, [civilian,west,independent], "Gang Wars Champion", {(getPlayerUID player) in life_GWWinners}, "Reigning Champion of<br/>the Asylum Gang Wars", [], "%1 Gang Wars Champion", false],
	[34, [civilian,west,independent], "Domination Defending Victor", {(A_stats_dominationStats select 3) >= 1}, "Reigning Champion of<br/>Asylum's Domination Event", ["Lost City of Atlantis Wallpaper"], "%1 the Vanquisher", false],
	[35, [civilian,west,independent], "Old School", {false}, "Donated before debit card changes.", [], "", true],
	[36, [civilian,west,independent], "2k19 Promotion Player", {false}, "Played during 2019 promo period.", [], "", true],
	[37, [civilian], "Nuclear", {false}, "Achieve the Nuclear Medal, 30 war kills without dying", [], "", false],
	[38, [civilian], "Death Harbringer", {A_stats_warKills >= 1250}, "Killed 1,250 rival gang members", [], "%1 Harbinger of Death", false],
	[39, [civilian], "Doom Slayer", {A_stats_warKills >= 2500}, "Killed 2,500 rival gang members", [], "%1 the Doom Slayer", false],
	[40, [civilian], "Reaper of Death", {A_stats_warRating >= 5000}, "Achieve 5,000 War Rating in the current season", [], "%1 the Reaper of Death", false],
	// [41, [civilian], "SWAT Reaper", {true}, "Complete Anti-SWAT seasonal quest", [], "%1 the SWAT Reaper", false],
	// [42, [civilian], "Robocop Genocider", {331 in life_completedSeasonalQuests}, "Complete Pig Sniper seasonal quest", [], "Robocop Genocider %1", false],
	// [43, [civilian], "Pig Slaughterer", {342 in life_completedSeasonalQuests}, "Complete HQ Heinous Acts seasonal quest", [], "Pig Eradicator %1", false],
	// [44, [civilian], "Psychopath", {338 in life_completedSeasonalQuests}, "Complete Wallbanger seasonal quest", [], "%1 the Serial Killer", false],
	// [45, [civilian], "God of Feds", {344 in life_completedSeasonalQuests}, "Complete Federal Ripper seasonal quest", [], "%1 the God of Feds", false],
	// [46, [civilian], "Cop Slayer", {334 in life_completedSeasonalQuests}, "Complete APD Reaper seasonal quest", [], "%1 the Cop Slayer", false],
	// [47, [civilian], "Deadeye", {346 in life_completedSeasonalQuests}, "Complete Deadeye seasonal quest", [], "Deadeye %1", false],
	// [48, [civilian], "The Walrider", {379 in life_completedSeasonalQuests}, "Complete Ghostbusters seasonal quest", [], "Walrider %1", false],
	// [50, [civilian], "Schizophrenic", {389 in life_completedSeasonalQuests}, "Complete Murkoff CEO seasonal quest", [], "Schizophrenic %1", false],
	[51, [civilian], "Obliterator", {482 in life_completedLifetimeQuests}, "Complete The APD's most wanted quest", [], "Obliterator %1", false],
	// [52, [civilian], "Jeff Bezos", {395 in life_completedSeasonalQuests}, "Complete Wolf Of Wallstreet seasonal quest", [], "Billionare %1", false],
	// [53, [civilian], "Joker", {391 in life_completedSeasonalQuests}, "Complete My Gold Bitch seasonal quest", [], "Joker %1", false],
	// [54, [civilian], "Ravager", {392 in life_completedSeasonalQuests}, "Complete Iced Out Rollie seasonal quest", [], "Ravager %1", false],
	[55, [civilian], "Conqueror", {(A_stats_dominationStats param [3, 0]) >= 25}, "Win 25 Dominations", [], "%1 the Conqueror", false],
	[56, [civilian], "Newporter", {(A_stats_dominationStats param [3, 0]) >= 15}, "Win 15 Dominations", [], "Newporter %1", false],
	[57, [civilian], "Founding Father", {((A_stats_dominationStats param [2, 0]) >= 750) && ((A_stats_dominationStats param [0, 0]) >= 2500)}, "Obtain 2,500 Domination kills and 750 Captures", [], "Founding Father %1", false],
	[58, [civilian], "Immortal", {((A_stats_dominationStats param [2, 0]) >= 500) && ((A_stats_dominationStats param [0, 0]) >= 1500)}, "Obtain 1,500 Domination kills and 500 Captures", [], "%1 the Immortal", false],
	[59, [civilian], "Undying", {(A_stats_dominationStats param [0, 0]) >= 750}, "Obtain 750 Domination kills", [], "%1 the Undying", false],
	[60, [civilian], "Tormented", {(A_stats_dominationStats param [0, 0]) >= 1000}, "Obtain 1,000 Domination kills", [], "%1 the Tormented", false],
	[61, [civilian], "Loremaster", {(A_stats_dominationStats param [0, 0]) >= 1500}, "Obtain 1,500 Domination kills", [], "Loremaster %1", false],
	[62, [civilian], "Vengeful", {(A_stats_dominationStats param [0, 0]) >= 2000}, "Obtain 2,000 Domination kills", [], "%1 the Vengeful", false],
	[63, [civilian], "Diabolical", {476 in life_completedLifetimeQuests}, "Complete APD mald generator quest", [], "Diabolical %1", false],
	[64, [civilian], "Skinwalker", {(A_stats_dominationStats param [1, 0]) >= 1000}, "Obtain 2,000 Domination deaths", [], "Skinwalker %1", false],
	[65, [civilian], "Spinner", {}, "Complete Judgement Day seasonal quest", [], "%1 the Spinner", false],
	// [66, [civilian], "Ban Evader", {606 in life_completedSeasonalQuests}, "Complete Greed And Envy seasonal quest", [], "Ban Evader %1", false],
	// [67, [civilian], "Net Limiter", {603 in life_completedSeasonalQuests}, "Complete Net Limiter seasonal quest", [], "Net Limiter %1", false],
	[68, [civilian], "Doomsday", {false}, "Achieve the Nuclear Medal, 30 dom kills without dying", [], "Doomsday %1", false],
	// [69, [civilian], "Hell Bringer", {607 in life_completedSeasonalQuests}, "Complete Beyond The Grave seasonal quest", [], "Hell Bringer %1", false],
	// [70, [civilian], "Dark Knight", {611 in life_completedSeasonalQuests}, "Complete The Dark Knight seasonal quest", [], "%1 the Dark Knight", false],
	[71, [civilian], "Menace", {480 in life_completedLifetimeQuests}, "Complete making bank quest", [], "%1 the Menace", false],
	[72, [civilian], "Carnage Creator", {getPlayerUID player isEqualTo SRV_dominationLastTopKillsUID}, "Be the top killer in the most recent domination", [], "Carnage Creator %1", false],
	[73, [civilian], "King of Carnage", {getPlayerUID player isEqualTo SRV_dominationLastTopKillsUID}, "Be the top killer in the most recent domination", [], "%1 King of Carnage", false],
	[74, [civilian], "Mass Murderer", {(A_stats_dominationStats param [0, 0]) >= 4000}, "Obtain 4,000 Domination kills", [], "Mass Murderer %1", false],
	// [75, [civilian], "Juggernaut", {602 in life_completedSeasonalQuests}, "Complete Juggernaut Bitch seasonal quest", [], "%1 the Juggernaut", false],
	[76, [civilian], "God Slayer", {(A_stats_dominationStats param [0, 0]) >= 5000}, "Obtain 5,000 Domination kills", [], "%1 the God Slayer", false],
	// [77, [civilian], "Apocalypse", {605 in life_completedSeasonalQuests}, "Complete Gay Vampire seasonal quest", [], "Apocalypse %1", false],
	// [78, [civilian], "Fallen King", {607 in life_completedSeasonalQuests}, "Complete Beyond The Grave seasonal quest", [], "Fallen King %1", false],
	// [79, [civilian], "Crimson Overlord", {613 in life_completedSeasonalQuests}, "Complete Judgement Day seasonal quest", [], "Crimson Overlord %1", false],
	// [80, [civilian], "Doctor Doom", {612 in life_completedSeasonalQuests}, "Complete Doctor Doom seasonal quest", [], "Doctor Doom %1", false]
	[83, [civilian], "Virtuous", {life_honor_exp >= 500000}, "Have 500,000 Unused Honor", [], "%1 the Virtuous", false],
	[84, [civilian,west,independent], "Support", {(call life_adminLevel) >= 1}, "Be an active Support Team Member", [], "Support Team %1", false],
	[88, [civilian,west,independent], "Moderator", {(call life_adminLevel) >= 2}, "Be an active Asylum Moderator", [], "Asylum Moderator %1", false],
	[85, [civilian,west,independent], "Admin",  {(call life_adminLevel) >= 3}, "Be an active Asylum Admin", [], "Asylum Admin %1", false],
	[86, [civilian,west,independent], "Developer", {(call life_adminLevel) >= 4}, "Be an active Asylum Developer", [], "Asylum Developer %1", false],
	[87, [civilian,west,independent], "Owner", {(call life_adminLevel) >= 5}, "Be the Asylum Owner", [], "Asylum Owner %1", false]

];

life_wallpapers = [
	// ID, fileName, Name, Condition
	[1, "palmtree.paa", "Palm Tree", {true}],
	[2, "ufo.paa", "UFO", {true}],
	[3, "spaceman.paa", "Space Man", {true}],
	[4, "slime.paa", "Slime", {true}],
	[5, "darktexture.paa", "Dark Texture", {true}],
	[6, "darksmoke.paa", "Dark Smoke", {true}],
	[7, "wavymountains.paa", "Wavy Mountains", {true}]
];

// Server constant config
// life_configuration = ["", nil, nil, 0, nil, nil, nil, nil, nil, nil, nil, nil, 0];

life_last_taxi = time;
life_arrested_uid = [];
life_object_inhand = objNull;
life_createVehicle = true;
life_last_transfer = (time - 3);
life_in_vehicle = false;
life_infamyScalps = [];
life_virt_open = false;
life_last_sold = time;
life_uniformCooldown = time;
life_masks = [
	"G_Balaclava_blk","G_Balaclava_combat","G_Balaclava_lowprofile","G_Balaclava_oli","G_Bandanna_aviator","G_Bandanna_beast","G_Bandanna_blk","G_Bandanna_khk","G_Bandanna_oli","G_Bandanna_shades","G_Bandanna_sport","G_Bandanna_tan",
	"G_Balaclava_TI_G_blk_F","G_Balaclava_TI_blk_F","G_Balaclava_TI_G_tna_F","G_Balaclava_TI_tna_F","G_blindfold_01_black_F","G_blindfold_01_white_F","G_AirPurifyingRespirator_01_F","G_AirPurifyingRespirator_02_sand_F","G_AirPurifyingRespirator_02_olive_F","G_AirPurifyingRespirator_02_black_F","G_RegulatorMask_F",
	"G_Balaclava_BlueStrips","G_Balaclava_Flecktarn","G_Balaclava_Halloween_01","G_Balaclava_Flames1","G_Balaclava_Scarecrow_01","G_Balaclava_Skull1","G_Balaclava_Tropentarn","G_Bandanna_BlueFlame1","G_Bandanna_BlueFlame2","G_Bandanna_CandySkull","G_Bandanna_OrangeFlame1","G_Bandanna_RedFlame1","G_Bandanna_Skull1","G_Bandanna_Syndikat1","G_Bandanna_Skull2","G_Bandanna_Vampire_01","G_Bandanna_Syndikat2"
];
life_tag_units = [];
life_tag_cache = [];
life_targetTag = false;
life_ping_list = [];
life_last_ping = 0;
life_old_goggles = "";
life_isDead = false;

// Cartel weapon blacklist
life_nonCartelGuns = [
	'',
	'binocular',
	'rangefinder',
	'smg_02_f',
	'hgun_pdw2000_f',
	'arifle_sdar_f'
];

//Crafting Sell Base Price
life_factory_prices = [
	["arifle_CTAR_blk_F", 4500],
	["arifle_CTAR_hex_F", 4500],
	["arifle_CTAR_ghex_F", 4500],
	["arifle_Katiba_F", 5000],
	["arifle_Katiba_C_F", 5000],
	["LMG_03_F", 30000],
	["LMG_Mk200_F", 25000],
	["srifle_DMR_01_F", 5000],
	["srifle_EBR_F", 8000],
	["srifle_DMR_03_khaki_F", 9000],
	["srifle_DMR_03_multicam_F", 9000],
	["srifle_DMR_03_tan_F", 9000],
	["srifle_DMR_03_woodland_F", 9000],
	["srifle_DMR_06_olive_F", 6500],
	["srifle_DMR_06_camo_F", 6500],
	["hgun_ACPC2_F", 2500],
	["hgun_Pistol_heavy_02_F", 2500],
	["hgun_PDW2000_F", 3500],
	["SMG_01_F", 4000],
	["SMG_02_F", 4000],
	["200Rnd_65x39_cased_Box", 2500],
	["arifle_AKM_F", 6000],
	["arifle_AK12_F", 6000],
	["arifle_SPAR_03_khk_F", 7000],
	["arifle_SPAR_03_snd_F", 7000],
	["arifle_SPAR_01_khk_F", 5000],
	["arifle_SPAR_01_snd_F", 5000],
	["arifle_MX_F", 6500],
	["arifle_MX_khk_F", 6500],
	["V_HarnessOGL_brn", 80000],
	["V_PlateCarrier1_blk", 1000],
	["V_TacVest_blk", 1000],
	["V_PlateCarrier1_blk", 1000],
	["V_PlateCarrier1_rgr_noflag_F", 1000],
	["V_PlateCarrier1_tna_F", 1000],
	["V_PlateCarrier1_wdl", 1000],
	["V_CarrierRigKBT_01_EAF_F", 1000],
	["V_CarrierRigKBT_01_Olive_F", 1000],
	["V_CarrierRigKBT_01_light_Olive_F", 1000],
	["V_TacVest_blk", 1000],
	["V_TacVest_brn", 1000],
	["V_TacVest_camo", 1000],
	["V_TacVest_khk", 1000],
	["V_TacVest_oli", 1000],
	["V_TacVestIR_blk", 1000],
	["optic_ACO", 250],
	["optic_Holosight", 250],
	["optic_Arco", 825],
	["optic_ERCO_blk_F", 825],
	["optic_MRCO", 825],
	["optic_hamr", 825]
];

// Pizza delivery mission
life_pizza_deliveries = [];
life_pizza_delivery_task = taskNull;

// Pizza delivery cooldown (if you get fired)
private _pizza_delivery_fired_cooldown = profileNamespace getVariable ["pizza_delivery_fired_cooldown", [ASY_instance_id, serverTime - 1200]];
profileNamespace setVariable ["pizza_delivery_fired_cooldown", _pizza_delivery_fired_cooldown];

// Cartel benefits (15 minutes)
life_cartel_benefits_duration = {900};