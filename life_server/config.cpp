class DefaultEventhandlers;
class CfgPatches {
	class life_server {
		units[] = {"C_man_1"};
		weapons[] = {};
		requiredAddons[] = {"A3_Data_F","A3_Soft_F","A3_Soft_F_Offroad_01","A3_Characters_F"};
		fileName = "life_server.pbo";
		author[]= {"TAW_Tonic"};
	};
};

class CfgFunctions {
	class MySQL_Database {
		tag = "RDB";
		class MySQL	{
			file = "\life_server\Functions\MySQL";
			class numberSafe {};
			class mresArray {};
			class queryRequest {};
			class asyncCall {};
			class insertRequest {};
			class getDateDiff {};
			class updateRequest {};
			class mresToArray {};
			class bool {};
			class mresString {};
			class updatePartial {};
			class getPlayerQuery {};
		};
	};

	class TON_System {
		tag = "TON";
		class Systems {
			file = "\life_server\Functions\Systems";
			class add2Lotto {};
			class addLottoFunds {};
			class copSplit {};
			class createAdminVeh {};
			class bustBonus {};
			class marketDemand {};
			class blackMarketSRV {};
			class clean1up {};
			class garageCount {};
			class getID {};
			class isDST {};
			class utcMinutes {};
			class vehicleSetActive {};
			class vehicleCreate {};
			class vehicleDead {};
			class getVehicles {};
			class vehicleStore {};
			class vehicleDelete {};
			class vehicleRepairSRV {};
			class vehicleInsure {};
			class vehOwnerSwap {};
			class updateVehicleMods {};
			class srvSpikeStrip {};
			class spawnPhysicalItem {};
			class lagCheck {};
			class srvChopShopSell {};
			class clientDisconnect {};
			class keyManagement {};
			class doOpenLootCrate {};
			class migrateLegacyLootCrates {};
			class doBuySkin {};
			class flipVehicle {};
			class createItem {};
			class handlePhoneMsg {};
			class bountyContractSRV {};
			class handleDispatch {};
			class handleEvents {};
			class srvRobStore {};
			class vehAddAlarm {};
			class srvSellVehicle {};
			class srvVehicleTransfer {};
			class visible {};
			class adminDelVeh {};
			class airDrop {};
			class processMailbox {};
			class statTableUpdate {};
			class srvPersistentBounties {};
			class shipwreck {};
			class slingAndMass {};
			class planeCrash {};
			class vehicleAirdrop {};
			class varPersist {};
			class medicSplit {};
			class requestSwat {};
			class registerSwat {};
			class igiInit {};
			class entityRespawned {};
			class fetchLoadouts {};
			class handleLoadouts {};
			class getStatsArr {};
			class srvObjectMonitor {};
			class airDropMedic {};
			class handleTimer {};
			class lootStashes {};
			class huntingGrounds {};
			class medSupplySpawn {};
			class medSupplyPay {};
			class ambientFlyOver {};
			class initRebelStats {};
			class initAircraftCarrier {};
			class ufoCrashSRV {};
			class loginBonusSRV {};
			class ignBombSRV {};
			class createP3DObjects {};
			class earthquakeSRV {};
			class duelArenaSystemSRV {};
			class handlePhoneCallSRV {};
			class syncRestartQuests {};
			class medicFireSRV {};
			class initMiscPlayerStats {};
			class initWeather {};
			class srvMobileHQ {};
			class handleWireTransfer {};
			class handleEC {};
			class createAdminCrate {};
			class createEventRebelCrate {};
			class drugContainers {};
			class lockdownSRV {};
			class spawnDrone {};
			class rewardInfamy {};
			class onUserConnected {};
			class onUserDisconnected {};
			class disabledVehicle {};
			class randomHotzone {};
			class trackUnionCars {};
			class initCustomModels {};
			class rebelCarePackages {};
			class warningSystem {};
			class createVehicleSmokeTrajectory {};
			class initHC {};
		};

		class Wanted_Sys {
			file = "\life_server\Functions\WantedSystem";
			class bulkAdd {};
			class wantedRemoveCharge {};
			class wantedFetch {};
			class wantedBounty {};
			class wantedTicket {};
			class wantedPardon {};
			class wantedRemove {};
			class wantedAdd {};
			class paroleSRV {};
		};

		class OwnableGasStations {
			file = "\life_server\Functions\ownableGasStations";
			class initGasStations {};
			class handleGasStations {};
			class SRVraidGasStation {};
		};

		class Housing {
			file = "\life_server\Functions\Housing";
			class addHouse {};
			class setUpInventory {};
			class ageHouseBarrelsSRV {};
			class fetchPlayerHouses {};
			class initHouses {};
			class srvSellHouse {};
			class updateHouseTrunk {};
			class updateHouseActivity {};
			class updateProperty {};
			class updateHousePrice {};
			class transferHouse {};
			class bldgUpdateKeys {};
			class initHouseInventory {};
			class repairBuildingSRV {};
			class houseTaxSRV {};
			class storageLockerSRV {};
			class replaceBuildings {};
		};

		class Gangs {
			file = "\life_server\Functions\Gangs";
			class insertGang {};
			class cartelEvent {};
			class getGangInfo {};
			class fetchPlayerGang {};
			class initTerritories {};
			class gangBank {};
			class gangBHistory {};
			class updateGangMem {};
			class removeGang {};
			class addGangHouse {};
			class update1GangTalents {};
			class initTurfs {};
			class updateWar {};
			class removeGangHouseSRV {};
			class changeGangHouseSRV {};
			class transferGangOwnerSRV {};
			class setGangTagSRV {};
			class gangGarageAddSRV {};
			class gangGarageCount {};
			class gangGarageGetVehicles {};
			class gangGarageStore {};
			class gangGarageSetActive {};
			class gangFortress {};
			class gangBoatFortress {};
			class handleFortresses {};
			class setupSafeRebels {};
			class cartelSRV {};
			class changeGangFlag {};
			class turfSRV {};
		};

