// File: fn_openStashDoorGasStation.sqf
// Author: ObiWoki
// Description: rent the gas station

private _data = switch (true) do {
	case ((player distance (getMarkerPos "owngas_athira")) < 30): {SRV_ownableGasStation_athira};
	case ((player distance (getMarkerPos "owngas_pyrgos")) < 30): {SRV_ownableGasStation_pyrgos};
	case ((player distance (getMarkerPos "owngas_kavala")) < 30): {SRV_ownableGasStation_kavala};
	default {[]};
};

if (count _data == 0) exitWith {["Something went wrong, contact a developer!", "basic"] spawn life_fnc_handleMessage;};
if ((_data select 2) == (getPlayerUID player)) exitWith {["You can not raid a vault door that is yours!", "basic"] spawn life_fnc_handleMessage;};
if ((_data select 2) == "") exitWith {["You cannot raid a vault that is not owned, go redeem this business!", "basic"] spawn life_fnc_handleMessage;};


private _door = _data select 9;
private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
private _open = false;
for "_i" from 1 to _numberOfDoors do {
	if (_door getVariable [format ["bis_disabled_Door_%1", _i], 1] != 1) then {
		_open = true;
	}
};

private _prompt = "";
if (_open) then {
	_prompt = "Do you wish to raid this vault? (it seems like the owner is dumb and failed to close it, for your information we will be closing and locking it directly after you start your raid)";
} else {
	_prompt = "Do you wish to raid this vault?";
};

private _dialogQuestion = [
	_prompt,
	"Ownable Gas Station",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if !(_dialogQuestion) exitWith {};

if (player getVariable ["ga_downed",false]) exitWith {["Do you really think you can do this whilst being downed?", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_surrendered",false]) exitWith {["Try putting your hands down first", "basic"] spawn life_fnc_handleMessage;};
if (player getVariable ["ga_restrained",false]) exitWith {["Woah buddy shake off the heat", "basic"] spawn life_fnc_handleMessage;};
if !(alive player) exitWith {["You are as dead as a doornail, try being alive first", "basic"] spawn life_fnc_handleMessage;};
if (life_action_in_use) exitWith {["You are already using something else", "basic"] spawn life_fnc_handleMessage;};
if ((_data select 7) > (serverTime - (60 * 7.5))) exitWith {["It's too close to the previous raid, the advanced protection system in place would detect you breaking in immediately, wait a few minutes before starting a new raid", "basic"] spawn life_fnc_handleMessage;};
// 5 min grace after renting before anyone can raid
if ((_data select 0) > (serverTime - (60 * 5))) exitWith {[format ["The shop's advanced protection system is still up, wait %1 more minute(s) for the owner to get settled before starting a raid", ceil (((_data select 0) - (serverTime - (60 * 5))) / 60)], "basic"] spawn life_fnc_handleMessage;};
if (_data select 5) exitWith {["What are you doing there is a raid already ongoing", "basic"] spawn life_fnc_handleMessage;};
if (life_inv_demoCharge < 1) exitWith {["You need a demo charge to start a raid", "basic"] spawn life_fnc_handleMessage;};
if ((_data select 2) == "") exitWith {["You cannot raid a vault that is not owned, go redeem this business!", "basic"] spawn life_fnc_handleMessage;};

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
private _text = format ["Planting charge on gas station vault"];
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
	if !(alive player) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if ((_data select 2) == "") exitWith {["Seems like the owner left, quickly rent this place!", "basic"] spawn life_fnc_handleMessage;};
	if ((player distance (_data select 9)) > 5) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (_cp >= 1) exitWith {_success = true;};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;

[] spawn life_fnc_handleAnim;
player switchMove "";

if !(_success) exitWith {
	["Your raid has been interrupted please try again.", "basic"] spawn life_fnc_handleMessage;
};
//
//
//

[false, "demoCharge", 1] call life_fnc_handleInv;

private _door = _data select 9;
{_door animate [_x, 0] } forEach (animationNames _door);
private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
for "_i" from 1 to _numberOfDoors do {
	_door animate [format ["door_%1_rot", _i], 0];
	_door setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
};

[[player, (_data select 11)], "TON_fnc_SRVraidGasStation", 2] call life_fnc_MP;

["Gas station vault breach has been started!", "owngas_robbery"] spawn life_fnc_handleMessage;
[format ["A raid has been started on your business's vault, quickly hurry to defuse it!"], "owngas_robbery"] remoteExec ["life_fnc_handleMessage", (allPlayers select {getPlayerUID _x == (_data select 2)})];
[["-OWNABLEBUSINESS-", player, (profileName), format ["(%1) has just started a raid against the business at %2", (getPlayerUID player), (_data select 11)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
// ["Gas station vault breach in progress, hurry up and defuse it", "owngas_robbery"] remoteExec ["life_fnc_handleMessage", (allPlayers select {getPlayerUID _x == (_data select 2)})];
