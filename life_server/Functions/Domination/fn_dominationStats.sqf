// File: fn_dominationStats.sqf
// Author: Mr. Slick

params [
	"_playerUID",
	["_playerName", "", [""]],
	["_playerGangName", "", [""]],
	["_playerGangID", -1, [0]],
	["_statType", "", [""]],
	["_statValue", -1, [0]]
];

// fn_updateRemoteStat.sqf
if (_playerUID isEqualType []) exitWith {
	{
		_x spawn TON_fnc_dominationStats;
	} forEach _playerUID;
};

if (_playerGangName isEqualTo "addToPaycheck") exitWith {
	[format ["CALL insertLog('%1','%2','%3','%4','%5')", _playerUID, _playerName, "-DOMINATIONPAY-", format ["played %1s Domination on %2 (Zone ID: %3) for 30 minutes", ASY_DayName, ASY_worldName, SRV_dominationID], ASY_Server], 1] spawn RDB_fnc_asyncCall;
	SRV_dominationUIDsForPaycheck pushBackUnique _playerUID;
};

if (_playerUID isEqualTo "dominationEnded") exitWith {
	publicVariable "SRV_dominationStats";

	{
		_x params [
			["_xPlayerUID", "", [""]],
			["_xPlayerName", "", [""]],
			["_xPlayerGang", "", [""]],
			["_xPlayerGangID", -1, [0]],
			["_xPlayerKills", 1, [0]],
			["_xPlayerDeaths", 1, [0]],
			["_xPlayerCaptures", 0, [0]],
			["_xPlayerHeadshots", 0, [0]],
			["_xPlayerArmorRips", 0, [0]],
			["_xPlayerMoneySpent", 0, [0]],
			["_xPlayerMoneyEarned", 0, [0]],
			["_xPlayerFullAuto250mRip", 0, [0]],
			["_xPlayerFullAuto250m", 0, [0]]
		];

		_xPlayerKills = selectMax [_xPlayerKills, 1];
		_xPlayerDeaths = selectMax [_xPlayerDeaths, 1];

		private _isSRT = (_xPlayerGang isEqualTo "SRT");
		private _xPlayerName = [_xPlayerName] call RDB_fnc_mresString;
		private _xPlayerGang = [_xPlayerGang] call RDB_fnc_mresString;
		private _queryResult = [format ["SELECT playerid FROM dominationplayerstats WHERE playerid='%1'", _xPlayerUID], 2, true] call RDB_fnc_asyncCall;

		IF (_isSRT) then {
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _xPlayerUID, _xPlayerName, "-DOMINATIONPLAYERSTATS-", format ["SRT - Kills: %1, Deaths: %2, KD: %3, Uncaps: %4, Headshots: %5, Headshot Percentage: %6%10, Rips: %7, FA 250m Rip: %8, FA 250m: %9, Money Spent: $%11, Money Earned: $%12", _xPlayerKills, _xPlayerDeaths, (_xPlayerKills / _xPlayerDeaths), _xPlayerCaptures, _xPlayerHeadshots, (_xPlayerHeadshots / _xPlayerKills), _xPlayerArmorRips, _xPlayerFullAuto250mRip, _xPlayerFullAuto250m, "%", [_xPlayerMoneySpent] call life_fnc_numberText, [_xPlayerMoneyEarned] call life_fnc_numberText], ASY_Server], 1] spawn RDB_fnc_asyncCall;
		} else {
			[format ["CALL insertLog('%1','%2','%3','%4','%5')", _xPlayerUID, _xPlayerName, "-DOMINATIONPLAYERSTATS-", format ["CIV - Kills: %1, Deaths: %2, KD: %3, Caps: %4, Headshots: %5, Headshot Percentage: %6%10, Rips: %7, FA 250m Rip: %8, FA 250m: %9, Money Spent: $%11, Money Earned: $%12", _xPlayerKills, _xPlayerDeaths, (_xPlayerKills / _xPlayerDeaths), _xPlayerCaptures, _xPlayerHeadshots, (_xPlayerHeadshots / _xPlayerKills), _xPlayerArmorRips, _xPlayerFullAuto250mRip, _xPlayerFullAuto250m, "%", [_xPlayerMoneySpent] call life_fnc_numberText, [_xPlayerMoneyEarned] call life_fnc_numberText], ASY_Server], 1] spawn RDB_fnc_asyncCall;
		};

		if (_queryResult isEqualTo []) then {
			[format ["INSERT INTO dominationplayerstats (playerid, name) VALUES('%1', '%2')", _xPlayerUID, _xPlayerName], 1] call RDB_fnc_asyncCall;
			uiSleep 2;
		};

		if (_isSRT) then {
			[format ["UPDATE dominationplayerstats SET name='%2', srtkills=srtkills+%3, srtdeaths=srtdeaths+%4, srtuncaps=srtuncaps+%5, srtheadshots=srtheadshots+%6, srtarmorrips=srtarmorrips+%7, lastmap='%8', lastzoneid=%9, moneyspent=moneyspent+%10, moneyearned=moneyearned+%11, fullauto_250m_rip=fullauto_250m_rip+%12, fullauto_250m=fullauto_250m+%13, lastdom=NOW(), domsplayed=domsplayed+1 WHERE playerid='%1'", _xPlayerUID, _xPlayerName, _xPlayerKills, _xPlayerDeaths, _xPlayerCaptures, _xPlayerHeadshots, _xPlayerArmorRips, ASY_worldName, SRV_dominationID, _xPlayerMoneySpent, _xPlayerMoneyEarned, _xPlayerFullAuto250mRip, _xPlayerFullAuto250m], 1] call RDB_fnc_asyncCall;
			[format ["INSERT INTO dominationplayerstatsweekly (playerid, srtkills, srtdeaths, srtuncaps, srtheadshots, srtarmorrips, zoneid, map, moneyspent, moneyearned) VALUES('%1', '%2', '%3', '%4', '%5', '%6', '%7', '%8', '%9', '%10')", _xPlayerUID, _xPlayerKills, _xPlayerDeaths, _xPlayerCaptures, _xPlayerHeadshots, _xPlayerArmorRips, ASY_worldName, SRV_dominationID, _xPlayerMoneySpent, _xPlayerMoneyEarned], 1] call RDB_fnc_asyncCall;
		} else {
			[format ["UPDATE dominationplayerstats SET name='%2', kills=kills+%3, deaths=deaths+%4, captures=captures+%5, headshots=headshots+%6, armorrips=armorrips+%7, lastmap='%8', lastzoneid=%9, moneyspent=moneyspent+%10, moneyearned=moneyearned+%11, lastdom=NOW(), domsplayed=domsplayed+1, fullauto_250m_rip=fullauto_250m_rip+%12, fullauto_250m=fullauto_250m+%13 WHERE playerid='%1'", _xPlayerUID, _xPlayerName, _xPlayerKills, _xPlayerDeaths, _xPlayerCaptures, _xPlayerHeadshots, _xPlayerArmorRips, ASY_worldName, SRV_dominationID, _xPlayerMoneySpent, _xPlayerMoneyEarned, _xPlayerFullAuto250mRip, _xPlayerFullAuto250m], 1] call RDB_fnc_asyncCall;
			[format ["INSERT INTO dominationplayerstatsweekly (playerid, kills, deaths, captures, headshots, armorrips, map, zoneid, moneyspent, moneyearned) VALUES('%1', '%2', '%3', '%4', '%5', '%6', '%7', '%8', '%9', '%10')", _xPlayerUID, _xPlayerKills, _xPlayerDeaths, _xPlayerCaptures, _xPlayerHeadshots, _xPlayerArmorRips, ASY_worldName, SRV_dominationID, _xPlayerMoneySpent, _xPlayerMoneyEarned], 1] call RDB_fnc_asyncCall;
		};

		uiSleep 0.5;
	} forEach SRV_dominationStats;

	// Find most kills
	private _mostKills = ["763", 0]; // UID, Kills
	{
		_x params [
			["_xPlayerUID", "", [""]],
			["_xPlayerName", "", [""]],
			["_xPlayerGang", "", [""]],
			["_xPlayerGangID", -1, [0]],
			["_xPlayerKills", 0, [0]]
		];

		if (_xPlayerKills > (_mostKills param [1, 0])) then {
			_mostKills = +[_xPlayerUID, _xPlayerKills];
		};
	} forEach SRV_dominationStats;

	[format ["UPDATE dominationcfg SET lastdom_topkills='%1'", (_mostKills param [0, "Error UID"])], 1] call RDB_fnc_asyncCall;

	SRV_dominationStatsCompleted = true;
};

