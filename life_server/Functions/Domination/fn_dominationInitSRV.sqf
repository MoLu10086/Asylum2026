// File: fn_dominationInitSRV.sqf
// Author: Mr. Slick
// Description: Starts domination event serverside

// Top killer
SRV_dominationLastTopKillsUID = ([format ["SELECT lastdom_topkills FROM dominationcfg"], 2] call RDB_fnc_asyncCall) param [0, "765"];
publicVariable "SRV_dominationLastTopKillsUID";

// Array of winnner UIDs
private _queryResult = (["SELECT lastdom_winners FROM dominationcfg", 2] call RDB_fnc_asyncCall) param [0, "[]"];
_queryResult = [_queryResult] call RDB_fnc_mresToArray;
if (_queryResult isEqualType "") then {_queryResult = parseSimpleArray _queryResult};
SRV_dominationLastWinnersUIDs = _queryResult;
publicVariable "SRV_dominationLastWinnersUIDs";

if (ASY_Server isNotEqualTo 2) exitWith {};

"JtzgjcqeFqQEckWJxfCB" serverCommand "#lock";

// private _dominationLocationID = ([format ["SELECT zoneid FROM dominationcfg"], 2] call RDB_fnc_asyncCall) param [0, 0];
//["startEvent", 1] spawn TON_fnc_dominationSRV;
/*
	// To export days to unlock, DAY, UTC TIME TO UNLOCK
	private _days = [["Tuesday", 14], ["Thursday", 14], ["Saturday", 12]];
	[format ["UPDATE dominationcfg SET startdays='%1'", [_days] call RDB_fnc_mresArray], 1] call RDB_fnc_asyncCall;
*/

// Find our day
private _queryResult = (["SELECT startdays FROM dominationcfg", 2] call RDB_fnc_asyncCall) select 0;
_queryResult = [_queryResult] call RDB_fnc_mresToArray;
if (_queryResult isEqualType "") then {_queryResult = parseSimpleArray _queryResult};

private _startDays = _queryResult apply {_x select 0};
private _startHour = (_queryResult param [_queryResult findIf {ASY_DayName isEqualTo (_x param [0, 0])}, []]) param [1, 0];

if !(ASY_DayName in _startDays) exitWith {};

private _pingedOneHourWarning = false;

while {true} do {
	(systemTimeUTC) params ["", "", "", "_hour", "_minute"];
	private _hour = _hour - (if (call TON_fnc_isDST) then {7} else {8}); // Convert UTC to PST/PDT, auto DST
	private _dominationLength = 10800; // 3 hours
	private _dominationLocationID = ([format ["SELECT zoneid FROM dominationcfg"], 2] call RDB_fnc_asyncCall) param [0, 0];

	//["startEvent", _dominationLocationID] spawn TON_fnc_dominationSRV;
	//if (true) exitWith {};

	// Discord ping 1 hour before domination starts
	if (!_pingedOneHourWarning && (_hour isEqualTo (_startHour - 1)) && (_minute isEqualTo 0)) then {
		_pingedOneHourWarning = true;
		["important_alert", ["1499966014085926915", format ["Server %1 - Domination Starting Soon!", ASY_Server], format ["Domination kicks off in 1 hour on Server %1! Finish up what you're doing, grab a drink, and get ready!", ASY_Server], "FF0000"]] call DiscordEmbedBuilder_fnc_buildCfg;
	};

	// Hard restart server at 5 mins before start hour
	if ((_hour isEqualTo (_startHour - 1)) && (_minute isEqualTo 55)) exitWith {
		serverCycleLength = (((0.01666 * 60) * 60) + 15) + (serverTime - serverStartTime);
		serverHardReboot = true;
		[1, format ["<t align='center'><t align='center' size='1.2' color='#ff0000'>Server Restart</t><br />The server restart time has been adjusted for Asylum's Domination Event and will reboot in <t color='#ff0000'>1 minute</t>! THIS WILL BE A HARD RESTART, so you will need to join the server again from the server selection screen. <t color='#ff0000'>Domination will start at 12 PM PST</t> You are on Asylum Server #%1.", ASY_Server]] remoteExecCall ["life_fnc_broadcast", -2];
		publicVariable "serverCycleLength";
	};

	// Check if we need to start domination at start hour
	if ((_hour isEqualTo _startHour) && !(call life_fnc_isDominationActive)) exitWith {
		["startEvent", _dominationLocationID] spawn TON_fnc_dominationSRV;

		// Log
		//[format ["CALL insertLog('%1','%2','%3','%4','%5')", 00000000, format ["ASY SERVER: %1", ASY_Server], "-DOMINATIONSERVER-", format ["Asylum Domination Server Unlocked - Day: %1, Map: %2, Zone ID: %3", ASY_DayName, ASY_worldName, SRV_dominationID], ASY_Server], 1] spawn RDB_fnc_asyncCall;
	};

	uiSleep 35; // Check every 35 seconds
};
