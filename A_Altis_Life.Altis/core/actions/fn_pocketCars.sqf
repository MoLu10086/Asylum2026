// File: fn_pocketCars.sqf
// Description: Spawns a pocket vehicle from a consumable item.

params [
	["_item", "", [""]]
];

// Vehicle config: [itemName, vehicleClass, displayText, requiredTalent (-1 = none)]
private _vehicles = [
	["quad", "B_Quadbike_01_F", "Assembling Quadbike", -1],
	["hatchback", "C_Hatchback_01_sport_F", "Assembling Hatchback Sport", 44],
	["hatchback2", "C_Hatchback_01_F", "Assembling Hatchback", 43],
	["offroad", "C_Offroad_01_F", "Assembling Offroad", 45]
];

// Limit each player to 2 active pocket vehicles at a time
private _activePocketVehicles = vehicles select {(_x getVariable ["ga_pocketVehicle", false]) && alive _x && ((((_x getVariable ["ga_vehOwners", [["", ""]]]) select 0) select 0) isEqualTo (getPlayerUID player))};
if ((count _activePocketVehicles) >= 2) exitWith {["You can only have 2 pocket vehicles assembled at once. Store or destroy one before assembling another.", "basic"] spawn life_fnc_handleMessage;};

if ((count (nearestTerrainObjects [(getPosATL player), ["House"], 4, true, true])) > 0) exitWith {["You cannot assemble a vehicle so close to a house.", "basic"] spawn life_fnc_handleMessage;};
if ((player distance (getMarkerPos "city") < 800) || (player distance (getMarkerPos "civ_spawn_1") < 800) || (player distance (getMarkerPos "civ_spawn_3") < 800) || (player distance (getMarkerPos "donor_town") < 800) || (player distance (getMarkerPos "civ_spawn_4") < 800) || (player distance (getMarkerPos "civ_spawn_2") < 800)) exitWith {["You're close enough to walk to town.", "basic"] spawn life_fnc_handleMessage;};
if !(isNull objectParent player) exitWith {["You cannot assemble a vehicle while inside another vehicle.", "basic"] spawn life_fnc_handleMessage;};
if (player distance (getMarkerPos "casino_marker") < 350) exitWith {["You're too close to the casino.", "basic"] spawn life_fnc_handleMessage;};
if (surfaceIsWater (getPosATL player)) exitWith {["You cannot assemble a vehicle in water.","basic"] spawn life_fnc_handleMessage;};
if (player distance (getMarkerPos "courtroom") < 300) exitWith {["Really???","basic"] spawn life_fnc_handleMessage;};
if (player distance (getMarkerPos "Respawn_west") < 1000) exitWith {["Really???","basic"] spawn life_fnc_handleMessage;};

private _config = _vehicles select {_x select 0 isEqualTo _item};
_config = _config select 0;
if (_config isEqualTo []) exitWith {};

_config params ["_itemName", "_vehClass", "_text", "_requiredTalent"];

if (_requiredTalent > -1 && !((_requiredTalent in life_infamy_talents) || (_requiredTalent in life_honor_talents))) exitWith {["You do not have the required prestige talent to assemble this vehicle."] spawn life_fnc_handleMessage};

if !([false, _item, 1] call life_fnc_handleInv) exitWith {};

private _asy_pos = [(getPos player), 1, 8, 4, 0, 0, 0, [], [0, 0, 50]] call BIS_fnc_findSafePos;
if (_asy_pos isEqualTo 0) exitWith {["You cannot place this here"] spawn life_fnc_handleMessage};

disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

_pgText ctrlSetText format ["%2 (1%1)...", "%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

closeDialog 0;
life_action_in_use = true;
private _success = false;

private _duration = 20;
private _animation = "AinvPknlMstpSnonWnonDnon_medic_1";
[_animation, _duration] spawn life_fnc_handleAnim;

// Assembly progress loop - fails if player dies, moves, or cancels
for "_i" from 0 to 1 step 0 do {
	uiSleep 0.09;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if (!alive player) exitWith {};
	if (speed player > 2) exitWith {};
	if (!life_action_in_use) exitWith {};
	if !(isNull objectParent player) exitWith {["You cannot assemble a vehicle while inside another vehicle.", "basic"] spawn life_fnc_handleMessage;};
	if (_cP >= 1) exitWith {_success = true;};
};

[_control_group] call life_fnc_deleteProgressBar;
life_action_in_use = false;
[] spawn life_fnc_handleAnim;

if (!alive player) exitWith {};

if !(_success) exitWith {[true, _item, 1] call life_fnc_handleInv};

private _veh = _vehClass createVehicle _asy_pos;
_veh setVariable ["ga_pocketVehicle", true, true];
_veh setVariable ["ga_vehOwners", [[getPlayerUID player, name player]], true];
_veh setObjectTexture [0, "#(rgb,8,8,3)color(1,1,1,0.22,adshq)"];
[_veh] call life_fnc_addVehicle2Chain;

// Despawn clock starts at assembly; fn_setVehicleIdle clamps pocket vehicles to two minutes
[_veh] call life_fnc_setVehicleIdle;