// File: fn_updateRemoteStat

params [
	["_stat", 0, [0]],
	["_toAdd", 0, [0]],
	["_extraBloodMoney", false, [false]],
	["_arrayStats", [], [[]]],
	"_extra"
];

A_stats_dominationStats params [
	["_domKills", 0, [0]],
	["_domDeaths", 0, [0]],
	["_domCaps", 0, [0]],
	["_domWins", 0, [0]]
];

if (_arrayStats isNotEqualTo []) exitWith {
	{ _x call life_fnc_updateRemoteStat } forEach _arrayStats;
};

private _exit = false;

private _killStreakMsg = {
	params [
		["_killCount", 0, [0]],
		["_killstreakType", "war", [""]]
	];
	if !(_killCount in [3, 5, 10, 15, 20, 25, 30]) exitWith {""};
	private _titleText = switch (_killCount) do {
		case (3): {"Triple Threat"};
		case (5): {"Bloodthirsty"};
		case (10): {"Merciless"};
		case (15): {"Ruthless"};
		case (20): {"Relentless"};
		case (25): {"Brutal"};
		case (30): {"Nuclear"};
	};
	_titleText
};

switch (_stat) do {
	case 1: {
		A_stats_civKills = A_stats_civKills + 1;
		["civ_kills", 1] call life_fnc_statArrUpdate;
	};

	// From capping cartels / Turfs / other
	case 2: {
		// Send the delta actually applied, not the requested one - see case 5.
		private _before = A_stats_warRating;
		A_stats_warRating = ((A_stats_warRating + _toAdd) max 0);
		life_gang_exp = life_gang_exp + _toAdd;

		["war_rating", A_stats_warRating - _before] call life_fnc_statArrUpdate;
	};

	case 3: {
		A_stats_copLethals = A_stats_copLethals + 1;
		["cop_lethals", 1] call life_fnc_statArrUpdate;
	};

	case 4: {
		A_stats_warDeaths = A_stats_warDeaths + 1;
		["war_deaths", 1] call life_fnc_statArrUpdate;
	};

	// War rating for gang war kills/deaths - can be a negative number
	case 5: {
		if (playerSide isNotEqualTo civilian) exitWith {_exit = true;};

		private _before = A_stats_warRating;
		A_stats_warRating = ((A_stats_warRating + _toAdd) max 0);

		["war_rating", A_stats_warRating - _before] call life_fnc_statArrUpdate;
	};

	case 6: {
		A_stats_copArrests = A_stats_copArrests + 1;
		["arrested_cop", 1] call life_fnc_statArrUpdate;
	};

	case 7: {
		A_stats_civArrests = A_stats_civArrests + 1;
		["arrested_civ", 1] call life_fnc_statArrUpdate;
	};

	// War kills
	case 8: {
		[5, _toAdd] call life_fnc_updateRemoteStat;
		A_stats_warKills = A_stats_warKills + 1;
		["war_kills", 1] call life_fnc_statArrUpdate;

		private _killstreak = player getVariable ["ga_warKillstreak", 0];
		player setVariable ["ga_warKillstreak", _killstreak + 1, true];
		[(_killstreak + 1)] spawn _killStreakMsg;

		_extraBloodMoney = if (_extraBloodMoney) then {500} else {0};
		if ((SRV_dominationEvent select 0) && ((getPosATL player) inPolygon life_drugPenPoly)) then {_extraBloodMoney = 2500};

		life_bloodMoney = life_bloodMoney + (1500 + _extraBloodMoney);
		life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);

		[18] call life_fnc_ClupdatePartial;
		_toAdd = 1;
	};

	case 9: {
		A_stats_apbEvades = A_stats_apbEvades + 1;
		["apb_evades", 1] call life_fnc_statArrUpdate;
	};

	// Domination deaths
	case 10: {

		if (playerSide isEqualTo west) exitWith {
			["killedByPlayer"] spawn life_fnc_dominationSRT;
			_exit = true;
		};

		A_stats_dominationStats set [1, _domDeaths + 1];
		["dominationdeaths", 1] call life_fnc_statArrUpdate;

		life_dominationStatCache pushBack [getPlayerUID player, profileName, (life_gang_data param [1, "No Gang"]), (life_gang_data param [0, -1]), "death", 1];
	};

	// Domination kills
	case 11: {

		_extra params [
			["_bonusType", "", [""]],
			["_distance", 0, [0]],
			["_killedName", "", [""]],
			["_armorRip", false, [false]],
			["_killerUID", "", [""]],
			["_isHeadshot", false, [false]],
			["_wasSRT", false, [false]],
			["_objectParent", objNull, [objNull]],
			["_highPing", false, [false]],
			["_isHVT", false, [false]]
		];

		if (_armorRip && (_distance >= 250) && (currentWeaponMode player isEqualTo "FullAuto") && (isNull objectParent player)) then {
			life_dominationStatCache pushBack [getPlayerUID player, profileName, (life_gang_data param [1, "No Gang"]), (life_gang_data param [0, -1]), "fullauto_250m_rip", 1];
		};
		if (!_armorRip && (_distance >= 250) && (currentWeaponMode player isEqualTo "FullAuto") && (isNull objectParent player)) then {
			life_dominationStatCache pushBack [getPlayerUID player, profileName, (life_gang_data param [1, "No Gang"]), (life_gang_data param [0, -1]), "fullauto_250m", 1];
		};

		if (_isHeadshot) then {
			playSound "domHeadshot";
			if (playerSide isEqualTo west) then {
				life_dominationStatCache pushBack [getPlayerUID player, profileName, "SRT", (life_gang_data param [0, -1]), "headshot", 1];
			} else {
				life_dominationStatCache pushBack [getPlayerUID player, profileName, (life_gang_data param [1, "No Gang"]), (life_gang_data param [0, -1]), "headshot", 1];
			};
		} else {
			playSound "domKill";
		};

		if (_armorRip) then {
			if (playerSide isEqualTo west) then {
				life_dominationStatCache pushBack [getPlayerUID player, profileName, "SRT", (life_gang_data param [0, -1]), "armorrip", 1];
			} else {
				life_dominationStatCache pushBack [getPlayerUID player, profileName, (life_gang_data param [1, "No Gang"]), (life_gang_data param [0, -1]), "armorrip", 1];
			};
		};

		private _bonusType = toUpper _bonusType;
		private _isPayback = (_killerUID isEqualTo life_lastKiller);
		private _killType = selectRandom ["Newported", "Annihilated", "Terminated", "Fragged", "Destroyed", "Obliterated", "Disintegrated", "Banished"];
		private _killstreak = (player getVariable ["ga_domKillstreak", 0]) + 1;

		if (_isPayback) then {life_lastKiller = ""};

		player setVariable ["ga_domKillstreak", _killstreak, true];
		private _killstreakMsg = [_killstreak, "domination"] call _killStreakMsg;

		private _bloodMoneyEarned = 0;
		private _extraBloodMoneyModifier = if (_extraBloodMoney) then {2} else {1};

		private _bloodMoneyEarned =	(2000 * _extraBloodMoneyModifier);

		private _moneyFormat = switch (true) do {
			case (playerSide isEqualTo west && !_extraBloodMoney): {format ["+$%1", [1000] call life_fnc_numberText]};
			case (playerSide isEqualTo west && _extraBloodMoney): {format ["+$%1", [2000] call life_fnc_numberText]};
			case (playerSide isEqualTo civilian): {format ["+%1 BM", [_bloodMoneyEarned] call life_fnc_numberText]};
		};

		if (_killStreakMsg isNotEqualTo "") then {
			playSound "medalGranted";
			if (_killstreakMsg isEqualTo "Nuclear") then {
				// if !(37 in life_achievements) then {[37] call life_fnc_achievementGrant};
				[[format ["<t align='center' size='1.5' color='#e62e21'>Nuclear Threat</t><br/><br/>Red Alert, Red Alert, Repeat Red Alert!<br/><br/>%1 has been deemed a nuclear threat! They have reached over 30 %2 kills without dying!", profileName, "dom"], "event"], "life_fnc_handleMessage", allPlayers] spawn life_fnc_MP;
				[[player, "nuclearSiren", true], "life_fnc_playSound", -2] spawn life_fnc_MP;
			};
		};

		private _textTitle0 = format ["<t font='EtelkaNarrowMediumPro' size='1.4'>%1 %2</t>", toUpper _killType, toUpper _killedName];
		private _textTitle1 = if (_killstreak >= 3) then {format ["<br/><t font='EtelkaNarrowMediumPro' color='#FFA500' size='1.2'>%1X KILLSTREAK</t>", _killstreak]} else {""};
		private _textTitle2 = if (_killstreakMsg isNotEqualTo "") then {format ["<br/><t font='EtelkaNarrowMediumPro' color='#f44336' size='1.2'>%1 MEDAL</t>", toUpper _killstreakMsg]} else {""};
		private _textTitle3 = switch (true) do {
			case ((_bonusType isNotEqualTo "") && !(_bonusType in ["DISTANCE", "HEIGHT"])): {format ["<br/><t font='EtelkaNarrowMediumPro' color='#ffd966' size='1.2'>%1 BONUS</t>", _bonusType]};
			case ((_bonusType isNotEqualTo "") && (_bonusType in ["DISTANCE", "HEIGHT"])): {format ["<br/><t font='EtelkaNarrowMediumPro' color='#ffd966' size='1.2'>%1M %2 BONUS</t>", [round _distance] call life_fnc_numberText, _bonusType]};
			default {""};
		};
		private _textTitle4 = if (_armorRip) then {format ["<br/><t font='EtelkaNarrowMediumPro' color='#c90076' size='1.2'>ARMOR RIP</t>"]} else {""};
		private _textTitle5 = if (_isPayback) then {format ["<br/><t font='EtelkaNarrowMediumPro' color='#1a5bee' size='1.2'>PAYBACK</t>"]} else {""};
		private _textTitle6 = if (_isHeadshot) then {format ["<br/><t font='EtelkaNarrowMediumPro' color='#fb4022' size='1.2'>HEADSHOT</t>"]} else {""};
		private _textTitle7 = format ["<br/><t font='EtelkaNarrowMediumPro' color='#65f427' size='1.2'>%1</t>", _moneyFormat];

		[parseText format ["%1%2%3%4%5%6%7%8", _textTitle0, _textTitle1, _textTitle2, _textTitle3, _textTitle4, _textTitle5, _textTitle6, _textTitle7], [0.8, 0.5, 1, 1], nil, 5, 1.3, 0] spawn BIS_fnc_textTiles;

		if (playerSide isEqualTo west && player getVariable ["ga_SRTActive", false]) exitWith {
			["killedPlayer", [1]] spawn life_fnc_dominationSRT;
			_exit = true;
		};

		A_stats_dominationStats set [0, _domKills + 1];
		["dominationkills", 1] call life_fnc_statArrUpdate;

		life_bloodMoney = life_bloodMoney + _bloodMoneyEarned;
		life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);

		[18] call life_fnc_ClupdatePartial;

		life_dominationStatCache pushBack [getPlayerUID player, profileName, (life_gang_data param [1, "No Gang"]), (life_gang_data param [0, -1]), "kill", 1];
	};

	case 12: {
	    ["dominationcaptures", 1] call life_fnc_statArrUpdate;
		A_stats_dominationStats set [2, _domCaps + 1];
	};

  	case 13: {["dominationwon", 1] call life_fnc_statArrUpdate; A_stats_dominationStats set [3, _domWins + 1];};

	// Cop kill
	case 14: {
		["cop_kills", 1] call life_fnc_statArrUpdate;

		// Cop killed by armed vehicle = true
		if !(_extraBloodMoney) then {
			if (((getPosATL player) inPolygon life_drugPenPoly) || ((getPosATL player) inPolygon life_warzonePoly)) then {
				life_bloodMoney = life_bloodMoney + 1500;
				life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);

				[18] call life_fnc_ClupdatePartial;
				[format ["You were awarded $1,500 BM for your cop kill inside a restricted area"], "basic"] spawn life_fnc_handleMessage;
			};
		};
	};

	// Headshots || spawned for killer from fn_handleDamage
	case 15: {
		_extra params [
			["_killedName", "", [""]],
			["_isCopKill", false, [false]],
			["_isWarKill", false, [false]],
			["_isHeadshot", false, [false]]
		];

		if (_isCopKill) then {
			["civ_cops_headshots", 1] call life_fnc_statArrUpdate;
		} else {
			if (_isWarKill) then {
				["warkill_headshots", 1] call life_fnc_statArrUpdate;
			} else {
				["civkill_headshots", 1] call life_fnc_statArrUpdate;
			};
		};
	};

	// Standalone kill notification when enabled
	case 16: {
		_extra params [
			["_killedName", "", [""]],
			["_isHeadshot", false, [false]],
			["_isDown", false, [false]]
		];

		if (life_enableKillNotifications) then {
			playSound "domKill";

			if (!_isDown) then {
				private _killstreak = (player getVariable ["ga_killstreak", 0]) + 1;
				player setVariable ["ga_killstreak", _killstreak, true];

				private _killstreakMsg = [_killstreak] call _killStreakMsg;
				if (_killstreakMsg isNotEqualTo "" && _killstreakMsg isNotEqualTo "Nuclear") then {
					playSound "medalGranted";
				};
			};

			private _killType = "Killed";
			if ((random 500) <= 1) then { _killType = selectRandom ["Annihilated", "Terminated", "Fragged", "Destroyed", "Obliterated", "Disintegrated", "Banished"]; };
			if (_isDown) then {_killType = "Downed"};

			private _textTitle0 = format ["<t font='EtelkaNarrowMediumPro' size='1.4'>%1 %2</t>", toUpper _killType, toUpper _killedName];
			private _textTitle1 = if (_isHeadshot) then {format ["<br/><t font='EtelkaNarrowMediumPro' color='#fb4022' size='1.2'>HEADSHOT</t>"]} else {""};

			[parseText format ["%1%2", _textTitle0, _textTitle1], [0.8, 0.5, 1, 1], nil, 5, 1.3, 0] spawn BIS_fnc_textTiles;
		}
	};

	// Double BM Kills
	case 17: {
		[5, _toAdd] call life_fnc_updateRemoteStat;
		A_stats_warKills = A_stats_warKills + 1;
		["war_kills", 1] call life_fnc_statArrUpdate;

		private _killstreak = player getVariable ["ga_warKillstreak", 0];
		player setVariable ["ga_warKillstreak", _killstreak + 1, true];
		[(_killstreak + 1)] spawn _killStreakMsg;

		_extraBloodMoney = if (_extraBloodMoney) then {500} else {0};

		life_bloodMoney = life_bloodMoney + (3000 + _extraBloodMoney);
		life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);

		[18] call life_fnc_ClupdatePartial;
		_toAdd = 1;
	};
};