		class dominationEvent {
			file = "\life_server\Functions\dominationEvent";
			class SRVdominationEvent {};
			class SRVdominationCaptureEvents {};
			class SRVHandleStrifeVehicles {};
		};


		class asyutils {
			file = "\life_server\Functions\utils";
			class banPlayer {};
			class changeServCycle {};
			class checkOwner {};
			class checkPlayer {};
			class handleServCycle {};
			class persistentVehiclesInit {};
			class persistentVehiclesLoad {};
			class persistentVehiclesSave {};
			class uidToPlayer {};
			class logIt {};
			class diagLog {};
			class getPlayer {};
			class hackDetection {};
			class setCleanTime {};
			class discordEmbed {};
			class changeWeather {};
			class adminNotify {};
			class isAdmin {};
			class wacClient {};
			class wacServer {};
			class wacConfig {};
			class copValidationCheck {};
			class validateRemoteExecutedAdmin {};
		};

		class Fed_Sys {
			file = "\life_server\Functions\Fed";
			class initFed {};
			class fedRobbery {};
			class spawnGoldBar {};
		};

		class Jewelry {
			file = "\life_server\Functions\Jewelry";
			class jewelryEmporiumSRV {};
		};

		class ShopRobbery {
			file = "\life_server\Functions\ShopRobbery";
			class shopRobberySRV {};
		};

		class Bank_Sys {
			file = "\life_server\Functions\Bank";
			class initBank {};
			class bankRobbery {};
			class bankLighthouseToggle {};
		};

		class Evidence_Sys {
			file = "\life_server\Functions\Evidence";
			class initEvidence {};
			class evidenceAppend {};
			class evidenceLoot {};

		};

		class Jail_Sys {
			file = "\life_server\Functions\Jail";
			class prisonSys {};
			class handlePrisonBreak {};
			class setPrison {};
			class trialSystemSRV {};
			class handlePrison {};
		};

		class Lasertag {
			file = "\life_server\Functions\Lasertag";
			class laserTag {};
			class laserQueue {};
			class laserEliminated {};
		};

		class MarkedAreas {
			file = "\life_server\Functions\MarkedAreas";
			class initMarkIllegalArea {};
			class markIllegalArea {};
			class unmarkIllegalArea {};
		};

		class Exchange_Sys {
			file = "\life_server\Functions\Exchange";
			class exchangeSaleSRV {};
			class exchangeSystemSRV {};
			class initExchangeSRV {};
		};

		class MentalAsylum {
			file = "\life_server\Functions\MentalAsylum";
			class mentalAsylumSRV {};
		};

		class Domination {
			file = "\life_server\Functions\Domination";
			class dominationInitSRV {};
			class dominationMissionsSRV {};
			class dominationSRV {};
			class dominationStats {};
			class dominationGulagSRV {};
			class domFetchLoadouts {};
			class domHandleLoadouts {};
			class adminPlayerQuerySRV {};
			class domCleanup {};
			class getGangParticipants {};
			class getGangStats {};
			class getTotalStats {};
		};

		class AdminEvents {
			file = "\life_server\Functions\AdminEvents";
			class eventBRSRV {};
			class eventGunGameSRV {};
			class eventParticipants {};
			class eventGraveyardSRV {};
			class eventPurgeSRV {};
			class eventSmirnoffJumpSRV {};
			class initCokeCastle {};
			class adminCircle {};
			class adminSpawns {};
		};

		class SeasonalEvents {
			file = "\life_server\Functions\SeasonalEvents";
			class communityEvent {};
			class initSeasonalEvents {};
			class easterSeasonalEvent {};
			class halloweenSeasonalEvent {};
			class winterSeasonalEvent {};
			class xmasTreeAndPresentsSRV {};
		};

		class Convoy {
			file = "\life_server\Functions\Convoy";
			class initConvoy {};
			class convoyRobbery {};
			class endConvoyRobbery {};
		};

		class Politics {
			file = "\life_server\Functions\Politics";
			class govSystemSRV {};
		};

		class TimeTrial {
			file = "\life_server\Functions\TimeTrial";
			class createTimeTrialVehSRV {};
			class timeTrialSRV {};
			class createTimeTrialAirVehSRV {};
			class timeTrialAirSRV {};
			class drugRunnerSRV {};
			class dpMissionSRV {};
		};

		class Casino {
			file = "\life_server\Functions\Casino";
			class initCasino {};
			class blackJackSRV {};
			class rouletteSRV {};
			class casinoEarnings {};
			class casinoTracker {};
		};

		class CasinoPhone {
			file = "\life_server\Functions\CasinoPhone";
			class blackJackPhoneSRV {};
			class casinoSRV {};
		};

		class Mart_Sys {
			file = "\life_server\Functions\Gasmart";
			class gasMart {};
			class initGasmart {};
		};

		class SRT {
			file = "\life_server\Functions\SRT";
			class handleSRT_SRV {};
		};
	};
};

class CfgVehicles {
	class Car_F;
	class CAManBase;
	class Civilian;
	class Civilian_F : Civilian	{
		class EventHandlers;
	};

	class C_man_1 : Civilian_F {
		class EventHandlers: EventHandlers {
			init = "(_this select 0) execVM ""\life_server\fix_headgear.sqf""";
		};
	};
};