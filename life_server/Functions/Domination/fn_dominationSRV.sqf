// File: fn_dominationSRV.sqf
// Author: Mr. Slick
// Description: Starts domination event serverside

params [
	["_caseType", "", [""]]
];

private _dominationSetDay = {
	(date) params ["_year", "_month", "_day", "_hour", "_minute"];
	setDate [_year, _month, _day, 12, 0];
};

private _dominationSetEndDay = {
	(date) params ["_year", "_month", "_day", "_hour", "_minute"];
	private _hour = switch (ASY_worldName) do {
		case ("Zargabad"): {18.9};
		case ("Utes"): {17.5};
		case ("Chernarus Autumn"): {17.5};
		case ("Sahrani"): {20};
		case ("Malden"): {20};
		case ("Altis"): {20};
		default {19};
	};
	setDate [_year, _month, _day, _hour, 0];
};

private _tieBreakerFnc = {

	private "_return";
	private _checkForTie = {
		params ["_firstGangPoints", "_secondGangPoints"];
		private _return = ((_firstGangPoints >= 4000) && (_secondGangPoints >= 4000) && ((_firstGangPoints - _secondGangPoints) isEqualTo 0));
		_return;
	};

	SRV_dominationData params ["", "_topGang1", "_topGang2", "_topGang3"];
	_topGang1 params ["", "_gang1Name", "_gang1Points"];
	_topGang2 params ["", "_gang2Name", "_gang2Points"];
	_topGang3 params ["", "_gang3Name", "_gang3Points"];

	if ((_gang1Points isEqualTo -1) || (_gang2Points isEqualTo -1) || (_gang3Points isEqualTo -1)) exitWith {false};

	private _return = switch (true) do {
		case ([_gang1Points, _gang2Points] call _checkForTie): {true};
		case ([_gang1Points, _gang3Points] call _checkForTie): {true};
		case ([_gang2Points, _gang1Points] call _checkForTie): {true};
		case ([_gang2Points, _gang3Points] call _checkForTie): {true};
		case ([_gang3Points, _gang1Points] call _checkForTie): {true};
		case ([_gang3Points, _gang2Points] call _checkForTie): {true};
		default {false};
	};

	_return
};

