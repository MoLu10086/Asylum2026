// File: fn_dominationMissionHardpoint.sqf
// Author: Mr. Slick

private _captureFlagObj = domination_flags param [(SRV_dominationEvent select 1) findIf {(_x getVariable ["ga_domination_hardpoint", [false, -1, "Unknown", 0]]) param [0, false]}, objNull];

if (isNil {player getVariable "gang_data"}) then {
	player setVariable ["gang_data", life_gang_data, true];
};

if (!(SRV_dominationEvent select 0) || (player getVariable ["ga_restrained",false]) || !(isNull objectParent player)) exitWith {};
if (life_dominationCapturingFlag) exitWith {};

life_gang_data params [
    ["_playerGangID", 0, [0]],
    ["_playerGangName", "Unknown", [""]]
];

private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _captureFlagObj, "Capture Point"];
private _playerGroupMembers = units group player;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _titleText = _control_group controlsGroupCtrl 200;

// ..
private _cpRate = 0;
private _title = format ["You have entered the hardpoint for %1!", _defaultFlagName];
_titleText ctrlSetText _title;
_progressBar progressSetPosition 1;

while {player inArea "domination_hardpoint"} do {
	if !(alive player) exitWith {};
	if !(player inArea "domination_hardpoint") exitWith {};
	if (player getVariable ["ga_restrained", false]) exitWith {};
	if !(isNull objectParent player) exitWith {};
    if !(SRV_dominationEvent select 0) exitWith {};
	if (life_dominationCapturingFlag) exitWith {};

	if (isNull _control_group) then {
        _control_group = [] call life_fnc_createProgressBar;
        _progressBar = _control_group controlsGroupCtrl 100;
        _titleText = _control_group controlsGroupCtrl 200;
	};

	uiSleep 1;


    (_captureFlagObj getVariable ["ga_domination_hardpoint", [false, -1, "Unknown", 0]]) params [
        ["_isHardpointActive", false, [false]],
        ["_currentGangID", -1, [0]],
        ["_currentGangName", "Unknown", [""]],
        ["_currentGangCount", 0, [0]]
    ];

    if !(_isHardpointActive) exitWith {};

	private _nearbyPlayers = allPlayers select { isPlayer _x && isNull objectParent _x && _x inArea "domination_hardpoint" && side _x isEqualTo civilian && alive _x && !(_x getVariable ["gang_data", [0]] isEqualTo 0) };
	private _nearbyGangs = [];
	{ _nearbyGangs pushBackUnique [(_x getVariable ["gang_data", [0]] select 0), (_x getVariable ["gang_data", [0, ""]] select 1)] } forEach _nearbyPlayers;

	private _playerGroupMembers = units group player;
	private _groupGangIDs = _playerGroupMembers apply {_x getVariable ["gang_data", [0]] param [0, 0]};
	private _isContested = ((_nearbyGangs findIf {((_x select 0) isNotEqualTo -1) && !((_x select 0) in _groupGangIDs)}) isNotEqualTo -1);
	private _onlyUsInRadius = (((count _nearbyGangs) isEqualTo 1) && ((_nearbyGangs param [0, 0]) isEqualTo (_playerGangID)));
    private _ourHardpoint = (_currentGangID isEqualTo _playerGangID);
	private _ourGangCount = count (allPlayers select {(side _x isEqualTo civilian) && ((_x getVariable ["gang_data", [0]] select 0) isEqualTo _playerGangID) && (_x inArea "domination_hardpoint")});

    private _hardPointGangs = [[-1, "Unknown", 0]];
    private _hardPointWinningGang = [-1, "Unknown", 0];  // Gang ID, Gang Name, Player Count
    {
        _x params ["_xGangID", "_xGangName"];
		_playerCount = count (allPlayers select {(side _x isEqualTo civilian) && ((_x getVariable ["gang_data", [0]] select 0) isEqualTo _xGangID) && (_x inArea "domination_hardpoint")});
		_hardPointGangs pushBack [_xGangID, _xGangName, _playerCount];
    } forEach _nearbyGangs;

    {
        _x params ["_xGangID", "_xGangName", "_xGangCount"];
        if (_xGangCount > (_hardPointWinningGang param [2, 0])) then { _hardPointWinningGang = _x };
    } forEach _hardPointGangs;

    _hardPointWinningGang params ["_wGangID", "_wGangName", "_wGangCount"];
    private _areWeWinning = (_playerGangID isEqualTo _wGangID);


    if (_areWeWinning) then {

        _title = if (_isContested) then {
            format ["%1 Hardpoint Controlled by %2 (Contested)", _defaultFlagName, _wGangName]
        } else {
            format ["%1 Hardpoint Controlled by %2", _defaultFlagName, _wGangName]
        };

        if (_isHardpointActive && (_currentGangID isNotEqualTo _playerGangID)) then {
            _captureFlagObj setVariable ["ga_domination_hardpoint", [true, _wGangID, _wGangName, _wGangCount], true];
        };

    } else {

        _title = if (_isContested) then {
            format ["%1 Hardpoint Losing to %2 (Contested)", _defaultFlagName, _wGangName]
        } else {
            format ["%1 Hardpoint Losing to %2", _defaultFlagName, _wGangName]
        };

    };

    _titleText ctrlSetText _title;
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;