if (_playerUID isEqualTo "" || _playerName isEqualTo "" || _playerGangName isEqualTo "" || _statType isEqualTo -1 || _statValue isEqualTo -1) exitWith {};

private _playerGangID = if (_playerGangName isEqualTo "SRT") then {-2} else {_playerGangID};

private _findStatIDX = SRV_dominationStats findIf {(_x param [0, "Error UID"]) isEqualTo _playerUID};
private _arrayFormat = +[_playerUID, _playerName, _playerGangName, _playerGangID, 0, 0, 0, 0, 0, 0, 0, 0, 0]; // Player UID, Player Name, Player Gang Name, Player Gang ID, Player Kills, Player Deaths, Player Captures, Player Headshots, Armor rips, Money Spent
private _statIDX = switch (_statType) do {
	case ("kill"): {4};
	case ("death"): {5};
	case ("capture"): {6};
	case ("headshot"): {7};
	case ("armorrip"): {8};
	case ("moneyspent"): {9};
	case ("moneyearned"): {10};
	case ("fullauto_250m_rip"): {11};
	case ("fullauto_250m"): {12};
	default {-1};
};

if (_statIDX isEqualTo -1) exitWith {};

if (_findStatIDX isEqualTo -1) then {
	_arrayFormat set [_statIDX, _statValue];
	SRV_dominationStats pushBack _arrayFormat;
} else {
	private _foundArray = (SRV_dominationStats select _findStatIDX);
	private _statsGangID = _foundArray select 3;

	if ((_playerGangID isNotEqualTo -1) && (_statsGangID isNotEqualTo _playerGangID)) then {
		_foundArray set [3, _playerGangID];
	};

	_foundArray set [_statIDX, _statValue + (_foundArray select _statIDX)];
	SRV_dominationStats set [_findStatIDX, _foundArray];
};

/*
[[getPlayerUID player, profileName, (life_gang_data param [1, "Gang Name"]), (life_gang_data param [0, -1]), "kill", 1], "TON_fnc_dominationStats", 2] spawn life_fnc_MP;
[[getPlayerUID player, profileName, (life_gang_data param [1, "Gang Name"]), (life_gang_data param [0, -1]), "death", 1], "TON_fnc_dominationStats", 2] spawn life_fnc_MP;
[[getPlayerUID player, profileName, (life_gang_data param [1, "Gang Name"]), (life_gang_data param [0, -1]), "capture", 1], "TON_fnc_dominationStats", 2] spawn life_fnc_MP;
*/
