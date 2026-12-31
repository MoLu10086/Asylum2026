// File: fn_repairTruck.sqf
// Author: Tonic
// Description: Main functionality for toolkits, to be revised in later version.

params [
	["_veh",objNull,[objNull]]
];

if (isNull _veh || life_action_in_use) exitWith {};
if !(_veh isKindOf "Car" || _veh isKindOf "Ship" || _veh isKindOf "Air") exitWith {};

life_action_in_use = true;
private _success = false;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// ..
private _displayName = getText(configFile >> "CfgVehicles" >> (typeOf _veh) >> "displayName");
private _text = format ["Repairing %1", _displayName];
_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

private _delay = 0.27;
if (!("ToolKit" in (items player)) && (playerSide isEqualTo civilian)) then { _delay = _delay * 3.55; };


["Acts_carFixingWheel", 100*_delay] spawn life_fnc_handleAnim;

for "_i" from 0 to 1 step 0 do {
	uiSleep _delay;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if !(alive player) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if ((player distance _veh) > 5) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (_cp >= 1) exitWith {_success = true;};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;

[] spawn life_fnc_handleAnim;

if !(_success) exitWith {
	["Your repair has been interrupted and failed.", "basic"] spawn life_fnc_handleMessage;
	["AinvPknlMstpSnonWnonDnon_medic_1", 0, "switchMove"] spawn life_fnc_handleAnim;
};

private _consume = true;

private _rand = floor (random 4);
if (_rand isEqualTo 0) then { _consume = false; };

if (_consume && !(playerSide isEqualTo west)) then {
	player removeItem "ToolKit";
	titleText["You have repaired the vehicle.","PLAIN DOWN"];
} else {
	titleText["You have repaired the vehicle without even scratching your tools.","PLAIN DOWN"];
};

if !(_veh isKindOf "Car" || _veh isKindOf "Ship" || _veh isKindOf "Air") exitWith {};

private _asy_dmg = _veh;
_asy_dmg setDamage 0;
life_side_exp = life_side_exp + 5;
if (_veh getVariable ["ga_EngineDisabled",false]) then {_veh setVariable ["ga_EngineDisabled",false,true];};
