if !(params [
	["_queryType", "", [""]],
	["_playerId", "", [""]]
]) exitWith {""};

private _query = switch (_queryType) do {
	case "civ": {
		format ["SELECT
			`playerid`,
			`cash`,
			`bankacc`,
			`adminlevel`,
			`eventcoordinatorlevel`,
			`donatorlvl`,
			`civ_gear`,
			`civ_licenses`,
			`civ_exp`,
			`civ_talents`,
			`title`,
			`achieve`,
			`lootrewards`,
			`keys`,
			`stats`,
			`arrested`,
			`wanted`,
			`coords`,
			TIME_TO_SEC(TIMEDIFF(NOW(), `last_updated`)) diff,
			`infamy`,
			`infamy_talents`,
			`honor`,
			`honor_talents`,
			`bloodmoney`,
			`subscriber`,
			`civ_title`,
			`completed_quests`,
			`progress_quests`,
			`gov_data`,
			`new_player`,
			`money_prestige`,
			`casino_banned`,
			`money_sink_tier`
		FROM `players`
		WHERE `playerid` = '%1';", _playerId];
	};

	case "undercover": {
		format ["SELECT
			`playerid`,
			`cash`,
			`bankacc`,
			`adminlevel`,
			`eventcoordinatorlevel`,
			`donatorlvl`,
			`undercover_gear`,
			`cop_licenses`,
			`cop_exp`,
			`cop_talents`,
			`title`,
			`achieve`,
			`lootrewards`,
			`keys`,
			`stats`,
			`coplevel`,
			`prestige`,
			`prestige_talents`,
			TIME_TO_SEC(TIMEDIFF(NOW(), `last_updated`)) diff,
			`subscriber`,
			`swat`,
			`cop_title`,
			`completed_quests`,
			`progress_quests`,
			`cop_retired_level`,
			`money_prestige`,
			`money_sink_tier`
		FROM `players`
		WHERE `playerid` = '%1';", _playerId];
	};

	case "cop": {
		format ["SELECT
			`playerid`,
			`cash`,
			`bankacc`,
			`adminlevel`,
			`eventcoordinatorlevel`,
			`donatorlvl`,
			`cop_gear`,
			`cop_licenses`,
			`cop_exp`,
			`cop_talents`,
			`title`,
			`achieve`,
			`lootrewards`,
			`keys`,
			`stats`,
			`coplevel`,
			`prestige`,
			`prestige_talents`,
			TIME_TO_SEC(TIMEDIFF(NOW(), `last_updated`)) diff,
			`subscriber`,
			`swat`,
			`cop_title`,
			`completed_quests`,
			`progress_quests`,
			`cop_retired_level`,
			`money_prestige`,
			`money_sink_tier`
		FROM `players`
		WHERE `playerid` = '%1';", _playerId];
	};

	case "medic": {
		format ["SELECT
			`playerid`,
			`cash`,
			`bankacc`,
			`adminlevel`,
			`eventcoordinatorlevel`,
			`donatorlvl`,
			`med_gear`,
			`med_licenses`,
			`med_exp`,
			`med_talents`,
			`title`,
			`achieve`,
			`lootrewards`,
			`keys`,
			`stats`,
			`mediclevel`,
			TIME_TO_SEC(TIMEDIFF(NOW(), `last_updated`)) diff,
			`subscriber`,
			`med_title`,
			`completed_quests`,
			`progress_quests`,
			`firefighter`,
			`money_prestige`,
			`blacklist`,
			`money_sink_tier`
		FROM `players`
		WHERE `playerid` = '%1';", _playerId];
	};
};

_query
