// File: fn_handleFortresses.sqf
// Author: ObiWoki
// Description: Schedules the Gang Fortress and Gang Boat capture events, plus the domination event.
//
//   Gang Fortress and Gang Boat run on an 8 hour cycle, offset 4 hours from each other, measured against
//   the wall clock rather than serverTime, which restarts from zero on every reboot. A restart no longer
//   shifts the schedule or swallows an event in progress. See TON_fnc_utcMinutes.
//
//   Restart times are deliberately not consulted any more. The old code forced a hard reboot whenever an
//   event would not fit in the session; the events persist their own progress and resume instead.
//
//   Domination is untouched: same days, hours and Eastern basis. Firing it no longer kills this loop.

private _cycleMinutes = 480; // 8 hours between two runs of the same event
private _captureMinutes = 60; // how long a capture window stays open
private _minRunMinutes = 10; // don't bother opening a window with less than this left in it
private _warnLeadMinutes = 60; // how far ahead the Discord ping goes out

private _dominationRoleID = "1499966014085926915"; // Discord role: Domination Event
private _serverEventRoleID = "1499966014027464863"; // Discord role: Server Event (gang fort / gang boat fortress)

// [db name, anchor hour (local), label, event function, discord title, discord body (%1 = server number)]
private _events = [
	[
		"fortress", 2, "Gang Fortress", TON_fnc_gangFortress,
		"Gang Fortress Alert",
		"The Gang Fortress opens for capture in 1 hour on Server %1! Get your gang ready to fight for control."
	],
	[
		"boatfortress", 6, "Gang Boat", TON_fnc_gangBoatFortress,
		"Gang Boat Fortress Alert",
		"The Gang Boat Fortress opens for capture in 1 hour on Server %1! Get your gang out on the water and ready to fight."
	]
];

// [day, start hour (Eastern), discord title, discord body (%1 = server number)]
private _dominationSchedule = [
	["Tuesday", 18, "Domination Alert", "The Domination Event kicks off in 1 hour on Server %1! Get your gang ready to fight for the capture points."],
	["Thursday", 18, "Domination Alert", "The Domination Event kicks off in 1 hour on Server %1! Get your gang ready to fight for the capture points."],
	["Saturday", 15, "Domination Alert", "The Domination Event kicks off in 1 hour on Server %1! Get your gang ready to fight for the capture points."],
	["Sunday", 14, "Domination Alert", "The Domination Event kicks off in 1 hour on Server %1! Get your gang ready to fight for the capture points."]
];

private _dominationFired = _dominationSchedule apply {false};
private _dominationPinged = _dominationSchedule apply {false};

// US Central. TON_fnc_isDST implements the US rules, so this is CDT (UTC-5) in summer and CST (UTC-6) in
// winter, and every hour in _events is a local hour. The old scheduler's offsets were Eastern despite its comments.
private _fnc_localMinutes = {
	(call TON_fnc_utcMinutes) - ((if (call TON_fnc_isDST) then {5} else {6}) * 60)
};

// Domination keeps the Eastern basis the old scheduler used. The mod stops the arithmetic going negative in the small hours UTC.
private _fnc_easternHour = {
	(((systemTimeUTC select 3) + (if (call TON_fnc_isDST) then {-4} else {-5})) + 24) mod 24
};

private _fnc_slotOf = {
	params ["_localNow", "_anchorHour", "_cycle"];
	floor ((_localNow - (_anchorHour * 60)) / _cycle)
};

private _fnc_slotStart = {
	params ["_slot", "_anchorHour", "_cycle"];
	(_slot * _cycle) + (_anchorHour * 60)
};

// Reads whatever the event stashed before the last restart. The event_* columns come from a migration; if
// it has not been run the SELECT fails and we run without resume support rather than taking the event system down.
private _fnc_readEventState = {
	params ["_dbName"];

	private _row = [format ["SELECT event_slot, event_end, event_data FROM turfs WHERE server='%1' AND name='%2'", ASY_Server, _dbName], 2] call RDB_fnc_asyncCall;
	if (!(_row isEqualType []) || {count _row < 3}) exitWith {
		format ["-GANGFORTRESSSRV- -LOGGED(%1)- could not read event_* columns for '%2' - has the turfs migration been run?", ASY_Server, _dbName] call A3Log;
		[-1, 0, []]
	};

	private _slot = _row param [0, -1, [0]];
	private _end = _row param [1, 0, [0]];
	private _raw = _row param [2, "", [""]];

	// Anything that is not obviously an array (NULL, empty, junk) counts as no progress.
	private _data = [];
	if (_raw isEqualType "" && {(_raw select [0, 1]) isEqualTo "["}) then {
		_data = parseSimpleArray _raw;
		if !(_data isEqualType []) then {_data = []};
	};

	[_slot, _end, _data]
};

// Ownership, restored from the last completed capture.

([format ["SELECT gang_id, gang_name FROM turfs WHERE server='%1' AND name='fortress'", ASY_Server], 2] call RDB_fnc_asyncCall) params [
	["_fortGangID", -1, [0]],
	["_fortGangName", "Uncontrolled", [""]]
];

gang_fortress_flag setVariable ["ga_gang_fortress_data", [_fortGangID, _fortGangName, false], true];
"gang_fortress_marker" setMarkerText format ["Gang Fortress - %1", _fortGangName];

([format ["SELECT gang_id, gang_name FROM turfs WHERE server='%1' AND name='boatfortress'", ASY_Server], 2] call RDB_fnc_asyncCall) params [
	["_boatGangID", -1, [0]],
	["_boatGangName", "Uncontrolled", [""]]
];

