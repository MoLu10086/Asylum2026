// File: fn_paroleSRV.sqf
// Description: Server side of the APD parole system. The server records who offered what to whom, holds the charges it wiped, decides when parole is violated and pings the tracking bracelet; clients only get told what happened.
//   Parole outlives a restart: the held charges are deleted from player_charges the moment parole is accepted, so the list is written to the server profile with deadlines on the wall clock (TON_fnc_utcMinutes) rather than serverTime, which restarts at zero.
//
//   SRV_paroleOffers   uid -> [copName, offerExpires, copOwner, cop]
//   SRV_paroleList     uid -> [name, endTime, originalCrimes, violated, lastPing, endUtc, violationUtc, seen, paidOut]
//   SRV_paroleTracking [[uid, name, position, pingTime], ...] - public, drawn on cop maps
//
//   endTime is serverTime for this session's countdown, endUtc the same deadline on the wall clock; seen tracks whether the violator's restored bounty has landed yet, and paidOut is the bounty already paid at acceptance, so TON_fnc_wantedBounty doesn't pay twice.

params [
	["_mode", "", [""]],
	["_arg", objNull, [objNull, ""]]
];

if (_mode isEqualTo "") exitWith {};

private _minCopLevel = ["minCopLevel"] call life_fnc_paroleCfg;
private _minBounty = ["minBounty"] call life_fnc_paroleCfg;
private _duration = ["duration"] call life_fnc_paroleCfg;
private _violationBounty = ["violationBounty"] call life_fnc_paroleCfg;
private _offerTimeout = ["offerTimeout"] call life_fnc_paroleCfg;
private _trackInterval = ["trackInterval"] call life_fnc_paroleCfg;
private _trackDuration = ["trackDuration"] call life_fnc_paroleCfg;
private _violationCharge = ["violationCharge"] call life_fnc_paroleCfg;

// Flatten the live list for the profile - hashmaps do not belong in profileNamespace, so the charges go in as key/value pairs.
private _fnc_persist = {
	private _blob = [];

	{
		private _uid = _x;
		_y params ["_name", "_endTime", "_originalCrimes", "_violated", "_lastPing", "_endUtc", "_violationUtc", "_seen", "_paidOut"];

		private _crimesArray = [];
		{_crimesArray pushBack [_x, _y]} forEach _originalCrimes;

		_blob pushBack [_uid, _name, _endUtc, _crimesArray, _violated, _violationUtc, _paidOut];
	} forEach SRV_paroleList;

	profileNamespace setVariable ["asy_paroleList", _blob];
	saveProfileNamespace;
};

