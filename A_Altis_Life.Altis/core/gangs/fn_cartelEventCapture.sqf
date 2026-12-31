// Author: WitZ
// File: fn_cartelEventcapture.sqf
// Description: Capture the flag!
params [
	["_flag", objNull, [objNull]]
];

if (life_gang_data isEqualTo []) exitWith {};
if (isNil "SRV_cartelEvent") exitWith {};
if (isNull _flag) exitWith {};

if !(SRV_cartelEvent select 0) exitWith {["The capture point cannot be capped yet!", "basic"] spawn life_fnc_handleMessage;};

if (life_cartelEventCapturingFlag) exitWith {};

(_flag getVariable ["ga_cartelevent_data", [-1, "Unknown"]]) params [
    ["_gangID", -1, [0]],
    ["_gangName", "Unknown", [""]]
];

life_gang_data params [
    ["_playerGangID", 0, [0]],
    ["_playerGangName", "Unknown", [""]]
];

if (_gangID isEqualTo _playerGangID) exitWith {["Your gang is already in control of the capture point.", "basic"] spawn life_fnc_handleMessage;};
if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't take this capture point without a weapon.", "basic"] spawn life_fnc_handleMessage;};

life_cartelEventCapturingFlag = true;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;

private _increment = 1;
private _totalTime = 7;
private _currentPoint = 0;
private _loopDelay = _totalTime / floor(100 / _increment);
private _defaultFlagName = "Capture Point";
private _text = format ["Capturing %1", _defaultFlagName];

// Start progress bar
private _startCount = 0;
_progressBar progressSetPosition _startCount;
_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

// Animate progress bar and return result
private _isSuccess = for "_i" from 0 to 1 step 0 do {
    uiSleep _loopDelay;

    if (isNull _progressBar) exitWith {["You have failed to cap!", "basic"] spawn life_fnc_handleMessage; false};

    _currentPoint = (progressPosition _progressBar) + (_increment / 100);
    _progressBar progressSetPosition _currentPoint;
    _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

    // Check to exit
    private _pos = getPosATL _flag;

	if (isNil "SRV_cartelEvent") exitWith {false};
    if (player distance _pos > 12 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {false};
    if !(isNull objectParent player) exitWith {false};
    if (_currentPoint >= 1) exitWith {true};

    false;
};

life_cartelEventCapturingFlag = false;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

if !(_isSuccess) exitWith {};

private _warzonePlayers = allPlayers select {((getPosATL _x) inPolygon life_warzonePoly) || ((getPosATL _x) inPolygon life_drugPenPoly)};
private _allGangMembers = _warzonePlayers select {(_x getVariable ["gang_data", [-1]] select 0) isEqualTo (life_gang_data select 0)};

_flag setVariable ["ga_cartelevent_data", [_playerGangID, _playerGangName, group player], true];

"CartelEvent1" setMarkerText format ["%1 - %2", _defaultFlagName, _playerGangName];

[[5, format ["%1 has been captured by %2!", _defaultFlagName, _playerGangName]], "life_fnc_broadcast", _warzonePlayers] spawn life_fnc_MP;
[[format ["%1 has captured %2 for your gang. Your gang will be given 1 point every 20 seconds if this flag is under your control.", name player, _defaultFlagName], "shortwarning"], "life_fnc_handleMessage", _allGangMembers] spawn life_fnc_MP;

