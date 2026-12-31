// File: fn_captureGangBoatFlag.sqf
// Author: ObiWoki
// Description: Begins gang boat capture progress

params [
	["_flag", objNull, [objNull]]
];

_flag getVariable ["ga_boatflag_data", ["", -1, "Uncontrolled"]] params [
	["_captureTarget", "", [""]],
	["_gangID", -1, [0]],
	["_gangName", "Uncontrolled", [""]]
];

if !(SRV_gangBoatFortressData select 0) exitWith {};
if ((currentWeapon player) in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) exitWith {["You can't take a flag without a weapon.", "basic"] spawn life_fnc_handleMessage;};
if (_gangID isEqualTo (life_gang_data select 0)) exitWith {["Your gang already owns this flag.", "basic"] spawn life_fnc_handleMessage;};

// A gang can only hold one of the two fortresses. This is the polite half of the rule; the boat's scoring
// loop hands the flag straight back if a locked out gang takes it anyway, since ownership is set from the client.
private _fortOwnerID = (gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Uncontrolled", false]]) param [0, -1, [0]];
if (_fortOwnerID > 0 && {_fortOwnerID isEqualTo (life_gang_data param [0, -1])}) exitWith {["Your gang holds the Gang Fortress, so you cannot contest the Gang Boat.", "basic"] spawn life_fnc_handleMessage;};

life_action_in_use = true;
private _text = "Capturing a Gang Boat Flag...";

disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

_pgText ctrlSetText format ["%2 (1%1)...","%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

private _success = false;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.3; // 30 seconds capture
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
	if (player distance _flag > 6 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {["You failed to capture the boat flag.", "basic"] spawn life_fnc_handleMessage;};
	if !(SRV_gangBoatFortressData select 0) exitWith {["You failed to capture the turf.", "basic"] spawn life_fnc_handleMessage;};
	if !(life_action_in_use) exitWith {["You failed to capture the turf.", "basic"] spawn life_fnc_handleMessage;};
	if !(isNull objectParent player) exitWith {["You failed to capture the turf.", "basic"] spawn life_fnc_handleMessage;};
	if (_cP >= 1) exitWith {_success = true;};
};

[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
if !(_success) exitWith {};
["You have claimed this boat flag for your gang. If your gang ends up having the most of the points you win the boat!", "basic"] spawn life_fnc_handleMessage;
_flag setVariable ["ga_boatflag_data", [_captureTarget, life_gang_data select 0, life_gang_data select 1], true];