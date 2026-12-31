// File: fn_persistentVehiclesSave.sqf

private _tickTime = diag_tickTime;
private ["_vehicle", "_dbInfo", "_plate", "_uid", "_lockpickers", "_saveVeh", "_vehPos", "_virtualTrunkData", "_query", "_maxAmmo", "_ammo", "_vehWear", "_classname", "_player", "_physicalTrunkData", "_side"];
private _totalSaved = 0;

{
	_vehicle = _x;
	_saveVeh = false;
	_dbInfo = _vehicle getVariable ["ga_dbInfo", []];
	_side = _vehicle getVariable ["ga_side", ""];

	if ((_dbInfo isNotEqualTo []) && !(_side isEqualTo "med")) then {

		_dbInfo params [
			["_uid", "", [""]],
			["_plate", 0, [0]],
			["_isGang", false, [false]]
		];

		_vehPos = getPos _vehicle;
		_lockpickers = (_vehicle getVariable ["ga_vehOwners", []]) select {!(_uid in _x)};

		if (_vehicle isKindOf "Air" && (speed _vehicle > 5)) exitWith {};

		// Check if owner is nearby
		_vehOwnerObj = [_uid] call TON_fnc_uidToPlayer;
		if (!(isNull _vehOwnerObj) || (isPlayer _vehOwnerObj)) then {
			if (_vehOwnerObj distance _vehPos < 250) then {
				_saveVeh = true;
			};
		};

		// Check for every key holder
		{
			if (_saveVeh) exitWith {};
			_x params ["_xVehKeychainUID", "_xVehOwnerName"];
			_xPlayerObj = [_xVehKeychainUID] call TON_fnc_uidToPlayer;
			if (!(isNull _xPlayerObj) || (isPlayer _xPlayerObj)) then {
				if (_xPlayerObj distance _vehPos < 250) exitWith {
					_saveVeh = true;
				};
			};
		} forEach _lockpickers;

		if !(_saveVeh) exitWith {};

		_vehicle setVariable ["ga_trunkLock", true, true];

		_virtualTrunkData = _vehicle getVariable ["ga_vinv", [[], 0]];
		_virtualTrunkData = [_virtualTrunkData] call RDB_fnc_mresArray;
		_physicalTrunkData = [getItemCargo _vehicle, getMagazineCargo _vehicle, getWeaponCargo _vehicle, getBackpackCargo _vehicle];
		_physicalTrunkData = [_physicalTrunkData] call RDB_fnc_mresArray;
		_lockpickers = [_lockpickers] call RDB_fnc_mresArray;
		_classname = typeOf _vehicle;
		_savedPos = if (surfaceIsWater (getPosATL _vehicle)) then {getPosASL _vehicle} else {getPosATL _vehicle};

		_ammo = 1;
		_maxAmmo = switch (typeOf _vehicle) do {
			case "B_G_Offroad_01_armed_F": {400};
			case "O_LSV_02_armed_F": {1500};
			case "I_C_Offroad_02_LMG_F": {600};
			default {400};
		};

		if (_classname in ["B_G_Offroad_01_armed_F", "I_C_Offroad_02_LMG_F", "O_LSV_02_armed_F"]) then {
			{
				_ammo = _ammo + (_x select 1);
			} forEach (magazinesAmmoFull _vehicle);
			_ammo = _ammo / _maxAmmo;
		};
		_vehWear = [(damage _vehicle), (fuel _vehicle), _ammo];

		if (_saveVeh) then {
			if (_isGang) then {
				_query = format ["UPDATE vehicles SET virt_inv='%1', phys_inv='%10', persistentServer='%2', persistentPos='%3', persistentDir='%4', persistentPickers='%5', vehwear='%6' WHERE gangid='%7' AND plate='%8' AND classname='%9'", _virtualTrunkData, ASY_Server, _savedPos, (getDir _vehicle), _lockpickers, _vehWear, _uid, _plate, _classname, _physicalTrunkData];
				[_query, 1] call RDB_fnc_asyncCall;
			} else {
				_query = format ["UPDATE vehicles SET virt_inv='%1', phys_inv='%10', persistentServer='%2', persistentPos='%3', persistentDir='%4', persistentPickers='%5', vehwear='%6' WHERE pid='%7' AND plate='%8' AND classname='%9'", _virtualTrunkData, ASY_Server, _savedPos, (getDir _vehicle), _lockpickers, _vehWear, _uid, _plate, _classname, _physicalTrunkData];
				[_query, 1] call RDB_fnc_asyncCall;
			};

			_totalSaved = _totalSaved + 1;
		};
	};
} forEach vehicles;

diag_log "------------- Persistent Vehicles Save  -------------";
diag_log format ["Time to complete: %1 (in seconds)", (diag_tickTime - _tickTime)];
diag_log format ["Total Persistent Vehicles: %1", _totalSaved];
diag_log "------------------------------------------------";

SRV_VehiclesSaved = true;
