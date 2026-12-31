// File: fn_airDropMedic.sqf
// Author: Henry
// Description: Medical airdrop with supplies

params [
	["_owner", objNull, [objNull]]
];

// limits drops to 10 min apart
if (life_airDropMed_last > serverTime - 1800) exitWith {};

// Limit to 1 drop on map
if !(isNull medicAirDrop) then {
	deleteVehicle medicAirDrop;
	deleteMarker "AirDropMed1";
	deleteMarker "AirDropMed1";
};

// Compacted Path Generator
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
	[18987, 15006, 0]
];

private _randomCenterPoint = [(selectRandom _centerPoints), 1, 1000, 1, 0, 0, 0, [], [[16993, 16010, 0], [16993, 16010, 0]]] call BIS_fnc_findSafePos;

private _randomDirection = floor (random 360);
private _fixedDistance = 5000;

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
[_startPoint, _endPoint, 400, "NORMAL", "O_Heli_Transport_04_medevac_F", CIVILIAN] call BIS_fnc_ambientFlyBy;
private _airplane = (_startPoint nearEntities ["O_Heli_Transport_04_medevac_F", 500]) param [0, objNull]; //credit to gnashes

[_airplane, 900] call TON_fnc_setCleanTime;
_airplane allowDamage false;

for "_i" from 1 to 4 do {
	_airplane setObjectTextureGlobal [(_i - 1), format ["images\med_heli_taruext%1.jpg", _i]];
};

uisleep 90;

// Spawn airdrop
medicAirDrop = "C_IDAP_CargoNet_01_supplies_F" createVehicle [0, 0, 0];
clearWeaponCargoGlobal medicAirDrop;
clearMagazineCargoGlobal medicAirDrop;
clearBackpackCargoGlobal medicAirDrop;
clearItemCargoGlobal medicAirDrop;

[_airplane] spawn{
	params ["_airplane"];

	// Spawn parachute
	private _parachute = "B_Parachute_02_F" createVehicle [0, 0, 0];
	medicAirDrop setPos [(getPos _airplane) select 0, (getPos _airplane) select 1, 350];
	_parachute setPos (getPos medicAirDrop);
	_parachute attachTo [medicAirDrop];

	uiSleep 1.5;
	detach _parachute;
	medicAirDrop attachTo [_parachute, [0, 0, 1]];
};

// Physical loot table
private _totalItems = round random [5, 10, 15];
private _lootSpawned = [];
private _lootTable = [
	// ["FirstAidKit", nil, nil], 25,
	["Toolkit", nil, nil], 25,
	["Binocular", nil, nil], 12,
	["Integrated_NVG_F", nil, nil], 13,
	["SmokeShell", nil, nil], 25
];

// Generate and add physical loot
for "_i" from 1 to _totalItems do {
	private _item = selectRandomWeighted _lootTable;
	_lootSpawned append [[(_item select 0), 1]];
};

{
	medicAirDrop addItemCargoGlobal _x;
} forEach _lootSpawned;

// Virtual loot table
private _totalItemsV = round random [2, 4, 6];
private _lootSpawnedV = [];
private _lootTableV = [
	["bloodbag", (round random [5, 10, 15])], 25,
	["redgull", (round random [3, 5, 10])], 25,
	["firstAidKit", (round random [3, 5, 10])], 25,
	["adrenalineShot", (round random [1, 3, 5])], 25,
	["defib", (round random [1, 3, 5])], 25
];

// Generate and add virtual loot
for "_i" from 1 to _totalItemsV do {
	private _itemV = selectRandomWeighted _lootTableV;
	_lootSpawnedV append [[(_itemV select 0), (_itemV select 1)]];
};

medicAirDrop setVariable ["ga_vehOwners", [[getPlayerUID _owner, name _owner]], true];
medicAirDrop setVariable ["ga_vcap", 500, true];
medicAirDrop setVariable ["ga_vinv", [_lootSpawnedV, 1000], true];

waitUntil {uiSleep 3; alive medicAirDrop};

_airplane allowDamage true;
{ _airplane deleteVehicleCrew _x } forEach crew _airplane;

uiSleep 1;

// Temporary 300m redzone on airdrop location
createMarkerLocal ["AirDropMed1", medicAirDrop];
"AirDropMed1" setMarkerTypeLocal "mil_dot";
"AirDropMed1" setMarkerColorLocal "ColorGreen";
"AirDropMed1" setMarkerText "";

createMarkerLocal ["AirDropMed2", medicAirDrop];
"AirDropMed2" setMarkerShapeLocal "ICON";
"AirDropMed2" setMarkerTypeLocal "respawn_para";
"AirDropMed2" setMarkerSizeLocal [0.8, 0.8];
"AirDropMed2" setMarkerColorLocal "ColorGreen";
"AirDropMed2" setMarkerText "Medical Airdrop";

waitUntil {uiSleep 3; ((getPosATL medicAirDrop) select 2) < 70};

// Attach smoke1 and flare1
private _flare1 = "F_20mm_White" createVehicle [0, 0, 0];
_flare1 attachTo [medicAirDrop, [0, 0, 1.5]];
private _smoke1 = "SmokeShellRed" createVehicle [0, 0, 0];
_smoke1 attachTo [medicAirDrop, [0, 0, 1]];

waitUntil {uiSleep 3; (getPosATL medicAirDrop select 2 < 15)};

// Attach smoke2 and flare2
private _flare2 = "F_20mm_White" createVehicle [0, 0, 0];
_flare2 attachTo [medicAirDrop, [0, 0, 1.5]];
private _smoke2 = "SmokeShellRed" createVehicle [0, 0, 0];
_smoke2 attachTo [medicAirDrop, [0, 0, 1]];

// Reset variables
life_airDropMed_last = serverTime;

[] spawn{
	while {alive medicAirDrop} do {
		"AirDropMed1" setMarkerPos (getPos medicAirDrop);
		"AirDropMed2" setMarkerPos (getPos medicAirDrop);

		// Teleport it back to land
		if (surfaceIsWater (getPos medicAirDrop)) then {
			private _landArea = [(getPos medicAirDrop), 1, 1000, 1, 0, 0, 0, [], [[12629, 8033, 5], [12629, 8033, 5]]] call BIS_fnc_findSafePos;
			medicAirDrop setPos [_landArea select 0, _landArea select 1, 10];
		};
		uiSleep 5;
	};
};

uiSleep 10;
format ["-RANDOMEVENT- -LOGGED(%1)- Medical Air Drop Event Completed", ASY_Server] call A3Log;