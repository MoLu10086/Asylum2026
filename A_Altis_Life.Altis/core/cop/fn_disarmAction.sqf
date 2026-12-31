// File: fn_disarmAction.sqf
// Author: Paratus
// Description: Removes weapons from an unconscious player.

params [
  ["_unit",objNull,[objNull]]
];

if (isNull _unit || alive _unit || _unit getVariable ["ga_disarmed", false] || !(_unit isKindOf "CAManBase")) exitWith {};
if (player getVariable ["ga_surrendered",false]) exitWith {["Hands in the air like you just don't care?", "basic"] spawn life_fnc_handleMessage;};

// Find a nearby vehicle
private _nearVehicles = (nearestObjects [_unit, ["Car","Air","Ship"], 30]) select {_x getVariable ["ga_side", ""] isEqualTo "cop"};
private _vehicle = _nearVehicles param [_nearVehicles findIf {!isNull _x}, objNull];

// Check if player is near a police station
private _nearStation = ({(position player) inPolygon (life_police_hq_polys select _x)} count [0,1,2,3,4,5] > 0);

// Check if a vehicle was found
if (isNull _vehicle && !(_nearStation)) exitWith {["There aren't any nearby Police vehicles to seize this player's gear into!", "basic"] spawn life_fnc_handleMessage;};
if (!alive _vehicle && !(_nearStation)) exitWith {["You cannot store items in a vehicle which has been destroyed!", "basic"] spawn life_fnc_handleMessage;};

private _targetName = _unit getVariable ["ga_name", "Unknown"];
player playMoveNow "AinvPknlMstpSnonWnonDnon_medic1";

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;
private _text = format ["Disarming %1.", _targetName];
_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

life_action_in_use = true;
private _success = false;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.038;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
  if (isNull _unit) exitWith {};
	if (alive _unit) exitWith {};
	if (player distance _unit > 3) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (_cp >= 1) exitWith {_success = true;};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
player playActionNow "stop";
if !(_success) exitWith {};

[format ["You removed all weapons from %1!", _targetName], "basic"] spawn life_fnc_handleMessage;

// Check for headquarters
private _vehicle = if (_nearStation) then {"HQ"} else {_vehicle};

// HandleQuestActions (Search me to find all handlers)
["action", "disarm", 1] call life_fnc_handleQuest;

// Disarm player
[[player, _vehicle],"life_fnc_disarmed",_unit,false,false] spawn life_fnc_MP;
