// File: fn_handlePrisonBreak.sqf
// Author: Jesse "tkcjesse"
// Modes: 1 - Civilian Starting   2 - Cop Ending
params [
	["_mode", -1, [0]],
	["_player", objNull, [objNull]],
	["_pid", "", [""]],
	"_group"
];

if (_mode isEqualTo -1 || isNull _player || _pid isEqualTo "") exitWith {};
if ((SRV_prisonData select 1) && _mode isEqualTo 1) exitWith {};
if !(_pid isEqualTo (getPlayerUID _player)) then {
	//(format ["-PID SPOOF- Provided: %1 -- Server: %2", _pid, getPlayerUID _player]) call ASY_fnc_doLog;
};

uiSleep ceil(random 4);
uiSleep ceil(random 4);

if ((SRV_prisonData select 1) && _mode isEqualTo 1) exitWith {};
private _robbers = allPlayers select {alive _x && (_x distance getMarkerPos "corrections") <= 500 && side _x isEqualTo civilian && !(_x getVariable ["ga_restrained", false]) && !(_x getVariable ["ga_arrested", false])};

switch (_mode) do {
	// Civilian Started Prison Break
	case 1: {
		if ((call life_fnc_copsOnline) < 4) exitWith {
			if !(remoteExecutedOwner isEqualTo 0) then {
				[1, "There needs to be at least 4 officers on-duty to start a prison break!"] remoteExec ["life_fnc_broadcast", remoteExecutedOwner];
			};
		};

		if ([] call life_fnc_activeFederalEvent) exitWith {};

		SRV_prisonData set [1, true];
		publicVariable "SRV_prisonData";

		// Community Event
		["activate"] spawn TON_fnc_communityEvent;

		private _PBPoly = [[16525.2,12983.6,0],[16213.3,13500.6,0],[16790.9,13858.6,0],[17181.8,13410.3,0]];

		private _robbers = allPlayers select {((getPos _x) inPolygon _PBPoly) && alive _x && !(_x getVariable ["ga_restrained", false]) && !(_x getVariable ["ga_arrested", false]) && side _x isEqualTo civilian};

		{["prison_break", _x] spawn TON_fnc_wantedAdd;} forEach _robbers;
		["Prison Break in Progress!", "prison_break", {(SRV_prisonData select 1)}] remoteExec ["life_fnc_handleMessage", _robbers];

		[0, format ["%1 has initiated a prison break!", name _player]] remoteExec ["life_fnc_broadcast",civilian];
		// [[0,1,2], format ["%1 has initiated a prison break!", name _player]] remoteExec ["life_fnc_broadcast",west];
		[_player, 0] spawn TON_fnc_requestSwat;

		life_prisonSoundSrc = createSoundSource ["Sound_Alarm", getMarkerPos "jail_marker2", [], 0];

		"corrections" setMarkerText "Prison [Break in Progress]";
		"corrections" setMarkerColor "ColorRed";

		[format ["%1 has initiated a prison break!", name _player], "copalert"] remoteExec ["life_fnc_handleMessage", west];

		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "corrections") <= 500 && side _x isEqualTo civilian && !(_x getVariable ["ga_arrested", false])}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Prison Break started. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

		private _timer = time + (60 * 10);
		waitUntil {uiSleep 0.5; (round(_timer - time) < 1) || !(SRV_prisonData select 1)};

		if !(SRV_prisonData select 1) exitWith {};

		[] remoteExec ["life_fnc_prisonBreakQuery",civilian];
		[[0, 1, 2], format ["The prison break has succeeded! The prisons security systems will be restored in 60 seconds."]] remoteExec ["life_fnc_broadcast", -2];
		life_prisonDispatch = -1;

		deleteVehicle life_prisonSoundSrc;
		uiSleep 1;
		life_prisonSoundSrc = objNull;

		// Count robbers and cops
		_robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "corrections") <= 500 && side _x isEqualTo civilian && !(_x getVariable ["ga_arrested", false])}) apply {getPlayerUID _x};
		_copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		["prisonsdone", 1] remoteExec ["life_fnc_statArrUpdate", _robbers];

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Prison Break was successful. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

		[350, true] remoteExec ["life_fnc_addInfamy", _robbers];

		// Consolation prestige for cops even though the break succeeded
		{
			[_x, 75, true] remoteExec ["life_fnc_addPrestige", _x];
		} forEach (call life_fnc_eventCops);

		uiSleep 60;

		"corrections" setMarkerText "Altis Maximum Security Prison";
		"corrections" setMarkerColor "ColorWEST";

		// set the last robbery active
		SRV_lastRobbery = serverTime;
		publicVariable "SRV_lastRobbery";

		private _newCopsRequiredNumber = (SRV_prisonData select 2);
		if ((SRV_prisonData select 2) < 7) then {
			_newCopsRequiredNumber = _newCopsRequiredNumber + 1;
		};
		SRV_prisonData = [serverTime, false, _newCopsRequiredNumber];
		publicVariable "SRV_prisonData";
	};

	// Cops Stop Prison Break
	case 2: {
		if !(SRV_prisonData select 1) exitWith {};

		deleteVehicle life_prisonSoundSrc;

		uiSleep 1;

		life_prisonSoundSrc = objNull;

		[[0, 1, 2], format ["The prison break has been quelled!"]] remoteExec ["life_fnc_broadcast", -2];
		life_prisonDispatch = -1;

		"corrections" setMarkerText "Altis Maximum Security Prison";
		"corrections" setMarkerColor "ColorWEST";

		// set the last robbery active
		SRV_lastRobbery = serverTime;
		publicVariable "SRV_lastRobbery";

		SRV_prisonData = [serverTime, false, (SRV_prisonData select 2)];
		publicVariable "SRV_prisonData";

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "corrections") <= 500 && side _x isEqualTo civilian && !(_x getVariable ["ga_arrested", false])}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Prison Break ended by APD. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

		// Reward cops
		private _cops = (call life_fnc_eventCops) select {(_x distance (getMarkerPos "Respawn_west") > 800) && ((_x distance getMarkerPos "corrections") < 2000)};
		private _robberCount = count _robbers;
		private _copCount = count _cops;
		private _copPayout = 5000 * _robberCount;

		if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0)) then {
			_copPayout = floor (_copPayout / _copCount);
			[2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
			[[0, 1], format ["You received $%1 for stopping the Prison Break.", [_copPayout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
		};

		{
			[_x, 150, true] remoteExec ["life_fnc_addPrestige", _x];
		} forEach (call life_fnc_eventCops);
	};
};
