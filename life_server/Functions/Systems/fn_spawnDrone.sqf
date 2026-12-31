// File: fn_spawnDrone.sqf
// Author: Fitz
// Description: Spawns drones in that need crews
params ["_player", "_spawnPoints","_vehicleClassname"];

		private _spawnPoint = "";
		if (_spawnPoints isEqualType []) then {
			_spawnPoints = _spawnPoints select {"_air_" in (str _x) || "_g_" in (str _x)};
			_spawnPoint = _spawnPoints param [_spawnPoints findIf {nearestObjects [getMarkerPos _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getMarkerPos _x, ["Air"], 14] isEqualTo []}, ""];
		} else {
			if (_spawnPoints isEqualType "") then {
				if (nearestObjects [getMarkerPos _spawnPoints, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getMarkerPos _spawnPoints, ["Air"], 14] isEqualTo []) then {_spawnPoint = _spawnPoints};
			} else {
				if (nearestObjects [getPosATL _spawnPoints, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getPosATL _spawnPoints, ["Air"], 14] isEqualTo []) then {_spawnPoint = _spawnPoints};
			};
		};
		private _markerPos = if (_spawnPoint isEqualType objNull) then {getPosATL _spawnPoint} else {getMarkerPos _spawnPoint};
		_markerPos set [2, (_markerPos select 2) + 1.5];
        private _vehicle = createVehicle [_vehicleClassname, [0, 0, 1000], [], 7, "CAN_COLLIDE"];
        waitUntil {uiSleep 0.1; !isNil "_vehicle" && {!isNull _vehicle}};
		createVehicleCrew _vehicle;
		clearWeaponCargoGlobal _vehicle;
		clearMagazineCargoGlobal _vehicle;
		clearItemCargoGlobal _vehicle;
		[_vehicle] call life_fnc_clearVehicleAmmo;
        _vehicle setPosATL _markerPos;

		if (_spawnPoint isEqualType objNull) then {_vehicle setDir ([((direction _spawnPoint) - 90), direction _spawnPoint] select ("VR" in typeOf _spawnPoint))} else {_vehicle setDir (markerDir _spawnPoint)};
		uiSleep 1;
		_vehicle setDamage 0;

	while {(alive _vehicle) && !(isNull _vehicle)} do {       
		private _updatedPosition = getPos _vehicle;
		private _updatedOp = getPosATL _player;       
		if (_updatedOp distance _updatedPosition >= 7000) then {["The vehicle's antenna is losing connection, if you go any further it will disconnect", "basic"] spawn life_fnc_handleMessage;};
		if (_updatedOp distance _updatedPosition >= 7500) then {_vehicle setFuel 0};
		uiSleep 10;
	};

	