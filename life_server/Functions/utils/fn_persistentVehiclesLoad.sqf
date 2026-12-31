// File: fn_persistentVehiclesLoad.sqf

private _spawnedVehicles = [];
private _tickTime = diag_tickTime;

private _query = format ["SELECT id, side, classname, type, pid, alive, active, plate, color, virt_inv, insured, mods, persistentPos, persistentDir, persistentPickers, vehwear, phys_inv, cus_plate, gangid FROM vehicles WHERE alive='1' AND (active='0' OR active='%1') AND persistentServer='%1'",ASY_Server];
private _queryResult = [_query,2,true] call RDB_fnc_asyncCall;

private ["_new","_name","_vehicle"];
{
	// vehicle t-inv
	_new = [(_x select 9)] call RDB_fnc_mresToArray;
	if (_new isEqualType "") then {_new = parseSimpleArray _new};
	_x set [9,_new];

	// vehicle p-inv
	_new = [(_x select 16)] call RDB_fnc_mresToArray;
	if (_new isEqualType "") then {_new = parseSimpleArray _new};
	_x set [16,_new];

	// mods (if ever used)
	_new = [(_x select 11)] call RDB_fnc_mresToArray;
	if (_new isEqualType "") then {_new = parseSimpleArray _new};
	_x set [11,_new];

	// position data
	_new = [(_x select 12)] call RDB_fnc_mresToArray;
	if (_new isEqualType "") then {_new = parseSimpleArray _new};
	_x set [12,_new];

	// lockpickers
	_new = [(_x select 14)] call RDB_fnc_mresToArray;
	if (_new isEqualType "") then {_new = parseSimpleArray _new};
	_x set [14,_new];

	// vehicle wear
	_new = [(_x select 15)] call RDB_fnc_mresToArray;
	if (_new isEqualType "") then {_new = parseSimpleArray _new};
	_x set [15,_new];
} forEach _queryResult;

