// File: fn_initRebelStats.sqf
// Author: Mr. Slick
// Desc: Fetches rebel stats, spawns once on server init & on domination end

params [
	["_statType", "", [""]],
	["_isDom", false, [false]]
];

SRV_rebelStats = [[], [], [], [], []]; //  gang top dom wins, gang top earned, top dom kills, top K/D, and bloodmoney
publicVariable "SRV_rebelStats";

private _gangTopWins = []; // Gang name, wins
private _gangTopMoneyWon = []; // Gang name, money won
private _playerTopDomKills = []; // Gang name, money won
private _playerTopKDs = []; // Gang name, money won
private _playerTopBloodmoney = [];

switch (_statType) do {
	case ("initStats"): {

		{
			private _queryString = _x;
			private _query = [_queryString, 2, true] call RDB_fnc_asyncCall;

			switch (_forEachIndex) do {

				// Top wins for gangs
				case (0): {
					{
						_x params ["_xGangName", "_xWon"];

						_gangTopWins pushBack [_xGangName, _xWon];
					} forEach _query;
				};

				// Money earned gangs
				case (1): {
					{
						_x params ["_xGangName", "_xWonMoney"];

						_gangTopMoneyWon pushBack [_xGangName, _xWonMoney];
					} forEach _query;
				};

				// Top domination kills and k/d
				case (2): {
					{
						_x params ["_xPlayerID", "_xDomKills", "_xDomDeaths", "_xPlayerName"];

						private _xDomDeaths = if (_xDomDeaths isEqualTo 0) then {1} else {_xDomDeaths};
						private _KDRatio = _xDomKills / _xDomDeaths;

						_playerTopKDs pushBack [_xPlayerName, (_KDRatio toFixed 1)];
						_playerTopDomKills pushBack [_xPlayerName, _xDomKills];
					} forEach _query;
				};

				// Top blood money
				case (3): {_playerTopBloodmoney = _query};
			};

			uiSleep 1.5;
		} forEach [
			"SELECT name, COUNT(won) as won_count FROM dominationgangstatsweekly WHERE (created > DATE_SUB(NOW(), INTERVAL 4 WEEK) AND won='won') GROUP BY name ORDER BY won_count DESC",
			"SELECT name, SUM(money_won) as total_money FROM dominationgangstatsweekly WHERE (created > DATE_SUB(NOW(), INTERVAL 4 WEEK)) GROUP BY name ORDER BY total_money DESC",
			"SELECT stats.playerid, stats.dominationkills, stats.dominationdeaths, players.name FROM stats INNER JOIN players ON stats.playerid=players.playerid ORDER BY dominationkills DESC LIMIT 35",
			"SELECT name, bloodmoney FROM players WHERE (last_updated > DATE_SUB(NOW(), INTERVAL 4 WEEK)) ORDER BY bloodmoney DESC LIMIT 35"
		];

		SRV_rebelStats = [_gangTopWins, _gangTopMoneyWon, _playerTopDomKills, _playerTopKDs, _playerTopBloodmoney];
		publicVariable "SRV_rebelStats";

		if (_isDom) then {
			// ["The domination stats have been updated! Type !stats in chat to see your new leaderboard status!", "basic"] remoteExec ["life_fnc_handleMessage", civilian];
		};
	};
};
