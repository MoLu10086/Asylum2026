// File: fn_vehAmmo.sqf
// Author: Paratus & Henry
// Description: Reload offroad 50cal and armored vehicle smoke.
private _copLevel = call life_copLevel;
private _retired = call life_copRetiredLevel;
if (isNull objectParent player) exitWith {["You have to be inside the vehicle gunner seat to use this.", "basic"] spawn life_fnc_handleMessage;};
if (((typeOf (vehicle player)) isEqualTo "B_Heli_Transport_01_F") && !(call life_copLevel >= 6)) exitWith {["You are not talented enough to reload this helicopter", "basic"] spawn life_fnc_handleMessage;};
if !(typeOf (vehicle player) in ["B_G_Offroad_01_armed_F","O_LSV_02_armed_F","I_C_Offroad_02_LMG_F","O_MRAP_02_F","I_MRAP_03_F","B_Heli_Transport_01_F"]) exitWith {["The ammunition does not fit this vehicle's weapons.", "basic"] spawn life_fnc_handleMessage;};
if (((typeOf (vehicle player)) isEqualTo "B_Heli_Transport_01_F") && (call life_copRetiredLevel > 0)) exitWith {["YOU OLD BASTARD, YOU CAN'T DO THAT OLD MAN","basic"] spawn life_fnc_handleMessage;};
if !([false,"vammo",1] call life_fnc_handleInv) exitWith {};

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;
private _text = "Reloading vehicle weapon...";
_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;
private _success = false;
life_action_in_use = true;

for "_i" from 0 to 1 step 0 do {
    uiSleep 0.09;
    _cP = _cP + 0.01;
    _progress progressSetPosition _cP;
    _pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
    if (_cP >= 1) exitWith {_success = true;};
	if (player == (vehicle player)) exitWith {};
	if (!alive player) exitWith {};
	if (!life_action_in_use) exitWith {};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
if !(_success) exitWith {};
life_side_exp = life_side_exp + 20;

_vehicle = (vehicle player);

if ((typeOf _vehicle) in ["O_MRAP_02_F","I_MRAP_03_F"]) then {
	private _turret = if (typeOf _vehicle == "O_MRAP_02_F") then {[-1]} else {[0]};
	private _emptySmoke = if (typeOf _vehicle == "O_MRAP_02_F") then {
		((magazinesAllTurrets _vehicle) select 0) select 2;
	} else {
		((magazinesAllTurrets _vehicle) select 1) select 2;
	};

	// if (_emptySmoke isEqualTo 0) then {
	// 	_vehicle setVehicleAmmoDef 1;
	// 	_vehicle addMagazineTurret ["SmokeLauncherMag", _turret];
	// } else {
	// 	for "_i" from 0 to 1 do {
	// 		_vehicle addMagazineTurret ["SmokeLauncherMag", _turret];
	// 	};
	// };


  	["Vehicle smokes have been reloaded.", "basic"] spawn life_fnc_handleMessage;
} else {
	if ((typeOf _vehicle) isEqualTo "B_G_Offroad_01_armed_F") then {
		// workaround for offroad armed
		private _vehMag = ((magazinesAllTurrets _vehicle) select 0) select 0;
		_vehicle setVehicleAmmo 0;
		_vehicle setVehicleAmmo 1;

		for "_i" from 1 to 3 do {
			_vehicle addMagazineTurret [_vehMag, [0]];
		};
	} else {
		_vehicle setVehicleAmmoDef 1;
	};

	["Vehicle weapons have been reloaded.", "basic"] spawn life_fnc_handleMessage;
};
