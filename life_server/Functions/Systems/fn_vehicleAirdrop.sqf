// File: fn_vehicleAirdrop.sqf
// Author: Mitch
// Description: Random vehicle airdrops

uiSleep (selectRandom [100, 300, 500]);

format ["-RANDOMEVENT- -LOGGED(%1)- Vehicle Airdrop Event started", ASY_Server] call A3Log;

// Delete old markers
deleteMarker "vehicle_airdrop";
deleteMarker "vehicle_airdrop2";

// Random Points
private _centerPoints = [
	[10998, 12013, 0],
	[9990, 7993, 0],
	[8002, 14996, 0],
	[11994, 17974, 0],
	[20989, 14721, 0],
	[23009, 18201, 0],
	[19004, 11026, 0],
	[6966, 18985, 0],
	[15984, 19005, 0],
	[5999, 13006, 0],
	[9993, 14025, 0],
	[7988, 13014, 0],
	[11994, 15997, 0],
	[9993, 16992, 0],
	[18998, 13002, 0],
	[16996, 9996, 0],
	[19003, 9003, 0],
	[21003, 12003, 0],
	[16993, 16010, 0],
	[20000, 18004, 0],
	[21988, 16010, 0],
	[23001, 20005, 0],
	[23988, 22012, 0],
	[26998, 22005, 0],
	[12014, 20013, 0],
	[9969, 20001, 0],
	[13997, 21006, 0],
	[4990, 15983, 0],
	[6996, 17017, 0],
	[14005, 17007, 0],
	[12005, 8013, 0],
	[10996, 8996, 0],
	[20995, 7491, 0],
	[18987, 15006, 0],
	[7985,22627,0]
];

private _randomCenterPoint = [(selectRandom _centerPoints), 1, 1000, 5, 0, 0.1, 0] call BIS_fnc_findSafePos;

private _randomDirection = floor (random 360);
private _fixedDistance = 4000;

private _startPoint = [
	floor ((_randomCenterPoint select 0) - (cos (_randomDirection) * _fixedDistance)),
	floor ((_randomCenterPoint select 1) - (sin (_randomDirection) * _fixedDistance)),
	400
];
private _endPoint = [
	floor ((_randomCenterPoint select 0) + (cos (_randomDirection) * _fixedDistance)),
	floor ((_randomCenterPoint select 1) + (sin (_randomDirection) * _fixedDistance)),
	400
];

// Spawn airplane on path
[_startPoint,_endPoint, 400, "LIMITED", "B_T_VTOL_01_infantry_F", CIVILIAN] call BIS_fnc_ambientFlyBy;
private _airplane = (_startPoint nearEntities ["B_T_VTOL_01_infantry_F", 500]) param [0, objNull]; //credit to gnashes

[_airplane, 900] call TON_fnc_setCleanTime;
_airplane allowDammage false;
copyToClipboard str _randomCenterPoint;
private _closestDistance = _airplane distance2D _randomCenterPoint;
private _currentDistance = 0;

// Wait until plane is closest to the drop point
waitUntil {
	uiSleep 1; 
	_currentDistance = _airplane distance2D _randomCenterPoint;
	if (_currentDistance > _closestDistance) then { (true) } else {
		_closestDistance = _currentDistance;
		(false)
	};
};

// Plane has a slight deviation, if it would drop in the water drop it on the original spot on land instead
private _vehicleSpawnLocation = [0,0,0];
if !(surfaceIsWater getpos _airplane) then {
	_vehicleSpawnLocation = getpos _airplane;
} else {
	_vehicleSpawnLocation = _randomCenterPoint;
	_vehicleSpawnLocation set [2, 400];
};

// Spawn airdrop
private _selectedVehicle = selectRandom ["O_MRAP_02_F", "O_LSV_02_armed_F", "I_MRAP_03_F", "I_C_Offroad_02_LMG_F", "B_G_Offroad_01_armed_F"];
vehicleAirdrop = createVehicle [_selectedVehicle, [0,0,500], [], 0, "CAN_COLLIDE"];
waitUntil {uiSleep 0.1; !isNil "vehicleAirdrop" && {!isNull vehicleAirdrop}};
[vehicleAirdrop] call life_fnc_clearVehicleAmmo;
vehicleAirdrop enableRopeAttach false;
vehicleAirdrop addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
vehicleAirdrop setVariable ["ga_vehOwners", [["76561198990000001", "Vehicle Airdrop"]], true];
vehicleAirdrop setVariable ["ga_side", "civ", true];
vehicleAirdrop setVariable ["ga_canSeize", true, true];
vehicleAirdrop setVariable ["ga_dbInfo", ["EVENTVEHICLE", 0], true];
vehicleAirdrop disableTIEquipment true;
vehicleAirdrop setDamage 0.5;
vehicleAirdrop setVehicleLock "LOCKED";
vehicleAirdrop lockCargo true;