life_gangBoatFortressObject setVariable ["ga_gang_fortress_data", [_boatGangID, _boatGangName, false], true];

["serverInit"] spawn TON_fnc_gangBoatFortress;

// The pre-event electric fence is off. It was driven by SRV_fortBoatLocked, which assumed the two sites are
// never locked at the same time - false once the events are only 4 hours apart. The triggers are also built
// once per client in life_fnc_zoneCreator and never rebuilt. Re-enabling it needs a rewrite, not a flag.
SRV_fortBoatLocked = [false, false];
publicVariable "SRV_fortBoatLocked";

// Recover anything that was interrupted, then fall into the schedule.

private _lastSlot = [];
private _lastWarnSlot = [];

{
	_x params ["_dbName", "_anchorHour", "_label", "_fnc"];

	private _now = call TON_fnc_utcMinutes;
	private _localNow = call _fnc_localMinutes;
	private _slot = [_localNow, _anchorHour, _cycleMinutes] call _fnc_slotOf;
	private _slotStart = [_slot, _anchorHour, _cycleMinutes] call _fnc_slotStart;
	private _nextStart = [_slot + 1, _anchorHour, _cycleMinutes] call _fnc_slotStart;

	// Don't re-fire the slot we are already sitting in, and don't re-send a warning that went
	// out before the restart.
	_lastSlot pushBack _slot;
	_lastWarnSlot pushBack (if ((_nextStart - _localNow) <= _warnLeadMinutes) then {_slot + 1} else {_slot});

	([_dbName] call _fnc_readEventState) params ["_savedSlot", "_savedEnd", "_savedData"];

	switch (true) do {
		// An event was running when the server went down. event_slot is cleared to -1 once an
		// event finishes, so anything >= 0 here is unfinished business.
		case (_savedSlot >= 0 && {_now < _savedEnd}): {
			format ["-GANGFORTRESSSRV- -LOGGED(%1)- resuming %2 slot %3, %4 minute(s) left", ASY_Server, _label, _savedSlot, _savedEnd - _now] call A3Log;
			["initCapture", [_savedSlot, _savedEnd, _savedData]] spawn _fnc;
		};

		// The window closed while we were down. Award it from the scores we managed to save
		// rather than letting the whole event evaporate.
		case (_savedSlot >= 0): {
			format ["-GANGFORTRESSSRV- -LOGGED(%1)- %2 slot %3 ended while the server was down, awarding from saved scores", ASY_Server, _label, _savedSlot] call A3Log;
			["finalize", [_savedSlot, _savedData]] spawn _fnc;
		};

		// Nothing saved, but we booted into the middle of a window that never got to start. Run
		// what is left of it -- the event still ends on schedule.
		case ((_localNow < (_slotStart + _captureMinutes)) && {(_slotStart + _captureMinutes - _localNow) >= _minRunMinutes}): {
			private _left = _slotStart + _captureMinutes - _localNow;
			format ["-GANGFORTRESSSRV- -LOGGED(%1)- starting %2 slot %3 late, %4 minute(s) of window left", ASY_Server, _label, _slot, _left] call A3Log;
			["initCapture", [_slot, _now + _left, []]] spawn _fnc;
		};
	};
} forEach _events;

// The schedule itself. This loop never exits.

while {true} do {

	private _now = call TON_fnc_utcMinutes;
	private _localNow = call _fnc_localMinutes;
	private _easternHour = call _fnc_easternHour;
	private _minute = systemTimeUTC select 4;

	{
		_x params ["_dbName", "_anchorHour", "_label", "_fnc", "_discordTitle", "_discordBody"];

		private _idx = _forEachIndex;
		private _slot = [_localNow, _anchorHour, _cycleMinutes] call _fnc_slotOf;
		private _nextStart = [_slot + 1, _anchorHour, _cycleMinutes] call _fnc_slotStart;

		// Discord ping, one hour out. Keyed on the slot it belongs to so a restart inside the
		// warning window cannot fire it twice.
		if ((_lastWarnSlot select _idx) < (_slot + 1) && {(_nextStart - _localNow) <= _warnLeadMinutes}) then {
			_lastWarnSlot set [_idx, _slot + 1];
			["important_alert", [_serverEventRoleID, _discordTitle, format [_discordBody, ASY_Server], "FF0000"]] call DiscordEmbedBuilder_fnc_buildCfg;
		};

		// A new slot has come around.
		if (_slot > (_lastSlot select _idx)) then {
			_lastSlot set [_idx, _slot];
			["initCapture", [_slot, _now + _captureMinutes, []]] spawn _fnc;
		};
	} forEach _events;

	// Domination, on its original day/hour schedule. ASY_DayName is read once at server init, so
	// it does not roll over midnight -- that is pre-existing behaviour and is left alone here.
	{
		_x params ["_day", "_startHour", "_discordTitle", "_discordBody"];

		private _idx = _forEachIndex;

		if (ASY_DayName isEqualTo _day) then {
			if (!(_dominationPinged select _idx) && {_easternHour isEqualTo (_startHour - 1)} && {_minute isEqualTo 0}) then {
				_dominationPinged set [_idx, true];
				["important_alert", [_dominationRoleID, _discordTitle, format [_discordBody, ASY_Server], "FF0000"]] call DiscordEmbedBuilder_fnc_buildCfg;
			};

			if (!(_dominationFired select _idx) && {_easternHour isEqualTo _startHour} && {_minute isEqualTo 0}) then {
				_dominationFired set [_idx, true];
				["initCapture"] spawn TON_fnc_SRVdominationEvent;
			};
		};
	} forEach _dominationSchedule;

	uiSleep 20;
};
