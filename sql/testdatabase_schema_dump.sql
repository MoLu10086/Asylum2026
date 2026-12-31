-- Schema dump of `testdatabase`
-- Generated 2026-12-24T03:53:18.769Z

-- ============================================================
-- TABLES (36) and VIEWS (0) -- curated: only tables referenced by game code (A_Altis_Life.Altis / life_server), directly or via a used stored procedure
-- ============================================================

-- Table: casinostats
CREATE TABLE `casinostats` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `pid` varchar(25) DEFAULT NULL,
  `typeGame` varchar(45) DEFAULT NULL,
  `timestamp` timestamp NULL DEFAULT current_timestamp(),
  `paidToCasino` int(11) DEFAULT 0,
  `payoutFromCasino` int(11) DEFAULT 0,
  `winloss` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_pid` (`pid`),
  KEY `idx_timestamp` (`timestamp`),
  KEY `idx_typeGame` (`typeGame`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: christmasgift_opened
CREATE TABLE `christmasgift_opened` (
  `playerid` varchar(50) DEFAULT NULL,
  `lasttime_opened` timestamp NULL DEFAULT current_timestamp(),
  KEY `idx_playerid` (`playerid`),
  KEY `idx_lasttime_opened` (`lasttime_opened`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: configs
CREATE TABLE `configs` (
  `server` int(11) NOT NULL AUTO_INCREMENT,
  `halloween` tinyint(1) DEFAULT 0,
  `xmas` tinyint(1) DEFAULT 0,
  `govUID` varchar(50) DEFAULT '',
  `govName` varchar(50) DEFAULT '',
  `govTax` float DEFAULT 0,
  `govIsWeedLegal` tinyint(1) DEFAULT 0,
  `govIsDeathPenActive` tinyint(1) DEFAULT 0,
  `govElected` timestamp(6) NULL DEFAULT current_timestamp(6),
  `govLastMonth` timestamp(6) NULL DEFAULT '0000-00-00 00:00:00.000000',
  `govElectionID` varchar(50) DEFAULT '0',
  PRIMARY KEY (`server`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: dominationcfg
CREATE TABLE `dominationcfg` (
  `zoneid` int(11) NOT NULL DEFAULT 0,
  `startdays` text NOT NULL,
  `map` varchar(100) DEFAULT 'Altis',
  `domactive` int(11) DEFAULT 0,
  `domserver` int(11) DEFAULT 0,
  `enablesrt` tinyint(1) DEFAULT 0,
  `lastdom_winners` text NOT NULL,
  `lastdom_topkills` varchar(40) DEFAULT '761782',
  `lastdomstarted` timestamp(6) NULL DEFAULT current_timestamp(6),
  `lastdomended` timestamp(6) NULL DEFAULT '0000-00-00 00:00:00.000000',
  PRIMARY KEY (`zoneid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: dominationgangstats