// Bonus cargo - one processed drug (or a gold bar) spawns with the vehicle
private _bonusLootTable = [
	["heroinp", 60, 100],
	["scotch_2", 60, 100],
	["moonshine", 60, 100],
	["marijuana", 60, 100],
	["meth", 25, 30],
	["crankp", 40, 50],
	["goldbar", 1, 1]
];
private _bonusLoot = selectRandom _bonusLootTable;
_bonusLoot params ["_bonusItem", "_bonusMin", "_bonusMax"];
private _bonusQty = round (_bonusMin + random (_bonusMax - _bonusMin));
private _bonusWeight = ["getItemWeight", _bonusItem] call life_fnc_virtItemCfg;

vehicleAirdrop setVariable ["ga_vinv", [[[_bonusItem, _bonusQty]], _bonusWeight * _bonusQty], true];
vehicleAirdrop setVariable ["ga_vcap", 500, true];

// Set variable
vehicleAirdrop setVariable ["ga_vehicleAirdrop", true, true];

private _para = objNull;

[_vehicleSpawnLocation, _para] spawn{
	params [
		["_vehicleSpawnLocation", [], [[]]],
		["_para", objNull, [objNull]]
	];

	// Spawn parachute
	_para = "B_Parachute_02_F" createVehicle [0, 0, 0];
	vehicleAirdrop setPos [(_vehicleSpawnLocation) select 0, (_vehicleSpawnLocation) select 1, 350];
	_para setPos (getPos vehicleAirdrop);
	_para attachTo [vehicleAirdrop];

	uiSleep 1.5;
	detach _para;
	vehicleAirdrop attachTo [_para, [0, 0, 1]];
};

["An illegal vehicle has recently been airdropped onto Altis! Make your way to the vehicle before any civilians get their hands on it!", "basic"] remoteExec ["life_fnc_handleMessage", west];
["An illegal vehicle has recently been airdropped onto Altis! Make your way to the vehicle before anyone else and take it for yourself! Make sure to bring some lockpicks!", "basic"] remoteExec ["life_fnc_handleMessage", civilian];

uiSleep 1;

// 300m redzone on crash site location
createMarkerLocal ["vehicle_airdrop", vehicleAirdrop];
"vehicle_airdrop" setMarkerShapeLocal "ELLIPSE";
"vehicle_airdrop" setMarkerSizeLocal [300, 300];
"vehicle_airdrop" setMarkerTypeLocal "mil_dot";
"vehicle_airdrop" setMarkerBrushLocal "DiagGrid";
"vehicle_airdrop" setMarkerColorLocal "ColorRed";
"vehicle_airdrop" setMarkerText "Vehicle airdrop";

createMarkerLocal ["vehicle_airdrop2", vehicleAirdrop];
"vehicle_airdrop2" setMarkerShapeLocal "ICON";
"vehicle_airdrop2" setMarkerTypeLocal "respawn_para";
"vehicle_airdrop2" setMarkerSizeLocal [1.3, 1.3];
"vehicle_airdrop2" setMarkerColorLocal "ColorBlack";
"vehicle_airdrop2" setMarkerText "Vehicle airdrop";

[vehicleAirdrop, _para] spawn{
	params [
		["_vehicleAirdrop", objNull, [objNull]],
		["_parachute", objNull, [objNull]]
	];

	private _markerPos = getMarkerPos "vehicle_airdrop";

	waitUntil {sleep 0.2; getPosATL _vehicleAirdrop select 2 < 8};
	deleteVehicle _Parachute;
	detach _vehicleAirdrop;

	while {(vehicleAirdrop distance2D _markerPos) < 300 && alive vehicleAirdrop} do {
		"vehicle_airdrop2" setMarkerPos (getPos vehicleAirdrop);
		uiSleep 5;
	};

	deleteMarker "vehicle_airdrop";
	deleteMarker "vehicle_airdrop2";
};
format ["-RANDOMEVENT- -LOGGED(%1)- Vehicle Airdrop Event Completed", ASY_Server] call A3Log;