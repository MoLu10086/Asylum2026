// File: fn_stopBankRobbery.sqf
// Author: Paratus
// Description: Stop bank vault drilling.

if (life_action_in_use) exitWith {};
if !(life_bank_robbed select 0) exitWith {["The bank vault is not being drilled!", "basic"] spawn life_fnc_handleMessage;};
if (count (nearestObjects [player, ["Land_DrillAku_F"], 5]) isEqualTo 0) exitWith {["Get closer to the drill please.", "basic"] spawn life_fnc_handleMessage;};

private _bankObject = cursorObject;
if (isNull _bankObject) exitWith {};
if (!(_bankObject isEqualTo life_bank_building)) exitWith {};

private _doorPos = getMarkerPos "life_bank_door";
if ((player distance _doorPos) > 3) exitWith {};

// Setup our progress bar
private _success = false;
private _title = format ["Disabling Drill"];

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _titleText = _control_group controlsGroupCtrl 200;
_titleText ctrlSetText format ["%2 (1%1)...","%",_title];
_progressBar progressSetPosition 0.01;
private _cP = 0.01;

life_action_in_use = true;
["AinvPknlMstpSnonWnonDnon_medic_1", 21] spawn life_fnc_handleAnim;

while {true} do {
	uiSleep 0.3;
	_cP = _cP + 0.01;
	_progressBar progressSetPosition _cP;
	_titleText ctrlSetText format ["%3 (%1%2)...",round(_cP * 100),"%",_title];
	if !(alive player) exitWith {};
	if (player distance _doorPos > 3) exitWith {};
	if (player getVariable ["ga_downed",false]) exitWith {};
	if (player getVariable ["ga_surrendered",false]) exitWith {};
	if (player getVariable ["ga_restrained",false]) exitWith {};
	if (_cP >= 1) exitWith { _success = true; };
	if !(life_action_in_use) exitWith {};
};

// Kill the UI display and check for various states
life_action_in_use = false;
[] spawn life_fnc_handleAnim;
player switchMove "";

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

if (_success) then {
	[[player, _bankObject], "TON_fnc_bankRobbery", 2] spawn life_fnc_MP;
};
