// File: fn_lockdownSRV.sqf
// Author: Fitz
// Description: Handles the lockdown of HQ and subsequent events
params [
	["_hqID", -1, [0]],
	["_player", objNull, [objNull]]
];

//SRV_lockdown = [false,false,-1800,-1800]
//0 active
//1 Crate spawned
//2 Start time
//3 Crate Time

SRV_lockdown set [0, true];
SRV_lockdown set [2, serverTime];
publicVariable "SRV_lockdown";

private _crateLocation = switch (_hqID) do {
	case 0: {selectRandom [[14093.8,18843.5,0], [14036.5,18470.1,0], [13934.2,18666.9,0], [13930.2,18662.9,0], [14414,18921.6,0]]};  //Athira
	case 1: {selectRandom [[3507.54,12737.3,0], [3781.15,12988.9,0], [3667.13,13345.7,0], [3504.98,13366.4,0], [3064.23,13194.1,0]]};  //Kavala
	case 2: {selectRandom [[16906.7,12641.1,0], [16963.2,12738.1,0], [16589.3,12460.9,0], [16542.7,12802.6,0], [17253.2,12394.5,0]]};  //Pyrgos
	case 3: {selectRandom [[25761,21371.5,0], [25682.2,21415.1,0], [25819.2,21295.6,0], [25632.3,21080.9,0], [25367.2,21578,0]]};  //Sofia
	default {};
};

private _hqName = switch (_hqID) do {
	case 0: {"Athira"};
	case 1: {"Kavala"};
	case 2: {"Pyrgos"};
	case 3: {"Sofia"};
	default {};
};

private _swat = switch (_hqID) do {
	case 0: {12};
	case 1: {13};
	case 2: {14};
	case 3: {15};
	default {};
};

private _hqMarker = switch (_hqID) do {
	case 0: {"police_hq_2"};
	case 1: {"police_hq_1"};
	case 2: {"police_hq_4"};
	case 3: {"copairshop_2"};
	default {};
};

private _centerPos = getMarkerPos _hqMarker;

[[1, format ["The APD is locking down %1 HQ under heavy attack!", _hqName]], "life_fnc_broadcast", [civilian, independent, west], false, false] spawn life_fnc_MP;
format ["-HQLOCKDOWN- -LOGGED(%1)- Officer %2(%3) has commenced the locking down of %4 HQ", ASY_Server, name _player, getPlayerUID _player, _hqName] call A3Log;

createMarkerLocal ["lockdownMarker", _centerPos];
"lockdownMarker" setMarkerShapeLocal "ICON";
"lockdownMarker" setMarkerTypeLocal "Contact_dot1";
"lockdownMarker" setMarkerSizeLocal [1.3, 1.3];
"lockdownMarker" setMarkerColorLocal "ColorBlack";
"lockdownMarker" setMarkerText "HQ in lockdown";

createMarkerLocal ["lockdownMarkerCircle", _centerPos];
"lockdownMarkerCircle" setMarkerShapeLocal "ellipse";
"lockdownMarkerCircle" setMarkerTypeLocal "select";
"lockdownMarkerCircle" setMarkerSizeLocal [120, 120];
"lockdownMarkerCircle" setMarkerColor "ColorRed";

[_player, _swat] spawn TON_fnc_requestSwat;

uiSleep 300;
SRV_lockdown set [3, serverTime];
publicVariable "SRV_lockdown";

private _lockdownCrate = "B_CargoNet_01_ammo_F" createVehicle _crateLocation;
clearWeaponCargoGlobal _lockdownCrate;
clearMagazineCargoGlobal _lockdownCrate;
clearBackpackCargoGlobal _lockdownCrate;
clearItemCargoGlobal _lockdownCrate;
_lockdownCrate setVariable ["ga_vehOwners", [[76561198990000001, "Asylum Police Department: Evidence Division"]], true];
_lockdownCrate setVariable ["ga_lockdownLoot", true, true];
[_lockdownCrate, 1200] spawn TON_fnc_setCleanTime;
uiSleep 1;

//Wipe Crate and add loot
private _loot =count (allPlayers select {side _x isEqualTo civilian && _x distance2D _centerPos <= 250});
private _cops =count (allPlayers select {side _x isEqualTo west && _x distance2D _centerPos <= 250});

private _totalItemsV = round random [75, 100, 175];
private _multiplier = (_loot + _cops) * 2;
_totalItemsV = (_totalItemsV + _multiplier);
private _lootSpawnedV = [];

//Loot Table
private _lootTableV = [
	["crankp", 15],
	["mullet", 45],
	["deskChair", 20],
	["apdIntel", 1],
	["cigars",15],
	// ["pixied",25],
	["scotch_3",25],
	["cocainep",25],
	["manflesh",30]
];

_lockdownCrate setVariable ["ga_vinv", [_lootTableV, 1000], true];
[[1, format ["In the chaos of the %1 APD HQ lockdown, a crate of valuable contraband has gone missing somewhere in %1, the APD Security Code expires in 10 minutes", _hqName]], "life_fnc_broadcast", [civilian, independent, west], false, false] spawn life_fnc_MP;

format ["-HQLOCKDOWN- -LOGGED(%1)- The HQ lockdown crate has spawned at %2, in city of %3 with loot: %4", ASY_Server, _crateLocation, _hqName, _lootSpawnedV] call A3Log;

uiSleep 300;

[[1, format ["An informant has located the APD crate in %1, a corrupt government stooge has pushed its location to your GPS", _hqName]], "life_fnc_broadcast", [civilian, independent, west], false, false] spawn life_fnc_MP;

createMarkerLocal ["crateMarkerCenter",  _crateLocation];
"crateMarkerCenter" setMarkerShapeLocal "ICON";
"crateMarkerCenter" setMarkerTypeLocal "Contact_dot1";
"crateMarkerCenter" setMarkerSizeLocal [1.3, 1.3];
"crateMarkerCenter" setMarkerColorLocal "ColorRed";
"crateMarkerCenter" setMarkerText "Stolen HQ Crate";

 createMarkerLocal ["crateMarkerCircle", _crateLocation];
"crateMarkerCircle" setMarkerShapeLocal "ellipse";
"crateMarkerCircle" setMarkerTypeLocal "select";
"crateMarkerCircle" setMarkerSizeLocal [35, 35];
"crateMarkerCircle" setMarkerColor "ColorRed";

 uiSleep 300;
 [[1, format ["The locking software on the illegal crate has been disabled"]], "life_fnc_broadcast", [west], false, false] spawn life_fnc_MP;

uiSleep 450;

deleteMarker "lockdownMarker";
deleteMarker "crateMarkerCenter";
deleteMarker "crateMarkerCircle";
deleteMarker "lockdownMarkerCircle";


SRV_lockdown =[false,false, -1800, -1800, serverTime];
publicVariable "SRV_lockdown";
SRV_lastRobbery = serverTime;
publicVariable "SRV_lastRobbery";

