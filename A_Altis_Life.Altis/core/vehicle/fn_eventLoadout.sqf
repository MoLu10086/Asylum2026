// File: fn_eventLoadout.sqf
// Author: Fitz
// Description: Event loadout

params [["_truck", objNull, [objNull]]];
if (isNull _truck) exitWith {};

private _action = [
	"Are you sure you want to equip this loadout, your current items will be lost?",
	"Admin Event Loadout",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if (_action) then {

["Now acquiring your loadout. Do not go further than 10 meters or get in a vehicle, else this process will fail.", "basic"] spawn life_fnc_handleMessage;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// ..
private _text = "Regearing, please wait...";
_pgText ctrlSetText format ["%2 (1%1)...", "%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

life_action_in_use = true;
private _success = false;
private _startPos = getPos player;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.15;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if (player distance _startPos > 10) exitWith {};
	if !(life_action_in_use) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if (isNull _truck) exitWith {};
	if (_cp >= 1) exitWith {_success = true;};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
if !(_success) exitWith {["The loadout process has failed.", "basic"] spawn life_fnc_handleMessage;};


private _outfit = switch (playerSide) do {
	case west:{[["srifle_DMR_03_F","","acc_pointer_IR","optic_Arco_blk_F",["20Rnd_762x51_Mag",20],[],""],[],[],["U_B_CombatUniform_mcam_worn",[["FirstAidKit",2],["SmokeShellBlue",2,1],["SmokeShell",2,1],["SmokeShellGreen",2,1]]],["V_PlateCarrier1_blk",[["20Rnd_762x51_Mag",10,20]]],["B_AssaultPack_blk",[["20Rnd_762x51_Mag",10,20]]],"H_CrewHelmetHeli_B","G_Balaclava_blk",["Rangefinder","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","","Integrated_NVG_F"]]};
	case civilian:{[["srifle_DMR_03_F","","acc_pointer_IR","optic_Arco_blk_F",["20Rnd_762x51_Mag",20],[],""],[],[],["U_C_Scientist",[["FirstAidKit",2],["SmokeShellBlue",2,1],["SmokeShell",2,1],["SmokeShellGreen",2,1]]],["V_PlateCarrier1_blk",[["20Rnd_762x51_Mag",10,20]]],["B_AssaultPack_sgg",[["20Rnd_762x51_Mag",10,20]]],"H_Cap_press","G_Balaclava_blk",["Rangefinder","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","","Integrated_NVG_F"]]};
};
// Only save the gear the player turned up with, re-gearing after a death would save the event loadout over the top of it
private _firstGearUp = isNil "life_eventLoadout";
if (_firstGearUp) then {life_eventLoadout = getUnitLoadout player;};

player setUnitLoadout _outfit;

// Track which gear pieces were granted for free so they can't be dropped/stored, without blocking normal pickup/drop
private _eventGear = [
	_outfit select 0 select 0,
	_outfit select 3 select 0,
	_outfit select 4 select 0,
	_outfit select 5 select 0,
	_outfit select 6,
	_outfit select 7,
	_outfit select 8 select 0
] select {_x isNotEqualTo ""};
player setVariable ["ga_eventLoadoutGear", _eventGear, true];

{ [true,"redgull",10] call life_fnc_handleInv; };
{ [true,"bloodbag",4] call life_fnc_handleInv; };
{ [true,"painkillers",4] call life_fnc_handleInv; };
{ [true,"defib",1] call life_fnc_handleInv; };

["You have successfully equipped an event loadout, please wait for further instructions", "basic"] spawn life_fnc_handleMessage;

[["-ADMINEVENT-", player, (profileName), format ["got an event loadout at %1", getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
player setVariable ["ga_eventSpawn", true, true];

// Only the first gear up watches the truck, a re-gear would otherwise stack another restore on top
if !(_firstGearUp) exitWith {};

// Wait for the loadout truck to be removed (admin uses DELETE (1KM) to end the event)
waitUntil {uiSleep 1; isNull _truck};
uiSleep 10;

["You have been given your previous loadout", "basic"] spawn life_fnc_handleMessage;
player setUnitLoadout life_eventLoadout;
life_eventLoadout = nil;
player setVariable ["ga_eventSpawn", false, true];
player setVariable ["ga_eventLoadoutGear", nil, true];
};