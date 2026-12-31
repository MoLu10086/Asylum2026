#include "macro.h"
#define EXTDB_FAILED(MESSAGE) \
	life_server_extDB_notLoaded = ##MESSAGE; \
	publicVariable "life_server_extDB_notLoaded";

life_server_extDB_notLoaded = "";
DB_Async_ExtraLock = false;
life_server_isReady = false;
publicVariable "life_server_isReady";

if (isNil {uiNamespace getVariable "life_sql_id"}) then {
	life_sql_id = round(random(9999));
	__SETCONST__(life_sql_id,life_sql_id);
	uiNamespace setVariable ["life_sql_id",life_sql_id];

	private _result = "extDB3" callExtension "9:VERSION";
	diag_log format["extDB3: Version: %1",_result];
	if (_result isEqualTo "") exitWith {EXTDB_FAILED("The server-side extension extDB was not loaded into the engine, report this to the server admin.")};
	_result = "extDB3" callExtension format["9:ADD_DATABASE:%1","Database"];
	if !(_result isEqualTo "[1]") exitWith {EXTDB_FAILED("extDB3: Error with Database Connection 1. Contact an administrator.")};
	_result = "extDB3" callExtension format["9:ADD_DATABASE_PROTOCOL:Database:SQL:%1:TEXT2",(call life_sql_id)];
	if !(_result isEqualTo "[1]") exitWith {EXTDB_FAILED("extDB3: Error with Database Connection 2. Contact an administrator.")};

	"extDB3" callExtension "9:LOCK";
} else {
	life_sql_id = uiNamespace getVariable "life_sql_id";
	__SETCONST__(life_sql_id,life_sql_id);
};

if !(life_server_extDB_notLoaded isEqualTo "") exitWith {};

ASY_instance_id = ceil(random(999999));
publicVariable "ASY_instance_id";

ASY_DayName = ((["SELECT DAYNAME(NOW())",2] call RDB_fnc_asyncCall) select 0);
publicVariable "ASY_DayName";

private _chars = ["A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","1","2","3","4","5","6","7","8","9"];
private _hashString = "";
for "_i" from 1 to 15 step 1 do {
	_hashString = format ["%1%2", _hashString, selectRandom _chars];
};
ASY_SessionID = _hashString;
publicVariable "ASY_SessionID";
ASY_LogYourShit = true;
publicVariable "ASY_LogYourShit";
SRV_houseTable = format ["houses%1", ASY_Server];
SRV_govTable = format ["governorcandidates%1", ASY_Server];
SRV_VehiclesSaved = false;
SRV_VehiclesLoaded = false;
life_adminLevel = {0};
life_eventCoordinatorLevel = {0};
life_medicLevel = {0};
life_copLevel = {0};
life_donorLevel = {0};
life_subscribed = {false};
//Null out harmful things for the server.
__SETCONST__(JxMxE_PublishVehicle,"No");
life_radio_civ = radioChannelCreate [[0, 0.95, 1, 0.8], "Side Channel", "%UNIT_NAME", []];
life_radio_med = radioChannelCreate [[0, 0.95, 1, 0.8], "Side Channel", "%UNIT_NAME", []];
publicVariable "life_radio_civ";
publicVariable "life_radio_med";
serv_sv_use = [];
life_gang_list = [];
publicVariable "life_gang_list";
life_wanted_list = createHashMap;
client_session_list = [];
SRV_SyncdHouses = [];
SRV_cleanUpArray = [];
randomized_life_group_list = [];
publicVariable "randomized_life_group_list";
SRV_prisonData = [-2000, false, 4];
publicVariable "SRV_prisonData";
serverRestartLock = false;
publicVariable "serverRestartLock";
life_airDrop_last = -1800;
publicVariable "life_airDrop_last";
life_drugDrop_last = -1800;
publicVariable "life_drugDrop_last";
life_airDropMed_last = -1800;
SRV_HousesSetup = false;
publicVariable "SRV_HousesSetup";
SRV_persistentBounties = [];
life_arrest_cap = 250000;
SRV_bonesBounty = [];
life_last_broadcast = -3000;
publicVariable "life_last_broadcast";
life_var_persist = [];
life_laser_queue = [];
life_laser_players = [];
life_laser_inprogress = false;
life_laser_group1 = (createGroup civilian);
life_laser_group2 = (createGroup civilian);
SRV_adminEventGroup1 = (createGroup civilian);
// Rounded on load as well as on write - fn_add2Lotto tests this for exact membership of the milestone list.
life_lotteryVal = round (profileNamespace getVariable ["asy_lotto", 0]);
if (life_lotteryVal <= 25) then {life_lotteryVal = 25;};
publicVariable "life_lotteryVal";
SRV_lottoFlushQueued = false; // See Functions\Systems\fn_addLottoFunds.sqf
SRV_lottoRemainder = 0; // Sub-$1000 lottery carry, see Functions\Systems\fn_addLottoFunds.sqf
rebelAirDrop = objNull;
vehicleAirdrop = objNull;
SRV_activeSWAT = [0, 0];
SRV_activeEnhancedResponse = [0, 0];
SRV_SWATEvent = -1;
SRV_SWATrequested = false;
SRV_EnhancedResponseRequested = false;
publicVariable "SRV_activeSWAT";
publicVariable "SRV_activeEnhancedResponse";
publicVariable "SRV_SWATrequested";
publicVariable "SRV_EnhancedResponseRequested";
// [rateMultiplier, corpSpar17Enabled]
SRV_EnhancedResponseSettings = [profileNamespace getVariable ["enhancedResponseSetting_multiplier", 2], profileNamespace getVariable ["enhancedResponseSetting_corpSpar17", true]];
publicVariable "SRV_EnhancedResponseSettings";
medicAirDrop = objNull;
SRV_eventParticipants = [];
SRV_unionTracking = [];
publicVariable "SRV_unionTracking";

