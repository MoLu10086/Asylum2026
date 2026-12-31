// File: fn_gangFortress.sqf
// Author: ObiWoki
// Description: Gang Fortress server side, works much like a turf or dom point. Scheduled by TON_fnc_handleFortresses on an 8 hour cycle; the capture window is measured in wall clock minutes (TON_fnc_utcMinutes) so it survives a restart, and scores are written to turfs every tick.
//
// Cases:
//   initCapture [_slot, _endUtc, _scores] - open (or reopen) the window until _endUtc.
//                                           _scores is [[gangID, points], ...] when resuming.
//   finalize    [_slot, _scores]          - the window closed while we were down; just award it.

params [
	["_caseType", "", [""]],
	["_extra", [], [[]]]
];

private _captureRange = 80; // how close you have to be to the flag to earn a point
private _maxPlayers = 8; // a gang fielding more than this within 1500m scores nothing and bleeds
private _tickSeconds = 30;

// Packed as [[gangID, points], ...] -- numbers only, so parseSimpleArray reads it back cleanly after a restart; gang names are resolved from the gangs table instead of stored.
private _fnc_saveProgress = {
	params ["_slot", "_end", "_scores"];
	private _packed = _scores apply {[_x select 0, _x select 2]};
	[format ["UPDATE turfs SET event_slot='%1', event_end='%2', event_data='%3' WHERE server='%4' AND name='fortress'", _slot, _end, str _packed, ASY_Server], 1] call RDB_fnc_asyncCall;
};

private _fnc_clearProgress = {
	[format ["UPDATE turfs SET event_slot='-1', event_end='0', event_data='' WHERE server='%1' AND name='fortress'", ASY_Server], 1] call RDB_fnc_asyncCall;
};

private _fnc_gangName = {
	params ["_gangID"];
	if (_gangID <= 0) exitWith {""};
	private _row = [format ["SELECT name FROM gangs WHERE id='%1'", _gangID], 2] call RDB_fnc_asyncCall;
	if !(_row isEqualType []) exitWith {""};
	_row param [0, "", [""]]
};

// Turns stored [[gangID, points], ...] back into the [[gangID, name, points], ...] shape the HUD reads, resolving names from the database since those gangs may have nobody online yet.
private _fnc_unpackScores = {
	params ["_packed"];
	private _out = [];
	{
		if (_x isEqualType [] && {count _x >= 2}) then {
			private _gangID = _x param [0, -1, [0]];
			private _points = _x param [1, 0, [0]];
			if (_gangID > 0) then {_out pushBack [_gangID, [_gangID] call _fnc_gangName, _points]};
		};
	} forEach _packed;
	_out
};

