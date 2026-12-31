// File: fn_dominationCapture.sqf
// Author:  Mr. Slick
// Description: Capture a flag point

params [
    ["_captureFlagObj", objNull, [objNull]]
];

if (life_gang_data isEqualTo []) exitWith {};
if !(SRV_dominationEvent select 0) exitWith {};
if (life_dominationCapturingFlag) exitWith {};

(_captureFlagObj getVariable ["ga_domEvent_data", [-1, "Unknown"]]) params [
    ["_gangID", -1, [0]],
    ["_gangName", "Unknown", [""]]
];


life_gang_data params [
    ["_playerGangID", 0, [0]],
    ["_playerGangName", "Unknown", [""]]
];

if (_gangID isEqualTo _playerGangID) exitWith {["Your gang is already in control of this capture point.", "basic"] spawn life_fnc_handleMessage;};
if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't take this capture point without a weapon.", "basic"] spawn life_fnc_handleMessage;};
if ((_captureFlagObj getVariable ["ga_domination_ticksLeft", 300]) <= 0) exitWith {["This capture point has run out of points! Wait for it to move!", "basic"] spawn life_fnc_handleMessage;};

life_dominationCapturingFlag = true;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;

private _increment = 1;
private _totalTime = 7;
private _currentPoint = 0;
private _loopDelay = _totalTime / floor(100 / _increment);
private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _captureFlagObj, "Capture Point"];
private _text = format ["Capturing %1", _defaultFlagName];
private _pos = getPosATL _captureFlagObj;

// Start progress bar
private _startCount = 0;
_progressBar progressSetPosition _startCount;
_progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

// Animate progress bar and return result
private _isSuccess = for "_i" from 0 to 1 step 0 do {

    // Loop delay
    uiSleep _loopDelay;

    // Error checks
    if (isNull _progressBar) exitWith {["You have failed to cap!", "basic"] spawn life_fnc_handleMessage; false};

    // Update current position
    _currentPoint = (progressPosition _progressBar) + (_increment / 100);

    // Update progress bar
    _progressBar progressSetPosition _currentPoint;
    _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

    // Check to exit
    private _checkToExit = !(SRV_dominationEvent select 0);
    private _pos = getPosATL _captureFlagObj;

    if (player inArea "domination_hardpoint") exitWith {["You cannot capture the hardpoint flag!", "basic"] spawn life_fnc_handleMessage; false};
    if (player distance _pos > 12 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {false};
    if (_checkToExit) exitWith {false};
    if ((_captureFlagObj getVariable ["ga_domination_ticksLeft", 300]) <= 0) exitWith {["This capture point has run out of points! Wait for it to move!", "basic"] spawn life_fnc_handleMessage; false};
    if !(isNull objectParent player) exitWith {false};
    if (_currentPoint >= 1) exitWith {true};

    false;
};

life_dominationCapturingFlag = false;

// [] spawn life_fnc_dominationMissionHardpoint;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

if !(_isSuccess) exitWith {};
private _allGangMembers = allPlayers select {((getPosATL _x) inPolygon life_polygonDomination) && (_x getVariable ["gang_data", [-1]] select 0) isEqualTo (life_gang_data select 0)};
private _gangMembersFlag = _allGangMembers select {_captureFlagObj distance2D _x <= 20};
private _warzonePlayers = allPlayers select {((getPosATL _x) inPolygon life_polygonDomination)};

// Set flag data
_captureFlagObj setvariable ["ga_domEvent_data", [life_gang_data select 0, life_gang_data select 1], true];

private _xMarkerIDX = (domination_flags find _captureFlagObj) + 1;
private _xMarker = format ["domination_cap_%1", _xMarkerIDX];
_xMarker setMarkerText format ["%1 - %2", _defaultFlagName, _playerGangName];

[[3, format ["%1 has been captured by %2!", _defaultFlagName, _playerGangName]], "life_fnc_broadcast", allPlayers select {(side _x == civilian) && (getPlayerUID _x in SRV_dominationPlayers)}] spawn life_fnc_MP;
[[format ["%1 has captured %2 for your gang. Your gang will be given 10 points every 20 seconds this flag is under your control.", name player, _defaultFlagName], "shortwarning"], "life_fnc_handleMessage", _allGangMembers] spawn life_fnc_MP;

// Stat for domination captures
[[12, 1], "life_fnc_updateRemoteStat", _gangMembersFlag] spawn life_fnc_MP;

life_dominationStatCache pushBack [getPlayerUID player, profileName, (life_gang_data param [1, "No Gang"]), (life_gang_data param [0, -1]), "capture", 1];