switch (_caseType) do {

	// Starts domination, manages all that stuff
	case ("startEvent"): {

		params [
			["_caseType", "", [""]],
			["_dominationLocationID", -1, [0]]
		];

		// Init
		private _dominationPot = 5000000; // Default price pool - $5,000,000
		private _dominationMaxPoints = 4000;
		private _dominationLength = 10800; // 3 hours
		private _dominationTop3Bonus = [1000000, 700000, 500000, 300000, 150000, 100000]; // 1st, 2nd, 3rd, 4th, 5th, 6th,

		if (serverTime >= ((serverStartTime + serverCycleLength) - _dominationLength)) exitWith {[[0, 1], "It is too close to restart to do this event type."] remoteExec ["life_fnc_broadcast", (allPlayers select {(getPlayerUID _x) in SRV_adminList})];};
		if (_dominationLocationID isEqualTo -1) exitWith {};
		if (call life_fnc_isDominationActive) exitWith {};

		// Check if srt is active
		private _srtQuery = ([format ["SELECT enablesrt FROM dominationcfg"], 2] call RDB_fnc_asyncCall) param [0, 0];
		SRV_dominationSrtActive = [_srtQuery, 1] call RDB_fnc_bool;
		publicVariable "SRV_dominationSrtActive";

		"JtzgjcqeFqQEckWJxfCB" serverCommand "#unlock";

		setWind [5, 5, true];

		SRV_dominationID = _dominationLocationID;
		publicVariable "SRV_dominationID";

		// Log
		[format ["CALL insertLog('%1','%2','%3','%4','%5')", 00000000, format ["ASYLUM SERVER: %1", ASY_Server], "-DOMINATIONSERVER-", format ["Asylum Domination Started - Day: %1, Map: %2, Zone ID: %3", ASY_DayName, ASY_worldName, SRV_dominationID], ASY_Server], 1] spawn RDB_fnc_asyncCall;
		[format ["UPDATE dominationcfg SET map='%1', domserver=%2, domactive=1, lastdomstarted=NOW()", ASY_worldName, ASY_Server], 1] call RDB_fnc_asyncCall;

		uiSleep 2;
		["Domination has begun, respawn to spawn at the warzone rebels. The capture zones will be ready in 10 minutes!", "domination"] remoteExec ["life_fnc_handleMessage", -2];
		uiSleep 5;

		(["getLocationData", _dominationLocationID] call life_fnc_dominationCfg) params [
			"", // Location ID
			["_dominationPossibleFlagLocations", [], [[]]],
			["_dominationMarkersArray", [], [[]]],
			["_dominationSafezones", [], [[]]],
			["_dominationPoly", [], [[]]]
		];

		life_dominationPoly = +_dominationPoly;
		publicVariable "life_dominationPoly";

		private _dominationPossibleFlagLocations = _dominationPossibleFlagLocations call BIS_fnc_arrayShuffle;
		private _dominationPossibleFlagLocations = _dominationPossibleFlagLocations call BIS_fnc_arrayShuffle;
		private _dominationPossibleFlagLocations = _dominationPossibleFlagLocations call BIS_fnc_arrayShuffle;

		// Get 4 random flag locations
		private _chosenFlagPositions = [];
		while {!((count _chosenFlagPositions) isEqualTo 4)} do {
			private _xRandomPos = selectRandom _dominationPossibleFlagLocations;
			if !(_xRandomPos in _chosenFlagPositions) then {
				_chosenFlagPositions pushBack _xRandomPos;
			};
		};
		_chosenFlagPositions params ["_dominationFlagLocation1", "_dominationFlagLocation2", "_dominationFlagLocation3", "_dominationFlagLocation4"];

		// Create domination physical flags
		domination_flag_1 = createVehicle ["Flag_Burstkoke_inverted_F", _dominationFlagLocation1, [], 0, "CAN_COLLIDE"];
		domination_flag_2 = createVehicle ["Flag_Burstkoke_inverted_F", _dominationFlagLocation2, [], 0, "CAN_COLLIDE"];
		domination_flag_3 = createVehicle ["Flag_Burstkoke_inverted_F", _dominationFlagLocation3, [], 0, "CAN_COLLIDE"];
		domination_flag_4 = createVehicle ["Flag_Burstkoke_inverted_F", _dominationFlagLocation4, [], 0, "CAN_COLLIDE"];
		domination_flags = [domination_flag_1, domination_flag_2, domination_flag_3, domination_flag_4];
		publicVariable "domination_flags";

		// Init flag data
		{
			_x enableSimulation false;
			_x allowDamage false;
			[_x, (_dominationLength + 300)] call TON_fnc_setCleanTime; // Just in case add buffer time so it doesnt delete during event

			_x setVariable ["ga_domination_data", [-1, "Unknown", grpNull], true];
			_x setVariable ["ga_domination_doubleRewards", false, true];
			_x setVariable ["ga_domination_ticksLeft", 300, true];

			_x setFlagTexture "images\asylum_logo.jpg";

			private _xMarker = createMarkerLocal [format ["domination_cap_%1", _forEachIndex + 1], getPos _x];
			private _xMarkerName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] select _forEachIndex;
			_xMarker setMarkerTextLocal _xMarkerName;
			_xMarker setMarkerTypeLocal "mil_triangle";
			_xMarker setMarkerColorLocal "ColorRed";
			_xMarker setMarkerAlpha 1;
		} forEach domination_flags;

		// Create markers
		private _dominationMarkers = [];
		if (_dominationMarkersArray isNotEqualTo []) then {
			{
				_x params ["_markerName", "_xMarkerText", "_xMarkerType", "_xMarkerPos", "_xMarkerSize", "_xMarkerDir", "_xMarkerShape", "_xMarkerBrush", "_xMarkerColor", "_xMarkerAlpha"];

				private _xDomMarker = createMarkerLocal [_markerName, [0, 0, 0]];
				_xDomMarker setMarkerTextLocal _xMarkerText;
				_xDomMarker setMarkerTypeLocal _xMarkerType;
				_xDomMarker setMarkerPosLocal _xMarkerPos;
				_xDomMarker setMarkerSizeLocal _xMarkerSize;
				_xDomMarker setMarkerDirLocal _xMarkerDir;
				_xDomMarker setMarkerShapeLocal _xMarkerShape;
				_xDomMarker setMarkerBrushLocal _xMarkerBrush;
				_xDomMarker setMarkerColorLocal _xMarkerColor;
				_xDomMarker setMarkerAlpha _xMarkerAlpha;

				_dominationMarkers pushBack _xDomMarker;
			} forEach _dominationMarkersArray;
		};

		[] spawn _dominationSetDay;

		SRV_dominationData = [["notReady", "PrizePool", _dominationPot], [-1, "Empty Spot", -1], [-1, "Empty Spot", -1], [-1, "Empty Spot", -1]];
		publicVariable "SRV_dominationData";

		// Start everything client side
		[] remoteExec ["life_fnc_dominationClient", -2];

		uiSleep 10;
		[3, "The domination capture zones will be ready in 10 minutes!"] remoteExec ["life_fnc_broadcast", -2];
		uiSleep 300;
		[3, "The domination capture zones will be ready in 5 minutes!"] remoteExec ["life_fnc_broadcast", -2];
		uiSleep 240;
		[3, "The domination capture zones will be ready in 1 minute!"] remoteExec ["life_fnc_broadcast", -2];
		uiSleep 60;
		[3, "The domination capture zones are now ready to be capped!"] remoteExec ["life_fnc_broadcast", -2];

		SRV_dominationData = [["isReady", "PrizePool", ((SRV_dominationData param [0, []]) param [2, 0])], [-1, "Empty Spot", -1], [-1, "Empty Spot", -1], [-1, "Empty Spot", -1]];
		publicVariable "SRV_dominationData";

		private _dominationStartTime = serverTime;

		// Timer every 25 minutes
		[_dominationStartTime, _dominationLength] spawn {
			params ["_dominationStartTime", "_dominationLength"];
			uiSleep 25;
			while {!(call life_fnc_isDominationActive)} do {
				[format ["Domination will end in %1 mins", round((_dominationLength - (serverTime - _dominationStartTime)) / 60)], "domination"] remoteExec ["life_fnc_handleMessage", -2];
				uiSleep 1500;
			};
		};

		// Handle misc domination events
		[] spawn {
			private _events = (["helicopterEvent", "aircraftCarrierEvent", "highValueTarget", "airdropEvent", "juggernautEvent"] call BIS_fnc_arrayShuffle);
			private _events = _events call BIS_fnc_arrayShuffle;
			private _events = _events call BIS_fnc_arrayShuffle;
			uiSleep (selectRandom [500, 800, 600]);
			{
				if !(call life_fnc_isDominationActive) exitWith {};
				[_x, getPosATL (selectRandom (domination_flags)), SRV_dominationID] spawn TON_fnc_dominationMissionsSRV;
				uiSleep 1200; // New event every 20 minutes
			} forEach _events;
		};

		// Handle misc domination events
		[] spawn {
			uiSleep (selectRandom [1000, 1500, 2000]);
			private _events = (["nuclearBunkerEvent", "captureFlag"] call BIS_fnc_arrayShuffle);
			private _events = _events call BIS_fnc_arrayShuffle;
			private _events = _events call BIS_fnc_arrayShuffle;
			uiSleep (selectRandom [60, 120, 180]);
			{
				if !(call life_fnc_isDominationActive) exitWith {};
				[_x, getPosATL (selectRandom (domination_flags)), SRV_dominationID] spawn TON_fnc_dominationMissionsSRV;
				uiSleep 1500; // New event every 25 minutes
			} forEach _events;
		};

		// Handle flag moving
		["handleFlagMoving", _dominationLocationID] spawn TON_fnc_dominationSRV;

		// Gulag
		["domInit"] spawn TON_fnc_dominationGulagSRV;

		// Loop for domination - every minute until domination is over
		private _dominationWon = false;
		private _isTieBreakerActive = false;
		private _tieBreakerBeenActivated = false;

		while {!_dominationWon} do {
			if (_dominationWon) exitWith {};
			if !(_dominationStartTime > serverTime - _dominationLength) exitWith {};

			{
				if ((_dominationWon) && !(_isTieBreakerActive)) exitWith {};

				private _flag = _x;
				(_flag getVariable ["ga_domination_data", [-1, "Unknown", grpNull]]) params [
					["_xGangID", -1, [0]],
					["_xGangName", "Unknown", [""]],
					["_xCaptureGroup", grpNull, [grpNull]]
				];

				private _isHotzone = _flag getVariable ["ga_domination_doubleRewards", false];
				private _friendlyInArea = if (_xCaptureGroup isEqualTo grpNull) then {[]} else {allPlayers select {(getPos _x inPolygon life_dominationPoly) && ((group _x isEqualTo _xCaptureGroup) || ((_x getVariable ["gang_data", [-1]] select 0) isEqualTo _xGangID))}};
				private _hasTooManyPlayers = (count _friendlyInArea > 10);

				// Update tick count
				private _tickCount = (_flag getVariable ["ga_domination_ticksLeft", 300]);
				private _amountToAdd = if (_isHotzone) then {20} else {10};
				private _updatedTickCount = switch (true) do {
					case (_isHotzone && ((_tickCount - _amountToAdd) isEqualTo 0) && (_tickCount isEqualTo 20)): {0};
					case (!_isHotzone && ((_tickCount - _amountToAdd) isEqualTo 0) && (_tickCount isEqualTo 10)): {0};
					case (_tickCount isEqualTo 0): {0};
					default {(_tickCount - _amountToAdd)};
				};
				private _amountToAdd = if (_tickCount isEqualTo 0) then {0} else {_amountToAdd};

				// 10 or more player check
				if (_hasTooManyPlayers) then {
					private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] select _forEachIndex;
					private _xMarkerID = _forEachIndex + 1;
					private _xMarker = format ["domination_cap_%1", _xMarkerID];

					_xMarker setMarkerText _defaultFlagName;
					_flag setVariable ["ga_domination_data", [-1, "Unknown"], true];
					[format ["Capture points during domination can't be captured with more than 10 friendlys in the warzone! Your gang has lost capture status for %1!", _defaultFlagName], "domination"] remoteExec ["life_fnc_handleMessage", _friendlyInArea];
					[3, format ["%1 has been uncapped!", _defaultFlagName]] remoteExecCall ["life_fnc_broadcast", -2];
				};

				// Check if we need to add points
				if ((_xGangID isNotEqualTo -1) && !(_hasTooManyPlayers) && !(_dominationWon)) then {

					_flag setVariable ["ga_domination_ticksLeft", _updatedTickCount, true];

					if (_amountToAdd isNotEqualTo 0) then {
						private _dominationArrayIDX = SRV_dominationData findIf { (_x select 0) isEqualTo _xGangID };
						if (_dominationArrayIDX isEqualTo -1) then {
							SRV_dominationData pushBack [_xGangID, _xGangName, _amountToAdd];
						} else {
							(SRV_dominationData select _dominationArrayIDX) params ["", "", "_currentGangPoints"];
							SRV_dominationData set [_dominationArrayIDX, [_xGangID, _xGangName, _amountToAdd + _currentGangPoints]];
						};
					};
				};

				// See if we need to activate a tie breaker
				private _isTieBreakerActive = [] call _tieBreakerFnc;
				private _tieBreakerBeenActivated = if (!(_tieBreakerBeenActivated) && (_isTieBreakerActive)) then {true} else {_tieBreakerBeenActivated};
				private _dominationMaxPoints = if (_tieBreakerBeenActivated) then {4100} else {_dominationMaxPoints};
				if ((_isTieBreakerActive) && (_forEachIndex isEqualTo 3)) then {
					["A tie breaker is currently active! While a tie breaker is active, the first gang to break the tie will win domination!", "domination"] remoteExec ["life_fnc_handleMessage", -2];
				};

				// Check if we have a winner in the last flag idx
				if (_forEachIndex isEqualTo 3) then {
					{
						_x params ["_wGangID", "_wGangName", "_wGangPoints"];
						if ((_forEachIndex in [1, 2, 3]) && !(_dominationWon)) then {
							private _dominationArrayIDX = SRV_dominationData findIf { (_x select 0) isEqualTo _wGangID };
							if ((_wGangPoints >= _dominationMaxPoints) && !(_isTieBreakerActive)) then {
								SRV_dominationData set [_dominationArrayIDX, [_wGangID, _wGangName, _dominationMaxPoints]];
								_dominationWon = true;
							};
						};
					} forEach SRV_dominationData;
				};
			} forEach (domination_flags call BIS_fnc_arrayShuffle);

			// Sort points
			SRV_dominationData = +[SRV_dominationData, [], {_x select 2}, "DESCEND"] call life_fnc_sortArray;
			publicVariable "SRV_dominationData";

			private _uiSleepDelay = if !(_dominationWon) then {20} else {10};
			uiSleep _uiSleepDelay;
		};

		// Sort the array one more time before finding winners...
		SRV_dominationData = +[SRV_dominationData, [], {_x select 2}, "DESCEND"] call life_fnc_sortArray;
		publicVariable "SRV_dominationData";

		// Broadcast winner
		SRV_dominationData params ["", "_topGang1", "_topGang2", "_topGang3"];
		_topGang1 params ["", "_gang1Name", "_gang1Points"];
		_topGang2 params ["", "_gang2Name", "_gang2Points"];
		_topGang3 params ["", "_gang3Name", "_gang3Points"];

		// Get total amount of points across all gangs
		private _totalPoints = 0;
		{
			_x params ["_xGangID", "_xGangName", "_xGangPoints"];
			if !(_xGangName in ["PrizePool", "Empty Spot"]) then {
				_totalPoints = _totalPoints + _xGangPoints;
			};
		} forEach SRV_dominationData;

		private _messageFormat = if (_dominationWon) then {
			format ["Asylum’s Domination has been completely won by %1 with %2 points out of %3 total points! Thank you for playing Asylum’s Domination!", _gang1Name, [_gang1Points] call life_fnc_numberText, [_totalPoints] call life_fnc_numberText];
		} else { // Time has ran out
			format ["Asylum’s Domination has finished after no clear winners reached more than %1 points. Top 3 Gangs: 1st - %2, 2nd - %3, 3rd - %4. Thank you for playing Asylum’s Domination, paychecks will now be sent out shortly to every participating gang!", [_dominationMaxPoints] call life_fnc_numberText, _gang1Name, _gang2Name, _gang3Name];
		};

		[_messageFormat, "domination"] remoteExec ["life_fnc_handleMessage", -2];
		[3, "Asylum's Domination Event has finished, thanks for playing!"] remoteExec ["life_fnc_broadcast", -2];

		// Pay each gang
		uiSleep 3;
		private _currentPotPrice = ((SRV_dominationData param [0, []]) param [2, 0]); // First index is the pot
		_currentPotPrice = _currentPotPrice * 0.95; // we take 5% fee for running the domination! Capitalism baby
		{
			_x params ["_xGangID", "_xGangName", "_xGangPoints"];
			if (!(_xGangName in ["PrizePool", "Empty Spot"]) && (_xGangPoints >= 250)) then {

				// Payout is total pot / total points * points earned. Need 100 points to earn any money.
				// Yeah rightttt mrSlick dunno where you pulled these numbers bud -> (Starting pot is 10 mil for an event that only runs 3x a week this is reasonably comparable to the daily amount of money generated in game from normal money making)
				private _onlineMembers = [_xGangID] call life_fnc_getOnlineMembers;
				private _participatedMembersUIDs = [_xGangID] call TON_fnc_getGangParticipants;
				private _participatedMemberCount = if ((count _participatedMembersUIDs) isEqualTo 0) then {1} else {count _participatedMembersUIDs};

				if (_participatedMemberCount >= 1) then {

					private _cashAmountEarned = (_currentPotPrice / _totalPoints) * _xGangPoints;
					private _bonusCash = if (_forEachIndex in [1, 2, 3, 4, 5, 6]) then {(_dominationTop3Bonus select (_forEachIndex - 1))} else {50000}; //50k Gang Participation
					private _cashAmountEarned = _cashAmountEarned + _bonusCash;
					private _splitMoney = round (_cashAmountEarned / _participatedMemberCount);

					{
						private _xUID = _x;
						private _xPlayerObj = (allPlayers select {_xUID isEqualTo (getPlayerUID _x)}) param [0, objNull];

						// Get name
						private _findStatIDX = SRV_dominationStats findIf {(_x param [0, "Error UID"]) isEqualTo _xUID};

						if (_findStatIDX isNotEqualTo -1) then {
							(SRV_dominationStats param [_findStatIDX, []]) params [
								["_xPlayerUID", "", [""]],
								["_xPlayerName", "", [""]],
								["_xPlayerGang", "", [""]],
								["_xPlayerGangID", -1, [0]]
							];

							[format ["CALL insertLog('%1','%2','%3','%4','%5')", _xUID, _xPlayerName, "-DOMINATIONPAY-", format ["Gang: (%1) %2 was payed $%3 for playing %4s Domination", _xPlayerGangID, _xPlayerGang, [_splitMoney] call life_fnc_numberText, ASY_DayName], ASY_Server], 1] spawn RDB_fnc_asyncCall;
							[_xUID, _xPlayerName, _xPlayerGang, _xPlayerGangID, "moneyearned", _splitMoney] call TON_fnc_dominationStats;
						};

						private _insertQuery = format ["INSERT INTO mailbox (pid, classname, value, type, qty, active, fromName, fromPid) VALUES('%1','%2','%3','6','1','1','%4','%5')", _x, format ["DOM PAYCHECK GANG ID: %1", _xGangID], _splitMoney, "DOMINATION SERVER", "DOMINATION SERVER"];
						[_insertQuery, 1] call RDB_fnc_asyncCall;

						if !(isNull _xPlayerObj) then {
							[format ["You have earned $%1 from playing %2's Domination on %3 on Server %4! Type !comp in chat to retrieve it from your mailbox.", [_splitMoney] call life_fnc_numberText, ASY_DayName, ASY_worldName, ASY_Server], "warning"] remoteExec ["life_fnc_handleMessage", _xPlayerObj];
						};
					} forEach _participatedMembersUIDs;

					private _extraText = if (_bonusCash isNotEqualTo 0) then {format [" including a bonus of $%1 for placing #%2", [_bonusCash] call life_fnc_numberText, _forEachIndex]} else {""};
					[format ["Your gang: %1, has received $%2%3! You have earned %4 out of %5 total domination points! The money has been split evenly across all participated gang members!", _xGangName, [_cashAmountEarned] call life_fnc_numberText, _extraText, [_xGangPoints] call life_fnc_numberText, [_totalPoints] call life_fnc_numberText], "domination"] remoteExec ["life_fnc_handleMessage", _onlineMembers];

					if ((_xGangID isEqualTo ((SRV_dominationData select 1) select 0))) then {
						{
							[format ["UPDATE stats SET dominationwon=dominationwon+1 WHERE playerid='%1'", _x], 1] call RDB_fnc_asyncCall;
						} forEach _participatedMembersUIDs;

						[format ["UPDATE dominationcfg SET lastdom_winners='%1'", [_participatedMembersUIDs] call RDB_fnc_mresArray], 1] call RDB_fnc_asyncCall;
					};

					// log game for gang
					private _placedPosition = SRV_dominationData findIf { (_x select 0) isEqualTo _xGangID }; // Don't need to + 1 since the first index is the pot.
					private _wonDomination = if (_placedPosition isEqualTo 1) then {"won"} else {"lost"};
					private _wonDominationNumber = if (_placedPosition isEqualTo 1) then {1} else {0};

					([_xGangID] call TON_fnc_getGangStats) params [
						["_xGangKills", 0, [0]],
						["_xGangDeaths", 0, [0]],
						["_xGangRips", 0, [0]],
						["_xGangHeadshots", 0, [0]],
						["_xGangHeadshotPercent", 0, [0]],
						["_xGangKD", 0, [0]]
					];

					[format ["CALL insertLog('%1','%2','%3','%4','%5')", (str _xGangID), _xGangName, "-DOMINATIONGANGSTATS-", format ["placed #%1 on %2s Domination on %3, Zone ID: %4, Cash Earned: $%5, Total Players: %6, Kills: %7, Deaths: %8, KD: %9, Headshots: %10, Headshot Percent: %11%13, Rips: %12", _placedPosition, ASY_DayName, ASY_worldName, SRV_dominationID, [_cashAmountEarned] call life_fnc_numberText, _participatedMemberCount, _xGangKills, _xGangDeaths, _xGangKD, _xGangHeadshots, _xGangHeadshotPercent, _xGangRips, "%"], ASY_Server], 1] spawn RDB_fnc_asyncCall;

					private _insertQuery = format ["INSERT INTO dominationgangstatsweekly (gangid, name, placed, money_won, points_earned, points_total, pot_total, won, map, zoneid) VALUES('%1','%2','%3','%4','%5','%6','%7','%8','%9','%10')", _xGangID, [_xGangName] call RDB_fnc_mresString, _placedPosition, _cashAmountEarned, _xGangPoints, _totalPoints, _currentPotPrice, _wonDomination, ASY_worldName, _dominationLocationID];
					[_insertQuery, 1] call RDB_fnc_asyncCall;

					private _queryResult = [format ["SELECT gangid FROM dominationgangstats WHERE gangid='%1'", _xGangID], 2, true] call RDB_fnc_asyncCall;
					if (_queryResult isEqualTo []) then {
						[format ["INSERT INTO dominationgangstats (gangid, name, money_won, points_earned, won, firstseen, lastseen) VALUES('%1', '%2', '%3', '%4', '%5', NOW(), NOW())", _xGangID, [_xGangName] call RDB_fnc_mresString, _cashAmountEarned, _xGangPoints, _wonDominationNumber], 1] call RDB_fnc_asyncCall;
					} else {
						[format ["UPDATE dominationgangstats SET name='%2', money_won=money_won+%3, points_earned=points_earned+%4, won=won+%5, lastseen=NOW() WHERE gangid='%1'", _xGangID, [_xGangName] call RDB_fnc_mresString, _cashAmountEarned, _xGangPoints, _wonDominationNumber], 1] call RDB_fnc_asyncCall;
					};
				};
			};
			uiSleep 0.25;
		} forEach SRV_dominationData;

		// Pay SRT
		{
			private _xUID = _x;
			private _xPlayerObj = (allPlayers select {_xUID isEqualTo (getPlayerUID _x)}) param [0, objNull];
			private _SRTpayout = 50000;

			private _insertQuery = format ["INSERT INTO mailbox (pid, classname, value, type, qty, active, fromName, fromPid) VALUES('%1','%2','%3','6','1','1','%4','%5')", _x, "DOM PAYCHECK SRT", _SRTpayout, "DOMINATION SERVER", "DOMINATION SERVER"];
			[_insertQuery, 1] call RDB_fnc_asyncCall;

			// Get name
			private _findStatIDX = SRV_dominationStats findIf {(_x param [0, "Error UID"]) isEqualTo _xUID};

			if (_findStatIDX isNotEqualTo -1) then {
				(SRV_dominationStats param [_findStatIDX, []]) params [
					["_xPlayerUID", "", [""]],
					["_xPlayerName", "", [""]],
					["_xPlayerGang", "", [""]],
					["_xPlayerGangID", -1, [0]]
				];
				[format ["CALL insertLog('%1','%2','%3','%4','%5')", _xPlayerUID, _xPlayerName, "-DOMINATIONPAY-", format ["SRT was payed $%1 for playing %2s Domination", [_SRTpayout] call life_fnc_numberText, ASY_DayName], ASY_Server], 1] spawn RDB_fnc_asyncCall;

				[_xPlayerUID, _xPlayerName, "SRT", -2, "moneyearned", _SRTpayout] call TON_fnc_dominationStats;
			};

			if !(isNull _xPlayerObj) then {
				[format ["You have earned a SRT paycheck $%1 from playing %2's domination on %3 on Server %4!", [_SRTpayout] call life_fnc_numberText, ASY_DayName, ASY_worldName, ASY_Server], "warning"] remoteExec ["life_fnc_handleMessage", _xPlayerObj];
			};
		} forEach ([-2] call TON_fnc_getGangParticipants);

		if ((_dominationLocationID isEqualTo 1) && (ASY_Server isEqualTo 1)) then {
			arms_flag hideObjectGlobal false;
		};

		// Lockup dom
		"JtzgjcqeFqQEckWJxfCB" serverCommand "#lock";

		// New stats
		["dominationEnded"] spawn TON_fnc_dominationStats;

		waitUntil {uiSleep 2; SRV_dominationStatsCompleted};

		(call TON_fnc_getTotalStats) params ["_totalCivs", "_totalGangs", "_totalCashSpent", "_totalCashPayedout", "_totalKills", "_totalDeaths", "_totalCaptures", "_totalUncaps", "_totalHeadshots", "_totalSRT", "_totalRips", "_avgKD", "_avgHeadshot"];

		// Log
		[format ["CALL insertLog('%1','%2','%3','%4','%5')", 00000000, format ["ASYLUM SERVER: %1", ASY_Server], "-DOMINATIONSERVER-",
		format ["Asylum Domination Ended - Day: %1, Map: %2, Zone ID: %3, Total Civs: %4, Total SRT: %5, Total Gangs: %6, Total Cash Payed Out: $%7, Total Cash Spent: $%8, Prize Pool: $%9",
		ASY_DayName, ASY_worldName, _dominationLocationID, _totalCivs, _totalSRT, _totalGangs, [_totalCashPayedout] call life_fnc_numberText, [_totalCashSpent] call life_fnc_numberText, [_currentPotPrice] call life_fnc_numberText], ASY_Server], 1] spawn RDB_fnc_asyncCall;

	 	[format ["CALL insertLog('%1','%2','%3','%4','%5')", 00000000, format ["ASYLUM SERVER: %1", ASY_Server], "-DOMINATIONSERVER-",
 		format ["Asylum Domination Ended - Total Kills: %1, Total Deaths: %2, Total Headshots: %3, Total Captures: %4, Total Uncaps: %5, Total Rips: %6, Avg KD: %7, Avg Heashot Perc: %8%9",
		_totalKills, _totalDeaths, _totalHeadshots, _totalCaptures, _totalUncaps, _totalRips, _avgKD, _avgHeadshot, "%"], ASY_Server], 1] spawn RDB_fnc_asyncCall;

		[format ["UPDATE dominationcfg SET domactive=0, lastdomended=NOW()"], 1] call RDB_fnc_asyncCall;

		SRV_dominationData = [];
		publicVariable "SRV_dominationData";

		[] spawn _dominationSetEndDay;

		uiSleep 12;

		[_gang1Name, (selectRandom domination_flags)] remoteExec ["life_fnc_dominationEnded", allPlayers];

		uiSleep 120;

		// Kick off all players after 2 minutes
		{ "JtzgjcqeFqQEckWJxfCB" serverCommand ("#kick " + (getPlayerUID _x)) } forEach allPlayers;

		// Cleanup
		{ deleteVehicle _x } forEach domination_flags;
		{ deleteMarker _x } forEach _dominationMarkers;
	};

	// Add money to pot
	case ("addToPrizePool"): {

		params [
			["_caseType", "", [""]],
			["_cashToAdd", -1, [0]],
			["_playerInfo", [], [[]]]
		];

		if (_cashToAdd < 1) exitWith {};
		if !(call life_fnc_isDominationActive) exitWith {};

		uiSleep (random 3);
		uiSleep (random 5);

		if !(call life_fnc_isDominationActive) exitWith {};

		private _updatedPot = ((SRV_dominationData param [0, []]) param [2, 0]) + _cashToAdd;
		SRV_dominationData set [0, [((SRV_dominationData param [0, []]) param [0, "isReady"]), "PrizePool", _updatedPot]];

		[_playerInfo param [0, ""], _playerInfo param [1, ""], _playerInfo param [2, ""], _playerInfo param [3, -1], "moneyspent", _cashToAdd] call TON_fnc_dominationStats;

		// Update if 25 seconds has passed BEFORE we started domination || to prevent spamming after we started
		if (((SRV_dominationData param [0, []]) param [0, "notReady"]) isNotEqualTo "isReady") then {
			if !(SRV_dominationPvarLastBroadcast > serverTime - 25) then {
				SRV_dominationPvarLastBroadcast = serverTime;
				publicVariable "SRV_dominationData";
			};
		};
	};

	case ("handleFlagMoving"): {

		params [
			["_caseType", "", [""]],
			["_dominationLocationID", -1, [0]]
		];

		private _flagMovedCount = 0;
		private _bombEventActive = false;
		private _hardPointActive = false;
		private _hotZoneActive = false;
		private _dominationLength = 10800; // 3 hours

		while {SRV_dominationData isNotEqualTo []} do {

			{
				private _flagObject = _x;
				(_flagObject getVariable ["ga_domination_data", [-1, "Unknown", grpNull]]) params [
					["_xGangID", -1, [0]],
					["_xGangName", "Unknown", [""]],
					["_xCaptureGroup", grpNull, [grpNull]]
				];
				private _rewardModifier = if (_flagObject getVariable ["ga_domination_doubleRewards", false]) then {2} else {1};
				private _timeToMoveFlag = ((_flagObject getVariable ["ga_domination_ticksLeft", 300]) <= 0);
				private _flagIndex = domination_flags find _flagObject;
				private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [_flagIndex, "Capture Point"];

				if (_timeToMoveFlag) then {

					_flagMovedCount = _flagMovedCount + 1;

					private _hotZoneActive = (_flagMovedCount in [10, 20]);
					private _hardPointActive = (_flagMovedCount in [15, 25]);
					private _bombEventActive = (_flagMovedCount in [30]);

					private _extra = switch (true) do {
						case (_hardPointActive): {" A Hardpoint will be activated at this flag!"};
						case (_hotZoneActive): {" A Hotzone will be activated at this flag, with 600 points!"};
						case (_bombEventActive): {" A Defusal Bomb will be placed at this flag!"};
						default {""};
					};

					private _lastPos = getPosATL _flagObject;

					// Find empty pos
					private _dominationPossibleFlagLocations = ["getDominationFlagPos", _dominationLocationID] call life_fnc_dominationCfg;
					private _dominationPossibleFlagLocations = _dominationPossibleFlagLocations call BIS_fnc_arrayShuffle;
					private _dominationPossibleFlagLocations = _dominationPossibleFlagLocations call BIS_fnc_arrayShuffle;
					private _dominationPossibleFlagLocations = _dominationPossibleFlagLocations call BIS_fnc_arrayShuffle;
					private _emptyLocation = [];
					{
						if (_emptyLocation isNotEqualTo []) exitWith {};
						if ((_x nearObjects ["Flag_Burstkoke_inverted_F", 150]) isEqualTo []) exitWith {_emptyLocation = _x;};
					} forEach _dominationPossibleFlagLocations;

					// If its a hardpoint, 600 points
					private _amountToStart = if (_hotZoneActive) then {600} else {300};

					// Create our new flag
					private _newFlag = objNull;
					switch (_flagObject) do {
						case (domination_flag_1): {
							deleteVehicle domination_flag_1;
							domination_flag_1 = createVehicle ["Flag_Burstkoke_inverted_F", _emptyLocation, [], 0, "CAN_COLLIDE"];
							_newFlag = domination_flag_1;
						};
						case (domination_flag_2): {
							deleteVehicle domination_flag_2;
							domination_flag_2 = createVehicle ["Flag_Burstkoke_inverted_F", _emptyLocation, [], 0, "CAN_COLLIDE"];
							_newFlag = domination_flag_2;
						};
						case (domination_flag_3): {
							deleteVehicle domination_flag_3;
							domination_flag_3 = createVehicle ["Flag_Burstkoke_inverted_F", _emptyLocation, [], 0, "CAN_COLLIDE"];
							_newFlag = domination_flag_3;
						};
						case (domination_flag_4): {
							deleteVehicle domination_flag_4;
							domination_flag_4 = createVehicle ["Flag_Burstkoke_inverted_F", _emptyLocation, [], 0, "CAN_COLLIDE"];
							_newFlag = domination_flag_4;
						};
					};

					domination_flags set [_flagIndex, _newFlag];
					publicVariable "domination_flags";

					_newFlag enableSimulation false;
					_newFlag allowDamage false;
					[_newFlag, (_dominationLength + 300)] call TON_fnc_setCleanTime;
					_newFlag setFlagTexture "images\asylum_logo.jpg";

					switch (true) do {
						case (_hotZoneActive): {
							["hotzoneEvent", getPosATL _newFlag, SRV_dominationID, [_newFlag]] spawn TON_fnc_dominationMissionsSRV;
						};
						case (_hardPointActive): {
							["hardpointEvent", getPosATL _newFlag, SRV_dominationID, [_newFlag]] spawn TON_fnc_dominationMissionsSRV;
						};
						case (_bombEventActive): {
							["defuseBombEvent", getPosATL _newFlag, SRV_dominationID, [_newFlag]] spawn TON_fnc_dominationMissionsSRV;
						};
					};

					[format ["%1 has moved to a new location!%2", _defaultFlagName, _extra], "domination"] remoteExec ["life_fnc_handleMessage", -2];

					// Update marker
					private _xMarkerIDX = (domination_flags find _newFlag) + 1;
					private _xMarker = format ["domination_cap_%1", _xMarkerIDX];
					_xMarker setMarkerTextLocal _defaultFlagName;
					_xMarker setMarkerPos (getPos _newFlag);

					// Uncap flag
					_newFlag setVariable ["ga_domination_data", [-1, "Unknown", grpNull], true];
					_newFlag setVariable ["ga_domination_ticksLeft", _amountToStart, true];

				};
			} forEach domination_flags;

			uiSleep 10;
		};
	};

	// Add points
	case ("addPoints"): {
		// ["addPoints", [-1, "", 3]] spawn TON_fnc_dominationSRV;

		params [
			["_caseType", "", [""]],
			"_arrayData"
		];

		_arrayData params [
			["_gangID", -1, [0]],
			["_gangName", "", [""]],
			["_points", 0, [0]]
		];

		if (_gangID isEqualTo -1 || _gangName isEqualTo "" || _points isEqualTo 0) exitWith {};

		private _dominationArrayIDX = SRV_dominationData findIf { (_x select 0) isEqualTo _gangID };
		if (_dominationArrayIDX isEqualTo -1) then {
			SRV_dominationData pushBack [_gangID, _gangName, _points];
		} else {
			(SRV_dominationData select _dominationArrayIDX) params ["_xGangID", "_xGangName", "_xCurrentGangPoints"];
			SRV_dominationData set [_dominationArrayIDX, [_xGangID, _xGangName, (_xCurrentGangPoints + _points)]];
		};
	};
};