{
	_x params [
		"_vehicleID",
		"_side",
		"_classname",
		"_type",
		"_ownerPID",
		"",
		"",
		"_plate",
		"_color",
		"_vinv",
		"_insurance",
		"_mods",
		"_position",
		"_direction",
		"_lockpickers",
		"_vehWear",
		"_pinv",
		"_customPlate",
		"_gangID"
	];


	private _name = switch (true) do {
		case (!isNil "_ownerPID" && _gangID isEqualTo 0): {([format["SELECT name FROM players WHERE playerid='%1'", _ownerPID], 2] call RDB_fnc_asyncCall) param [0, "No Name"]};
		case (!isNil "_gangID" && _gangID isNotEqualTo 0): {format ["%1's Gang Vehicle", ([format ["SELECT name FROM gangs WHERE id='%1'", _gangID], 2] call RDB_fnc_asyncCall) param [0, "No Gang Name"]]};
		default {"No Name"};
	};

	if (count _vinv isEqualTo 0) then {
		_vinv = [[], 0];
	};

	serv_sv_use pushBack _vehicleID;

	_vehicle = createVehicle [_classname, [random(1000), random(1000), random(1000)], [], 0, "CAN_COLLIDE"];
	waitUntil {!isNil "_vehicle" && {!isNull _vehicle}};
	_vehicle allowDamage false;
	_vehicle enableSimulation false;
	_vehicle lock 2;
	_position set [2, ((_position select 2) + 2)];
	_vehicle setDir _direction;
	_vehicle setVectorUp (surfaceNormal _position);
	_vehicle setVelocity [0,0,-0.1];

	if (surfaceIsWater _position) then {
		_vehicle setPosASL _position;
	} else {
		_vehicle setPosATL _position;
	};

	_query = format ["UPDATE vehicles SET active='%1', persistentServer='0', persistentPos='%2', persistentDir='0', persistentPickers='%3' WHERE pid='%4' AND id='%5'",ASY_Server,[[0,0,0]] call RDB_fnc_mresArray,[[]] call RDB_fnc_mresArray,_ownerPID,_vehicleID];
	[_query,1] call RDB_fnc_asyncCall;

	_spawnedVehicles pushBack _vehicle;

	[_ownerPID, _vehicle, 4] call TON_fnc_keyManagement;

	if (!(isNil "_lockpickers") && {_lockpickers isNotEqualTo []}) then {
		{
			_x params ["_playerUID", "_playerName"];
			[_playerUID, _vehicle, 4] call TON_fnc_keyManagement;
		} forEach _lockpickers;
	};

	// Handle Vehicle Mods stuff
	//[alarm, vStorage, handling, hornID, nitrous, tracker, storage, lockpickResistance, qilin doors]
	if (count _mods < 9) then {
		private _toAdd = 9 - (count _mods);
		for [{_x = 1}, {_x <= _toAdd}, {_x = _x + 1}] do {
			_mods pushBack 0;
		};
	};

	// Virtual item capacity [1] 50/75/100
	private _virtualModCap = ["getVirtualStorage", [_mods select 1]] call life_fnc_vehicleModConfig;
	private _virtualCap = ["getVirtCap", "", typeOf _vehicle] call life_fnc_vehicleConfig;
	_virtualCap = _virtualCap + _virtualModCap;

	// Vehicle handling [2] 1/2
	private _handling = _mods select 2;
	if (_handling isEqualTo 1) then {_vehicle setMass ((getMass _vehicle) / 1.35)};
	if (_handling isEqualTo 2) then {_vehicle setMass ((getMass _vehicle) / 1.53)};

	// Custom number plate
	_vehicle setPlateNumber _customPlate;

	// Nitrous [4] 1/2/3
	private _nitrous = _mods select 4;
	if (_nitrous > 0) then {
		_vehicle setVariable ["ga_nitro", _nitrous, true];
	};

	// Process Truck [6] 1/2
	private _processTruck = _mods select 6;
	if (_processTruck > 0) then {
		_vehicle setVariable ["ga_processTruck", true, true];
	};

	// Doors (qilin/prowler) [8] 0/1
	private _showDoors = (_mods select 8) isEqualTo 1;

	if ((_mods findIf {_x isNotEqualTo 0}) isNotEqualTo -1) then {_vehicle setVariable ["ga_mods", _mods, true]};

	if (_gangID isNotEqualTo 0) then {
		private _vehicleOwnerArray = [[str _gangID, _name]];

		if (!(isNil {_lockpickers}) && _lockpickers isNotEqualTo []) then {
			{
				_x params ["_playerUID", "_playerName"];
				_vehicleOwnerArray pushBack [_playerUID, _playerName];
			} forEach _lockpickers;
		};

		_vehicle setVariable ["ga_vehOwners", _vehicleOwnerArray, true];
		_vehicle setVariable ["ga_dbInfo", [str _gangID, _plate, true], true];
	} else {
		_vehicle setVariable ["ga_dbInfo", [_ownerPID, _plate], true];
		_vehicle setVariable ["ga_vehOwners", [[_ownerPID, _name]], true];
	};

	_vehicle setVariable ["ga_vinv", _vinv, true];
	_vehicle setVariable ["ga_vcap", _virtualCap, true];
	_vehicle setVariable ["ga_side", _side, true];


	if !(_color isEqualTo -1) then {
		_vehicle setVariable ["ga_vehicleColor", _color,true];
		[[_vehicle, _color], "life_fnc_colorVehicle", true] spawn life_fnc_MP;
	};

	_vehicle addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];

	[_className, _vehicle, true, _color, _mods] spawn life_fnc_vehicleAnimate;

	_vehicle setDamage (_vehWear select 0);
	_vehicle setFuel (_vehWear select 1);
	if (_classname in ["B_G_Offroad_01_armed_F","I_C_Offroad_02_LMG_F","O_LSV_02_armed_F"]) then {
		_vehicle setVehicleAmmoDef ((_vehWear select 2) / 100);
	};

	if ((typeof _vehicle) in ["B_Truck_01_fuel_F","C_Truck_02_fuel_F","C_Van_01_fuel_F"]) then {
		_vehicle setFuelCargo 0;
	};

	clearWeaponCargoGlobal _vehicle;
	clearMagazineCargoGlobal _vehicle;
	clearItemCargoGlobal _vehicle;
	[_vehicle] call life_fnc_clearVehicleAmmo;

	if (count _pinv > 0) then {
		//_physicalTrunkData = [getItemCargo _vehicle, getMagazineCargo _vehicle, getWeaponCargo _vehicle, getBackpackCargo _vehicle];
		if ((count _pinv) > 0) then {
			_x = _pinv select 0;
			for "_i" from 0 to ((count (_x select 0)) - 1) do {
				if (_vehicle canAdd [(_x select 0) select _i,(_x select 1) select _i]) then {
					_vehicle addItemCargoGlobal [(_x select 0) select _i,(_x select 1) select _i];
				};
			};
			_x = _pinv select 1;
			for "_i" from 0 to ((count (_x select 0)) - 1) do {
				if (_vehicle canAdd [(_x select 0) select _i,(_x select 1) select _i]) then {
					_vehicle addMagazineCargoGlobal [(_x select 0) select _i,(_x select 1) select _i];
				};
			};
			_x = _pinv select 2;
			for "_i" from 0 to ((count (_x select 0)) - 1) do {
				if (_vehicle canAdd [(_x select 0) select _i,(_x select 1) select _i]) then {
					_vehicle addWeaponCargoGlobal [(_x select 0) select _i,(_x select 1) select _i];
				};
			};
			_x = _pinv select 3;
			for "_i" from 0 to ((count (_x select 0)) - 1) do {
				if (_vehicle canAdd [(_x select 0) select _i,(_x select 1) select _i]) then {
					_vehicle addBackpackCargoGlobal [(_x select 0) select _i,(_x select 1) select _i];
				};
			};
		};
	};

	_vehicle spawn {
		uiSleep 10;
		_this allowDamage true;
		_this enableSimulation true;
	};
} forEach _queryResult;

