// File: fn_keyDrop.sqf

params[["_control", controlNull]];
disableSerialization;

// Find display
private _display = findDisplay 2700;
if (isNull _display) exitWith {};

// Controls
private _vehicleList = _display displayCtrl 2702;
private _playerList = _display displayCtrl 2703;

// Find selected vehicle
private _vehicleIndex = (lbCurSel _vehicleList);
private _vehicle = life_vehicles select _vehicleIndex;
_owners = _vehicle getVariable "ga_vehOwners";

// Check if player has keys
private _vehicleOwners = _vehicle getVariable ["ga_vehOwners", []];
if ((_vehicleOwners findIf {(getPlayerUID player) isEqualTo (_x select 0)}) isEqualTo -1) exitWith {};

// Check if vehicle is impounded
if (((_vehicle distance impound_obj) < 50)) exitWith {

	// Check if player is orininal owner of car
	if ((getPlayerUID player) isEqualTo (_vehicleOwners select 0) select 0) exitWith {

		// Remove vehicle
		life_vehicles deleteAt _vehicleIndex;
		deleteVehicle _vehicle;
	};

	// Remove vehicle from keychain
	life_vehicles deleteAt _vehicleIndex;
	_vehicleOwners deleteAt (_vehicleOwners findIf {(getPlayerUID player) isEqualTo (_x select 0)});
	_vehicle setVariable ["ga_vehOwners", _vehicleOwners, true];
};

// Remove vehicle from keychain
life_vehicles deleteAt _vehicleIndex;
_vehicleOwners deleteAt (_vehicleOwners findIf {(getPlayerUID player) isEqualTo (_x select 0)});
_vehicle setVariable ["ga_vehOwners", _vehicleOwners, true];

// Refresh
[] spawn life_fnc_keyMenu;
