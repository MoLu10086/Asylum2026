// File: fn_stopMartRobbery.sqf
// Author: Fitz
// Description: Stop the mart robbery.

if (life_action_in_use) exitWith {};
if !(life_mart_robbed select 0) exitWith {["The mart vault is not being drilled!", "basic"] spawn life_fnc_handleMessage;};

private _martObject = cursorObject;
if (isNull _martObject) exitWith {};
if (!(_martObject isEqualTo life_mart_building_1) && !(_martObject isEqualTo life_mart_building_2)) exitWith {};

private _doorPos = if (_martObject isEqualTo life_mart_building_1) then [{getMarkerPos "life_ivan_door"}, {getMarkerPos "life_hugo_door"}];
if ((player distance _doorPos) > 3) exitWith {};

// Setup our progress bar
private _success = false;
private _title = format ["Disabling Drill"];

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _titleText = _control_group controlsGroupCtrl 200;

// ...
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
	[[player, _martObject], "TON_fnc_gasmart", 2] spawn life_fnc_MP;
};
