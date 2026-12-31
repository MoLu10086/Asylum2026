// File: fn_captureBlackMarket.sqf
// Description: Take the flag at a black market drug house for your gang. Standing at the flag doesn't hand the zone over by itself; the first grab opens a contest window, and whoever holds the flag when it ends keeps the zone. The server re-checks everything; this only runs the bar and gives useful refusals.

params [
	["_flag", objNull, [objNull]]
];

if (isNull _flag) exitWith {};
if (life_action_in_use) exitWith {};
if (life_gang_data isEqualTo []) exitWith {["You need a gang to hold a drug house.", "basic"] spawn life_fnc_handleMessage;};
if !(alive player) exitWith {};
if (life_isDowned || {player getVariable ["ga_restrained", false]}) exitWith {};
if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You cannot take a black market without a weapon.", "basic"] spawn life_fnc_handleMessage;};

private _lockout = ["lockoutSeconds"] call life_fnc_blackMarketCfg;
private _duration = ["captureSeconds"] call life_fnc_blackMarketCfg;
private _zoneName = (["zone", (_flag getVariable ["ga_bmId", ""])] call life_fnc_blackMarketCfg) param [1, "This black market"];

(_flag getVariable ["ga_bmData", [-1, "Uncontrolled", -99999, -1, -1, "None"]]) params ["_owner", "_ownerName", "_ownedAt", "_contestEnd", "_leaderID", "_leaderName"];

private _myGang = life_gang_data select 0;

// Inside a window the flag is what matters, not who owns the place; outside one it's the other way round.
if (_contestEnd > -1 && {_leaderID isEqualTo _myGang}) exitWith {["Your gang has the flag here. Hold it until the timer runs out.", "basic"] spawn life_fnc_handleMessage;};

if (_contestEnd < 0 && {_owner isEqualTo _myGang}) exitWith {["Your gang already holds this one.", "basic"] spawn life_fnc_handleMessage;};

// Told how long is left rather than just that it's shut; minutes alone would read "0m" for the last stretch and look open when it isn't.
if (_contestEnd < 0 && {_owner > -1} && {(serverTime - _ownedAt) < _lockout}) exitWith {
	private _left = ceil (_lockout - (serverTime - _ownedAt));
	private _mins = floor (_left / 60);
	private _secs = _left - (_mins * 60);
	private _wait = if (_mins > 0) then {format ["%1m %2s", _mins, _secs]} else {format ["%1s", _secs]};

	[format ["%1 belongs to %2 and can be contested again in %3.", _zoneName, _ownerName, _wait], "basic"] spawn life_fnc_handleMessage;
};

life_action_in_use = true;

disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;

private _step = _duration / 100;
private _cP = 0.01;
private _success = false;
private _startPos = getPosATL player;

// fn_createProgressBar hands the bar back at 75% with placeholder text, so paint over it before the first tick lands.
_progressBar progressSetPosition _cP;
_progressText ctrlSetStructuredText parseText format ["<t size='0.925'>Taking %1 (1%2)...</t>", _zoneName, "%"];

for "_i" from 0 to 1 step 0 do {
	uiSleep _step;
	_cP = _cP + 0.01;

	_progressBar progressSetPosition _cP;
	_progressText ctrlSetStructuredText parseText format ["<t size='0.925'>Taking %1 (%2%3)...</t>", _zoneName, round (_cP * 100), "%"];

	if ((getPosATL player) distance _startPos > 10) exitWith {};
	if (!alive player || life_isDowned) exitWith {};
	if (player getVariable ["ga_restrained", false]) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (_cP >= 1) exitWith {_success = true};
};

[_control_group] call life_fnc_deleteProgressBar;
life_action_in_use = false;

if !(_success) exitWith {["You failed to take the black market.", "basic"] spawn life_fnc_handleMessage;};

// The server reads gang membership off the unit, and it is only pushed there when something needs it.
player setVariable ["gang_data", life_gang_data, true];

["capture", _flag] remoteExec ["TON_fnc_blackMarketSRV", 2];