// APD parole system, see Functions/WantedSystem/fn_paroleSRV.sqf
SRV_paroleOffers = createHashMap;   // uid -> pending offer
SRV_paroleList = createHashMap;     // uid -> live parole
SRV_paroleTracking = [];            // public, drawn on cop maps
publicVariable "SRV_paroleTracking";
SRV_lastRobbery = -1800;
publicVariable "SRV_lastRobbery";
life_revokedBH = [];
publicVariable "life_revokedBH";

// [robbery active, fence active, last fence time, last robbery time, policeRequired]
SRV_evidence_status = [false, true, -1800, -1800, 5];
publicVariable "SRV_evidence_status";
SRV_rig_systems = [false, false, -5401, -1800, -1800, 7, false];
publicVariable "SRV_rig_systems";
SRV_stash_systems = [false, false, -3000];
publicVariable "SRV_stash_systems";
SRV_lockdown = [false,false,-1800,-1800,-1800];
publicVariable "SRV_lockdown";
SRV_disableVehicle = false;
publicVariable "SRV_disableVehicle";
SRV_HotzoneActive = false;
publicVariable "SRV_HotzoneActive";
SRV_evidence_vloot = profileNamespace getVariable ["serv_vLoot", []];
SRV_evidence_ploot = profileNamespace getVariable ["serv_pLoot", []];
life_topWealth = [];
life_topDonor = [];
SRV_huntingGround = false;
life_allPointsBulletin_lastUIDs = [];
life_allPointsBulletin = [];
publicVariable "life_allPointsBulletin";
SRV_lastMedSupply = -1800;
publicVariable "SRV_lastMedSupply";
SRV_bustBonusActive = false;
SRV_bustTimer = -2000;
publicVariable "SRV_bustBonusActive";
// [inProgress, started, eventID, locationID, last admin event]
SRV_adminEvent = [false, false, -1, nil, 0];
publicVariable "SRV_adminEvent";
life_adminCircle = [false,false,[0,0,0],objNull,"",0,"ColorRed","Contact_dot1"]; // Circle active, spawn active, spawn location, tracked player, circle name, circle size, marker color, marker icon
publicVariable "life_adminCircle";
SRV_adminSpawns = []; // Up to 5 admin placed spawn points, each [name, position]
publicVariable "SRV_adminSpawns";
SRV_ufoCrash = [false, false, -2700, [0, 0, 0]]; // Ufos flying, ufo crashed, start time, chosen position
publicVariable "SRV_ufoCrash";
SRV_exchangeIsReady = false;
publicVariable "SRV_exchangeIsReady";
SRV_trialData = [objNull, [], [], false, false, false, ""]; // Player for trial, jury members array, vote array, jury register started, trial is in court, jury is deliberating, verdict chosen
publicVariable "SRV_trialData";
SRV_trialPreviousDefenders = []; // Previous defendants, contains uid strings only
publicVariable "SRV_trialPreviousDefenders";
SRV_mentalAsylumData = [-2700, false, false, "", true, objNull, 5]; // Started server time, entrance breached, all laptops hacked, generated keycode string, is remains locked, patient remains object, cops required
publicVariable "SRV_mentalAsylumData";
SRV_housesForFire = [];
SRV_houseOnFire = [];
publicVariable "SRV_houseOnFire";
SRV_urlRequestData = "";
SRV_housesElectricChecked = [];
SRV_housesTaxChecked = [];
SRV_jewelryEmporiumSRV = [-1800, false, false, false, false, objNull, 5]; // time breached, drill started, loading started, can open safe, hope diamond spawned, garage vehicle object, cops required (climbs by 1 per breach, capped at 8)
publicVariable "SRV_jewelryEmporiumSRV";
SRV_pawnRobbery = [-1800, false, false, 1]; // last robbed time, robbery in progress, gate unlocked, cops required (flat -- never escalates)
publicVariable "SRV_pawnRobbery";
SRV_gunstoreRobbery = [-1800, false, false, 1]; // last robbed time, robbery in progress, gate unlocked, cops required (flat -- never escalates)
publicVariable "SRV_gunstoreRobbery";
SRV_blueprintRobbery = [-1800, false, false, 1]; // last robbed time, robbery in progress, gate unlocked, cops required (flat -- never escalates)
publicVariable "SRV_blueprintRobbery";
life_jewerlyContainer = objNull;
life_jewelryBrokenCases = 0;
SRV_governorTaxCache = 0;
SRV_dominationPotCache = 0; // Banked on the 20s dom tick, see Functions\Politics\fn_govSystemSRV.sqf
SRV_gangFortressData = [];
publicVariable "SRV_gangFortressData";
SRV_dominationEvent = [false, [],[],[],[], false];
publicVariable "SRV_dominationEvent";
SRV_dominationEventFlagMovedCount = 0;
SRV_strifeDominationVehicles = [];
SRV_dominationPlayers = [];
publicVariable "SRV_dominationPlayers";
SRV_gangBoatFortressData = [false, []];
publicVariable "SRV_gangBoatFortressData";
SRV_fortBoatLocked = [false,false];
publicVariable "SRV_fortBoatLocked";
SRV_restartQuestsData = [];
publicVariable "SRV_restartQuestsData";
SRV_civilianRestartQuests = ["getRandomRestartQuests", civilian] call life_fnc_questsCfg;
publicVariable "SRV_civilianRestartQuests";
// [illegal item, legal item] selling 20% over sell price this restart. Set here too so a client reading it before the pick lands sees the empty pair.
SRV_marketDemand = ["", ""];
publicVariable "SRV_marketDemand";
[] call TON_fnc_marketDemand;
// we might use this in the future but its a no for now
// SRV_westRestartQuests = ["getRandomRestartQuests", west] call life_fnc_questsCfg;
// SRV_independentRestartQuests = ["getRandomRestartQuests", independent] call life_fnc_questsCfg;
// SRV_serverRestartQuestData = [SRV_civilianRestartQuests, SRV_westRestartQuests, SRV_independentRestartQuests];
// publicVariable "SRV_serverRestartQuestData";
life_seasonalEvent = [false, false, ""];
publicVariable "life_seasonalEvent";
SRV_mobileHQ = [-1800, objnull, false, [-1, objNull, objNull]];
publicVariable "SRV_mobileHQ";
SRV_enabledSeasonalEvents = [];
publicVariable "SRV_enabledSeasonalEvents";
SRV_cartelTaxCache = [0, 0, 0, 0]; // arms, drug, oil, wongs
SRV_lastCartelCap = [0, 0, 0, 0];
SRV_SRTActive = [false,[]];
publicVariable "SRV_SRTActive";


