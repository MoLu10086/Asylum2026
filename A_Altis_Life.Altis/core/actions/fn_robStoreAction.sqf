// File: fn_robStoreAction.sqf
// Author: Paratus
// Description: Starts the robbing process

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_unit",objNull,[objNull]]
];

if (ASY_Server isEqualTo 2) exitWith {["Please use server 1. Thank you.", "basic"] spawn life_fnc_handleMessage};
if (playerSide isEqualTo west) exitWith { ["Police can't rob stores! Damned crooked cops.", "basic"] spawn life_fnc_handleMessage; };
if (_unit getVariable ["ga_robProgress",false]) exitWith { ["This store is already being robbed!", "basic"] spawn life_fnc_handleMessage; };
if !(alive player) exitWith {};

private _lastRobbed = _unit getVariable ["ga_lastRobbed",-2000];
if ((time - _lastRobbed) < 1800) exitWith { ["This location was recently robbed and cannot be robbed again so soon.", "basic"] spawn life_fnc_handleMessage; };

titleText["Stay near this store for at least 1 minute and 5 minutes for MAX payout! You can leave earlier for a much smaller payout.","PLAIN DOWN"];
private _nearestLocation = text (nearestLocations [player, ["NameCityCapital", "NameCity"], 3000] select 0);

[_nearestLocation] spawn{
	params ["_nearestLocation"];
	if !(alive player) exitWith {};
	playSound3D ["A3\Sounds_F\sfx\alarm_independent.wss", player];
	[[1, format ["A gas station is being robbed by %1!", profileName]],"life_fnc_broadcast",[civilian, independent],false,false] spawn life_fnc_MP;
	[[format["A gas station is being robbed by %1 near %2.", profileName, _nearestLocation], "copalert"],"life_fnc_handleMessage",west,false,false] spawn life_fnc_MP;
};

_unit setVariable ["ga_lastRobbed",time,true];
_unit setVariable ["ga_robProgress",true,true];
life_use_atm = false;
[[player, _unit],"TON_fnc_srvRobStore", 2] spawn life_fnc_MP;
[["robbery",player],"TON_fnc_wantedAdd",false,false] spawn life_fnc_MP;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// ..
private _text = "Robbing Store";
_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

private _success = true;
private _started = time;

for "_i" from 0 to 1 step 0 do {
	uiSleep 1;
	_cP = _cP + 0.003333;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
  	if (_cP >= 1) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if (player getVariable ["ga_restrained", false]) exitWith { _success = false; };
	if (player getVariable ["ga_downed", false]) exitWith { _success = false; };
	if ((player distance _unit) > 15) exitWith {};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

[[format ["The gas station near %1 is no longer being robbed.", _nearestLocation], "copalert"], "life_fnc_handleMessage",west] spawn life_fnc_MP;
_unit setVariable ["ga_robProgress",false,true];
[] spawn{ uiSleep 300; life_use_atm = true; };

if (_success) then {
	private _duration = (time - _started) / 60;
	if (_duration < 1) exitWith {["You failed to get any cash!", "basic"] spawn life_fnc_handleMessage;}; // Less than a minute? Nadda!

	private _cash = round (_duration * 2700); // $2,700 per minute

	// HandleQuestActions (Search me to find all handlers)
	["action", "robgasstation", 1] call life_fnc_handleQuest;

	[format ["You have robbed the store of $%1!", [_cash] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
	life_cash = life_cash + _cash;
	life_ucashCacheC = ((life_cash / 2) + 5);
	["gasrob", 1] call life_fnc_statArrUpdate;
	["gasrobmoney", _cash] call life_fnc_statArrUpdate;

	// HandleQuestActions (Search me to find all handlers)
	["action", "robstore", 1] spawn life_fnc_handleQuest;

	[_duration * 7, true] call life_fnc_addInfamy;
} else {
  ["You failed to rob the store!", "basic"] spawn life_fnc_handleMessage;
};