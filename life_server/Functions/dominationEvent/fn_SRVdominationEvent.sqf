// File: fn_dominationEvent.sqf
// Author: ObiWoki + Fitz
// Description: Domination Event server side (works kinda like a turf/dom point)

params [
	["_caseType", "", [""]],
	["_strifeDomination", false, [false]]
];

// configs
private _captureTime = 5400;
private _tickAmount = 10;
private _flagStartingPoints = 300;
private _domGangBankID = 65000;
private _pointCap = 3500;
private _startingPot = 8000000;

// Script to display capture points, spawn a flag and teleport the player there
// [] spawn {
// 	private _array = INSERTCAPTUREARRAYHERE;
// 	{
// 		private _markerName = format["cap-%1", _forEachIndex];
// 		createMarkerLocal [_markerName, _x];
// 		_markerName setMarkerShapeLocal "ICON";
// 		_markerName setMarkerTypeLocal "Contact_dot1";
// 		_markerName setMarkerSizeLocal [1.3, 1.3];
// 		_markerName setMarkerColorLocal "ColorBlack";
// 		_markerName setMarkerTextLocal _markerName;
// 		createVehicle ["Flag_Burstkoke_inverted_F", _x, [], 0, "CAN_COLLIDE"];
// 		uiSleep 5;
// 		player setPos _x;
// 		hint _markerName;
// 	} forEach _array;
// };