// buyTimeStamp, ownerUID, moneyInSafe, moneyEarnedTotal, beingRaided, raidSucces, lastRaid, raider, door, vault
SRV_ownableGasStation_athira = [-1, 0, "", 0, 0, false, false, -1, "", life_athira_ownablegasstation_door, life_athira_ownablegasstation_vault, "owngas_athira"];
publicVariable "SRV_ownableGasStation_athira";
SRV_ownableGasStation_pyrgos = [-1, 0, "", 0, 0, false, false, -1, "", life_pyrgos_ownablegasstation_door, life_pyrgos_ownablegasstation_vault, "owngas_pyrgos"];
publicVariable "SRV_ownableGasStation_pyrgos";
SRV_ownableGasStation_kavala = [-1, 0, "", 0, 0, false, false, -1, "", life_kavala_ownablegasstation_door, life_kavala_ownablegasstation_vault, "owngas_kavala"];
publicVariable "SRV_ownableGasStation_kavala";


// Casino zone polygon (Athira) -- MUST mirror core\configuration.sqf's copy of this variable exactly.
// That file is the CLIENT init, so on a dedicated server life_athiraCasino was otherwise never defined and
// every server-side inPolygon check threw "Undefined variable" there.
life_athiraCasino = [[21951.5,21074,0], [21921.6,21035.4,0], [21985.7,20975.5,0],[22016.2,21009.7,0]];

