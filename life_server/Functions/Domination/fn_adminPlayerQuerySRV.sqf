// File: fn_domAdminQuery.sqf
// Author: Mr. Slick
// Description: In effort to detect 3rd party applications in domination

params [
	["_requestedAdminObj", objNull, [objNull]],
	["_requestedAdminUID", "", [""]],
	["_espSuspectObj", objNull, [objNull]],
	["_espSuspectUID", "", [""]]
];

if ([_requestedAdminObj, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if ([_requestedAdminObj] call TON_fnc_isAdmin) exitWith {};

(([format ["SELECT joined, stats FROM players WHERE playerid='%1'", _espSuspectUID], 2, true] call RDB_fnc_asyncCall) param [0, []]) params [
	["_firstJoined", [0, 0, 0, 0, 0, 0], [[]]],
	["_statsArray", "", [""]]
];

if !(call life_fnc_isDominationActive) exitWith {
	private _firstJoined = format ["%1/%2/%3 at %4:%5:%6", _firstJoined select 1, _firstJoined select 2, _firstJoined select 0, _firstJoined select 3, _firstJoined select 4, _firstJoined select 5];
	private _statsArray = [_statsArray] call RDB_fnc_mresToArray;
	if (_statsArray isEqualType "") then {_statsArray = parseSimpleArray _statsArray;};

	private _suspectCivTime = ((_statsArray param [11, 0]) / 60);
	private _suspectInfo = (getUserInfo (getPlayerID _espSuspectObj));
	private _suspectNetworkInfo = (_suspectInfo param [9, []]);
	private _suspectDomStatIDX = SRV_dominationStats findIf {(_x param [0, "Error UID"]) isEqualTo _espSuspectUID};

	["life_suspectInfo", [_suspectNetworkInfo, _firstJoined, _suspectCivTime]] remoteExec ["life_fnc_netSetVar", _requestedAdminObj];
};

private _longTermQuery = if (side _espSuspectObj isEqualTo west) then {format ["SELECT srtkills, srtdeaths, srtheadshots, srtuncaps, srtarmorrips, domsplayed, fullauto_250m_rip, fullauto_250m FROM dominationplayerstats WHERE playerid='%1'", _espSuspectUID]} else {format ["SELECT kills, deaths, headshots, captures, armorrips, domsplayed, fullauto_250m_rip, fullauto_250m FROM dominationplayerstats WHERE playerid='%1'", _espSuspectUID]};

(([_longTermQuery, 2, true] call RDB_fnc_asyncCall) param [0, []]) params [
	["_longTermKills", 1, [0]],
	["_longTermDeaths", 1, [0]],
	["_longTermsHeadshots", 0, [0]],
	["_longTermCaptures", 0, [0]],
	["_longTermRips", 0, [0]],
	["_domsPlayed", 0, [0]],
	["_longTermFullAuto250mRip", 0, [0]],
	["_longTermFullAuto250m", 0, [0]]
];

private _firstJoined = format ["%1/%2/%3 at %4:%5:%6", _firstJoined select 1, _firstJoined select 2, _firstJoined select 0, _firstJoined select 3, _firstJoined select 4, _firstJoined select 5];
private _statsArray = [_statsArray] call RDB_fnc_mresToArray;
if (_statsArray isEqualType "") then {_statsArray = parseSimpleArray _statsArray;};

private _suspectCivTime = ((_statsArray param [11, 0]) / 60);
private _suspectInfo = (getUserInfo (getPlayerID _espSuspectObj));
private _suspectNetworkInfo = (_suspectInfo param [9, []]);
private _suspectDomStatIDX = SRV_dominationStats findIf {(_x param [0, "Error UID"]) isEqualTo _espSuspectUID};

(SRV_dominationStats param [_suspectDomStatIDX, []]) params [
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

_xPlayerKills = selectMax [1, _xPlayerKills];
_xPlayerDeaths = selectMax [1, _xPlayerDeaths];
_xPlayerHeadshots = selectMax [1, _xPlayerHeadshots];
_longTermDeaths = selectMax [1, _longTermDeaths];
_longTermKills = selectMax [1, _longTermKills];
_longTermsHeadshots = selectMax [1, _longTermsHeadshots];

["life_suspectInfo", [_suspectNetworkInfo, _firstJoined, _suspectCivTime, _xPlayerKills, _xPlayerDeaths, _xPlayerCaptures, _xPlayerHeadshots, _xPlayerArmorRips, _xPlayerFullAuto250mRip, _xPlayerFullAuto250m, [_longTermKills, _longTermDeaths, _longTermsHeadshots, _longTermCaptures, _longTermRips, _domsPlayed, _longTermFullAuto250mRip, _longTermFullAuto250m]]] remoteExec ["life_fnc_netSetVar", _requestedAdminObj];