// Award the fortress from a finished score table, shared by the normal end of the window and the after-the-fact path; _heldBy is passed in as it stood before the window opened since initCapture blanks the flag to Unknown for the duration.
private _fnc_award = {
	params ["_scores", ["_heldBy", [], [[]]]];

	private _winningGang = [-1, "", 0];
	{
		if ((_x select 2) > (_winningGang select 2)) then {_winningGang = _x};
	} forEach _scores;

	_winningGang params ["_gangID", "_gangName", "_pointsTotal"];

	if (_heldBy isEqualTo []) then {
		_heldBy = (gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) select [0, 2];
	};

	_heldBy params [
		["_heldByID", -1, [0]],
		["_heldByName", "Uncontrolled", [""]]
	];

	// Nobody scored -- leave the current holder alone rather than writing -1/"Unknown" into turfs and announcing that Unknown conquered the fortress.
	if (_gangID <= 0 || {_pointsTotal <= 0}) exitWith {
		gang_fortress_flag setVariable ["ga_gang_fortress_data", [_heldByID, _heldByName, false], true];
		"gang_fortress_marker" setMarkerText format ["Gang Fortress - %1", _heldByName];
		format ["-GANGFORTRESSSRV- -LOGGED(%1)- Gang Fortress window closed with no scoring gang. Still held by (%2)(%3)", ASY_Server, _heldByID, _heldByName] call A3Log;
	};

	if (_gangName isEqualTo "") then {_gangName = [_gangID] call _fnc_gangName};
	if (_gangName isEqualTo "") then {_gangName = "Unknown"};

	private _winningGangMembers = [_gangID] call life_fnc_getOnlineMembers;
	private _nearbyParticipants = _winningGangMembers + (allPlayers select {_x distance2D gang_fortress_flag <= 800 && alive _x && side _x isEqualTo civilian});
	_nearbyParticipants = _nearbyParticipants arrayIntersect _nearbyParticipants;

	[format ["%1 has conquered the Gang Fortress of Altis! With a total amount of points of %2", _gangName, _pointsTotal], "gang_fortress_long"] remoteExec ["life_fnc_handleMessage", civilian];
	[4, format ["%1 has conquered the Gang Fortress of Altis", _gangName]] remoteExec ["life_fnc_broadcast", civilian];

	[objNull, "fortressEnding", true] remoteExec ["life_fnc_playSound", _nearbyParticipants];
	[getPosATL gang_fortress_flag, 30, {true}, format ["%1 Has Conquered The Gang Fortress Of Altis", _gangName], 50, 100, (random 360), 0] remoteExec ["life_fnc_uavCinematic", _nearbyParticipants];

	"gang_fortress_marker" setMarkerText format ["Gang Fortress - %1", _gangName];
	gang_fortress_flag setVariable ["ga_gang_fortress_data", [_gangID, _gangName, false], true];

	[format ["UPDATE turfs SET gang_id='%1', gang_name='%2' WHERE server='%3' AND name='fortress'", _gangID, [_gangName] call RDB_fnc_mresString, ASY_Server], 1] call RDB_fnc_asyncCall;

	format ["-GANGFORTRESSSRV- -LOGGED(%1)- Gang Fortress Capture Event Ended. Winners: (%2)(%3)", ASY_Server, _gangID, _gangName] call A3Log;

	uiSleep 15;
	[format ["Your gang has captured the coveted Gang Fortress of Altis!<br/><br/>Your rewards include: <br/>10%1 increased chance of lockpicking any vehicle.<br/>15%1 off on all purchasable items at the Gang Fortress.", "%"], "gang_fortress_long"] remoteExec ["life_fnc_handleMessage", _winningGangMembers];

	[2, 75] remoteExec ["life_fnc_updateRemoteStat", _winningGangMembers];
	[400, true] remoteExec ["life_fnc_addInfamy", _winningGangMembers];
};