SRV_wcweather = [0, 0, 0, date];
publicVariable "SRV_wcweather";

// arenaActive, lastInviteSent, _invitingPlayer, _invitedPlayer, _valueBet, _score, paidPlayers
SRV_duelArenaData = [false, -1800, "", "", 0, [0,0], false];
publicVariable "SRV_duelArenaData";

SRV_diedInGangFort = [];
publicVariable "SRV_diedInGangFort";

SRV_communityEvent = [false, false];
publicVariable "SRV_communityEvent";

SRV_gangSkinsMap = createHashMap;
SRV_houseShareKeysMap = createHashMap;

// Domination
SRV_dominationData = [];
SRV_dominationWinner = [-1, "No gang", 0];
SRV_dominationStats = [];
SRV_dominationPvarLastBroadcast = -2200;
SRV_dominationSrtActive = false;
SRV_dominationCheapWeapons = false;
SRV_dominationCTF = objNull;
SRV_dominationLastTopKillsUID = "";
life_dominationPoly = [];
SRV_dominationLastWinnersUIDs = [];
SRV_dominationUIDsForPaycheck = [];
SRV_dominationStatsCompleted = false;
SRV_dominationPot = [];

publicVariable "SRV_dominationCheapWeapons";
publicVariable "SRV_dominationSrtActive";
publicVariable "SRV_dominationData";
publicVariable "SRV_dominationLastTopKillsUID";
publicVariable "SRV_dominationCTF";
publicVariable "life_dominationPoly";
publicVariable "SRV_dominationLastWinnersUIDs";
publicVariable "SRV_dominationPot";

SRV_recentWireTransfers = createHashMap;

// PVAR EventHandlers
"mpid_log" addPublicVariableEventHandler {diag_log (_this select 1)};
"report_me" addPublicVariableEventHandler {diag_log (_this select 1)}; // This variable auto-bans

// Run procedures for SQL cleanup on mission start.
[format ["CALL resetLifeVehicles%1", ASY_Server], 1] spawn RDB_fnc_asyncCall;
["CALL deleteDeadVehicles", 1] spawn RDB_fnc_asyncCall;

//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
if (ASY_Server isEqualTo 1) then {
	[format ["CALL deleteOldHouses%1", ASY_Server], 1] spawn RDB_fnc_asyncCall;
};

