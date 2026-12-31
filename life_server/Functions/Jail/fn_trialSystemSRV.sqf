// Author: Mr. Slick
// File: fn_trialSystemSRV.sqf
// Description: Trial system serverside

params [
	["_caseType", "", [""]],
	["_trialData", [], [[]]]
];

if (_caseType isEqualTo "" || _trialData isEqualTo []) exitWith {};

switch (_caseType) do {
	case "startTrial": {

		_trialData params [
			["_jailedPlayer", objNull, [objNull]],
			["_bailAmount", -1, [0]]
		];

		// Gather 30 players to be invited for jury duty - only 12 max allowed in courtroom
		private _possibleJuryParticipants = allPlayers select {!(_x distance (getMarkerPos "respawn_west") < 1000) && side _x != west && !(player getVariable ["ga_restrained", false]) && !((group _x) isEqualTo (group _jailedPlayer)) && !((_jailedPlayer getVariable ["gang_data", [-123]] select 0) isEqualTo (_x getVariable ["gang_data", [-321]] select 0))};
		private _playersNeededToInvite = if (count (allPlayers select {side _x isEqualTo civilian}) >= 30) then {30} else {12};
		private _invitedToBeJury = [];
		private _trialStartTime = serverTime;

		SRV_trialPreviousDefenders pushBack (getPlayerUID _jailedPlayer);
		publicVariable "SRV_trialPreviousDefenders";

		if (_possibleJuryParticipants isEqualTo []) exitWith {
			uiSleep 3;
			[[0, 1, 2], "Your request for a trial was denied. Not enough players were online to invite to jury duty. Enjoy your stay!"] remoteExecCall ["life_fnc_broadcast", _jailedPlayer];
		};

		while {(count _invitedToBeJury) < _playersNeededToInvite && (count _possibleJuryParticipants) > 0} do {
			private _chosenPlayer = (selectRandom _possibleJuryParticipants);
			if !(_chosenPlayer in _invitedToBeJury) then {
				_invitedToBeJury pushBack _chosenPlayer;
				_possibleJuryParticipants = _possibleJuryParticipants - [_chosenPlayer];
			};
		};

		// Player for trial, jury members array, vote array, jury register started, trial is in court, jury is deliberating, verdict chosen
		SRV_trialData = [_jailedPlayer, [], [], true, false, false, ""];
		publicVariable "SRV_trialData";

		["juryInviteToTrial", [_jailedPlayer]] remoteExec ["life_fnc_trialSystem", _invitedToBeJury];

		waitUntil { uiSleep 3; (serverTime - _trialStartTime > 300 || (count (SRV_trialData select 1)) isEqualTo 12 || isNull _jailedPlayer || !(_jailedPlayer getVariable ["ga_arrested", false])) };

		// Not enought to players to start, exit out and pay
		if ((count (SRV_trialData select 1)) < 3 && (serverTime - _trialStartTime > 300) || isNull _jailedPlayer || !(_jailedPlayer getVariable ["ga_arrested", false])) exitWith {

			private _moneyEarned = 20000;
			private _juryMembers = (SRV_trialData select 1);

			[[0, 2], format ["The trial for which you were summoned has been cancelled. The convicted will serve their sentence. You have been awarded $%1 for answering your Summons.", [_moneyEarned] call life_fnc_numberText]] remoteExecCall ["life_fnc_broadcast", _juryMembers];
			[[2, _moneyEarned, "registeredForJuryDuty"], "life_fnc_adjustMoney",  _juryMembers, false] spawn life_fnc_MP;

			if (!isNull _jailedPlayer) then {
				[[0, 1, 2], "Your request for a trial was denied. Enjoy your stay!"] remoteExecCall ["life_fnc_broadcast", _jailedPlayer];
			};

			SRV_trialData = [objNull, [], [], false, false, false, ""];
			publicVariable "SRV_trialData";
		};

		// Spawn positions
		private _defendantPosition = switch (worldName) do {
			case "Altis": { [24980.7,16751.7,1.58393] };
		};
		private _juryPositions = switch (worldName) do {
			case "Altis": { [[24977.8,16744.4,3], [24981.1,16744.6,3], [24977.2,16742,3], [24982.1,16742.2,3]] };
		};

		// Save jury positions
		private _juryMembers = (SRV_trialData select 1);
		private _jurySavedPosArray = (_juryMembers select {!isNull _x}) apply {[_x, getPosATL _x]};

		// Init jury clientside
		{
			_x setDir 171.224;
			_x setPosASL (selectRandom _juryPositions);
		} forEach _juryMembers;
		["juryTrialStart", [_jailedPlayer, _bailAmount]] remoteExec ["life_fnc_trialSystem", _juryMembers];

		// Init defendant clientside
		["defendantTrialStart", [_jailedPlayer, [_defendantPosition, 180]]] remoteExec ["life_fnc_trialSystem", _jailedPlayer];

		// Trial has started in the courtroom
		SRV_trialData set [4, true];
		publicVariable "SRV_trialData";

		// Wait 3 minutes for defendants pleading case
		uiSleep 180;

		// Set jury is deliberating
		SRV_trialData set [5, true];
		publicVariable "SRV_trialData";

		// Send defendant back to jail
		_jailedPlayer setPosATL (getMarkerPos "jail_marker2");

		// Wait 2 minutes for jury to discuss
		uiSleep 120;

		// Find verdict
		private _chosenVerdict = "";
		private _notGuilty = (SRV_trialData select 2) select { !(_x isEqualTo "GUILTY") && !(_x isEqualTo "") };
		private _isGuilty = (SRV_trialData select 2) select {_x isEqualTo "GUILTY"};

		private _chosenVerdict = if (count _notGuilty > count _isGuilty) then {"INNOCENT"} else {"GUILTY"};

		// 33% chance player is free if has prominet tag
		private _isJuryCorrupt = if (((round random 100) <= 33) && ((_jailedPlayer getVariable ["ga_prefix", "Empty"]) isEqualTo "The Prominent %1")) then {true} else {false};
		private _chosenVerdict = if (_isJuryCorrupt) then {"INNOCENT"} else {_chosenVerdict};
		private _stringFormat = if (_chosenVerdict isEqualTo "INNOCENT") then {"NOT GUILTY"} else {"GUILTY"};

		// Teleport jury back to their original positions
		{
			_x params ["_xObj", "_xPos"];
			private _asy_pos = _xPos;
			private _asy_obj = _xObj;
			if (!isNull _asy_obj) then {
				_asy_pos set [2, (_asy_pos select 2) + 3];
				_asy_obj setPosATL _asy_pos;
			};
		} forEach _jurySavedPosArray;

		["trialEnded", [_jailedPlayer, "jailedPlayer", _stringFormat, _isJuryCorrupt]] remoteExec ["life_fnc_trialSystem", _jailedPlayer];
		["trialEnded", [_jailedPlayer, "juryPlayer", _stringFormat, _isJuryCorrupt]] remoteExec ["life_fnc_trialSystem", _juryMembers];

		// Pay jury
		private _moneyEarned = 20000;
		[[2, _moneyEarned, "payedForJuryDuty"], "life_fnc_adjustMoney", _juryMembers] spawn life_fnc_MP;

		SRV_trialData = [objNull, [], [], false, false, false, ""];
		publicVariable "SRV_trialData";
	};

	case "addJuryPlayer": {

		_trialData params [
			["_juryPlayer", objNull, [objNull]],
			["_addOrRemove", "", [""]]
		];

		if (isNull _juryPlayer) exitWith {};
		if (count (SRV_trialData select 1) isEqualTo 12) exitWith {};
		if (_addOrRemove isEqualTo "") exitWith {};

		if (_addOrRemove isEqualTo "add") then {
			(SRV_trialData select 1) pushBackUnique _juryPlayer;
		} else {
			(SRV_trialData select 1) deleteAt ((SRV_trialData select 1) find _juryPlayer);
		};

		// Trial has reached max 12 jury
		if (count (SRV_trialData select 1) isEqualTo 12) then {
			publicVariable "SRV_trialData";
		};
	};

	case "addJuryVote": {

		_trialData params [
			["_juryPlayer", objNull, [objNull]],
			["_verdictType", "", [""]]
		];

		if !(SRV_trialData select 3) exitWith {};
		if (isNull _juryPlayer) exitWith {};
		if (_verdictType isEqualTo "") exitWith {};

		(SRV_trialData select 2) pushBack _verdictType;
	};
};
