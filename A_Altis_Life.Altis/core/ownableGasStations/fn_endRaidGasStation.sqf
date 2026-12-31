// File: fn_openStashDoorGasStation.sqf
// Author: ObiWoki
// Description: rent the gas station

private _data = switch (true) do {
	case ((player distance (getMarkerPos "owngas_athira")) < 30): {[SRV_ownableGasStation_athira, "SRV_ownableGasStation_athira"]};
	case ((player distance (getMarkerPos "owngas_pyrgos")) < 30): {[SRV_ownableGasStation_pyrgos, "SRV_ownableGasStation_pyrgos"]};
	case ((player distance (getMarkerPos "owngas_kavala")) < 30): {[SRV_ownableGasStation_kavala, "SRV_ownableGasStation_kavala"]};
	default {[]};
};

if (count _data == 0) exitWith {["Something went wrong, contact a developer!", "basic"] spawn life_fnc_handleMessage;};
// Cops can defuse any station, everyone else only their own
private _isCop = (playerSide isEqualTo west);
if (!_isCop && {((_data select 0) select 2) != (getPlayerUID player)}) exitWith {["You can not end a raid on a vault door that is not yours!", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_downed",false]) exitWith {["Do you really think you can do this whilst being downed?", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_surrendered",false]) exitWith {["Try putting your hands down first", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_restrained",false]) exitWith {["Woah buddy shake off the heat", "basic"] spawn life_fnc_handleMessage;};
if !(alive player) exitWith {["You are as dead as a doornail, try being alive first", "basic"] spawn life_fnc_handleMessage;};
if (life_action_in_use) exitWith {["You are already using something else", "basic"] spawn life_fnc_handleMessage;};
if !((_data select 0) select 5) exitWith {["What are you doing there is no raid ongoing", "basic"] spawn life_fnc_handleMessage;};

life_action_in_use = true;
private _success = false;

//
//
// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// ..
private _text = ["Defusing charge on gas station vault", "Disabling charge on gas station vault"] select _isCop;
_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

private _delay = 0.15;

["Acts_carFixingWheel", 100*_delay] spawn life_fnc_handleAnim;

for "_i" from 0 to 1 step 0 do {
	uiSleep _delay;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if (player getVariable ["ga_downed",false]) exitWith {["Do you really think you can do this whilst being downed?", "basic"] spawn life_fnc_handleMessage;};
	if (player getVariable ["ga_surrendered",false]) exitWith {["Try putting your hands down first", "basic"] spawn life_fnc_handleMessage;};
	if (player getVariable ["ga_restrained",false]) exitWith {["Woah buddy shake off the heat", "basic"] spawn life_fnc_handleMessage;};
	if !((_data select 0) select 5) exitWith {["What are you doing there is no raid ongoing", "basic"] spawn life_fnc_handleMessage;};
	if ((_data select 0) select 6) exitWith {["Well too late but at least you tried I guess?", "basic"] spawn life_fnc_handleMessage;};
	if !(alive player) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if ((player distance ((_data select 0) select 9)) > 5) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (_cp >= 1) exitWith {_success = true;};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;

[] spawn life_fnc_handleAnim;
player switchMove "";

if !(_success) exitWith {
	["Your defusal has been interrupted please try again.", "basic"] spawn life_fnc_handleMessage;
};

if ((_data select 0) select 6) exitWith {["Well too late but at least you tried I guess?", "basic"] spawn life_fnc_handleMessage;};
private _owner = (_data select 0) select 2;
private _raider = (_data select 0) select 8;

(_data select 0) set [5, false];
publicVariable (_data select 1);
["You have successfully defused the gas station raid.", "basic"] spawn life_fnc_handleMessage;

if (_isCop) then {
	["The police disabled the charge on your gas station vault, the raid is over", "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {getPlayerUID _x == _owner}];
	["The police disabled the charge before it could blow, your raid is over", "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {getPlayerUID _x == _raider}];
};

// I am updating this variable quite frequently so doing it after 3 seconds again to make sure it goes off (sometimes it just didn't idk why)
uiSleep 3;
if ((_data select 0) select 6) exitWith {};
(_data select 0) set [5, false];
publicVariable (_data select 1);

[["-OWNABLEBUSINESS-", player, (profileName), format ["(%1) has just ended a raid %3against the business at %2", (getPlayerUID player), (_data select 0) select 11, ["", "as police "] select _isCop]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
