// File: fn_timeTrialAirSRV.sqf
// Author:
// Description: Server-sided script to store air time trial data into the DB

params [
	["_playerObj", objNull, [objNull]],
	["_timetrialID",-1,[0]],
	["_aircraftCFG","",[""]],
	["_timer",-1,[0]],
	["_courseType","",[""]]];

if (_playerObj == objNull) exitWith {};
if (_timetrialID == -1) exitWith {};
if (_aircraftCFG == "") exitWith {};
if (_timer == -1) exitWith {};
if (_courseType == "") exitWith {};

private _query = format ["SELECT time FROM timetrials_air WHERE playerid='%1' AND timetrial_id='%2'", getPlayerUID _playerObj, _timetrialID];
private _timeRetrieved = ([_query, 2, true] call RDB_fnc_asyncCall) param [0, []];

private _timerFormattedNew = [_timer, "MM:SS.MS"] call BIS_fnc_secondsToString;

if (_timeRetrieved param[0, []] isEqualTo []) then {
	private _insertQuery = format ["INSERT INTO timetrials_air (timetrial_id, name, playerid, time, aircraft, course_type) VALUES('%1','%2','%3','%4','%5','%6')", _timetrialID, name _playerObj, getPlayerUID _playerObj, _timer, _aircraftCFG, _courseType];
	[_insertQuery, 1] call RDB_fnc_asyncCall;
	[[format ["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/> You have finished the air time trial with a time of %1<br/><br/>This is the first time you completed this time trial, attempt it a second time to improve on your previous time!", _timerFormattedNew], "airtimetrialevent"], "life_fnc_handleMessage", _playerObj] spawn life_fnc_MP;
} else {
	private _timerFormattedOld = [_timeRetrieved param[0], "MM:SS.MS"] call BIS_fnc_secondsToString;
	if (_timeRetrieved param[0] > _timer) then {
		_query = format ["UPDATE timetrials_air SET time='%1', name='%2'  WHERE playerid='%3' AND timetrial_id='%4'", _timer, name _playerObj, getPlayerUID _playerObj, _timetrialID];
		[_query, 1] call RDB_fnc_asyncCall;
		[[format ["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/> You have finished the air time trial with a time of %1<br/><br/>With this time you beat your previous time of %2", _timerFormattedNew, _timerFormattedOld], "airtimetrialevent"], "life_fnc_handleMessage", _playerObj] spawn life_fnc_MP;
	} else {
		[[format ["<t color='#FF0000' size='1.5' align='center'>Air Time Trials</t><br/><br/> You have finished the air time trial with a time of %1<br/><br/>With this time you did not beat your previous time of %2", _timerFormattedNew, _timerFormattedOld], "airtimetrialevent"], "life_fnc_handleMessage", _playerObj] spawn life_fnc_MP;
	};
};
