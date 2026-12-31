// File: fn_challengeWar.sqf
// Author: Paratus
// Description: Challenge another gang to war

disableSerialization;

if (life_gang_data isEqualTo []) exitWith {["You are not currently a member of a gang. You must create one or receive an invitation.", "basic"] spawn life_fnc_handleMessage; closeDialog 0};
if ((life_gang_data select 2) > 3) exitWith {["You are not of sufficient rank within your gang.", "basic"] spawn life_fnc_handleMessage; closeDialog 0};
if (time < life_gang_war_timeout) exitWith {["Wait a bit before sending a war request again.", "basic"] spawn life_fnc_handleMessage;};

if (isNull (findDisplay 9580)) exitWith {systemChat "INVALID GANG UI"};
if (lbCurSel 9581 isEqualTo -1) exitWith {["You need to select a gang to challenge", "basic"] spawn life_fnc_handleMessage};

private _enemyGangID = parseNumber (lbData [9581, lbCurSel 9581]);

private _findGang = life_gang_war_list getOrDefault [_enemyGangID, -1];
if (_findGang != -1 && {(time - _findGang) < 300}) exitWith {["You recently sended a war request to that gang already.", "basic"] spawn life_fnc_handleMessage;};

life_gang_war_list set [_enemyGangID, time];

private _toSend = allPlayers select {(_x getVariable ["gang_data", [-1]] select 0) isEqualTo _enemyGangID};
[[player, life_gang_data select 0, life_gang_data select 1], "life_fnc_warChallenged", _toSend] spawn life_fnc_MP;

life_gang_war_timeout = time + 30;

["A war challenge has been sent to all online members of the gang!", "basic"] spawn life_fnc_handleMessage;