diag_log "------------- Persistent Vehicles Load  -------------";
diag_log format["Time to complete: %1 (in seconds)",(diag_tickTime - _tickTime)];
diag_log format["Total Persistent Vehicles: %1", count _spawnedVehicles];
diag_log "------------------------------------------------";

SRV_VehiclesLoaded = true;
publicVariable "SRV_VehiclesLoaded";

_spawnedVehicles spawn {
	uiSleep 900;

	{
		private _vehicle = _x;
		private _dbInfo = _vehicle getVariable ["ga_dbInfo",[]];
		private _side = _vehicle getVariable ["ga_side",""];

		if (count _dbInfo > 0) then {
			if (count (crew  _vehicle) > 0) exitWith {};
			if !(local _vehicle) exitWith {};

			private _uid = _dbInfo select 0;
			private _plate = _dbInfo select 1;
			private _classname = typeof _vehicle;

			private _player = [_uid, false] call TON_fnc_getPlayer;
			if !(isNull _player && _side == "cop") exitWith {};
			if (isPlayer _player && _side == "cop") exitWith {};

			deleteVehicle _vehicle;

			//_query = format["UPDATE vehicles SET active='0', inventory='%4', persistentServer='0' WHERE pid='%1' AND plate='%2' AND classname='%3'",_uid,_plate,_classname, [[[],0]] call RDB_fnc_mresArray];
			_query = format["UPDATE vehicles SET active='0', persistentServer='0' WHERE pid='%1' AND plate='%2' AND classname='%3'",_uid,_plate,_classname];
			[_query,1] call RDB_fnc_asyncCall;
		};
	} forEach _this;
};