switch (_mode) do {

	// --- monitor
	// Expiry, violation detection and tracking pings. Spawned once from init.sqf.
	case "init": {
		if !(remoteExecutedOwner isEqualTo 0) exitWith {}; // server only
		if !(ASY_Server isEqualTo 1) exitWith {};

		// Pick up anyone who was mid-parole when the server went down
		private _nowUtc = call TON_fnc_utcMinutes;
		private _stored = profileNamespace getVariable ["asy_paroleList", []];
		private _resumed = 0;
		private _served = 0;

		{
			_x params [
				["_uid", "", [""]],
				["_name", "", [""]],
				["_endUtc", 0, [0]],
				["_crimesArray", [], [[]]],
				["_violated", false, [false]],
				["_violationUtc", 0, [0]],
				["_paidOut", 0, [0]]
			];

			if !(_uid isEqualTo "") then {
				// The hour runs on the wall clock, so downtime counts towards it
				private _remaining = (_endUtc - _nowUtc) * 60;

				if (!_violated && {_remaining <= 0}) then {
					// Ran out while we were down. They served it, charges stay gone.
					_served = _served + 1;
				} else {
					SRV_paroleList set [_uid, [
						_name,
						serverTime + (_remaining max 0),
						createHashMapFromArray _crimesArray,
						_violated,
						0,
						_endUtc,
						_violationUtc,
						false,
						_paidOut
					]];

					_resumed = _resumed + 1;
				};
			};
		} forEach _stored;

		if (_resumed > 0 || _served > 0) then {
			call _fnc_persist;
			diag_log format ["PAROLE: resumed %1 parole(s) across the restart, %2 finished their hour while down", _resumed, _served];
		};

		for "_i" from 0 to 1 step 0 do {
			uiSleep 10;

			private _finished = [];
			private _trackingChanged = false;
			private _listChanged = false;

			{
				private _uid = _x;
				_y params ["_name", "_endTime", "_originalCrimes", "_violated", "_lastPing", "_endUtc", "_violationUtc", "_seen", "_paidOut"];

				private _unit = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _uid}, objNull];

				if (_violated) then {
					// The bracelet stays live until the account is settled (prison, or ticket paid) -- both end with the bounty back at zero, which is what this watches for.
					private _bounty = (life_wanted_list getOrDefault [_uid, []]) param [3, 0];
					private _settled = false;

					if (_bounty > 0) then {
						// Their restored bounty is on the books now, so a later zero is a real payment rather than a list still loading
						if !(_seen) then {
							(SRV_paroleList get _uid) set [7, true];
						};
					} else {
						_settled = _seen;
					};

					private _capped = _trackDuration > 0 && {_violationUtc > 0} && {(((call TON_fnc_utcMinutes) - _violationUtc) * 60) > _trackDuration};

					if (_settled || _capped) then {
						_finished pushBack _uid;
					} else {
						// Logged off - pull the stale marker; the entry stays so tracking resumes the moment they come back
						if (isNull _unit) then {
							private _idx = SRV_paroleTracking findIf {(_x param [0, ""]) isEqualTo _uid};

							if !(_idx isEqualTo -1) then {
								SRV_paroleTracking deleteAt _idx;
								_trackingChanged = true;
							};
						};

						// Death and reconnects hand out a fresh unit, so put the flag back or officers get offered parole again
						if (!isNull _unit && {!(_unit getVariable ["ga_paroleViolator", false])}) then {
							_unit setVariable ["ga_paroleViolator", true, true];
						};

						if (!isNull _unit && {alive _unit} && {(serverTime - _lastPing) >= _trackInterval}) then {
							private _idx = SRV_paroleTracking findIf {(_x param [0, ""]) isEqualTo _uid};
							private _ping = [_uid, _name, getPosATL _unit, serverTime];

							if (_idx isEqualTo -1) then {
								SRV_paroleTracking pushBack _ping;
							} else {
								SRV_paroleTracking set [_idx, _ping];
							};

							(SRV_paroleList get _uid) set [4, serverTime];
							_trackingChanged = true;
						};
					};
				} else {
					if (serverTime >= _endTime) then {
						// Served the full hour without going over
						if !(isNull _unit) then {
							_unit setVariable ["ga_onParole", false, true];
							["expired"] remoteExec ["life_fnc_paroleClient", _unit];
						};

						_finished pushBack _uid;
					} else {
						// Re-sync anyone who reconnected part way through, including everyone who came back after a restart
						if (!isNull _unit && {!(_unit getVariable ["ga_onParole", false])}) then {
							_unit setVariable ["ga_onParole", true, true];
							["start", _endTime] remoteExec ["life_fnc_paroleClient", _unit];
						};

						// Only judge someone who is actually here - their charges stay in the database until they come back
						if !(isNull _unit) then {
							private _bounty = (life_wanted_list getOrDefault [_uid, []]) param [3, 0];

							if (_bounty > _violationBounty) then {
								["violation", _uid] call TON_fnc_paroleSRV;
								_trackingChanged = true;
								_listChanged = true;
							};
						};
					};
				};
			} forEach SRV_paroleList;

			{
				private _doneUid = _x;

				SRV_paroleList deleteAt _doneUid;
				_listChanged = true;

				private _idx = SRV_paroleTracking findIf {(_x param [0, ""]) isEqualTo _doneUid};
				if !(_idx isEqualTo -1) then {
					SRV_paroleTracking deleteAt _idx;
					_trackingChanged = true;
				};
			} forEach _finished;

			if (_trackingChanged) then {
				publicVariable "SRV_paroleTracking";
			};

			if (_listChanged) then {
				call _fnc_persist;
			};
		};
	};

	// --- offer
	// An officer offered parole. Re-validate everything the client claimed.
	case "offer": {
		private _cop = allPlayers param [allPlayers findIf {(owner _x) isEqualTo remoteExecutedOwner}, objNull];
		if (isNull _cop) exitWith {};
		if !(side _cop isEqualTo west) exitWith {};
		if ((_cop getVariable ["ga_copLevel", 0]) < _minCopLevel) exitWith {};

		private _target = _arg;
		if !(_target isEqualType objNull) exitWith {};
		if (isNull _target || {!(isPlayer _target)} || {!(alive _target)}) exitWith {};
		if !(side _target isEqualTo civilian) exitWith {};
		if !(_target getVariable ["ga_restrained", false]) exitWith {};
		if ((_cop distance _target) > 6) exitWith {};

		private _uid = getPlayerUID _target;
		if (_uid isEqualTo "") exitWith {};

		if (_uid in SRV_paroleList) exitWith {
			[1, format ["%1 is already on parole.", name _target]] remoteExec ["life_fnc_broadcast", _cop];
		};

		private _bounty = (life_wanted_list getOrDefault [_uid, []]) param [3, 0];

		if (_bounty < _minBounty) exitWith {
			[1, format ["%1 is not wanted for enough to be offered parole.", name _target]] remoteExec ["life_fnc_broadcast", _cop];
		};

		SRV_paroleOffers set [_uid, [name _cop, serverTime + _offerTimeout, owner _cop, _cop]];

		[name _cop] remoteExec ["life_fnc_paroleOffer", _target];
	};

	// --- accept
	case "accept": {
		private _unit = allPlayers param [allPlayers findIf {(owner _x) isEqualTo remoteExecutedOwner}, objNull];
		if (isNull _unit) exitWith {};
		if !(side _unit isEqualTo civilian) exitWith {};

		private _uid = getPlayerUID _unit;
		private _offer = SRV_paroleOffers getOrDefault [_uid, []];
		if (_offer isEqualTo []) exitWith {};

		_offer params ["_copName", "_offerExpires", "_copOwner", ["_cop", objNull, [objNull]]];
		SRV_paroleOffers deleteAt _uid;

		if (serverTime > _offerExpires) exitWith {
			["That offer of parole has expired.", "basic"] remoteExec ["life_fnc_handleMessage", _unit];
		};

		if (_uid in SRV_paroleList) exitWith {};

		private _wantedData = life_wanted_list getOrDefault [_uid, []];
		private _crimes = _wantedData param [2, createHashMap];
		private _bounty = _wantedData param [3, 0];

		if (_bounty < _minBounty) exitWith {};

		private _endTime = serverTime + _duration;
		private _endUtc = (call TON_fnc_utcMinutes) + round (_duration / 60);

		// Hold onto the charges before the pardon wipes them. _bounty is banked as paidOut so an arrest after a violation does not pay for it twice.
		SRV_paroleList set [_uid, [name _unit, _endTime, +_crimes, false, 0, _endUtc, 0, false, _bounty]];
		call _fnc_persist;

		[_uid] call TON_fnc_wantedPardon;

		_unit setVariable ["ga_onParole", true, true];
		_unit setVariable ["ga_paroleViolator", false, true];

		["start", _endTime] remoteExec ["life_fnc_paroleClient", _unit];

		// The officer is paid as though they had made the arrest: same 90% cut, cap, split and prestige.
		if (!isNull _cop && {side _cop isEqualTo west}) then {
			[_bounty, _bounty, _cop, _bounty] remoteExec ["life_fnc_bountyReceive", _cop];
		};

		[0, format ["%1 has accepted parole offered by %2. The $%3 bounty has been paid out to the force.", name _unit, _copName, [_bounty] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", west];

		["-PAROLE-", _unit, name _unit, format ["accepted parole from %1, bounty of $%2 cleared, held, and paid out", _copName, _bounty]] spawn TON_fnc_logIt;
	};

	// --- decline
	case "decline": {
		private _unit = allPlayers param [allPlayers findIf {(owner _x) isEqualTo remoteExecutedOwner}, objNull];
		if (isNull _unit) exitWith {};

		private _uid = getPlayerUID _unit;
		private _offer = SRV_paroleOffers getOrDefault [_uid, []];
		if (_offer isEqualTo []) exitWith {};

		SRV_paroleOffers deleteAt _uid;

		private _copOwner = _offer param [2, 0];
		if !(_copOwner isEqualTo 0) then {
			[1, format ["%1 declined your offer of parole.", name _unit]] remoteExec ["life_fnc_broadcast", _copOwner];
		};
	};

	// --- violation
	// Bounty went over the line while on parole. Give back everything held, add the violation charge, and light up the bracelet.
	case "violation": {
		if !(remoteExecutedOwner isEqualTo 0) exitWith {}; // server only

		private _uid = _arg;
		if !(_uid isEqualType "") exitWith {};

		private _entry = SRV_paroleList getOrDefault [_uid, []];
		if (_entry isEqualTo []) exitWith {};

		_entry params ["_name", "_endTime", "_originalCrimes", "_violated", "_lastPing", "_endUtc", "_violationUtc", "_seen", "_paidOut"];
		if (_violated) exitWith {};

		private _unit = [_uid, false] call TON_fnc_getPlayer;
		if (isNull _unit) exitWith {}; // Wait until they are back to settle up

		// Everything they picked up while on parole, plus what was held back
		private _currentCrimes = (life_wanted_list getOrDefault [_uid, []]) param [2, createHashMap];
		private _merged = +_currentCrimes;

		{
			_merged set [_x, (_merged getOrDefault [_x, 0]) + _y];
		} forEach _originalCrimes;

		_merged set [_violationCharge, (_merged getOrDefault [_violationCharge, 0]) + 1];

		[_uid, _name, _merged] call TON_fnc_bulkAdd;

		SRV_paroleList set [_uid, [_name, _endTime, _originalCrimes, true, 0, _endUtc, (call TON_fnc_utcMinutes), true, _paidOut]];
		call _fnc_persist;

		_unit setVariable ["ga_onParole", false, true];
		_unit setVariable ["ga_paroleViolator", true, true];

		["violated", _merged] remoteExec ["life_fnc_paroleClient", _unit];

		// First bracelet ping goes out straight away
		private _idx = SRV_paroleTracking findIf {(_x param [0, ""]) isEqualTo _uid};
		private _ping = [_uid, _name, getPosATL _unit, serverTime];

		if (_idx isEqualTo -1) then {
			SRV_paroleTracking pushBack _ping;
		} else {
			SRV_paroleTracking set [_idx, _ping];
		};

		(SRV_paroleList get _uid) set [4, serverTime];
		publicVariable "SRV_paroleTracking";

		[format ["%1 has violated their parole, track them down!", _name], "copalert"] remoteExec ["life_fnc_handleMessage", west];

		["-PAROLE-", _unit, _name, format ["violated parole, original charges restored plus a %1 charge", _violationCharge]] spawn TON_fnc_logIt;
	};

	// --- jail
	// Going inside settles the whole account; an active parole's held charges go back on the sheet before the sentence is worked out, so the stretch and bail cover what's owed.
	case "jailed": {
		if !(remoteExecutedOwner isEqualTo 0) exitWith {}; // server only

		private _uid = _arg;
		if !(_uid isEqualType "") exitWith {};

		private _entry = SRV_paroleList getOrDefault [_uid, []];

		if !(_entry isEqualTo []) then {
			_entry params ["_name", "_endTime", "_heldCrimes", "_violated"];

			// A violator's held charges went back on their sheet at the violation
			if (!_violated && {(count _heldCrimes) > 0}) then {
				private _currentCrimes = (life_wanted_list getOrDefault [_uid, []]) param [2, createHashMap];
				private _merged = +_currentCrimes;

				{
					_merged set [_x, (_merged getOrDefault [_x, 0]) + _y];
				} forEach _heldCrimes;

				[_uid, _name, _merged] call TON_fnc_bulkAdd;

				private _unit = [_uid, false] call TON_fnc_getPlayer;

				if !(isNull _unit) then {
					["restore", _merged] remoteExec ["life_fnc_paroleClient", _unit];
				};

				["-PAROLE-", _unit, _name, "jailed while on parole, held charges added to the sentence"] spawn TON_fnc_logIt;
			};
		};

		["cancel", _uid] call TON_fnc_paroleSRV;
	};

	// --- cancel
	// Parole ends with no penalty - jailed, pardoned, or otherwise already dealt with. Server side only, _arg is the player's UID.
	case "cancel": {
		if !(remoteExecutedOwner isEqualTo 0) exitWith {};

		private _uid = _arg;
		if !(_uid isEqualType "") exitWith {};

		SRV_paroleOffers deleteAt _uid;

		if !(_uid in SRV_paroleList) exitWith {};

		SRV_paroleList deleteAt _uid;
		call _fnc_persist;

		private _idx = SRV_paroleTracking findIf {(_x param [0, ""]) isEqualTo _uid};
		if !(_idx isEqualTo -1) then {
			SRV_paroleTracking deleteAt _idx;
			publicVariable "SRV_paroleTracking";
		};

		private _unit = [_uid, false] call TON_fnc_getPlayer;
		if !(isNull _unit) then {
			_unit setVariable ["ga_onParole", false, true];
			_unit setVariable ["ga_paroleViolator", false, true];
			["cancel"] remoteExec ["life_fnc_paroleClient", _unit];
		};
	};
};
