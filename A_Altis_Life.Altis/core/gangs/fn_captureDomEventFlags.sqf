// File: fn_captureDomEventFlags.sqf
// Author: ObiWoki + Fitz

params [
	["_flag", objNull, [objNull]]
];

_flag getVariable ["ga_domEvent_data", ["", -1, "Uncontrolled"]] params [
	["_gangID", -1, [0]],
	["_gangName", "Uncontrolled", [""]]
];

life_gang_data params [
    ["_playerGangID", 0, [0]],
    ["_playerGangName", "Unknown", [""]]
];


if !(SRV_dominationEvent select 0) exitWith {};
if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't take a flag without a weapon.", "basic"] spawn life_fnc_handleMessage;};
if (_gangID isEqualTo _playerGangID) exitWith {["Your gang is already in control of this capture point.", "basic"] spawn life_fnc_handleMessage;};
if (life_dominationCapturingFlag) exitWith {};
if (life_gang_data isEqualTo []) exitWith {};

life_action_in_use = true;
life_dominationCapturingFlag = true;

private _text = "Capturing a Domination Event Flag...";

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

_pgText ctrlSetText format ["%2 (1%1)...","%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

private _success = false;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.1; // 30 seconds capture
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
	if (player distance _flag > 12 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {["You failed to capture the event flag.", "basic"] spawn life_fnc_handleMessage;};
	if !(SRV_dominationEvent select 0) exitWith {["You failed to capture the flag.", "basic"] spawn life_fnc_handleMessage;};
	if !(life_action_in_use) exitWith {["You failed to capture the flag.", "basic"] spawn life_fnc_handleMessage;};
	if !(isNull objectParent player) exitWith {["You failed to capture the flag.", "basic"] spawn life_fnc_handleMessage;};
	if (_cP >= 1) exitWith {_success = true;};
};

life_dominationCapturingFlag = false;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
if !(_success) exitWith {};
["You have claimed this domination event flag for your gang. If your gang ends up having the most of the points you win the domination event!", "basic"] spawn life_fnc_handleMessage;
_flag setVariable ["ga_domEvent_data", [life_gang_data select 0, life_gang_data select 1], true];
if (_flag getVariable ["ga_domination_kingofthehill", false]) then {
	["Your gang is now the king of the hill", "warning"] spawn life_fnc_handleMessage;
};

[12, 1] call life_fnc_updateRemoteStat;