switch (_caseType) do {
	case ("initCapture"): {
		SRV_dominationEventFlagMovedCount = 0;

		// Force the pot to the starting value here too, since the UPDATE at the bottom of this case only runs after a full event cycle completes.
		[format ["UPDATE gangs SET bank='%1' WHERE id='%2'", _startingPot, _domGangBankID], 1] call RDB_fnc_asyncCall;

		//Location config
		private _dominationID = selectRandom [0,1];

		SRV_dominationID = _dominationID;
		publicVariable "SRV_dominationID";

		private _locationConfig = switch (_dominationID) do {
			case 0: { //Sofia
				[
					[[27961.1,22327.5,0.0698533],[27277.5,22357.3,0],[27544.1,22134.8,0.0698528],[27018.9,22045.6,4.81745],[26673.3,22314.8,0.373989],[26745.5,22601,1.08893],[27068,23122,0.0698528],[27444.9,22948.2,0.600584],[27871,22796.2,0.497313]],
					[27281.6,22555.3,0],
					[[26420.9,22103.6,0.00138855],[26727.5,23389.1,0.00144005],[28251.2,23915.2,0.0016489],[28447.5,22078.1,-2.10501],[27178.9,21208.9,0.00143051],[26741.9,21758,0.00140762]]
				]
			};

			case 1: { //Panagia
				[
					[[22289.4,8372.22,0.570344],[22193.1,7098.09,0],[22705.2,6921.58,-0.146762],[21753.7,8158.66,0.111597],[21669,7795.31,0.0802946],[21728.6,7456.37,0.158465],[22248,7504.45,1],[22658.3,7802.85,0],[22073.2,8001.82,1.11854]],
					[22280.6,7630.17,0],
					[[20951.2,7808.65,0.00118065],[21796.2,9077.83,-1.44171],[23062.5,8075.47,-1.67823],[23596.6,6971.55,-2.19634],[22139.2,6591.5,-2.53322]]
				]
			};

			case 2: { //Drug
				[
					[[11495.3,12959,0.29022],[12543.6,13008.8,0],[13345,13386,0],[12030.8,12328.2,0],[11745.1,13604.9,0],[11055.6,13313.2,0],[12613.1,13655.2,0],[12015.7,13195,0],[12549.6,13594.9,0]],
					[12830.6,13391.3,-0.00422478],
					[[10013.5,12762,0.00159454],[10908.2,14024.5,0.00172424],[12608.6,13977,-1.93379],[14680.9,13206.2,-2.12784],[14395.8,12543.7,-2.29759],[13324.4,12765.5,-1.68783],[12613,11959.1,-1.57782]]
				]
			};

			case 3: {  //Arms
				[
					[[10387.8,8737.2,0],[9565.92,9236.32,0],[8909.31,7485.57,0],[10092.4,7723.44,0],[11549,7044.91,0],[13801.8,6385.48,0.228485],[12568.7,8465.94,0],[12292.4,8882.91,0],[11205.3,8718.36,0],[11739.2,9307.49,-0.165432]],
					[10997.5,8688.63,0],
					[[10362.7,11353.4,0.00162458],[11597.4,11297.1,0.0017221],[13168,10554.1,-1.9854],[15164.8,5693.44,-2.09957],[6943.18,6245.43,-2.36414],[8601.29,9252.91,-1.96564]]
				]
			};
		};

		_locationConfig params [
			["_dominationPossibleFlagLocations", [], [[]]],
			["_centerPoint", [], [[]]],
			["_polygonDomination", [], [[]]]
		];

		// Hide cartel flags
		{
			_x params ["_flag", "_marker","_area"];
			if ((_flag distance _centerPoint) < 3000) then {
				_flag hideObjectGlobal true;
				_marker setMarkerAlpha 0;
				_area setMarkerAlpha 0;
			};
		} forEach [[arms_flag, "arms_cartel", "arms_area"], [drug_flag, "drug_cartel" ,"drug_area"], [oil_flag, "oil_cartel", "oil_area"], [wongs_flag, "wongs_cartel" ,"wongs_area"]];

		// unlock housing
		private _houseConfig = ["getHouses"] call life_fnc_houseConfig;
		private _buildingsInPolygon = [];
		{
			if (((typeOf _x) in _houseConfig) && (_x inPolygon _polygonDomination)) then {
				_buildingsInPolygon pushBack _x;
			};
		} forEach (nearestObjects [_centerPoint, ["house"], 3000]); // Adjust radius as needed

		{
			private _doorCount = getNumber(configFile >> "CfgVehicles" >> (typeOf _x) >> "numberOfDoors");
			for "_i" from 1 to _doorCount do {
				_x setVariable [format ["bis_disabled_Door_%1", _i], 0, true];
				_x animate [format ["Door_%1_rot", _i], 0];
			};
			_x setVariable ["ga_locked", false,true];
		} forEach _buildingsInPolygon;


		// Extend server time if needed based on capture time + safety time || 5400 seconds needed
		if ((serverCycleLength - (serverTime - serverStartTime)) <= (_captureTime + 800))  then {
			serverHardReboot = true;
			serverCycleLength = (((1.83 * 60) * 60) + 15) + (serverTime - serverStartTime);
			[1, "<t align='center'><t align='center' size='1.2' color='#ff0000'>Server Restart</t><br />The server restart time has been adjusted and will reboot for maintenance in <t color='#ff0000'>1 hour and 50 minutes</t>! We recommend that you press Y and click ""SYNC DATA"". THIS WILL BE A HARD RESTART, so you will need to join the server again from the server selection screen. You are on Asylum Redux."] remoteExecCall ["life_fnc_broadcast", -2];
			format ["-SERVER- adjusted the server restart for Domination Event, Mode: Hard 1 hour and 50 minute(s)."] call TON_fnc_diagLog;
			uiSleep 10;
			publicVariable "serverCycleLength";
		};

		format ["-DOMEVENTSRV- -LOGGED(%1)- Domination Event Capture Event Started", ASY_Server] call A3Log;

		["important_alert", ["1499966014085926915", format ["Server %1 - Domination Started!", ASY_Server], format ["The Domination Event has started on Server %1! If you're not already on the server, now's the time to join! Hit 9 in-game to get teleported to the event.", ASY_Server], "00FF00"]] call DiscordEmbedBuilder_fnc_buildCfg;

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


		{
			_x enableSimulation false;
			_x allowDamage false;
			_x setVariable ["ga_domination_doubleRewards", false, true];
			_x setVariable ["ga_domination_ticksLeft", _flagStartingPoints, true];

			_x setFlagTexture "images\asylum_logo.jpg";

			private _xMarker = createMarkerLocal [format ["domination_cap_%1", _forEachIndex + 1], getPos _x];
			private _xMarkerName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] select _forEachIndex;
			_xMarker setMarkerTextLocal _xMarkerName;
			_xMarker setMarkerTypeLocal "mil_triangle";
			_xMarker setMarkerColorLocal "ColorRed";
			_xMarker setMarkerAlpha 1;
		} forEach domination_flags;

		private _rebels = switch (_dominationID) do {
			case 0: {"dominationEventSofia"};
			case 1: {"dominationEventPanagia"};
			case 2: {"dominationEventDrug"};
			case 3: {"dominationEventArms"};
		};

		SRV_dominationEvent = [true, domination_flags, [], _dominationPossibleFlagLocations, _polygonDomination, _strifeDomination];
		publicVariable "SRV_dominationEvent";

		if (_strifeDomination) then {
			["initLoop"] call TON_fnc_SRVHandleStrifeVehicles;
		};

		[_rebels] call TON_fnc_setupSafeRebels;

		//Turn off SRT if on from rebel
		SRV_SRTActive = [false,[]];
		publicVariable "SRV_SRTActive";
		{_x setVariable ["ga_srtActive",false,true]} forEach (allPlayers select {_x getVariable ["ga_srtActive",false]});

		uiSleep 1;


		//Enable for Dom
		SRV_SRTActive = [true,[]];
		publicVariable "SRV_SRTActive";

		createMarkerLocal ["domevent_zone", _centerPoint];
		"domevent_zone" setMarkerShapeLocal "ICON";
		"domevent_zone" setMarkerTypeLocal "Contact_dot1";
		"domevent_zone" setMarkerSizeLocal [1.3, 1.3];
		"domevent_zone" setMarkerColorLocal "ColorBlack";
		"domevent_zone" setMarkerText "Domination Event in Progress";


		["initMessages"] remoteExec ["life_fnc_initDominationEvent", civilian];
		["initPolygon"] remoteExec ["life_fnc_initDominationEvent", west];
		["initPolygon"] remoteExec ["life_fnc_initDominationEvent", independent];

		private _startTime = serverTime;
		private _gangsData = SRV_dominationEvent select 2;
		private _flags = SRV_dominationEvent select 1;
		private _maxPlayersInZone = 8;
		private _pointCapReached = false;

		while {(_startTime > serverTime - _captureTime) && !_pointCapReached} do {

			private _gangsOwningFlag = [];

			{
				_x getVariable ["ga_domEvent_data", [-1, "Uncontrolled"]] params [
					["_gangID", -1, [0]],
					["_gangName", "Uncontrolled", [""]]
				];

				private _hotzone = _x getVariable ["ga_domination_doubleRewards", false];

				private _tickCount = _x getVariable ["ga_domination_ticksLeft", _flagStartingPoints];

				if (_gangID == -1) then { continue };

				_gangsOwningFlag pushBackUnique _gangID;

				private _index = _gangsData findIf {_gangID isEqualTo (_x select 0)};

				if (_index == -1) then {
					_gangsData pushBack [_gangID, _gangName, 0];
				} else {
					private _storedData = _gangsData param [_gangsData findIf {_gangID isEqualTo (_x select 0)}];
					private _storedPoints = _storedData select 2;

					// Anti-zerg: count this gang's players inside the domination zone
					private _gangPlayersInZone = {
						(side _x isEqualTo civilian) &&
						!(_x getVariable ["ga_restrained", false]) &&
						(((_x getVariable ["gang_data", [-1]]) select 0) isEqualTo _gangID) &&
						((getPosATL _x) inPolygon _polygonDomination)
					} count allPlayers;

					private _pointsThisTick = if (_hotzone) then {_tickAmount * 2} else {_tickAmount};
					private _newTickCount = _tickCount - _pointsThisTick;
					_x setVariable ["ga_domination_ticksLeft", _newTickCount, true];

					if (_gangPlayersInZone > _maxPlayersInZone) then {
						if (_storedPoints <= _gangPlayersInZone) then {
							_gangsData set [_index, [_gangID, _gangName, 0]];
						} else {
							_gangsData set [_index, [_gangID, _gangName, _storedPoints - _gangPlayersInZone]];
						};
					} else {
						_gangsData set [_index, [_gangID, _gangName, _storedPoints + _pointsThisTick]];
					};
				};

			} foreach domination_flags;

			// Anti-zerg: gangs that don't currently own any flag still bleed banked points if they're over cap in the zone
			{
				_x params ["_gangID", "_gangName", "_storedPoints"];

				if !(_gangID in _gangsOwningFlag) then {
					private _gangPlayersInZone = {
						(side _x isEqualTo civilian) &&
						!(_x getVariable ["ga_restrained", false]) &&
						(((_x getVariable ["gang_data", [-1]]) select 0) isEqualTo _gangID) &&
						((getPosATL _x) inPolygon _polygonDomination)
					} count allPlayers;

					if (_gangPlayersInZone > _maxPlayersInZone) then {
						private _newPoints = if (_storedPoints <= _gangPlayersInZone) then {0} else {_storedPoints - _gangPlayersInZone};
						_gangsData set [_forEachIndex, [_gangID, _gangName, _newPoints]];
					};
				};
			} forEach _gangsData;

			SRV_dominationEvent set [2, _gangsData];
			publicVariable "SRV_dominationEvent";

			// Auto-end the event once a gang reaches the point cap
			_pointCapReached = (_gangsData findIf {(_x select 2) >= _pointCap}) != -1;

			["handleFlagMoving"] spawn TON_fnc_SRVdominationEvent;
			["storeTaxedMoney"] spawn TON_fnc_govSystemSRV;
			["storeDominationPot"] spawn TON_fnc_govSystemSRV;

			_queryBank = format ["SELECT bank FROM gangs WHERE id='%1'", _domGangBankID];
			_queryBankResult = [_queryBank, 2] call RDB_fnc_asyncCall;

			if (_queryBankResult isNotEqualTo SRV_dominationPot) then {
				SRV_dominationPot = _queryBankResult;
				publicVariable "SRV_dominationPot";
			};

			uiSleep 20;
		};

		SRV_dominationEvent set [0, false];
		publicVariable "SRV_dominationEvent";

		// Find our winner
		private _winningGang = [-1, "No gang", 0];
		{
			_x params ["_gangID", "_gangName", "_storedPoints"];
			if (_storedPoints > (_winningGang select 2)) then {
				_winningGang = _x;
			};
		} forEach (SRV_dominationEvent select 2);

		SRV_dominationWinner = _winningGang;
		private _gangID = _winningGang select 0;
		private _gangName = _winningGang select 1;
		private _pointsTotal = _winningGang select 2;

		private _winningGangMembers = [_gangID] call life_fnc_getOnlineMembers;

		private _nearbyParticipants = ([_gangID] call life_fnc_getOnlineMembers) + (allPlayers select {_x inPolygon _polygonDomination && alive _x && side _x isEqualTo civilian});
		private _nearbyParticipants = _nearbyParticipants arrayIntersect _nearbyParticipants;

		[format ["%1 has conquered the Domination Event of Altis! With a total amount of points of %2", _gangName, _pointsTotal], "dom_event_long"] remoteExec ["life_fnc_handleMessage", civilian];
		[4, format ["%1 has conquered the Domination Event of Altis", _gangName]] remoteExec ["life_fnc_broadcast", civilian];

		[objNull, "fortressEnding", true] remoteExec ["life_fnc_playSound", _nearbyParticipants];
		[_centerPoint, 30, {true}, format ["%1 Has Conquered The Domination Event Of Altis", _gangName], 500, 500, (random 360), 0] remoteExec ["life_fnc_uavCinematic", _nearbyParticipants];

		private _endReason = if (_pointCapReached) then {format ["Point Cap Reached (%1)", _pointCap]} else {"Timer Expired"};
		format ["-DOMEVENTSRV- -LOGGED(%1)- Domination Event Capture Event Ended. Reason: %2. Winners: (%3)(%4)", ASY_Server, _endReason, _gangID, _gangName] call A3Log;

		uiSleep 15;



		["dominationEndClient"] remoteExec ["life_fnc_initDominationEvent", civilian];
		["dominationEndClient"] remoteExec ["life_fnc_initDominationEvent", (allPlayers select {_x getVariable ["ga_srtActive",false]})];

		//Turn off SRT if on from rebel
		SRV_SRTActive = [false,[]];
		publicVariable "SRV_SRTActive";
		{_x setVariable ["ga_srtActive",false,true]} forEach (allPlayers select {_x getVariable ["ga_srtActive",false]});

		{
			_x hideObjectGlobal true;
		} foreach domination_flags;


		{
			_x params ["_flag", "_marker","_area"];
			_flag hideObjectGlobal false;
			_marker setMarkerAlpha 1;
			_area setMarkerAlpha 1;
		} forEach [
		// Captures
		[arms_flag, "arms_cartel", "arms_area"],
		[drug_flag, "drug_cartel" ,"drug_area"],
		[oil_flag, "oil_cartel", "oil_area"],
		[wongs_flag, "wongs_cartel" ,"wongs_area"]];

		["dominationEnded"] spawn TON_fnc_dominationStats;

		if ((_winningGang select 2) != 0) then {
			["payDomParticipants"] spawn TON_fnc_SRVdominationEvent;
			[2, 75] remoteExec ["life_fnc_updateRemoteStat", _winningGangMembers];
			[13, 1] remoteExec ["life_fnc_updateRemoteStat", _winningGangMembers];
			[150, true] remoteExec ["life_fnc_addInfamy", _winningGangMembers];
		};

		["cleanup"] call TON_fnc_setupSafeRebels;

		uiSleep 180;

		// Drop any stragglers that arrived after the payout flush, so a purchase in flight when the event flipped doesn't land on top of the next event's starting pot.
		SRV_dominationPotCache = 0;

		[format ["UPDATE gangs SET bank='%1' WHERE id='%2'", _startingPot, _domGangBankID], 1] call RDB_fnc_asyncCall;

	};
	case ("handleFlagMoving"): {
		private _bombEventActive = false;
		private _hardPointActive = false;
		private _hotZoneActive = false;
		private _dominationLength = 10800; // 3 hours

		{
			private _flagObject = _x;
				_flagObject getVariable ["ga_domEvent_data", [-1, "Uncontrolled"]] params [
				["_gangID", -1, [0]],
				["_gangName", "Uncontrolled", [""]]
			];

			private _timeToMoveFlag = ((_flagObject getVariable ["ga_domination_ticksLeft", _flagStartingPoints]) <= 0);
			private _flagIndex = domination_flags find _flagObject;
			private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [_flagIndex, "Capture Point"];

			if (_timeToMoveFlag) then {

				SRV_dominationEventFlagMovedCount = SRV_dominationEventFlagMovedCount + 1;

				private _hotZoneActive = (SRV_dominationEventFlagMovedCount in [5, 20]);
				private _hardPointActive = (SRV_dominationEventFlagMovedCount in [1, 25]);
				private _bombEventActive = (SRV_dominationEventFlagMovedCount in [15]);

				private _extra = switch (true) do {
					case (_hardPointActive): {" A Hardpoint will be activated at this flag!"};
					case (_hotZoneActive): {" A Hotzone will be activated at this flag, with 600 points!"};
					case (_bombEventActive): {" A KOTH will be placed at this flag!"};
					default {""};
				};

				// Find empty pos
				private _emptyLocation = [];
				{
					if ((_x nearObjects ["Flag_Burstkoke_inverted_F", 150]) isEqualTo []) then {_emptyLocation = _x;};
				} forEach (SRV_dominationEvent select 3) call BIS_fnc_arrayShuffle;

				// If its a hardpoint, 600 points
				private _amountToStart = if (_hotZoneActive) then {(_flagStartingPoints * 2)} else {_flagStartingPoints};

				// Create our new flag
				private _newFlag = objNull;
				switch (_flagObject) do {
					case (domination_flags select 0): {
						deleteVehicle domination_flag_1;
						domination_flag_1 = createVehicle ["Flag_Burstkoke_inverted_F", _emptyLocation, [], 0, "CAN_COLLIDE"];
						_newFlag = domination_flag_1;
						domination_flags set [_flagIndex, _newFlag];
						publicVariable "domination_flags";
					};
					case (domination_flags select 1): {
						deleteVehicle domination_flag_2;
						domination_flag_2 = createVehicle ["Flag_Burstkoke_inverted_F", _emptyLocation, [], 0, "CAN_COLLIDE"];
						_newFlag = domination_flag_2;
						domination_flags set [_flagIndex, _newFlag];
						publicVariable "domination_flags";
					};
					case (domination_flags select 2): {
						deleteVehicle domination_flag_3;
						domination_flag_3 = createVehicle ["Flag_Burstkoke_inverted_F", _emptyLocation, [], 0, "CAN_COLLIDE"];
						_newFlag = domination_flag_3;
						domination_flags set [_flagIndex, _newFlag];
						publicVariable "domination_flags";

					};
					case (domination_flags select 3): {
						deleteVehicle domination_flag_4;
						domination_flag_4 = createVehicle ["Flag_Burstkoke_inverted_F", _emptyLocation, [], 0, "CAN_COLLIDE"];
						_newFlag = domination_flag_4;
						domination_flags set [_flagIndex, _newFlag];
						publicVariable "domination_flags";
					};
				};

				_newFlag enableSimulation false;
				_newFlag allowDamage false;
				[_newFlag, (_dominationLength + 300)] call TON_fnc_setCleanTime;
				_newFlag setFlagTexture "images\asylum_logo.jpg";

				switch (true) do {
					case (_hotZoneActive): {
						["hotzoneEvent", getPosATL _newFlag, [_newFlag]] spawn TON_fnc_SRVdominationCaptureEvents;
					};
					case (_hardPointActive): {
						["hardpointEvent", getPosATL _newFlag, [_newFlag]] spawn TON_fnc_SRVdominationCaptureEvents;
					};
					case (_bombEventActive): {
						["defuseBombEvent", getPosATL _newFlag, [_newFlag]] spawn TON_fnc_SRVdominationCaptureEvents;
					};
					default {};
				};

				[format ["%1 has moved to a new location!%2", _defaultFlagName, _extra], "domination"] remoteExec ["life_fnc_handleMessage", allPlayers select {(side _x == civilian) && (getPlayerUID _x in SRV_dominationPlayers)}];

				// Update marker
				private _xMarkerIDX = (domination_flags find _newFlag) + 1;
				private _xMarker = format ["domination_cap_%1", _xMarkerIDX];
				_xMarker setMarkerTextLocal _defaultFlagName;
				_xMarker setMarkerPos (getPos _newFlag);

				// Uncap flag
				_newFlag setVariable ["ga_domEvent_data", [-1, "Unknown", grpNull], true];
				_newFlag setVariable ["ga_domination_ticksLeft", _amountToStart, true];
			};
		} forEach domination_flags;

		SRV_dominationEvent set [1, domination_Flags];
		publicVariable "SRV_dominationEvent";
	};
	case ("payDomParticipants"): {
		private _totalPoints = 0;
		{
			_x params ["_gangID", "_gangName", "_storedPoints"];
			_totalPoints = _totalPoints + _storedPoints;
		} forEach (SRV_dominationEvent select 2);

		// Banks anything bought since the last 20s tick before reading the pot; called rather than spawned so it finishes before the SELECT below runs.
		["storeDominationPot"] call TON_fnc_govSystemSRV;

		([format ["SELECT bank FROM gangs WHERE id='%1'", _domGangBankID], 2] call RDB_fnc_asyncCall) params [
			["_domBankAmount", 0, [0]]
		];

		private _dominationTop3Bonus = [750000, 500000, 250000]; // 1st, 2nd, 3rd

		// Sort the array one more time before finding winners...

		private _gangPointsPool = SRV_dominationEvent select 2;
		_gangPointsPool = +[_gangPointsPool, [], {_x select 2}, "DESCEND"] call life_fnc_sortArray;

		{
			_x params ["_gangID", "_gangName", "_storedPoints"];
			if (_storedPoints >= 250) then {

				// Payout is total pot / total points * points earned, with a 100-point minimum to earn anything. The 10 mil starting pot for an event that runs 3x a week is comparable to the daily amount of money generated in-game from normal money making.
				private _onlineMembers = [_gangID] call life_fnc_getOnlineMembers;
				private _participatedMembersUIDs = [_gangID] call TON_fnc_getGangParticipants;
				private _participatedMemberCount = if ((count _participatedMembersUIDs) isEqualTo 0) then {1} else {count _participatedMembersUIDs};

				if (_participatedMemberCount >= 1) then {

					private _cashAmountEarned = (_domBankAmount / _totalPoints) * _storedPoints;
					private _bonusCash = if (_forEachIndex in [0,1,2]) then {(_dominationTop3Bonus select (_forEachIndex))} else {50000}; //50k Gang Participation
					private _cashAmountEarned = _cashAmountEarned + _bonusCash;
					private _splitMoney = round (_cashAmountEarned / _participatedMemberCount);

					{
						private _xUID = _x;

						// Get name
						private _findStatIDX = SRV_dominationStats findIf {(_x param [0, "Error UID"]) isEqualTo _xUID};

						if (_findStatIDX isNotEqualTo -1) then {
							(SRV_dominationStats param [_findStatIDX, []]) params [
								["_xPlayerUID", "", [""]],
								["_xPlayerName", "", [""]],
								["_xPlayerGang", "", [""]],
								["_xPlayerGangID", -1, [0]]
							];

							[format ["CALL insertLog('%1','%2','%3','%4','%5')", _xUID, _xPlayerName, "-DOMINATIONPAY-", format ["Gang: (%1) %2 contributed to a $%3 gang bank payout for playing %4s Domination", _xPlayerGangID, _xPlayerGang, [_splitMoney] call life_fnc_numberText, ASY_DayName], ASY_Server], 1] spawn RDB_fnc_asyncCall;
							[_xUID, _xPlayerName, _xPlayerGang, _xPlayerGangID, "moneyearned", _splitMoney] call TON_fnc_dominationStats;
						};
					} forEach _participatedMembersUIDs;

					// Pay the gang bank directly instead of splitting cash to individual player mailboxes
					[3, [_gangID, (domination_flags select 0), round _cashAmountEarned, 0, 0, "Domination Event"]] spawn TON_fnc_gangBank;

					private _extraText = if (_bonusCash isNotEqualTo 0) then {format [" including a bonus of $%1 for placing #%2", [_bonusCash] call life_fnc_numberText, _forEachIndex + 1]} else {""};
					[format ["Your gang: %1, has received $%2%3 to the gang bank! You have earned %4 out of %5 total Domination points!", _gangName, [_cashAmountEarned] call life_fnc_numberText, _extraText, [_storedPoints] call life_fnc_numberText, [_totalPoints] call life_fnc_numberText], "domination"] remoteExec ["life_fnc_handleMessage", _onlineMembers];

					if (_gangID isEqualTo ((SRV_dominationWinner select 0))) then {
						{
							[format ["UPDATE stats SET dominationwon=dominationwon+1 WHERE playerid='%1'", _x], 1] call RDB_fnc_asyncCall;
						} forEach _participatedMembersUIDs;

						[format ["UPDATE dominationcfg SET lastdom_winners='%1'", [_participatedMembersUIDs] call RDB_fnc_mresArray], 1] call RDB_fnc_asyncCall;
					};

					// log game for gang
					private _placedPosition = _forEachIndex + 1; // Don't need to + 1 since the first index is the pot.
					private _wonDomination = if (_placedPosition isEqualTo 1) then {"won"} else {"lost"};
					private _wonDominationNumber = if (_placedPosition isEqualTo 1) then {1} else {0};

					([_gangID] call TON_fnc_getGangStats) params [
						["_xGangKills", 0, [0]],
						["_xGangDeaths", 0, [0]],
						["_xGangRips", 0, [0]],
						["_xGangHeadshots", 0, [0]],
						["_xGangHeadshotPercent", 0, [0]],
						["_xGangKD", 0, [0]]
					];

					[format ["CALL insertLog('%1','%2','%3','%4','%5')", (str _gangID), _gangName, "-DOMINATIONGANGSTATS-", format ["placed #%1 on %2s Domination on %3, Zone ID: %4, Cash Earned: $%5, Total Players: %6, Kills: %7, Deaths: %8, KD: %9, Headshots: %10, Headshot Percent: %11%13, Rips: %12", _placedPosition, ASY_DayName, ASY_worldName, SRV_dominationID, [_cashAmountEarned] call life_fnc_numberText, _participatedMemberCount, _xGangKills, _xGangDeaths, _xGangKD, _xGangHeadshots, _xGangHeadshotPercent, _xGangRips, "%"], ASY_Server], 1] spawn RDB_fnc_asyncCall;

					private _insertQuery = format ["INSERT INTO dominationgangstatsweekly (gangid, name, placed, money_won, points_earned, points_total, pot_total, won, map, zoneid) VALUES('%1','%2','%3','%4','%5','%6','%7','%8','%9','%10')", _gangID, [_gangName] call RDB_fnc_mresString, _placedPosition, _cashAmountEarned, _storedPoints, _totalPoints, _domBankAmount, _wonDomination, ASY_worldName, _dominationLocationID];
					[_insertQuery, 1] call RDB_fnc_asyncCall;

					private _queryResult = [format ["SELECT gangid FROM dominationgangstats WHERE gangid='%1'", _gangID], 2, true] call RDB_fnc_asyncCall;
					if (_queryResult isEqualTo []) then {
						[format ["INSERT INTO dominationgangstats (gangid, name, money_won, points_earned, won, firstseen, lastseen) VALUES('%1', '%2', '%3', '%4', '%5', NOW(), NOW())", _gangID, [_gangName] call RDB_fnc_mresString, _cashAmountEarned, _storedPoints, _wonDominationNumber], 1] call RDB_fnc_asyncCall;
					} else {
						[format ["UPDATE dominationgangstats SET name='%2', money_won=money_won+%3, points_earned=points_earned+%4, won=won+%5, lastseen=NOW() WHERE gangid='%1'", _gangID, [_gangName] call RDB_fnc_mresString, _cashAmountEarned, _storedPoints, _wonDominationNumber], 1] call RDB_fnc_asyncCall;
					};
				};
			};
			uiSleep 0.25;
		} forEach _gangPointsPool;
	};
};