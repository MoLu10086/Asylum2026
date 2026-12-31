// File: fn_getTotalStats.sqf
// Author: Mr. Slick

private _totalCivs = 0;
private _totalGangsArray = [];
private _totalGangs = 0;
private _totalCashSpent = 0;
private _totalCashPayedout = 0;
private _totalKills = 0;
private _totalDeaths = 0;
private _totalCaptures = 0;
private _totalUncaps = 0;
private _totalHeadshots = 0;
private _totalSRT = 0;
private _totalRips = 0;
private _avgKD = 0;
private _avgHeadshot = 0;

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

	private _isSRT = (_xPlayerGang isEqualTo "SRT");

	if (!(_isSRT) && !(_xPlayerGangID in _totalGangsArray)) then {
		_totalGangs = _totalGangs + 1;
		_totalGangsArray pushBack _xPlayerGangID;
	};

	if (_isSRT) then {
		_totalUncaps = _totalUncaps + _xPlayerCaptures;
		_totalSRT = _totalSRT + 1;
	} else {
		_totalCivs = _totalCivs + 1;
		_totalCaptures = _totalCaptures + _xPlayerCaptures;
	};

	_xPlayerKills = selectMax [_xPlayerKills, 1];
	_xPlayerDeaths = selectMax [_xPlayerDeaths, 1];

	_avgKD = _avgKD + (_xPlayerKills / _xPlayerDeaths);
	_avgHeadshot = _avgHeadshot + (_xPlayerHeadshots / _xPlayerKills);
	_totalKills = _totalKills + _xPlayerKills;
	_totalDeaths = _totalDeaths + _xPlayerDeaths;
	_totalRips = _totalRips + _xPlayerArmorRips;
	_totalHeadshots = _totalHeadshots + _xPlayerHeadshots;
	_totalCashPayedout = _totalCashPayedout + _xPlayerMoneyEarned;
	_totalCashSpent = _totalCashSpent + _xPlayerMoneySpent;
} forEach SRV_dominationStats;

[_totalCivs, _totalGangs, _totalCashSpent, _totalCashPayedout, _totalKills, _totalDeaths, _totalCaptures, _totalUncaps, _totalHeadshots, _totalSRT, _totalRips, (_avgKD / (_totalSRT + _totalCivs)), (_avgHeadshot / _totalKills)]
