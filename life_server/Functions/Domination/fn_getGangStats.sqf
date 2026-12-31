// File: fn_getGangStats.sqf
// Author: Mr. Slick

params [
	["_gangID", -1, [0]]
];

private _gangKills = 0;
private _gangDeaths = 0;
private _gangRips = 0;
private _gangHeadshots = 0;
private _gangHeadshotPercent = 0;
private _gangKD = 0;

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

	_gangKills = _gangKills + _xPlayerKills;
	_gangDeaths = _gangDeaths + _xPlayerDeaths;
	_gangHeadshots = _gangHeadshots + _xPlayerHeadshots;
	_gangRips = _gangRips + _xPlayerArmorRips;

} forEach (SRV_dominationStats select {(_x param [3, 0]) isEqualTo _gangID});

_gangDeaths = selectMax [1, _gangDeaths];
_gangKills = selectMax [1, _gangKills];
_gangKD = (_gangKills / _gangDeaths);
_gangHeadshotPercent = (_gangHeadshots / _gangKills);

[_gangKills, _gangDeaths, _gangRips, _gangHeadshots, _gangHeadshotPercent, _gangKD]
