// TON_fnc_disabledVehicle.sqf
//Author : Fitz
//Handles the random event for the disabling of vehicles

if (SRV_disableVehicle) exitWith {};

waitUntil{ uiSleep 5; (!([] call life_fnc_activeFederalEvent) && !(SRV_lastRobbery > (serverTime - (60 * 15))))};

private _number = selectRandom [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16];
//Possible locations
private _vehicleConfig = switch (_number) do {
	case 1: {["B_Heli_Transport_01_camo_F",[16587.4,17219.2,0]]; };

	case 2: {["B_T_LSV_01_armed_F", [10387.5,8729.71,0]]; };
	case 3: {["B_T_LSV_01_armed_F", [4231.03,15070.5,0]]; };
	case 4: {["B_T_LSV_01_armed_F", [14234.2,21226.7,0]]; };
	case 5: {["B_T_LSV_01_armed_F", [12807.5,16662.9,0]]; };

	case 6: {["B_Boat_Armed_01_minigun_F",[15455,15813.7,0]]; };
	case 7: {["B_Boat_Armed_01_minigun_F", [12622,14169.1,0]]; };

	case 8: {["B_CargoNet_01_ammo_F",[14508.4,17594.1,0]]; };
	case 9: {["B_CargoNet_01_ammo_F",[13344.8,13387,0]]; };
	case 10: {["B_CargoNet_01_ammo_F",[4870.84,21930.4,0]]; };
	case 11: {["B_CargoNet_01_ammo_F",[20238.5,11546.6,0]]; };
	case 12: {["B_CargoNet_01_ammo_F",[13797.2,6391.56,0]]; };

	case 13: {["B_Heli_Transport_03_unarmed_F",[13592.8,12172,0]]; };
	case 14: {["B_Heli_Transport_03_unarmed_F",[7128.01,22061.1,0]]; };
	case 15: {["B_Heli_Transport_03_unarmed_F",[4213.88,11725.7,0]]; };
	case 16: {["B_Heli_Transport_03_unarmed_F",[18371.1,15538.1,0]]; };
};

_vehicleConfig params ["_vehicle","_location"];

private _vehicleName = switch (_vehicle) do {
	case "B_Heli_Transport_01_camo_F" :{"Ghosthawk Armed"};
	case "B_T_LSV_01_armed_F" : {"Prowler HMG"};
	case "B_Boat_Armed_01_minigun_F" : {"Minigun Boat"};
	case "B_CargoNet_01_ammo_F" : {"Rebel Weapons Cache"};
	case "B_Heli_Transport_03_unarmed_F" : {"APD Evidence Transfer"};
	default {""};
};

private _lootCache = false;
private _apdCache = false;

if (_vehicle isEqualTo "B_CargoNet_01_ammo_F") then {_lootCache = true;};
if (_vehicle isEqualTo "B_Heli_Transport_03_unarmed_F") then {_apdCache = true;};

//Log
format ["-RandomEvent- -LOGGED(%1)- Disabled Vehicle event started - vehicle: %2 - %3 - pos: ", ASY_Server, _vehicleName, _vehicle, _location] call A3Log;

private _vehicle = createVehicle [_vehicle, _location, [], 0, "CAN_COLLIDE"];
if ((typeOf _vehicle) isEqualTo "B_Boat_Armed_01_minigun_F") then {[_vehicle] call life_fnc_clearVehicleAmmo;};

_vehicle enableRopeAttach false;
_vehicle addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
_vehicle setVariable ["ga_vehOwners", [["000000000", "Disabled Vehicle"]], true];
_vehicle setVariable ["ga_side", "civ", true];
_vehicle setVariable ["ga_dbInfo", ["EVENTVEHICLE", 0], true];
_vehicle setVariable ["ga_disabledVehicle", [-1, false, "", objNull], true];
_vehicle setHitPointDamage ["HitHull", 0.5];
_vehicle setVariable ["ga_disableVehicle", true, true];
_vehicle disableTIEquipment true;
_vehicle setVehicleLock "LOCKED";
_vehicle lockCargo true;
_vehicle setPosATL _location;
_vehicle allowDamage false;

clearWeaponCargoGlobal _vehicle;
clearMagazineCargoGlobal _vehicle;
clearBackpackCargoGlobal _vehicle;
clearItemCargoGlobal _vehicle;

SRV_disableVehicle = true;
publicVariable "SRV_disableVehicle";

[format ["A disabled %1 has been located by an informant, get over there and secure it before the rebels do", _vehicleName], "basic"] remoteExec ["life_fnc_handleMessage", west];
[format ["A disabled %1 has been located, get over there and secure the it before the APD does!", _vehicleName], "basic"] remoteExec ["life_fnc_handleMessage", civilian];