["CALL deleteOldGangs", 1] spawn RDB_fnc_asyncCall;
["CALL updateMemberNames", 1] spawn RDB_fnc_asyncCall;

//General cleanup for clients disconnecting.
addMissionEventHandler ["HandleDisconnect", {_this spawn TON_fnc_clientDisconnect; false;}];

[] spawn TON_fnc_initHC;
[] spawn TON_fnc_handleServCycle;
[] spawn TON_fnc_persistentVehiclesInit;
[] spawn TON_fnc_dominationInitSRV;

enableEnvironment false;
enableEngineArtillery false;
enableCaustics false;
disableRemoteSensors true;

/*[] spawn {
  while {true} do {
    uiSleep 30;
    private _runningScripts = diag_activeSQFScripts apply {
      private _file = _x select 1;
      private _line = _x select 3;

      format ["File: %1 - Line: %2", _file, _line];
    };

    format ["Server FPS: %1 - Players: %2 - Running scripts: %3", diag_fps, count allPlayers, _runningScripts] call A3Log;
  };
};*/

server_corpses = [];
addMissionEventHandler ["EntityRespawned", {_this call TON_fnc_entityRespawned}];

SRV_RecentlyConnectedPlayers = [];
addMissionEventHandler ["OnUserConnected", {
	params ["_networkId", "_clientStateNumber", "_clientState"];
	[_networkId, _clientStateNumber, _clientState] spawn TON_fnc_onUserConnected;
}];
addMissionEventHandler ["OnUserDisconnected", {_this call TON_fnc_onUserDisconnected}];

// Fetch Gang Skins, init before initTerrirories.
private _gangSkinsQuery = "SELECT gangid, uniforms, vehicles FROM gangskins WHERE CURRENT_TIMESTAMP() >= fromDateTime AND CURRENT_TIMESTAMP() < endDateTime";
private _gangSkins = [_gangSkinsQuery, 2, true] call RDB_fnc_asyncCall;

{
	_x params ["_gangID", "_gangUniforms", "_gangVehicles"];

	if (_gangUniforms isEqualType "") then {_gangUniforms = parseSimpleArray _gangUniforms};
	if (_gangVehicles isEqualType "") then {_gangVehicles = parseSimpleArray _gangVehicles};

	SRV_gangSkinsMap set [_gangID, [_gangUniforms, _gangVehicles]];
} forEach _gangSkins;

private _initHouseThread = scriptNull;

// Initialise Fed, Bank, Evidence, Convoy, Turfs, Lasertag, shipwreck, Aircraft Carrier, Exchange, Mental Asylum, and Jewelry Emporium
if (ASY_Server isEqualTo 1) then {
	_initHouseThread = [] spawn TON_fnc_initHouses;
	[] spawn TON_fnc_ageHouseBarrelsSRV;
	[] spawn TON_fnc_handleFortresses;
	[] spawn TON_fnc_initTerritories;
	[] spawn TON_fnc_initFed;
	[] spawn TON_fnc_initBank;
	[] spawn TON_fnc_initTurfs;
	[] spawn TON_fnc_initEvidence;
	[] spawn TON_fnc_initConvoy;
	[] spawn TON_fnc_laserTag;
	[] spawn TON_fnc_handleEvents;
	[] spawn TON_fnc_initCokeCastle;
	[] spawn TON_fnc_initAircraftCarrier;
	[] spawn TON_fnc_initExchangeSRV;
	[] spawn TON_fnc_initSeasonalEvents;
	[] spawn TON_fnc_initWeather;
	[] spawn TON_fnc_initCustomModels;
	[] spawn TON_fnc_initGasStations;
	[] spawn TON_fnc_initGasmart;
	["initGov"] spawn TON_fnc_govSystemSRV;
	["initMentalAsylum", [true]] spawn TON_fnc_mentalAsylumSRV;
	["initStats"] spawn TON_fnc_initRebelStats;
	["initServer"] spawn TON_fnc_handlePhoneCallSRV;
	["initServer"] spawn TON_fnc_bountyContractSRV;
	["initJewelryEmporium", [true]] spawn TON_fnc_jewelryEmporiumSRV;
	["initShops"] spawn TON_fnc_shopRobberySRV;
	[] spawn TON_fnc_initCasino;
	[] spawn TON_fnc_clean1up;
	["init"] spawn TON_fnc_paroleSRV;
	["init"] spawn TON_fnc_blackMarketSRV;
} else {
	[] spawn TON_fnc_domCleanup;
	["initStats"] spawn TON_fnc_initRebelStats;
	["initServer"] spawn TON_fnc_handlePhoneCallSRV;
	["initServer"] spawn TON_fnc_bountyContractSRV;
	["initGov"] spawn TON_fnc_govSystemSRV;
};

