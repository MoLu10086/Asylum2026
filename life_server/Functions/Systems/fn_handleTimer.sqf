//	File: fn_handleTimer
//	Author: Jesse "tkcjesse"
//	Handle timers that should be server side due to potential player DC/etc
// SRV_evidence_status = robbery active, fence active, last fence time, last robbery time

if !(params [
	["_mode", -1, [0]],
	["_duration", -1, [0]]
]) exitWith {};

private _endTime = _duration + time;

switch (_mode) do {
	case 0: {
		// Disable Evidence Security Systems
		evidenceLaptop setVariable ["ga_laptopstatus", 2, true];
		"armory_fence" setMarkerTextLocal "Defense Systems [Disabling]";
		"armory_fence" setMarkerColor "ColorRed";

		SRV_evidence_status set [0, true];
		SRV_evidence_status set [3, serverTime];
		publicVariable "SRV_evidence_status";

		// Community Event
		["activate"] spawn TON_fnc_communityEvent;

		// Apply charge to robbers
		private _robbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && _x distance (getMarkerPos "armory_marker") <= 200 && side _x isEqualTo civilian};
		{["raiding_evidence_lockup", _x] spawn TON_fnc_wantedAdd} forEach _robbers;

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "armory_marker") <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Evidence Lockup Robbery started. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

		waitUntil {uiSleep 1; time >= _endTime || !(evidenceLaptop getVariable ["ga_laptopstatus", 2] isEqualTo 2)};
		if (time < _endTime) exitWith {};

		evidenceLaptop setVariable ["ga_laptopstatus", 3, true];
		SRV_evidence_status set [1, false];
		SRV_evidence_status set [3, serverTime];
		publicVariable "SRV_evidence_status";

		"armory_fence" setMarkerText "Defense Systems [Offline]";
		["The defense systems at the Evidence Lockup have been disabled!", "copalert"] remoteExec ["life_fnc_handleMessage", west];

		private _nearbyPlayers = ((getMarkerPos "armory_fence") nearEntities ["CAManBase", 200]) select {isPlayer _x && alive _x && side _x isEqualTo civilian};
		["The defense system has been disabled!", "basic"] remoteExec ["life_fnc_handleMessage", _nearbyPlayers];
	};

	case 1: {
		evidenceLaptop setVariable ["ga_laptopstatus", 1, true];

		SRV_evidence_status set [0, false];
		SRV_evidence_status set [3, serverTime];
		SRV_evidence_status set [1, true];
		publicVariable "SRV_evidence_status";

		"armory_fence" setMarkerText "Defense Systems [Online]";
		"armory_fence" setMarkerColor "ColorWEST";

		["The defense systems at the Evidence Lockup have been repaired!", "basic"] remoteExec ["life_fnc_handleMessage", -2];
	};

	case 2: {
		private _type = if (_duration > 900 && playerSide isEqualTo west) then [{"evidence_lockup_ext"}, {"evidence_lockup"}];
		private _type = if (_duration > 900 && playerSide isEqualTo civilian) then [{"civ_lockup_ext"}, {"civ_lockup"}];

		SRV_evidence_dome setVariable ["ga_bombPlanted", true, true];

		"armory_marker" setMarkerText "Robbery in Progress";
		"armory_marker" setMarkerColor "ColorRed";

		["An explosive device has been placed on the Evidence Lockup! Disable the device as soon as possible!", _type, {(SRV_evidence_status select 0)}] remoteExec ["life_fnc_handleMessage", west];
		private _nearbyPlayers = ((getMarkerPos "armory_marker") nearEntities ["CAManBase", 200]) select {isPlayer _x && alive _x && side _x isEqualTo civilian};
		["Keep the police away from the dome!", _type, {(SRV_evidence_status select 0)}] remoteExec ["life_fnc_handleMessage", _nearbyPlayers];

		waitUntil {uiSleep 1; time >= _endTime || !(SRV_evidence_dome getVariable ["ga_bombPlanted", false])};
		if (time < _endTime) exitWith {};
		if !(SRV_evidence_dome getVariable ["ga_bombPlanted", false]) exitWith {};

		SRV_evidence_dome setVariable ["ga_bombPlanted", false, true];
		SRV_evidence_dome setVariable ["ga_evidenceOpen", true, true];

		_nearbyPlayers = ((getMarkerPos "armory_marker") nearEntities ["CAManBase", 200]) select {isPlayer _x && alive _x && side _x isEqualTo civilian};
		["The Evidence Lockup has been breached!", "basic"] remoteExec ["life_fnc_handleMessage", _nearbyPlayers];
		["The Evidence Lockup has been breached!", "copalert"] remoteExec ["life_fnc_handleMessage", west];

		[] spawn TON_fnc_evidenceLoot;

		SRV_evidence_status set [3, serverTime];

		private _newCopsRequiredNumber = SRV_evidence_status select 4;
		if (SRV_evidence_status select 4 < 8) then {
			_newCopsRequiredNumber = _newCopsRequiredNumber + 1;
		};

		life_bank_robbed = [false, serverTime, _newCopsRequiredNumber];
		SRV_evidence_status set [4, _newCopsRequiredNumber];
		publicVariable "SRV_evidence_status";

		[600, true] remoteExec ["life_fnc_addInfamy", _nearbyPlayers];
	};

	case 3: {
		private _evidenceOpened = SRV_evidence_dome getVariable ["ga_evidenceOpen", false];
		if !(_evidenceOpened) exitWith {};

		private _nearbyPlayers = ((getMarkerPos "armory_marker") nearEntities ["CAManBase", 200]) select {isPlayer _x && alive _x};
		["The Evidence Lockup is being secured by the APD! The dome will be locked in 3 minutes", "basic"] remoteExec ["life_fnc_handleMessage", _nearbyPlayers];

		waitUntil {uiSleep 1; time >= _endTime};

		"armory_marker" setMarkerText "APD Evidence Lockup";
		"armory_marker" setMarkerColor "ColorWEST";

		private _doorCount = getNumber(configFile >> "CfgVehicles" >> (typeOf SRV_evidence_dome) >> "numberOfDoors");
		for "_i" from 1 to _doorCount do {
			SRV_evidence_dome setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
			SRV_evidence_dome animate [format ["Door_%1_rot", _i], 0];
		};

		SRV_evidence_dome setVariable ["ga_evidenceOpen", false, true];

		SRV_evidence_status set [0, false];
		SRV_evidence_status set [3, serverTime];
		publicVariable "SRV_evidence_status";

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "armory_marker") <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Evidence Lockup Robbery ended by APD (secured). Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

		// Reward cops
		private _cops = allPlayers select {side _x isEqualTo west && (_x distance (getMarkerPos "Respawn_west") > 800) && ((_x distance getMarkerPos "armory_marker") < 2000)};
		private _robbers = allPlayers select {alive _x && _x distance (getMarkerPos "armory_marker") <= 200 && side _x isEqualTo civilian && !(_x getVariable ["ga_restrained", false])};
		private _robberCount = count _robbers;
        private _copCount = count _cops;
        private _copPayout = 20000; // * _robberCount * _copCount;

        if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0)) then {
            [2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
            [[0, 1], format ["You received $%1 for stopping the Evidence Lockup Robbery.", [_copPayout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
        };
	};

	// Defuse
	case 4: {
		if !(SRV_evidence_dome getVariable ["ga_bombPlanted", false]) exitWith {};
		SRV_evidence_dome setVariable ["ga_bombPlanted", false, true];
		SRV_evidence_dome setVariable ["ga_evidenceOpen", false, true];

		SRV_evidence_status set [0, false];
		SRV_evidence_status set [3, serverTime];
		publicVariable "SRV_evidence_status";

		private _doorCount = getNumber(configFile >> "CfgVehicles" >> (typeOf SRV_evidence_dome) >> "numberOfDoors");
		for "_i" from 1 to _doorCount do {
			SRV_evidence_dome setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
			SRV_evidence_dome animateSource [format ["Door_%1_rot", _i], 0];
		};

		"armory_marker" setMarkerText "APD Evidence Lockup";
		"armory_marker" setMarkerColor "ColorWEST";

		["The attack on the APD Evidence Lockup has failed. The bomb was defused!", "basic"] remoteExec ["life_fnc_handleMessage", -2];

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "armory_marker") <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Evidence Lockup Robbery ended by APD (defused). Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

		// Reward cops
		private _cops = allPlayers select {side _x isEqualTo west && (_x distance (getMarkerPos "Respawn_west") > 800) && ((_x distance getMarkerPos "armory_marker") < 2000)};
		private _robbers = allPlayers select {alive _x && _x distance (getMarkerPos "armory_marker") <= 200 && side _x isEqualTo civilian && !(_x getVariable ["ga_restrained", false])};
		private _robberCount = count _robbers;
        private _copCount = count _cops;
        private _copPayout = 20000; // * _robberCount * _copCount;

        if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0)) then {
            [2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
            [[0, 1], format ["You received $%1 for stopping the Evidence Lockup Robbery.", [_copPayout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
        };
	};
};
