// File: fn_createAdminVeh.sqf
// Author: Jesse "tkcjesse"
// Creates a simple admin veh server side
params [
	["_mode", 0, [0]],
	["_playerObject", objNull, [objNull]],
	["_className", "", [""]],
	["_position", [], [[]]],
	["_weapons", [], [[]]]
];

if (isNull _playerObject) exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};
if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if ([_playerObject] call TON_fnc_isAdmin) exitWith {};

switch (_mode) do {
	case 1: {
		if (_className isEqualTo "" || {_position isEqualTo []}) exitWith {};

		if (diag_fps < 18) exitWith {
				["Your vehicle could not be created due to server FPS being under 18 FPS! Please wait for the server FPS to settle and recover.", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner, false];
		};

		private _vehicle = _className createVehicle _position;
		[_vehicle] call life_fnc_clearVehicleAmmo;
		_vehicle setVariable ["ga_adminVehicle", true, true];
		clearWeaponCargo _vehicle;
		clearMagazineCargo _vehicle;

		// Give admin vehicles the max trunk storage upgrade
		private _vehCap = (["getVirtCap", "", _className] call life_fnc_vehicleConfig) + (["getVirtualStorage", [3]] call life_fnc_vehicleModConfig);
		_vehicle setVariable ["ga_mods", [0, 3, 0, 0, 0, 0, 0, 0, 0], true];
		_vehicle setVariable ["ga_vinv", [[], 0], true];
		_vehicle setVariable ["ga_vcap", _vehCap, true];

		[_vehicle] call TON_fnc_igiInit;

		uiSleep 0.01;

		// Add weapon and ammo to vehicle
		{
			private _ammoClass = (getArray (configFile >> "CfgWeapons" >> _x >> "magazines")) select 0;

			if (_className isEqualTo "B_Plane_Fighter_01_F" && {_x isEqualTo "weapon_AMRAAMLauncher"}) then {
				_ammoClass = "PylonRack_Missile_AMRAAM_D_x1";
			};

			for "_i" from 0 to 5 do {
				_vehicle addMagazineTurret [_ammoClass,[-1]];
			};
			_vehicle addWeaponTurret [_x,[-1]];
		} forEach _weapons;

		for "_i" from 0 to 5 do {
			_vehicle setObjectTextureGlobal [_i,'#(argb,8,8,3)color(0,0,0,1)'];
		};


		["Your vehicle has been spawned!", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner, false];
	};

	case 2: {
		private _deleteCount = 0;
		private _playerPos = getPosATL _playerObject;

		{
			if (!isNull _x && {alive _x && {(_playerPos distance2D _x) <= 1000}}) then {
				if (_x getVariable ["ga_adminVehicle", false]) then {
					deleteVehicle _x;
					_deleteCount = _deleteCount + 1;
					uiSleep 0.1;
				};
			};
		} forEach vehicles;

		[format["You successfully deleted %1 vehicle(s).", _deleteCount], "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner, false];
	};

	default {};
};