[] spawn{
	uiSleep 60;
	if !(SRV_VehiclesLoaded) then {diag_log "!!! -- PERSISTENT VEHICLES FAILED TO LOAD IN 60 SECONDS NOTIFY A DEVELOPER -- !!!";};
	SRV_VehiclesLoaded = true;
};

// Fetch all admins
private _query = "SELECT playerid FROM players WHERE adminlevel > '0' OR eventcoordinatorlevel > '0'";
private _admins = [_query, 2, true] call RDB_fnc_asyncCall;
SRV_adminList = _admins apply {_x select 0};

// Fetch all devs
SRV_devList = ["76561198990000020", "76561198990000001", "76561198990000021"];

// Fetch all cops
private _copQuery = "SELECT playerid FROM players WHERE coplevel > '0'";
private _cops = [_copQuery, 2, true] call RDB_fnc_asyncCall;
SRV_copList = _cops apply {_x select 0};
[] spawn TON_fnc_copValidationCheck;

// SRV_Config - 0 = disabled / 1 = enabled
SRV_Config = ([format ["SELECT halloween, xmas FROM configs WHERE server = '%1'", ASY_Server], 2] call RDB_fnc_asyncCall);

if !(isNull _initHouseThread) then {
	waitUntil {uiSleep 0.1; scriptDone _initHouseThread};
};

life_server_isReady = true;
publicVariable "life_server_isReady";

[] spawn {
	private _topWealthquery = "SELECT name FROM players WHERE (adminlevel='0' AND last_updated > DATE_SUB(NOW(), INTERVAL 2 WEEK)) ORDER BY bankacc DESC LIMIT 10";
	life_topWealth = ([_topWealthquery, 2, true] call RDB_fnc_asyncCall) select {!((toLower (_x select 0)) in ["money", "remote"])};
	publicVariable "life_topWealth";

	private _topDonorquery = "SELECT name FROM players WHERE (adminlevel='0' AND donatorlvl='10' AND last_updated > DATE_SUB(NOW(), INTERVAL 2 WEEK)) ORDER BY last_updated DESC LIMIT 10";
	life_topDonor = [_topDonorquery, 2, true] call RDB_fnc_asyncCall;
	publicVariable "life_topDonor";

	if (ASY_Server isEqualTo 2) exitWith {};
	call TON_fnc_lootStashes;
};

[] spawn {

	if (ASY_Server isEqualTo 2) exitWith {};

	private "_count";
	while {true} do {
		uiSleep 300;
		_count = 0;
		{
			if (typeOf _x == "#lightpoint" || typeOf _x == "#dynamicsound") then {
				if (local _x) then {
					deleteVehicle _x;
				} else {
					_x enableSimulation false;
				};
				_count = _count + 1;
			};
			uiSleep 0.01;
		} forEach (allMissionObjects "");

		uiSleep 2;

		if (profileName in ["AsylumServer1", "AsylumServer2"]) then {
			//["dev_perf", [diag_fps, count allPlayers, diag_activeScripts, count diag_activeSQFScripts, round(serverTime / 60)]] call DiscordEmbedBuilder_fnc_buildCfg;
			// Sheriffs excluded, same as fn_initCop.sqf's ratio gate.
			private _copsOnline = {(side _x isEqualTo west) && !(_x getVariable ["ga_isSheriff", false])} count allPlayers;
			["gen_info", [diag_fps, count allPlayers, round(serverTime / 60), _copsOnline, independent countSide allPlayers, civilian countSide allPlayers, round(((serverStartTime + serverCycleLength) - servertime) / 60), if (serverHardReboot) then {"Hard"} else {"Soft"}]] call DiscordEmbedBuilder_fnc_buildCfg;
		};
	};
};

