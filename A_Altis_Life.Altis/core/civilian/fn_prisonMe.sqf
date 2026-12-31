// File: fn_prisonMe.sqf
// Author Tonic
// Description: Once word is received by the server the rest of the jail execution is completed.

params [
	["_ret",[],[[]]],
	["_jailSpawn","jail_marker2",[""]],
	["_jailRelease","jail_release2",[""]]
];

_ret params [
	["_name","",[""]],
	["_PID","",[""]],
	["_crimes",createHashMap,[createHashMap]],
	["_bounty",1500,[0]]
];

// The server's sheet wins when it sent one; reading A_stats_crimes here could race the parole restore
private _charges = if ((count _crimes) > 0) then {_crimes} else {A_stats_crimes};
private _deathPenMinimum = 200000; // $200,000 to get death pen

private _jailTime = 0;

{
	private _chargeId = _x;
	private _chargeAmount = _y;

	if (_chargeAmount > 0) then {
		private _crimeTime = ["getChargeTime", _chargeId] call life_fnc_wantedChargesConfig;
		private _timeForCrime = _crimeTime * _chargeAmount;
		_jailTime = _jailTime + _timeForCrime;
	};
} forEach _charges;

if (_bounty isEqualTo 0) then {
	if (life_wantedAmount > 0) then {
		_bounty = life_wantedAmount;
	} else {
		_bounty = 1500;
	};
};

life_is_arrested set [0, 1];
life_is_arrested set [1, _bounty];
if ((life_is_arrested select 2) isEqualTo 0) then {life_is_arrested set [2, _jailTime]};
if ((life_is_arrested select 2) < 0) then {life_is_arrested set [2, 1]};

life_bail_paid = false;
life_breakout = false;
life_bail_amount = _bounty;

private _jailSpawnPos = [16713,13589.4,1.60656]; //  getMarkerPos _jailSpawn;
private _jailReleasePos = getMarkerPos _jailRelease;
player setPosATL _jailSpawnPos;

closeDialog 0;

["ALL"] call life_fnc_seizePlayerIllegalAction;
[5] call life_fnc_ClUpdatePartial;
[0] call life_fnc_virtItemCfg;

if !(isNil {player getVariable ["ga_blinded", nil]}) then {player setVariable ["ga_blinded", nil]};

removeVest player;
removeHeadgear player;
removeBackpack player;

private _asy_dmg = player;
_asy_dmg setDamage 0;

player forceAddUniform "U_C_Scientist";
[] spawn{
	uiSleep 0.5;
	[uniform player, "setIdx", 28] call life_fnc_clothingTextures;
};

private _bail = false;
private _toServeTime = selectMin [life_is_arrested select 2, 1500 * 1]; // Community goal 2 = 1800x.8
private _startTime = time;
life_jailReleaseTime = round (_startTime + _toServeTime);

// Sync jail time every 5 minutes
private _jailTimerSync = time + 300;

disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;
_progressText ctrlSetText "Time to collect";
_progressBar progressSetPosition 1;
private ["_timeRemaining","_isSeconds"];

while {(life_is_arrested select 0) isEqualTo 1} do {
	if (life_jailReleaseTime > time) then {
		_timeRemaining = toArray ([life_jailReleaseTime - time, "MM:SS"] call BIS_fnc_secondsToString);
		if ((_timeRemaining select 0) in [48]) then {_timeRemaining deleteAt 0};
		_isSeconds = (_timeRemaining select 0) in [48];
		_timeRemaining = toString _timeRemaining;

		_progressText ctrlSetText format ["Time remaining: %1 %2", _timeRemaining, if (_isSeconds) then {"seconds"} else {"minutes"}];
		_progressBar progressSetPosition (1 - ((time - _startTime) / (life_jailReleaseTime - _startTime)));
	};

	//if (!life_laser_inprogress && !(weapons player isEqualTo [])) then {removeAllWeapons player};
	if (time > life_jailReleaseTime) exitWith {};
	if (life_bail_paid) exitWith {_bail = true;};
	if ((SRV_prisonData select 1) && life_breakout) exitWith {};
	if !(isNull objectParent player) then {player action ["Eject", vehicle player]};
	if (life_wantedAmount isEqualTo 0) exitWith {};

	if (!((getPosATL player) inPolygon life_jailPoly) && !life_laser_inprogress && !(life_clientTrialData select 0)) then {
		systemChat "Stay within the confines of the yard!";
		player setPos (getMarkerPos "jail_marker_asylum");
	};

	if (_toServeTime > 0 && !(alive player)) exitWith {};

	asyv_thirst = 100;
	asyv_hunger = 100;
	[] call life_fnc_hudUpdate;

	if (time > _jailTimerSync) then {
		life_is_arrested set [2, life_jailReleaseTime - time];
		_jailTimerSync = time + 300;
		[5] call life_fnc_ClUpdatePartial;
		["prison_time", 300] call life_fnc_statArrUpdate;
	};
};

[_control_group] call life_fnc_deleteProgressBar;

waitUntil {!life_isDowned};

player setVariable ["ga_arrested", false, true];
life_is_arrested = [0,0,0];
life_jailReleaseTime = 99999;

[5] call life_fnc_ClUpdatePartial;
life_inv_shank = 0;
life_action_in_use = false;

[true] spawn life_fnc_loadGear;

switch (true) do {
	case (_bail): {
		life_bail_paid = false;
		["You have been released from prison.", "basic"] spawn life_fnc_handleMessage;
		[] call life_fnc_clearBounty;

		player setPosATL _jailReleasePos;
	};

	case (life_breakout): {
		life_breakout = false;
		["You have escaped from prison, you still retain your previous crimes and now have a count of escaping prison.", "basic"] spawn life_fnc_handleMessage;
		[["escaping_jail", player], "TON_fnc_wantedAdd", 2] spawn life_fnc_MP;
		[[0, format ["%1 has escaped from prison!", profileName]], "life_fnc_broadcast", west] spawn life_fnc_MP;
		uiSleep 2;
		player setPos (getMarkerPos "jail_release2");
	};

	case (alive player && !life_breakout && !_bail): {

		if ((life_wantedAmount >= _deathPenMinimum) && (SRV_governorData param [4, false]) && ((serverCycleLength - (serverTime - serverStartTime)) >= 300)) exitWith {
			["electricChair"] spawn life_fnc_govSystem;
		};

		["You have been released from prison.", "basic"] spawn life_fnc_handleMessage;
		[] call life_fnc_clearBounty;
		player setPosATL _jailReleasePos;
	};
};