CREATE TABLE `dominationgangstats` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `gangid` int(11) DEFAULT NULL,
  `name` varchar(32) DEFAULT NULL,
  `money_won` int(11) DEFAULT 0,
  `points_earned` int(11) DEFAULT 0,
  `won` int(11) DEFAULT NULL,
  `firstseen` timestamp NULL DEFAULT current_timestamp(),
  `lastseen` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`),
  KEY `idx_gangid` (`gangid`),
  KEY `idx_firstseen` (`firstseen`),
  KEY `idx_lastseen` (`lastseen`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: dominationgangstatsweekly
CREATE TABLE `dominationgangstatsweekly` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `gangid` int(11) DEFAULT NULL,
  `name` varchar(32) DEFAULT NULL,
  `placed` int(11) DEFAULT 0,
  `money_won` int(11) DEFAULT 0,
  `points_earned` int(11) DEFAULT 0,
  `points_total` int(11) DEFAULT 0,
  `pot_total` int(11) DEFAULT 0,
  `won` varchar(50) DEFAULT NULL,
  `map` varchar(50) DEFAULT NULL,
  `zoneid` int(11) DEFAULT NULL,
  `created` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`),
  KEY `idx_gangid` (`gangid`),
  KEY `idx_zoneid` (`zoneid`),
  KEY `idx_created` (`created`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: dominationloadouts
CREATE TABLE `dominationloadouts` (
  `uid` int(11) DEFAULT NULL,
  `pid` varchar(50) DEFAULT NULL,
  `side` varchar(45) DEFAULT 'sideUnknown',
  `type` varchar(45) DEFAULT '""',
  `physical_loadout` text NOT NULL,
  `virtual_loadout` text NOT NULL,
  `name` varchar(60) DEFAULT NULL,
  `autoinc` int(11) NOT NULL AUTO_INCREMENT,
  `skins` varchar(45) DEFAULT '[-1,-1]',
  PRIMARY KEY (`autoinc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: dominationplayerstats
CREATE TABLE `dominationplayerstats` (
  `playerid` varchar(25) NOT NULL,
  `name` varchar(25) DEFAULT '',
  `kills` int(11) DEFAULT 0,
  `deaths` int(11) DEFAULT 0,
  `headshots` int(11) DEFAULT 0,
  `captures` int(11) DEFAULT 0,
  `armorrips` int(11) DEFAULT 0,
  `srtkills` int(11) DEFAULT 0,
  `srtdeaths` int(11) DEFAULT 0,
  `srtuncaps` int(11) DEFAULT 0,
  `srtheadshots` int(11) DEFAULT 0,
  `srtarmorrips` int(11) DEFAULT 0,
  `fullauto_250m_rip` int(11) DEFAULT 0,
  `fullauto_250m` int(11) DEFAULT 0,
  `moneyspent` int(11) DEFAULT 0,
  `moneyearned` int(11) DEFAULT 0,
  `domsplayed` int(11) DEFAULT 0,
  `lastzoneid` int(11) DEFAULT 0,
  `lastmap` varchar(100) DEFAULT '',
  `lastdom` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`playerid`),
  UNIQUE KEY `playerid_UNIQUE` (`playerid`),
  KEY `idx_playerid` (`playerid`),
  KEY `idx_lastzoneid` (`lastzoneid`),
  KEY `idx_lastdom` (`lastdom`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: dominationplayerstatsweekly
CREATE TABLE `dominationplayerstatsweekly` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `playerid` varchar(25) DEFAULT NULL,
  `kills` int(11) DEFAULT 0,
  `deaths` int(11) DEFAULT 0,
  `headshots` int(11) DEFAULT 0,
  `captures` int(11) DEFAULT 0,
  `armorrips` int(11) DEFAULT 0,
  `srtkills` int(11) DEFAULT 0,
  `srtdeaths` int(11) DEFAULT 0,
  `srtuncaps` int(11) DEFAULT 0,
  `srtheadshots` int(11) DEFAULT 0,
  `srtarmorrips` int(11) DEFAULT 0,
  `moneyspent` int(11) DEFAULT 0,
  `moneyearned` int(11) DEFAULT 0,
  `zoneid` int(11) DEFAULT 0,
  `map` varchar(50) DEFAULT '',
  `created` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `playerid_UNIQUE` (`id`),
  KEY `idx_playerid` (`playerid`),
  KEY `idx_zoneid` (`zoneid`),
  KEY `idx_created` (`created`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: exchange
CREATE TABLE `exchange` (
  `ID` int(11) NOT NULL AUTO_INCREMENT,
  `playerUID` char(50) DEFAULT NULL,
  `playerName` char(50) DEFAULT NULL,
  `itemClassname` char(50) DEFAULT NULL,
  `vehiclePlateID` varchar(50) DEFAULT '0',
  `listingFee` int(11) DEFAULT 0,
  `sellingPricePer` int(11) DEFAULT 0,
  `Quantity` int(11) DEFAULT 0,
  `isVirtualItem` tinyint(1) DEFAULT 0,
  `isPhysicalItem` tinyint(1) DEFAULT 0,
  `isVehicle` tinyint(1) DEFAULT 0,
  `isListingSold` tinyint(1) DEFAULT 0,
  `createdDate` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`ID`),
  KEY `idx_playerUID` (`playerUID`),
  KEY `idx_itemClassname` (`itemClassname`),
  KEY `idx_createdDate` (`createdDate`),
  KEY `idx_isListingSold` (`isListingSold`),
  KEY `idx_vehiclePlateID` (`vehiclePlateID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: exchange_storage
CREATE TABLE `exchange_storage` (
  `ID` int(11) NOT NULL AUTO_INCREMENT,
  `purchaserUID` char(50) DEFAULT NULL,
  `soldFromUID` char(50) DEFAULT NULL,
  `itemClassname` char(50) DEFAULT NULL,
  `Quantity` int(11) DEFAULT 1,
  `sellingPricePer` int(11) DEFAULT 0,
  `isVirtualItem` tinyint(1) DEFAULT 0,
  `isPhysicalItem` tinyint(1) DEFAULT 0,
  `isStorageActive` tinyint(1) DEFAULT 1,
  `createdDate` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`ID`),
  KEY `idx_purchaserUID` (`purchaserUID`),
  KEY `idx_soldFromUID` (`soldFromUID`),
  KEY `idx_itemClassname` (`itemClassname`),
  KEY `idx_createdDate` (`createdDate`),
  KEY `idx_isStorageActive` (`isStorageActive`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: gameplaylogs
CREATE TABLE `gameplaylogs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(45) DEFAULT NULL,
  `srvr` tinyint(1) DEFAULT 1,
  `playerid` varchar(45) DEFAULT NULL,
  `name` varchar(64) DEFAULT NULL,
  `action` text DEFAULT NULL,
  `date_time` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `datetimeIndex` (`date_time`),
  KEY `gameplaylogs_identifier_IDX` (`identifier`),
  KEY `gameplaylogs_playerid_IDX` (`playerid`),
  KEY `idx_srvr` (`srvr`),
  KEY `idx_date_time_playerid` (`date_time`,`playerid`),
  KEY `idx_date_playerid_action` (`date_time`,`playerid`,`action`(100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: gangbankhistory
CREATE TABLE `gangbankhistory` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(45) DEFAULT NULL,
  `playerid` varchar(17) DEFAULT NULL,
  `type` tinyint(1) DEFAULT 0,
  `amount` int(11) DEFAULT 0,
  `gangid` int(11) DEFAULT 0,
  `timestamp` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_gangid` (`gangid`),
  KEY `idx_playerid` (`playerid`),
  KEY `idx_timestamp` (`timestamp`),
  KEY `idx_type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: gangmembers
CREATE TABLE `gangmembers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `playerid` varchar(50) DEFAULT NULL,
  `name` varchar(50) DEFAULT NULL,
  `gangname` varchar(50) DEFAULT NULL,
  `gangid` int(11) DEFAULT -1,
  `rank` int(2) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name_UNIQUE` (`playerid`),
  KEY `idx_playerid` (`playerid`),
  KEY `idx_gangid` (`gangid`),
  KEY `idx_gangname` (`gangname`),
  KEY `idx_name` (`name`),
  KEY `idx_gangid_playerid` (`gangid`,`playerid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: gangs
CREATE TABLE `gangs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(32) DEFAULT NULL,
  `bank` int(100) DEFAULT 0,
  `active` tinyint(4) DEFAULT 1,
  `tag` varchar(45) DEFAULT NULL,
  `talents` text DEFAULT NULL,
  `created` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `name_UNIQUE` (`name`),
  KEY `idx_active` (`active`),
  KEY `idx_created` (`created`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: gangskins
CREATE TABLE `gangskins` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `gangid` int(11) DEFAULT NULL,
  `uniforms` varchar(100) DEFAULT '[]',
  `vehicles` varchar(100) DEFAULT '[]',
  `fromDateTime` timestamp NULL DEFAULT current_timestamp(),
  `endDateTime` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `gangid` (`gangid`),
  KEY `idx_gangid` (`gangid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: gangwars
CREATE TABLE `gangwars` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `gang1` int(11) DEFAULT -1,
  `gang2` int(11) DEFAULT -1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: governorcandidates1
CREATE TABLE `governorcandidates1` (
  `ID` int(11) NOT NULL AUTO_INCREMENT,
  `playerUID` varchar(25) DEFAULT NULL,
  `playerName` varchar(350) DEFAULT '',
  `policy` varchar(350) DEFAULT '',
  `investment` int(11) DEFAULT 0,
  `votes` int(11) DEFAULT 0,
  `gangID` int(11) DEFAULT 0,
  `isActive` tinyint(4) DEFAULT 1,
  PRIMARY KEY (`ID`),
  KEY `idx_playerUID` (`playerUID`),
  KEY `idx_gangID` (`gangID`),
  KEY `idx_isActive` (`isActive`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: houses1
CREATE TABLE `houses1` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `pid` varchar(50) NOT NULL,
  `classname` varchar(50) DEFAULT NULL,
  `pos` varchar(64) DEFAULT NULL,
  `virt_inv` text DEFAULT NULL,
  `phys_inv` text DEFAULT NULL,
  `owned` tinyint(1) DEFAULT 1,
  `player_keys` varchar(500) DEFAULT '[]',
  `sellprice` int(11) DEFAULT -1,
  `last_active` timestamp NULL DEFAULT current_timestamp(),
  `purchased` timestamp NULL DEFAULT current_timestamp(),
  `scotch` tinyint(1) DEFAULT 0,
  `greenhouse` tinyint(1) DEFAULT 0,
  `leadcontainer` tinyint(1) DEFAULT 0,
  `virt_cap` int(11) DEFAULT 100,
  `phys_cap` int(11) DEFAULT 100,
  `gangid` int(11) DEFAULT -1,
  `oid` varchar(10) DEFAULT NULL,
  `key_cap` tinyint(4) DEFAULT 0,
  `last_updated` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `crypto` varchar(50) DEFAULT '"[]"',
  `taxLastPayed` timestamp NULL DEFAULT current_timestamp(),
  `taxPlaytime` int(11) DEFAULT 0,
  PRIMARY KEY (`id`,`pid`),
  KEY `idx_pid` (`pid`),
  KEY `idx_gangid` (`gangid`),
  KEY `idx_last_active` (`last_active`),
  KEY `idx_purchased` (`purchased`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: houses2
CREATE TABLE `houses2` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `pid` varchar(50) NOT NULL,
  `classname` varchar(50) DEFAULT NULL,
  `pos` varchar(64) DEFAULT NULL,
  `virt_inv` text DEFAULT NULL,
  `phys_inv` text DEFAULT NULL,
  `owned` tinyint(1) DEFAULT 1,
  `player_keys` varchar(500) DEFAULT '[]',
  `sellprice` int(11) DEFAULT -1,
  `last_active` timestamp NULL DEFAULT current_timestamp(),
  `purchased` timestamp NULL DEFAULT current_timestamp(),
  `scotch` tinyint(1) DEFAULT 0,
  `virt_cap` int(11) DEFAULT 100,
  `phys_cap` int(11) DEFAULT 100,
  `gangid` int(11) DEFAULT -1,
  `oid` varchar(10) DEFAULT NULL,
  `last_updated` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`,`pid`),
  KEY `idx_pid` (`pid`),
  KEY `idx_gangid` (`gangid`),
  KEY `idx_last_active` (`last_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: houses3
CREATE TABLE `houses3` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `pid` varchar(50) NOT NULL,
  `classname` varchar(50) DEFAULT NULL,
  `pos` varchar(64) DEFAULT NULL,
  `virt_inv` text DEFAULT NULL,
  `phys_inv` text DEFAULT NULL,
  `owned` tinyint(1) DEFAULT 1,
  `player_keys` varchar(500) DEFAULT '[]',
  `sellprice` int(11) DEFAULT -1,
  `last_active` timestamp NULL DEFAULT current_timestamp(),
  `purchased` timestamp NULL DEFAULT current_timestamp(),
  `scotch` tinyint(1) DEFAULT 0,
  `virt_cap` int(11) DEFAULT 0,
  `phys_cap` int(11) DEFAULT 0,
  `gangid` int(11) DEFAULT -1,
  `oid` varchar(10) DEFAULT NULL,
  `last_updated` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`,`pid`),
  KEY `idx_pid` (`pid`),
  KEY `idx_gangid` (`gangid`),
  KEY `idx_last_active` (`last_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: loadouts
CREATE TABLE `loadouts` (
  `uid` int(12) DEFAULT NULL,
  `pid` varchar(50) DEFAULT NULL,
  `side` varchar(45) DEFAULT 'sideUnknown',
  `type` varchar(45) DEFAULT '""',
  `loadout` text NOT NULL,
  `virtual_loadout` text NOT NULL,
  `name` varchar(60) DEFAULT NULL,
  `autoinc` int(12) NOT NULL AUTO_INCREMENT,
  `skins` varchar(45) DEFAULT '[-1,-1]',
  PRIMARY KEY (`autoinc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: login_bonus
CREATE TABLE `login_bonus` (
  `ID` int(11) NOT NULL AUTO_INCREMENT,
  `playerUID` varchar(25) DEFAULT NULL,
  `started_date` timestamp(6) NULL DEFAULT NULL,
  `last_online` timestamp(6) NULL DEFAULT NULL,
  `previous_gift_opened` timestamp(6) NULL DEFAULT NULL,
  PRIMARY KEY (`ID`),
  UNIQUE KEY `playerUID` (`playerUID`),
  KEY `idx_playerUID` (`playerUID`),
  KEY `idx_last_online` (`last_online`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: mailbox
CREATE TABLE `mailbox` (
  `id` int(12) NOT NULL AUTO_INCREMENT,
  `pid` varchar(50) DEFAULT NULL,
  `classname` varchar(75) DEFAULT NULL,
  `value` int(12) DEFAULT 0,
  `type` tinyint(1) DEFAULT -1,
  `qty` int(12) DEFAULT 1,
  `active` tinyint(1) DEFAULT 1,
  `fromName` varchar(50) DEFAULT '',
  `fromPid` varchar(50) DEFAULT '',
  `timestamp` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_pid` (`pid`),
  KEY `idx_timestamp` (`timestamp`),
  KEY `idx_active` (`active`),
  KEY `idx_fromPid` (`fromPid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: messages
CREATE TABLE `messages` (
  `id` int(12) NOT NULL AUTO_INCREMENT,
  `fromID` varchar(50) DEFAULT NULL,
  `toID` varchar(50) DEFAULT NULL,
  `message` text DEFAULT NULL,
  `fromName` varchar(32) DEFAULT NULL,
  `toName` varchar(32) DEFAULT NULL,
  `time` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_fromID` (`fromID`),
  KEY `idx_toID` (`toID`),
  KEY `idx_time` (`time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: players
CREATE TABLE `players` (
  `uid` int(12) NOT NULL AUTO_INCREMENT,
  `name` varchar(32) DEFAULT NULL,
  `playerid` varchar(50) DEFAULT NULL,
  `cash` int(100) DEFAULT 0,
  `bankacc` int(100) DEFAULT 10000,
  `bloodmoney` int(100) DEFAULT 0,
  `donatorlvl` enum('0','1','2','3','4','5','6','7','8','9','10') DEFAULT '0',
  `donation` int(4) DEFAULT 0,
  `subscriber` tinyint(1) DEFAULT 0,
  `credit` float(7,2) DEFAULT 0.00,
  `coplevel` enum('0','1','2','3','4','5','6','7') DEFAULT '0',
  `swat` tinyint(1) DEFAULT 0,
  `firefighter` tinyint(1) DEFAULT 0,
  `adminlevel` enum('0','1','2','3','4','5') DEFAULT '0',
  `mediclevel` enum('0','1','2','3','4','5','6') DEFAULT '0',
  `med_blacklist` tinyint(1) NOT NULL DEFAULT 0,
  `eventcoordinatorlevel` int(11) DEFAULT 0,
  `cop_licenses` text DEFAULT NULL,
  `civ_licenses` text DEFAULT NULL,
  `med_licenses` text DEFAULT NULL,
  `civ_gear` text DEFAULT NULL,
  `cop_gear` text DEFAULT NULL,
  `med_gear` text DEFAULT NULL,
  `undercover_gear` text DEFAULT NULL,
  `dom_gear` text DEFAULT NULL,
  `srt_gear` text DEFAULT NULL,
  `arrested` varchar(255) DEFAULT '[0,0,0]',
  `blacklist` tinyint(1) DEFAULT 0,
  `coords` varchar(100) DEFAULT '"[]"',
  `civ_talents` varchar(255) DEFAULT '"[]"',
  `cop_talents` varchar(255) DEFAULT '"[]"',
  `med_talents` varchar(255) DEFAULT '"[]"',
  `civ_exp` int(10) DEFAULT 40,
  `cop_exp` int(10) DEFAULT 40,
  `med_exp` int(10) DEFAULT 40,
  `joined` timestamp NULL DEFAULT current_timestamp(),
  `last_side` varchar(8) DEFAULT NULL,
  `last_updated` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `last_instance` int(1) DEFAULT 1,
  `infamy` int(10) DEFAULT 0,
  `infamy_talents` varchar(120) DEFAULT '"[]"',
  `title` varchar(45) DEFAULT '',
  `stats` varchar(255) DEFAULT '"[]"',
  `lootrewards` varchar(400) DEFAULT '[]',
  `keys` varchar(255) DEFAULT '[1,0,0]',
  `achieve` varchar(255) DEFAULT '"[]"',
  `wanted` varchar(255) DEFAULT '"[]"',
  `honor` int(10) DEFAULT 0,
  `honor_talents` varchar(120) DEFAULT '"[]"',
  `prestige` int(11) DEFAULT 0,
  `prestige_talents` varchar(140) DEFAULT '"[]"',
  `gov_data` varchar(150) DEFAULT '"[]"',
  `civ_title` int(3) DEFAULT -1,
  `cop_title` int(3) DEFAULT -1,
  `med_title` int(3) DEFAULT -1,
  `completed_quests` varchar(255) DEFAULT '"[]"',
  `progress_quests` varchar(1500) DEFAULT '"[]"',
  `forumsid` varchar(45) DEFAULT NULL,
  `subscribe_date` timestamp NULL DEFAULT current_timestamp(),
  `subscribe_months` varchar(3) DEFAULT NULL,
  `new_player` tinyint(1) DEFAULT 1,
  `cop_retired_level` enum('0','1','2','3','4','5','6','7') DEFAULT NULL,
  `money_prestige` int(11) DEFAULT 0,
  `casino_banned` tinyint(1) NOT NULL DEFAULT 0,
  `wheel_last_free` datetime DEFAULT NULL,
  `money_sink_tier` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `loadout_slots` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`uid`),
  UNIQUE KEY `playerid` (`playerid`),
  KEY `blacklist` (`blacklist`),
  KEY `name` (`name`),
  KEY `idx_playerid` (`playerid`),
  KEY `idx_joined` (`joined`),
  KEY `idx_last_updated` (`last_updated`),
  KEY `idx_coplevel` (`coplevel`),
  KEY `idx_mediclevel` (`mediclevel`),
  KEY `idx_adminlevel` (`adminlevel`),
  KEY `idx_donatorlvl` (`donatorlvl`),
  KEY `idx_subscriber` (`subscriber`),
  KEY `idx_joined_blacklist` (`joined`,`blacklist`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: player_charges
CREATE TABLE `player_charges` (
  `playerid` varchar(50) NOT NULL,
  `side` varchar(45) DEFAULT 'civ',
  `wanted_amount` int(11) DEFAULT 0,
  `suicide_bomber` int(11) DEFAULT 0,
  `explosive_terrorism` int(11) DEFAULT 0,
  `poss_explosives` int(11) DEFAULT 0,
  `bank_robbery` int(11) DEFAULT 0,
  `fed_reserve_robbery` int(11) DEFAULT 0,
  `unauthorized_parking` int(11) DEFAULT 0,
  `attempted_bank_rob` int(11) DEFAULT 0,
  `bounty_hunter_exec` int(11) DEFAULT 0,
  `execution` int(11) DEFAULT 0,
  `hit_and_run` int(11) DEFAULT 0,
  `gang_homicide` int(11) DEFAULT 0,
  `manslaughter` int(11) DEFAULT 0,
  `escaping_jail` int(11) DEFAULT 0,
  `prison_break` int(11) DEFAULT 0,
  `prison_conspire` int(11) DEFAULT 0,
  `attempted_auto_theft` int(11) DEFAULT 0,
  `attempted_manslaughter` int(11) DEFAULT 0,
  `robbery` int(11) DEFAULT 0,
  `kidnapping` int(11) DEFAULT 0,
  `unlawful_detain` int(11) DEFAULT 0,
  `grand_theft` int(11) DEFAULT 0,
  `landing_city_limits` int(11) DEFAULT 0,
  `insurance_fraud` int(11) DEFAULT 0,
  `aiding_escape` int(11) DEFAULT 0,
  `identity_fraud` int(11) DEFAULT 0,
  `harassment` int(11) DEFAULT 0,
  `disobeying_officer` int(11) DEFAULT 0,
  `poss_police_eqp` int(11) DEFAULT 0,
  `public_intox` int(11) DEFAULT 0,
  `manipulate_police_gate` int(11) DEFAULT 0,
  `evading_arrest` int(11) DEFAULT 0,
  `poss_cannabis` int(11) DEFAULT 0,
  `poss_heroin` int(11) DEFAULT 0,
  `poss_cocaine` int(11) DEFAULT 0,
  `poss_meth` int(11) DEFAULT 0,
  `poss_reserve_gold` int(11) DEFAULT 0,
  `poss_turtle_meat` int(11) DEFAULT 0,
  `terrorism` int(11) DEFAULT 0,
  `threaten_officer` int(11) DEFAULT 0,
  `speeding` int(11) DEFAULT 0,
  `no_license` int(11) DEFAULT 0,
  `reckless_drive` int(11) DEFAULT 0,
  `unreg_vehicle` int(11) DEFAULT 0,
  `failure_stop` int(11) DEFAULT 0,
  `failure_headlight` int(11) DEFAULT 0,
  `illegal_vehicle` int(11) DEFAULT 0,
  `poss_illegal_firearm` int(11) DEFAULT 0,
  `poss_illegal_liquor` int(11) DEFAULT 0,
  `poss_pcp` int(11) DEFAULT 0,
  `money_laundering` int(11) DEFAULT 0,
  `discharge_city` int(11) DEFAULT 0,
  `traffic_weapons` int(11) DEFAULT 0,
  `second_degree_murder` int(11) DEFAULT 0,
  `organ_theft` int(11) DEFAULT 0,
  `cannibalism` int(11) DEFAULT 0,
  `raiding_evidence_lockup` int(11) DEFAULT 0,
  `admin_jailed` int(11) DEFAULT 0,
  `destroy_property` int(11) DEFAULT 0,
  `drug_traffic` int(11) DEFAULT 0,
  `poss_uranium` int(11) DEFAULT 0,
  `poss_barley` int(11) DEFAULT 0,
  `poss_heisenberg_meth` int(11) DEFAULT 0,
  `poss_cocaine_bricks` int(11) DEFAULT 0,
  `theft_cargo` int(11) DEFAULT 0,
  `poss_oysters` int(11) DEFAULT 0,
  `poss_fried_oysters` int(11) DEFAULT 0,
  `poss_high_potency_cannabis` int(11) DEFAULT 0,
  `poss_element_115` int(11) DEFAULT 0,
  `poss_drug_para` int(11) DEFAULT 0,
  `excessive_speed` int(11) DEFAULT 0,
  `intent_arson` int(11) DEFAULT 0,
  `arson` int(11) DEFAULT 0,
  `abuse_bounty_weapon` int(11) DEFAULT 0,
  `poss_pixie_dust` int(11) DEFAULT 0,
  `illegal_vehicle_disasm` int(11) DEFAULT 0,
  `poss_high_powered_rifle` int(11) DEFAULT 0,
  `poss_illegal_mod` int(11) DEFAULT 0,
  `indian_casino_robbery` int(11) DEFAULT 0,
  `warehouse_robbery` int(11) DEFAULT 0,
  `poss_cigars` int(11) DEFAULT 0,
  `srt_raid` int(11) DEFAULT 0,
  `parole_violation` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`playerid`),
  KEY `idx_playerid` (`playerid`),
  KEY `idx_side` (`side`),
  KEY `idx_wanted_amount` (`wanted_amount`),
  CONSTRAINT `fk_player_charges_playerid` FOREIGN KEY (`playerid`) REFERENCES `players` (`playerid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: seasonalevents
CREATE TABLE `seasonalevents` (
  `id` int(10) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(255) DEFAULT '0',
  `active` int(10) DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: stats
CREATE TABLE `stats` (
  `playerid` varchar(25) NOT NULL,
  `cop_kills` int(11) DEFAULT 0,
  `defib` int(11) DEFAULT 0,
  `lockpick_suc` int(11) DEFAULT 0,
  `lockpick_fail` int(11) DEFAULT 0,
  `prison_time` int(11) DEFAULT 0,
  `speedbomb` int(11) DEFAULT 0,
  `sui_vests` int(11) DEFAULT 0,
  `bank_drill` int(11) DEFAULT 0,
  `goldbar_sold` int(11) DEFAULT 0,
  `adrenaline` int(11) DEFAULT 0,
  `coffee` int(11) DEFAULT 0,
  `redgull` int(11) DEFAULT 0,
  `boltcut` int(11) DEFAULT 0,
  `bloodbag` int(11) DEFAULT 0,
  `berries` int(11) DEFAULT 0,
  `kebab` int(11) DEFAULT 0,
  `cooked` int(11) DEFAULT 0,
  `fuelcans` int(11) DEFAULT 0,
  `hydrogen` int(11) DEFAULT 0,
  `phosph` int(11) DEFAULT 0,
  `ironore` int(11) DEFAULT 0,
  `diamond` int(11) DEFAULT 0,
  `donuts` int(11) DEFAULT 0,
  `crank_proc` int(11) DEFAULT 0,
  `crankp_proc` int(11) DEFAULT 0,
  `crankp_sold` int(11) DEFAULT 0,
  `ephedra` int(11) DEFAULT 0,
  `methcocktail_proc` int(11) DEFAULT 0,
  `meth_proc` int(11) DEFAULT 0,
  `meth_sold` int(11) DEFAULT 0,
  `heroinu` int(11) DEFAULT 0,
  `heroinp_proc` int(11) DEFAULT 0,
  `heroinp_sold` int(11) DEFAULT 0,
  `cannabis` int(11) DEFAULT 0,
  `marijuana_proc` int(11) DEFAULT 0,
  `marijuana_sold` int(11) DEFAULT 0,
  `marijuanam_proc` int(11) DEFAULT 0,
  `marijuanam_sold` int(11) DEFAULT 0,
  `meatcooked` int(11) DEFAULT 0,
  `manflesh` int(11) DEFAULT 0,
  `wreckexcav` int(11) DEFAULT 0,
  `moonshinehash_proc` int(11) DEFAULT 0,
  `moonshine_proc` int(11) DEFAULT 0,
  `moonshine_sold` int(11) DEFAULT 0,
  `moonshinep_proc` int(11) DEFAULT 0,
  `moonshinep_sold` int(11) DEFAULT 0,
  `scotch_0_sold` int(11) DEFAULT 0,
  `scotch_1_sold` int(11) DEFAULT 0,
  `scotch_2_sold` int(11) DEFAULT 0,
  `scotch_3_sold` int(11) DEFAULT 0,
  `shank` int(11) DEFAULT 0,
  `salt` int(11) DEFAULT 0,
  `salt_r_proc` int(11) DEFAULT 0,
  `salt_r_sold` int(11) DEFAULT 0,
  `rubber` int(11) DEFAULT 0,
  `rubber_sold` int(11) DEFAULT 0,
  `timber` int(11) DEFAULT 0,
  `fishcaught` int(11) DEFAULT 0,
  `fishsales` int(11) DEFAULT 0,
  `vehiclesbought` int(11) DEFAULT 0,
  `turtlescaught` int(11) DEFAULT 0,
  `ziptied` int(11) DEFAULT 0,
  `oilu` int(11) DEFAULT 0,
  `oilp_proc` int(11) DEFAULT 0,
  `oilp_sold` int(11) DEFAULT 0,
  `gasrob` int(11) DEFAULT 0,
  `casinoloss` int(11) DEFAULT 0,
  `casinogain` int(11) DEFAULT 0,
  `lottoloss` int(11) DEFAULT 0,
  `lottowin` int(11) DEFAULT 0,
  `moneypickup` int(11) DEFAULT 0,
  `wreckmoney` int(11) DEFAULT 0,
  `gasrobmoney` int(11) DEFAULT 0,
  `vehchop` int(11) DEFAULT 0,
  `vehclaim` int(11) DEFAULT 0,
  `fugitivesarr` int(11) DEFAULT 0,
  `ticketspaid` int(11) DEFAULT 0,
  `ticketspaidamount` int(11) DEFAULT 0,
  `ticketsgiven` int(11) DEFAULT 0,
  `ticketsgivenamount` int(11) DEFAULT 0,
  `treasure` int(11) DEFAULT 0,
  `dominationkills` int(11) DEFAULT 0,
  `dominationdeaths` int(11) DEFAULT 0,
  `dominationcaptures` int(11) DEFAULT 0,
  `dominationwon` int(11) DEFAULT 0,
  `normquests_completed` int(11) DEFAULT 0,
  `seasquests_completed` int(11) DEFAULT 0,
  `bluemeth_proc` int(11) DEFAULT 0,
  `bluemeth_sold` int(11) DEFAULT 0,
  `uraniump_proc` int(11) DEFAULT 0,
  `uraniump_sold` int(11) DEFAULT 0,
  `cokebrick_proc` int(11) DEFAULT 0,
  `cokebrick_sold` int(11) DEFAULT 0,
  `rpg_vehhits` int(11) DEFAULT 0,
  `civ_cops_downed` int(11) DEFAULT 0,
  `civ_cops_restrained` int(11) DEFAULT 0,
  `civ_cops_grenaded` int(11) DEFAULT 0,
  `civ_cops_swatkilled` int(11) DEFAULT 0,
  `civ_cops_headshots` int(11) DEFAULT 0,
  `warkill_headshots` int(11) DEFAULT 0,
  `civ_cops_vested` int(11) DEFAULT 0,
  `civ_cops_speedbombed` int(11) DEFAULT 0,
  `turfscaptured` int(11) DEFAULT 0,
  `cartelscaptured` int(11) DEFAULT 0,
  `drugrunnerplanes` int(11) DEFAULT 0,
  `drugrunnerboats` int(11) DEFAULT 0,
  `boltcutted` int(11) DEFAULT 0,
  `weaponscrafted` int(11) DEFAULT 0,
  `vehiclescrafted` int(11) DEFAULT 0,
  `moneyspentrebel` int(11) DEFAULT 0,
  `moneyspentbail` int(11) DEFAULT 0,
  `moneyspenthouses` int(11) DEFAULT 0,
  `fedsafeopened` int(11) DEFAULT 0,
  `killsbyarmedoffroad` int(11) DEFAULT 0,
  `killsbyarmedquil` int(11) DEFAULT 0,
  `killsbyarmedjeep` int(11) DEFAULT 0,
  `moneyearnedcop` int(11) DEFAULT 0,
  `moneyearnedmedic` int(11) DEFAULT 0,
  `distancewalked` int(11) DEFAULT 0,
  `distancedrove` int(11) DEFAULT 0,
  `graveyardwon` int(11) DEFAULT 0,
  `battleroyalewon` int(11) DEFAULT 0,
  `gungamewon` int(11) DEFAULT 0,
  `barley` int(11) DEFAULT 0,
  `corn` int(11) DEFAULT 0,
  `oyster_proc` int(11) DEFAULT 0,
  `oyster_sold` int(11) DEFAULT 0,
  `oysterfry_proc` int(11) DEFAULT 0,
  `oysterfry_sold` int(11) DEFAULT 0,
  `blackjackwon` int(11) DEFAULT 0,
  `blackjacklost` int(11) DEFAULT 0,
  `slotswon` int(11) DEFAULT 0,
  `slotslost` int(11) DEFAULT 0,
  `prisonsdone` int(11) DEFAULT 0,
  `convoysdone` int(11) DEFAULT 0,
  `convoymoneyearned` int(11) DEFAULT 0,
  `banksdone` int(11) DEFAULT 0,
  `bankmoneystolen` int(11) DEFAULT 0,
  `executedelectricchair` int(11) DEFAULT 0,
  `pardonedbygov` int(11) DEFAULT 0,
  `vehiclesconsumedkraken` int(11) DEFAULT 0,
  `ignitionbomb` int(11) DEFAULT 0,
  `lootcrateopened` int(11) DEFAULT 0,
  `giveawaymoneywon` int(11) DEFAULT 0,
  `loginbonusopened` int(11) DEFAULT 0,
  `housefirecompleted` int(11) DEFAULT 0,
  `remotecarexplosive` int(11) DEFAULT 0,
  `housetaxpaid` int(11) DEFAULT 0,
  `gangfortresscapped` int(11) DEFAULT 0,
  `srtdominationkills` int(11) DEFAULT 0,
  `srtdominationdeaths` int(11) DEFAULT 0,
  `srtdominationuncaps` int(11) DEFAULT 0,
  `platespressed` int(11) DEFAULT 0,
  `wreckexcavate` int(11) DEFAULT 0,
  `bankmoneyconv` int(11) DEFAULT 0,
  `silverpiece` int(11) DEFAULT 0,
  `doubloon` int(11) DEFAULT 0,
  `pearl` int(11) DEFAULT 0,
  `ruby` int(11) DEFAULT 0,
  `arrested_civ` int(11) DEFAULT 0,
  `remoteenginekillswitch` int(11) DEFAULT 0,
  `ironr_proc` int(11) DEFAULT 0,
  `ironr_sold` int(11) DEFAULT 0,
  `diamondc_proc` int(11) DEFAULT 0,
  `diamondc_sold` int(11) DEFAULT 0,
  `diamondf` int(11) DEFAULT 0,
  `diamondf_sold` int(11) DEFAULT 0,
  `timber_sold` int(11) DEFAULT 0,
  `mailbox_received` int(11) DEFAULT 0,
  `wiretransfer_received` int(11) DEFAULT 0,
  `cash_send` int(11) DEFAULT 0,
  `cash_received` int(11) DEFAULT 0,
  `wiretransfer_send` int(11) DEFAULT 0,
  `cash_dropped` int(11) DEFAULT 0,
  `arrested_cop` int(11) DEFAULT 0,
  `uranium` int(11) DEFAULT 0,
  `exchangemoneysold` int(11) DEFAULT 0,
  `compmoneyreceived` int(11) DEFAULT 0,
  `gbtransferreceived` int(11) DEFAULT 0,
  `executes` int(11) DEFAULT 0,
  `civ_kills` int(11) DEFAULT 0,
  `civ_deaths` int(11) DEFAULT 0,
  `civ_revives` int(11) DEFAULT 0,
  `war_rating` int(11) DEFAULT 0,
  `war_kills` int(11) DEFAULT 0,
  `war_deaths` int(11) DEFAULT 0,
  `war_points` int(11) DEFAULT 0,
  `cop_revives` int(11) DEFAULT 0,
  `cop_deaths` int(11) DEFAULT 0,
  `cop_lethals` int(11) DEFAULT 0,
  `apb_evades` int(11) DEFAULT 0,
  `medic_deaths` int(11) DEFAULT 0,
  `medic_revives` int(11) DEFAULT 0,
  `civ_playtime` int(11) DEFAULT 0,
  `cop_playtime` int(11) DEFAULT 0,
  `medic_playtime` int(11) DEFAULT 0,
  PRIMARY KEY (`playerid`),
  UNIQUE KEY `playerid_UNIQUE` (`playerid`),
  KEY `idx_playerid` (`playerid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: storage_lockers
CREATE TABLE `storage_lockers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `pid` varchar(50) NOT NULL,
  `virt_inv` text DEFAULT NULL,
  `phys_inv` text DEFAULT NULL,
  `virt_cap` int(11) DEFAULT 100,
  `phys_cap` int(11) DEFAULT 100,
  `last_updated` timestamp NULL DEFAULT current_timestamp(),
  `insert_time` timestamp NULL DEFAULT current_timestamp(),
  `side` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`id`,`pid`),
  KEY `idx_pid` (`pid`),
  KEY `idx_side` (`side`),
  KEY `idx_last_updated` (`last_updated`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: territories
CREATE TABLE `territories` (
  `id` int(11) NOT NULL,
  `server` int(11) DEFAULT NULL,
  `name` varchar(32) DEFAULT NULL,
  `gang_id` int(11) DEFAULT NULL,
  `gang_name` varchar(32) DEFAULT NULL,
  `progress` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_gang_id` (`gang_id`),
  KEY `idx_server` (`server`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: timetrials
CREATE TABLE `timetrials` (
  `scoreid` int(10) NOT NULL AUTO_INCREMENT,
  `timetrial_id` int(10) DEFAULT NULL,
  `name` varchar(32) DEFAULT NULL,
  `playerid` varchar(45) DEFAULT NULL,
  `time` float DEFAULT NULL,
  `vehicle` varchar(100) DEFAULT NULL,
  `last_updated` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`scoreid`),
  KEY `idx_timetrial_id` (`timetrial_id`),
  KEY `idx_playerid` (`playerid`),
  KEY `idx_last_updated` (`last_updated`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: timetrials_dp
CREATE TABLE `timetrials_dp` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `playerid` varchar(50) NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `start_location` int(11) DEFAULT NULL,
  `delivery_location` int(11) DEFAULT NULL,
  `mission_type` int(11) DEFAULT NULL,
  `total_time` int(11) DEFAULT NULL,
  `distance` int(11) DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: timetrials_drug
CREATE TABLE `timetrials_drug` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `playerid` varchar(50) NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `start_location` int(11) DEFAULT NULL,
  `collection_location` int(11) DEFAULT NULL,
  `delivery_location` int(11) DEFAULT NULL,
  `time_to_collection` int(11) DEFAULT NULL,
  `time_to_delivery` int(11) DEFAULT NULL,
  `total_time` int(11) DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: turfs
CREATE TABLE `turfs` (
  `id` int(11) NOT NULL,
  `server` int(11) DEFAULT NULL,
  `name` varchar(32) DEFAULT NULL,
  `gang_id` int(11) DEFAULT NULL,
  `gang_name` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_gang_id` (`gang_id`),
  KEY `idx_server` (`server`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Table: vehicles
CREATE TABLE `vehicles` (
  `id` int(12) NOT NULL AUTO_INCREMENT,
  `side` varchar(15) DEFAULT NULL,
  `classname` varchar(32) DEFAULT NULL,
  `type` varchar(12) DEFAULT NULL,
  `pid` varchar(32) DEFAULT NULL,
  `alive` tinyint(1) DEFAULT 1,
  `active` tinyint(1) DEFAULT 0,
  `plate` int(20) DEFAULT NULL,
  `color` int(20) DEFAULT NULL,
  `virt_inv` text DEFAULT NULL,
  `insured` tinyint(1) DEFAULT 0,
  `mods` varchar(30) DEFAULT '[0]',
  `purchased` timestamp NULL DEFAULT current_timestamp(),
  `updated` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `persistentServer` tinyint(1) DEFAULT 0,
  `persistentPickers` varchar(255) DEFAULT '[]',
  `persistentPos` varchar(50) DEFAULT '[0,0,0]',
  `persistentDir` int(5) DEFAULT 0,
  `saleprice` int(12) DEFAULT 0,
  `vehwear` varchar(50) DEFAULT '[0,0.5,1]',
  `phys_inv` text DEFAULT NULL,
  `cus_plate` varchar(45) DEFAULT '',
  `isListedExchange` tinyint(1) DEFAULT 0,
  `gangid` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `pid` (`pid`),
  KEY `side` (`side`),
  KEY `type` (`type`),
  KEY `idx_pid` (`pid`),
  KEY `idx_type` (`type`),
  KEY `idx_side` (`side`),
  KEY `idx_alive` (`alive`),
  KEY `idx_active` (`active`),
  KEY `idx_gangid` (`gangid`),
  KEY `idx_purchased` (`purchased`),
  KEY `idx_pid_alive_type` (`pid`,`alive`,`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ============================================================
-- STORED PROCEDURES (1) and FUNCTIONS (0) -- curated: only procedures actually CALLed from game code
-- ============================================================

DELIMITER $$

-- Procedure: insertLog
CREATE DEFINER=`gameserver`@`51.222.244.142` PROCEDURE `insertLog`(IN pid VARCHAR(25), IN pName VARCHAR(32), IN ident VARCHAR(25), IN msg TEXT, IN srvr TINYINT)
BEGIN
	INSERT INTO `gameplaylogs` (`playerid`, `name`, `identifier`, `action`, `srvr`) VALUES (pid, pName, ident, msg, srvr);
END$$

DELIMITER ;

-- ============================================================
-- DEFAULT / SEED DATA
-- ============================================================
-- The following tables are only ever SELECTed and UPDATEd by the game code
-- (life_server/Functions/Politics/fn_govSystemSRV.sqf, life_server/init.sqf,
-- life_server/Functions/Gangs/fn_initTerritories.sqf, fn_initTurfs.sqf) --
-- never INSERTed. A fresh database needs these rows to already exist or the
-- related feature silently no-ops (empty election results, no cartel/turf
-- flags).
--
-- Row shape/column coverage mirrors what a live server actually has
-- populated, but every gang name/ID and the elected-governor ID below is
-- FABRICATED for illustration -- none of it is copied from any real
-- player, gang, or Steam64 ID.
--
-- `server` values of 1 and 2 match the only two server IDs the game code
-- checks for (ASY_Server isEqualTo 1 / 2).

-- configs: one row per server. Server 1 shows an example elected
-- government; server 2 shows the "no government elected yet" starting
-- state.
INSERT INTO `configs` (`server`, `halloween`, `xmas`, `govUID`, `govName`, `govTax`, `govIsWeedLegal`, `govIsDeathPenActive`, `govElected`, `govLastMonth`, `govElectionID`) VALUES
	(1, 0, 0, '76561198000000001', 'Example Gang Alpha', 15, 1, 1, '2026-01-01 00:00:00', '2025-12-01 00:00:00', 'EXAMPLE0001');
INSERT INTO `configs` (`server`) VALUES (2);

-- dominationcfg: singleton row. `startdays`/`lastdom_winners` use the mod's
-- own array-escaping format (see life_server/Functions/MySQL/fn_mresArray.sqf:
-- str() of the array with " swapped for ` ), decoded back by fn_mresToArray.sqf.
-- `startdays` here is a generic weekly schedule (not identifying data);
-- `lastdom_topkills` is a fabricated example UID, not a real player's.
INSERT INTO `dominationcfg` (`startdays`, `map`, `domserver`, `enablesrt`, `lastdom_winners`, `lastdom_topkills`, `lastdomstarted`, `lastdomended`) VALUES
	('"[[`Tuesday`,14],[`Thursday`,15],[`Saturday`,12],[`Sunday`,12]]"', 'Altis', 1, 1, '"[]"', '76561198000000002', '2026-01-01 00:00:00', '2026-01-01 01:00:00');

-- territories: the 4 cartel names are read from
-- life_server/Functions/Gangs/fn_initTerritories.sqf's `_supportedTerritories`
-- array. Three are shown claimed by fabricated example gangs at different
-- capture progress; `wongs` is left unclaimed (NULL) to show that state too.
INSERT INTO `territories` (`id`, `server`, `name`, `gang_id`, `gang_name`, `progress`) VALUES
	(1, 1, 'arms', 90001, 'Example Gang Alpha', 25),
	(2, 1, 'drug', 90002, 'Example Gang Beta', 50),
	(3, 1, 'oil', 90003, 'Example Gang Gamma', 75),
	(4, 1, 'wongs', NULL, NULL, 0);

-- turfs: the 6 turf names (incl. the two gang-fortress event turfs) are read
-- from life_server/Functions/Gangs/fn_initTurfs.sqf. `zaros` is left
-- unclaimed (NULL); `fortress`/`boatfortress` use gang_id=-1/'Inactive',
-- the same "no gang holds this" marker the live game code writes itself
-- (see life_server/Functions/Gangs/fn_gangFortress.sqf).
INSERT INTO `turfs` (`id`, `server`, `name`, `gang_id`, `gang_name`) VALUES
	(1, 1, 'rodo', 90001, 'Example Gang Alpha'),
	(2, 1, 'syrta', 90002, 'Example Gang Beta'),
	(3, 1, 'panagia', 90003, 'Example Gang Gamma'),
	(4, 1, 'zaros', NULL, NULL),
	(5, 1, 'fortress', -1, 'Inactive'),
	(6, 1, 'boatfortress', -1, 'Inactive');

