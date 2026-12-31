// File: fn_vehicleCreate.sqf
// Author: Tonic
// Description: Adds a vehicle to the DB from vehicleShopBuy

params [
	["_playerObj", objNull, [objNull]],
	["_vehicle", objNull, [objNull]],
	["_playerUID", "", [""]],
	["_side", "", [""]],
	["_color", 0, [0]],
	["_mods", [0,0,0,0,0,0,0,0,0], [[]]],
	["_isSwat", false, [false]],
	["_isFirefighter", false, [false]],
	["_isSRT", false, [false]]
];

if (isNull _playerObj || isNull _vehicle || _side isEqualTo "") exitWith {};

if ([_playerObj, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

if !(_playerUID isEqualTo (getPlayerUID _playerObj)) exitWith {};
if !(_side in ["med", "civ", "cop"]) exitWith {};

private _classname = typeOf _vehicle;
private _plate = round (random 999998);

private _type = switch (true) do {
	case (_className in ["C_Kart_01_Blu_F", "C_Kart_01_Fuel_F", "C_Kart_01_Red_F", "C_Kart_01_Vrana_F"]): {"Kart"};
	case (_vehicle isKindOf "Car"): {"Car"};
	case (_vehicle isKindOf "Tank"): {"Car"}; // Obviously <--
	case (_vehicle isKindOf "Air"): {"Air"};
	case (_vehicle isKindOf "Ship"): {"Ship"};
};

if (!_isSwat && !_isFirefighter) then {
	_mods = [_mods] call RDB_fnc_mresArray;
	if (_isSRT) then {
		private _query = format ["INSERT INTO vehicles (side, classname, type, pid, alive, active, virt_inv, color, plate, phys_inv, mods) VALUES ('%1', '%2', '%3', '%4', '1','%7','""[[],0]""', '%5', '%6','""[[],0]""','%8')", "srt", _classname, _type, _playerUID, _color, _plate, ASY_Server, _mods];
		[_query,1] spawn RDB_fnc_asyncCall;
	} else {
		private _query = format ["INSERT INTO vehicles (side, classname, type, pid, alive, active, virt_inv, color, plate, phys_inv, mods) VALUES ('%1', '%2', '%3', '%4', '1','%7','""[[],0]""', '%5', '%6','""[[],0]""','%8')", _side, _classname, _type, _playerUID, _color, _plate, ASY_Server, _mods];
		[_query,1] spawn RDB_fnc_asyncCall;
	};
};

_vehicle setVariable ["ga_dbInfo", [_playerUID, _plate], true];

[_vehicle] call life_fnc_clearVehicleAmmo;

switch (true) do {
	case (_isSwat): {
		format ["-SWATVEHICLE- %1 (%2) pulled out a %3 (%4), POS: %5", (name _playerObj), _playerUID, getText (configFile >> "CfgVehicles" >> _className >> "displayName"), _plate, (getPos _playerObj)] call TON_fnc_logIt;
	};
	case (_isFirefighter): {
		format ["-FIREFIGHTERVEHICLE- %1 (%2) pulled out a %3 (%4), POS: %5", (name _playerObj), _playerUID, getText (configFile >> "CfgVehicles" >> _className >> "displayName"), _plate, (getPos _playerObj)] call TON_fnc_logIt;
	};
	case (_isSRT): {
		format ["-SRTVEHICLE- %1 (%2) bought a %3 (%4), POS: %5", (name _playerObj), _playerUID, getText (configFile >> "CfgVehicles" >> _className >> "displayName"), _plate, (getPos _playerObj)] call TON_fnc_logIt;
	};
	default {
		format ["-VEHICLEBUY- %1 (%2) bought a %3 (%4), POS: %5", (name _playerObj), _playerUID, getText (configFile >> "CfgVehicles" >> _className >> "displayName"), _plate, (getPos _playerObj)] call TON_fnc_logIt;
	};
};