// Add smoke to LSD factory smokestacks
/*
[] spawn {

	if (ASY_Server isEqualTo 2) exitWith {};

	uiSleep 60;
	private _smokeStacks = nearestObjects [[4549.13,21506.6,0.317993], ["Land_Smokestack_03_F"], 50];
	{ [_x, "initLSDsmokestacks"] spawn TON_fnc_srvObjectMonitor } forEach _smokeStacks;

	private _smokeStacks = nearestObjects [[20897.4,14666.2,0], ["Land_Smokestack_01_factory_F"], 50];
	{ [_x, "mentalAsylumSmokeStack"] spawn TON_fnc_srvObjectMonitor } forEach _smokeStacks;
};
*/
// Find highest bounty, place them as APB
[] spawn {

	if (ASY_Server isEqualTo 2) exitWith {};

	for "_i" from 0 to 1 step 0 do {

		// Wait 15 minutes before we try to find an APB
		uiSleep 900;

		private _largestBountyData = [nil, nil, nil, 0];

		// Find highest bounty on wanted list
		{
			private _playerUID = _x;
			private _wantedData = _y;

			_wantedData params ["_playerName", "_playerUID", "_playerCrimesArray", "_bountyPrice"];

			if (_bountyPrice > (_largestBountyData select 3) && !(_playerUID in life_allPointsBulletin_lastUIDs)) then {
				private _wantedPlayerObj = allPlayers param [
					allPlayers findIf {(getPlayerUID _x) isEqualTo _playerUID && !(_x getVariable ["ga_arrested", false]) && side _x isEqualTo civilian && !(_x distance (getMarkerPos "respawn_west") < 1000) && !isNull _x},
					objNull
				];

				if !(isNull _wantedPlayerObj) then {
					_largestBountyData = _wantedData;
				};
			};
		} forEach life_wanted_list;

		_largestBountyData params ["_highestPlayerName", "_highestPlayerUID", "_highestCrimesArray", "_highestBountyPrice"];

		if (_highestBountyPrice > 0) then {
			life_allPointsBulletin = [_highestPlayerName, _highestPlayerUID, _highestBountyPrice];
			life_allPointsBulletin_lastUIDs pushBack _highestPlayerUID;
			publicVariable "life_allPointsBulletin";

			// Wait 15 minutes before checking to add stats
			uiSleep 900;

			private _evaded = true;

			if !(life_allPointsBulletin isEqualTo []) then {
				// Find our APB evader
				private _apbEvaderObj = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _highestPlayerUID && !(_x getVariable ["ga_arrested", false]) && side _x isEqualTo civilian && !(_x distance (getMarkerPos "respawn_west") < 1000) && !isNull _x}, objNull];
				// Find player and add their stat
				if !(isNull _apbEvaderObj) then {
					// Check if in custody by cops.
					if ((_apbEvaderObj getVariable ["ga_restrained", false]) && !(_apbEvaderObj getVariable ["ga_civRestrained", false])) then {
						waitUntil {uiSleep 15; (isNull _apbEvaderObj) || {!(_apbEvaderObj getVariable ["ga_restrained", false])} || {life_allPointsBulletin isEqualTo []}};

						uiSleep 3;

						if (isNull _apbEvaderObj || life_allPointsBulletin isEqualTo []) then {_evaded = false;};
					};

					if (_evaded) then {
						["You have successfully evaded the APB placed on you!", "basic"] remoteExec ["life_fnc_handleMessage", _apbEvaderObj];
						[9, 1] remoteExec ["life_fnc_updateRemoteStat", _apbEvaderObj];
					};
				};

				life_allPointsBulletin = [];
				publicVariable "life_allPointsBulletin";
			} else {
				uiSleep 900; // Wait 15 minutes to find another APB
			};
		};
	};
};