switch (_caseType) do {

	// The window closed while the server was down. Award it from whatever we managed to save.
	case ("finalize"): {
		_extra params [
			["_slot", -1, [0]],
			["_packed", [], [[]]]
		];

		call _fnc_clearProgress;
		[[_packed] call _fnc_unpackScores] call _fnc_award;
	};

	case ("initCapture"): {
		_extra params [
			["_slot", -1, [0]],
			["_endUtc", 0, [0]],
			["_packed", [], [[]]]
		];

		if (_endUtc <= (call TON_fnc_utcMinutes)) exitWith {};

		format ["-GANGFORTRESSSRV- -LOGGED(%1)- Gang Fortress Capture Event Started (slot %2)", ASY_Server, _slot] call A3Log;

		// Remember who holds it before the flag is blanked for the fight, so an uncontested window can hand it back to them instead of to nobody.
		private _heldBy = (gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) select [0, 2];

		// Reset per event -- initialising this only in life_server\init.sqf was survivable when the event ran once per session, and is not now.
		SRV_gangFortressData = [_packed] call _fnc_unpackScores;
		publicVariable "SRV_gangFortressData";

		["gangfortress"] call TON_fnc_setupSafeRebels;

		uiSleep 1;

		gang_fortress_flag setVariable ["ga_gang_fortress_data", [-1, "Unknown", true], true];
		"gang_fortress_marker" setMarkerText format ["Gang Fortress - %1 (Contested)", "Uncontrolled"];

		["initMessages"] remoteExec ["life_fnc_initGangFortClient", civilian];

		// One nudge per player per event -- a locked out gang scoring nothing with no explanation reads as a bug.
		private _warned = [];

		while {(call TON_fnc_utcMinutes) < _endUtc} do {

			// A gang that already holds the Gang Boat cannot score here; read fresh each tick so an ownership change part way through is picked up.
			private _blockedGangID = (life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) param [0, -1, [0]];

			private _peopleInGangFortRange = allPlayers select {
				side _x == civilian
				&& {(_x distance2D (getMarkerPos "gang_fortress_marker")) <= 1500}
				&& {((_x getVariable ["gang_data", [-1]]) select 0) != -1}
				&& {!(_x getVariable ["ga_restrained", false])}
			};

			// Split the locked out gang off before scoring so they can't contribute points or drag anyone else's headcount around.
			private _blocked = _peopleInGangFortRange select {((_x getVariable ["gang_data", [-1]]) select 0) isEqualTo _blockedGangID && {_blockedGangID > 0}};
			_peopleInGangFortRange = _peopleInGangFortRange - _blocked;

			{
				private _uid = getPlayerUID _x;
				if !(_uid in _warned) then {
					_warned pushBack _uid;
					["Your gang holds the Gang Boat, so you cannot capture the Gang Fortress.", "gang_fortress_long"] remoteExec ["life_fnc_handleMessage", _x];
				};
			} forEach (_blocked select {(_x distance2D (getMarkerPos "gang_fortress_marker")) <= _captureRange});

			private _gangData = [];

			{
				private _playerGangID = ((_x getVariable ["gang_data", [-1]]) select 0);
				private _playerGangName = ((_x getVariable ["gang_data", [-1]]) select 1);

				// On foot and inside the ring counts toward capture; anything else toward the headcount that can disqualify the gang.
				private _scoring = ((_x distance2D (getMarkerPos "gang_fortress_marker")) <= _captureRange) && {isNull objectParent _x};
				private _capture = if (_scoring) then {1} else {0};
				private _disqualify = 1 - _capture;

				private _index = _gangData findIf {_playerGangID isEqualTo (_x select 0)};

				if (_index isEqualTo -1) then {
					_gangData pushBack [_playerGangID, _playerGangName, [_capture, _disqualify]];
				} else {
					(_gangData select _index) params ["", "", "_stats"];
					_stats params ["_inCaptureRangeStats", "_inDisqualifyRangeStats"];
					_gangData set [_index, [_playerGangID, _playerGangName, [_inCaptureRangeStats + _capture, _inDisqualifyRangeStats + _disqualify]]];
				};

			} forEach _peopleInGangFortRange;

			// Disqualify zone around donor_town
			private _gangFortDisqualifyZone = allPlayers select {
				side _x == civilian
				&& {(_x distance2D (getMarkerPos "donor_town")) <= 300}
				&& {((_x getVariable ["gang_data", [-1]]) select 0) != -1}
				&& {!(_x getVariable ["ga_restrained", false])}
			};

			{
				private _playerGangID = ((_x getVariable ["gang_data", [-1]]) select 0);
				private _index = _gangData findIf {_playerGangID isEqualTo (_x select 0)};

				if (_index != -1) then {
					(_gangData select _index) params ["_id", "_name", "_stats"];
					_stats params ["_inCaptureRangeStats", "_inDisqualifyRangeStats"];
					_gangData set [_index, [_id, _name, [_inCaptureRangeStats, _inDisqualifyRangeStats + 1]]];
				};

			} forEach _gangFortDisqualifyZone;

			{
				_x params ["_gangID", "_gangName", "_gangPointStats"];
				_gangPointStats params ["_inCaptureRangeStats", "_inDisqualifyRangeStats"];

				private _totalPlayers = _inCaptureRangeStats + _inDisqualifyRangeStats;
				private _index = SRV_gangFortressData findIf {_gangID isEqualTo (_x select 0)};

				if (_index isEqualTo -1) then {
					if (_totalPlayers > _maxPlayers) then {
						SRV_gangFortressData pushBack [_gangID, _gangName, 0];
					} else {
						SRV_gangFortressData pushBack [_gangID, _gangName, _inCaptureRangeStats];
					};
				} else {
					private _storedPoints = (SRV_gangFortressData select _index) select 2;

					if (_totalPlayers > _maxPlayers) then {
						if (_storedPoints <= _totalPlayers) then {
							SRV_gangFortressData set [_index, [_gangID, _gangName, 0]];
						} else {
							SRV_gangFortressData set [_index, [_gangID, _gangName, _storedPoints - _totalPlayers]];
						};
					} else {
						SRV_gangFortressData set [_index, [_gangID, _gangName, _storedPoints + _inCaptureRangeStats]];
					};
				};
			} forEach _gangData;

			publicVariable "SRV_gangFortressData";
			[_slot, _endUtc, SRV_gangFortressData] call _fnc_saveProgress;

			uiSleep _tickSeconds;
		};

		call _fnc_clearProgress;
		[SRV_gangFortressData, _heldBy] call _fnc_award;

		["cleanup"] call TON_fnc_setupSafeRebels;
	};
};