// 300m redzone on crash site location
createMarkerLocal ["disabled_vehicle", _location];
"disabled_vehicle" setMarkerShapeLocal "ELLIPSE";
"disabled_vehicle" setMarkerSizeLocal [300, 300];
"disabled_vehicle" setMarkerTypeLocal "mil_dot";
"disabled_vehicle" setMarkerBrushLocal "DiagGrid";
"disabled_vehicle" setMarkerColorLocal "ColorRed";
"disabled_vehicle" setMarkerText _vehicleName;

createMarkerLocal ["disabled_vehicle_1", _location];
"disabled_vehicle_1" setMarkerShapeLocal "ICON";
"disabled_vehicle_1" setMarkerTypeLocal "respawn_para";
"disabled_vehicle_1" setMarkerSizeLocal [1.3, 1.3];
"disabled_vehicle_1" setMarkerColorLocal "ColorBlack";
"disabled_vehicle_1" setMarkerText _vehicleName;

private _startTime = serverTime;
_vehicle setVariable ["ga_disabledVehicle", [-1, false, "", objNull], true];

waitUntil {uiSleep 5; (!(_startTime > serverTime - 900))};

// If not defused in time, kaboom!
if (!(_startTime > serverTime - 900) && !(_vehicle getVariable ["ga_disabledVehicle", [-1, false, "", objNull]] param [1, false])) exitWith {

	_vehicle allowDamage true;
	[format ["The bomb was not defused in time and will explode in 3 seconds!"], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
	uiSleep 3;

	private _bomb = "Bo_Mk82" createVehicle [0,0,9999];
	private _asy_pos = getPosATL _vehicle;
	_bomb setPosATL _asy_pos;
	_bomb setVelocity [100, 0, 0];
	private _nearVehicles = nearestObjects [_bomb, ["Car", "Truck", "Air", "Ship"], 10];
	{ _x setDamage 1 } forEach _nearVehicles;

	deleteMarker "disabled_vehicle";
	deleteMarker "disabled_vehicle_1";
	format ["-RandomEvent- -LOGGED(%1)- Disabled Vehicle drop ended - exploded", ASY_Server] call A3Log;
	SRV_disableVehicle = false;
	publicVariable "SRV_disableVehicle";
	if ((_lootCache) || _apdCache) then {deleteVehicle _vehicle};
	if (!SRV_disableVehicle) exitWith {};
};

SRV_disableVehicle = false;
publicVariable "SRV_disableVehicle";

(_vehicle getVariable ["ga_disabledVehicle", [-1, false, "", objNull]]) params ["_gangID", "_isDefused", "_gangName", "_defuserObj"];
_vehicle setVariable ["ga_disableVehicle", false, true];
_vehicle allowDamage true;

//Spawn Loot
private _playerCount = count allPlayers;
private _totalItems = 0;

switch (true) do {
	case (_playerCount >= 80) : {_totalItems = 18};
	case (_playerCount >= 60) : {_totalItems = 15};
	case (_playerCount >= 40) : {_totalItems = 12};
	case (_playerCount >= 20) : {_totalItems = 10};
	default {_totalItems = 10};
};

private _lootSpawned = [];
private _lootSpawnedV = [];
if (_lootCache) then {
	private _lootTable = [
		["V_HarnessOGL_brn", nil, nil], 5,													//Suicide vest
		[selectRandom ["HandGrenade", "MiniGrenade"], nil, nil], 7, 						//Grenades
		["arifle_Katiba_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 13, 	//Katiba
		["arifle_ARX_hex_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 13, 	//Type 115
		["LMG_Mk200_F", "200Rnd_65x39_cased_Box", (round random [1, 2, 4])], 7, 			//MK200
		["LMG_03_F", "200Rnd_556x45_Box_F", (round random [1, 2, 4])], 7, 					//LIM
		["launch_RPG7_F", "RPG7_F", (round random [1, 1, 3])], 5, 							//RPG-7
		[selectRandom ["srifle_DMR_03_multicam_F", "srifle_EBR_F", "arifle_SPAR_03_snd_F"], "20Rnd_762x51_Mag", (round random [5, 7, 10])], 13, 	//762mm rifles
		["arifle_AK12_F", "75rnd_762x39_AK12_Mag_F", (round random [2, 3, 4])], 8, 			//AK-12
		[selectRandom ["arifle_MXC_Black_F", "arifle_MX_F"], "30Rnd_65x39_caseless_mag", (round random [1, 2, 4])], 13, 	//BH rifles
		[selectRandom ["SMG_03C_TR_khaki", "SMG_03_TR_khaki"], "50Rnd_570x28_SMG_03", (round random [1, 2, 4])], 9 		//P90s
	];

	// Generate and add physical loot
	for "_i" from 1 to _totalItems do {
		private _item = selectRandomWeighted _lootTable;
		_lootSpawned append [[(_item select 0), 1]];
		if (!isNil {_item select 1;}) then {
			_lootSpawned append [[_item select 1, _item select 2]];
		};
		_lootSpawned append [[selectRandom ["optic_Arco_blk_F", "optic_MRCO", "optic_hamr"], 1]];
	};

	{
		_vehicle addItemCargoGlobal _x;
	} forEach _lootSpawned;
};

if (_apdCache) then {
	private _lootTable = [
	["V_HarnessOGL_ghex_F", nil, nil], 5,													//Suicide vest
	[selectRandom ["HandGrenade", "MiniGrenade"], nil, nil], 7, 							//Grenades
	["LMG_Mk200_F", "200Rnd_65x39_cased_Box", (round random [1, 2, 4])], 7, 				//MK200
	["LMG_03_F", "200Rnd_556x45_Box_F", (round random [1, 2, 4])], 7, 						//LIM
	//["launch_RPG32_green_F", "RPG32_HE_F", (round random [1, 1, 3])], 5, 					//RPG-32
	["srifle_DMR_07_blk_DMS_F", "20Rnd_650x39_Cased_Mag_F", (round random [1, 1, 3])], 5, 	//CMR
	["LMG_Zafir_F", "150Rnd_762x54_Box", (round random [1, 1, 3])], 5, 						//Zafir
	[selectRandom ["srifle_DMR_03_multicam_F", "srifle_EBR_F", "arifle_SPAR_03_snd_F"], "20Rnd_762x51_Mag", (round random [5, 7, 10])], 13,		//762mm rifles
	[selectRandom ["arifle_MXC_Black_F", "arifle_MX_F"], "30Rnd_65x39_caseless_mag", (round random [1, 2, 4])], 13		//BH rifles
	];

	// Generate and add physical loot
	for "_i" from 1 to _totalItems do {
		private _item = selectRandomWeighted _lootTable;
		_lootSpawned append [[(_item select 0), 1]];
		if (!isNil {_item select 1;}) then {
			_lootSpawned append [[_item select 1, _item select 2]];
		};
		_lootSpawned append [[selectRandom ["optic_Arco_blk_F", "optic_MRCO", "optic_hamr"], 1]];
	};

	{
		_vehicle addItemCargoGlobal _x;
	} forEach _lootSpawned;

	// Virtual loot table
	private _totalItemsV = _totalItems * 2;
	private _lootTableV = [
		["lockpick", (round random [10, 15, 20])], 60,
		["redgull", (round random [10, 15, 20])], 60,
		["speedbomb", (round random [1, 1, 3])], 1,
		["element115", (round random [1, 1, 3])], 1,
		["phonebomb", (round random [1, 1, 3])], 1,
		["arsonistkit", (round random [1, 1, 3])], 1,
		["scotch_2", (round random [30, 35, 40])], 20,
		["bank_money", (round random [9000, 12000, 20000])], 25,
		["meth", (round random [10, 15, 20])], 40,
		["heroinp", (round random [20, 30, 35])], 45,
		["turtle", (round random [6, 8, 12])], 30,
		["crankp", (round random [6, 8, 15])], 30,
		["nitro", 3], 15,
		["moonshine", (round random [15, 20, 35])], 20,
		["goldbar", 1], 8,
		["goldnugget", 1], 12
	];

	// Generate and add virtual loot
	for "_i" from 1 to _totalItemsV do {
		private _itemV = selectRandomWeighted _lootTableV;

		private _index = _lootSpawnedV findIf {(_x select 0) == (_itemV select 0)};
		if (_index isEqualTo -1) then {
			_lootSpawnedV pushBack [(_itemV select 0), (_itemV select 1)];
		} else {
			private _currentAmount = (_lootSpawnedV select _index) select 1;
			(_lootSpawnedV select _index) set [1, _currentAmount + (_itemV select 1)];
		};
	};

	// Add virtual items & weight for the vehicle
	private _totalWeight = 0;
	private _itemWeight = 0;
	private _vLoot = [_lootSpawnedV, 0];

	if !(_vLoot isEqualTo ([[], 0])) then {
		{
			_x params ["_item", "_amount"];
			_itemWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
			_totalWeight = _totalWeight + (_itemWeight * _amount);
		} forEach (_vLoot select 0);

		if !(_totalWeight isEqualTo (_vLoot select 1)) then {
			_vLoot set [1, _totalWeight];
		};
	};

	_vehicle setVariable ["ga_vinv", _vLoot, true];
};

private _defuserObjName = if (isNull _defuserObj) then {_gangName} else {name _defuserObj};

if !(_gangName == "APD") then {[format ["%1 has successfully secured the %3. %2 Are now able to use the %3.", _defuserObjName, _gangName,_vehicleName], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
	_vehicle setVehicleLock "UNLOCKED";
}
else
{
	[format ["APD has successfully secured the %1.", _vehicleName], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
};

deleteMarker "disabled_vehicle";
deleteMarker "disabled_vehicle_1";
format ["-RandomEvent- -LOGGED(%1)- Disabled Vehicle drop ended - secured - loot: %2 vloot: %3", ASY_Server, _lootSpawned, _lootSpawnedV] call A3Log;