// Shanks
[] spawn {
	// Figure tape positions
	private _tapePositions = [[16752.5,13656.5,0.00140285],[16739.6,13648.4,0.624934]];
	// Run until mission end
	for "_i" from 0 to 1 step 0 do {
		// SHANKED!
		if ((count _tapePositions) >= 1) then {
			private _tapePos = selectRandom _tapePositions;
			private _tapeCount = {((_x getVariable ["ga_droppedItems", [""]]) select 0 select 0) isEqualTo "ducttape"} count (nearestObjects [_tapePos, ["Land_Suitcase_F"], 1.5]);
			if (_tapeCount isEqualTo 0 && (floor (random 2)) isEqualTo 0) then {
				private _tape = "Land_Suitcase_F" createVehicle [0,0,0];
				_tape setPosATL _tapePos;
				_tape setVariable ["ga_droppedItems", [["ducttape", 1], ["plateMetal", 1]], true];
				[_tape] call life_fnc_simDisable;
			};
		};
		// Wait
		uiSleep (10 + (ceil(random 2)));
	};
};

/*
// Coke trees
[] spawn {
	if (ASY_Server isEqualTo 2) exitWith {};

	for "_i" from 0 to 35 do {
		private _asy_pos = [[11564,16342.2,0.00143814], 1, 50, 0.5, 0, 0, 0, [], [11564,16342.2,0.00143814]] call BIS_fnc_findSafePos;
		_asy_pos set [2,37.5];

		private _cokeTree = createSimpleObject ["a3\vegetation_f_exp\crop\t_cacao_ripe_f.p3d", _asy_pos];
		_cokeTree setObjectScale random [1, 1.5, 2];
		_cokeTree setPosATL [(_asy_pos select 0), (_asy_pos select 1), 0];
	};
};
*/

//City Trees
[] spawn {
	// Define the markers and model path
	private _markers = ["civ_spawn_3", "civ_spawn_1", "civ_spawn_2"];
	private _modelSubstring = "treebin_f.p3d";
	private _radius = 300; // Use a reasonable radius for testing

	private _allPositions = [];

	// Iterate over each marker
	{
		private _markerPos = getMarkerPos _x;
		if (!(isNil "_markerPos") && { !(_markerPos isEqualTo [0,0,0]) }) then {
			// Find all tree bins within the radius
			private _allNearbyObjects = nearestObjects [_markerPos, [], _radius];

			// Filter objects by checking if their model path contains tree bins
			private _filteredObjects = _allNearbyObjects select {((toLower (getModelInfo _x select 0)) find _modelSubstring > -1) && !(isObjectHidden _x)};

			// Extract the positions of the filtered objects
			private _filteredPositions = _filteredObjects apply {getPos _x};

			_allPositions append _filteredPositions;

			{
				//Palm Trees _x set [2, (_x select 2) + 4.2];
				_x set [2, 5.5];

			} forEach _allPositions;
		};
	} forEach _markers;

	// Spawn a tree at each of the found positions
	{
		// Pam Trees _tree = createSimpleObject ["a3\vegetation_f_exp\tree\t_cocosnucifera3s_tall_f.p3d", AGLToASL _x];
		_tree = createSimpleObject ["a3\plants_f\tree\t_pinuss2s_b_f.p3d", AGLToASL _x];
	} forEach _allPositions;
};

// Marked illegal areas for police
[] spawn TON_fnc_initMarkIllegalArea;

ASY_customVehicleSmoke = false;
publicVariable "ASY_customVehicleSmoke";

if (ASY_customVehicleSmoke) then {
	addMissionEventHandler ["ProjectileCreated", {
		params ["_projectile"];

		if (typeOf _projectile isEqualTo "SmokeLauncherAmmo") then {
			private _vehicle = (getShotParents _projectile) param [0, objNull];
			if !(isNull _vehicle) then {
				[_vehicle] call TON_fnc_createVehicleSmokeTrajectory;
			};
		};
	}];
};

// Allow clients local to vehicle to call this function
publicVariable "TON_fnc_slingAndMass";