// Cases 2 and 5 now clamp as they apply, so this is a backstop for any future writer rather than the
// primary floor. Note war_points (below) is deliberately unclamped and may legitimately be negative.
if (A_stats_warRating < 0) then {A_stats_warRating = 0};

if (_exit) exitWith {};

// Things to display in chat/notifications
if (_stat in [2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13,17]) then {
	(switch (_stat) do {
		case 2: {["war rating", A_stats_warRating]};
		case 4: {["war deaths", A_stats_warDeaths]};
		case 5: {["war rating", A_stats_warRating]};
		case 6: {["police arrests", A_stats_copArrests]};
		case 7: {["bounty arrests", A_stats_civArrests]};
		case 8: {["war kills", A_stats_warKills]};
		case 9: {["APB evades", A_stats_apbEvades]};
		case 10: {["domination deaths", (A_stats_dominationStats select 1)]};
		case 11: {["domination kills", (A_stats_dominationStats select 0)]};
		case 12: {["domination captures", (A_stats_dominationStats select 2)]};
	  	case 13: {["domination won", (A_stats_dominationStats select 3)]};
		case 16: {["war kills", A_stats_warKills]};
		default {["Error", 0]};
	}) params ["_statName", "_statVar"];

	systemChat format ["Your statistic for %1 has changed by %2 to %3!", _statName, _toAdd, _statVar];

	if (_stat in [4, 8, 9, 10, 11, 13]) then {
		if (_toAdd < 0) then {
			["StatLoss", [format ["%1 decreased by %2", toUpper _statName, abs _toAdd]]] call BIS_fnc_showNotification;
		} else {
			if (_toAdd > 0) then {
				private _statText = switch (true) do {
					case (_stat isEqualTo 4): {"warDeath"};
					case (_stat isEqualTo 8): {"warKill"};
					case (_stat isEqualTo 11): {"domKill"};
					case (_stat isEqualTo 10): {"domDeath"};
					default {"StatGain"};
				};
				[_statText, [format ["%1 increased by %2", toUpper _statName, _toAdd]]] call BIS_fnc_showNotification;
			};
		};
	};
};

// Global war points
if (_stat in [2, 5]) then {
	A_stats_warPoints = A_stats_warPoints + _toAdd;
	["war_points", _toAdd] call life_fnc_statArrUpdate;
	player setVariable ["ga_season", A_stats_warRating, true];
};
