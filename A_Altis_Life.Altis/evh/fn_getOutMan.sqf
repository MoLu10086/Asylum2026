// File: fn_getOutMan.sqf

params ["_unit", "_role", "_vehicle", "_turret"];

life_isHealing = false;
life_nextAlert = diag_tickTime + 10;

if (_role isEqualTo "driver") then {
	[_vehicle, 900] call life_fnc_setVehicleIdle;
	if (_vehicle isKindOf "LandVehicle") then {
		_vehicle engineOn false;
	};
};

[] call life_fnc_updateViewDistance;

if (!isNil "life_previousChatChannel") then {
	setCurrentChannel life_previousChatChannel;
	life_previousChatChannel = nil;
};

if ((_vehicle isKindOf "Air") && (currentWeapon player == "launch_RPG7_F")) then {
	player action ["WeaponOnBack", player];
};

private _holdingFlag = (life_dominatonCTF param [0, false]);
private _ctfFlag = (life_dominatonCTF param [1, objNull]);
private _isFrit = typeOf _vehicle isEqualTo "O_MRAP_02_F";
if (_holdingFlag && !isNull _ctfFlag && (call life_fnc_isDominationActive)) then {
	SRV_dominationCTF attachTo [player, [0, 0, -0.7]];
};

// For ejecting players on vehicle death
_vehicle removeEventHandler ["Killed", 0];
