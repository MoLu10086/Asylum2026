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
if ((_data select 2) != (getPlayerUID player)) exitWith {["You can not open a vault that is not yours, try raiding it!", "basic"] spawn life_fnc_handleMessage;};


private _door = _data select 9;
private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
private _open = false;
for "_i" from 1 to _numberOfDoors do {
	// _door animate [format ["door_%1_rot", _i], 0];

	if (_door getVariable [format ["bis_disabled_Door_%1", _i], 1] != 1) then {
		_open = true;
	}
};

private _prompt = "";
if (_open) then {
	_prompt = "Do you wish to close your vaults door?";
} else {
	_prompt = "Do you wish to open your vaults door?";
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
if (_data select 5) exitWith {["What are you doing there is a raid ongoing", "basic"] spawn life_fnc_handleMessage;};

private _message = "";
if (_open) then {
	_message = "Closing up your vault door";
	private _door = _data select 9;
	{_door animate [_x, 0] } forEach (animationNames _door);
	private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
	for "_i" from 1 to _numberOfDoors do {
		_door animate [format ["door_%1_rot", _i], 0];
		_door setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
	};
} else {
	_message = "Opening that vault door of yours, watch your back!";
	private _door = _data select 9;
	{_door animate [_x, 0] } forEach (animationNames _door);
	private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
	for "_i" from 1 to _numberOfDoors do {
		_door animate [format ["door_%1_rot", _i], 1];
		_door setVariable [format ["bis_disabled_Door_%1", _i], 0, true];
	};
};
[_message, "basic"] spawn life_fnc_handleMessage;

