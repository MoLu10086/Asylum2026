// Author: WitZ
// File: fn_cartelEvent.sqf
// Description: Cartel event every restart.
params [
	["_pos", [0,0,0], [[]]]
];

if (_pos isEqualTo [0,0,0]) exitWith {};

uiSleep (selectRandom [1800, 2900, 3600, 4000, 5400, 7200]);

waitUntil {uiSleep 30; (count allPlayers) >= 70};

if ((serverCycleLength - (serverTime - serverStartTime)) <= 2400) exitWith {};

// Dont start it when gang fortress is active
if (!isNil "gang_fortress_flag" && {((gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) param [2] isEqualTo true)}) exitWith {};

private _spawnAirDrop = {
	params [
		["_pos", [0,0,0], [[]]]
	];

	// Airdrop
	_pos set [2, 150];

	private _container = createVehicle ["B_CargoNet_01_ammo_F", _pos, [], 0, "CAN_COLLIDE"];

	waitUntil {uiSleep 0.5; !isNil "_container" && {!isNull _container}};

	clearWeaponCargoGlobal _container;
	clearMagazineCargoGlobal _container;
	clearBackpackCargoGlobal _container;
	clearItemCargoGlobal _container;
	_container enableRopeAttach false;

	private _parachute = createVehicle ["B_Parachute_02_F", _pos, [], 0, "NONE"];

	_container attachTo [_parachute, [0,0,-0.6]];

	uiSleep 5;

	private _smoke = "SmokeShellRed" createVehicle [0, 0, 0];
	_smoke attachTo [_container, [0, 0, 0]];
	private _light = "Chemlight_red" createVehicle [0, 0, 0];
	_light attachTo [_container, [0,0,0]];

	// Generate Loot
	private _playerCount = count allPlayers;

	private _totalItems = call {
		if (_playerCount >= 90) exitWith {10};
		if (_playerCount >= 80) exitWith {8};
		if (_playerCount >= 70)  exitWith {6};
		if (true) exitWith {4};
	};

	private _lootSpawned = [];
	private _lootTable = [
		["LMG_Zafir_F", "150Rnd_762x54_Box", selectRandom [1, 2]], 3,
		[selectRandom ["arifle_RPK12_lush_F", "arifle_RPK12_arid_F"], "75Rnd_762x39_Mag_F", selectRandom [2, 3, 4]], 3,
		["V_HarnessOGL_brn", nil, nil], 5,													//Suicide vest
		[selectRandom ["HandGrenade", "MiniGrenade"], nil, nil], 7, 					    //Grenades
		["arifle_Katiba_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 13, 	//Katiba
		["arifle_ARX_hex_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 13, 	//Type 115
		["LMG_Mk200_F", "200Rnd_65x39_cased_Box", (round random [1, 2, 4])], 7, 			//MK200
		["LMG_03_F", "200Rnd_556x45_Box_F", (round random [1, 2, 4])], 7, 					//LIM
		["launch_RPG7_F", "RPG7_F", (round random [1, 1, 3])], 5, 							//RPG-7
		[selectRandom ["srifle_DMR_03_multicam_F", "srifle_EBR_F", "arifle_SPAR_03_snd_F"], "20Rnd_762x51_Mag", (round random [5, 7, 10])], 10, //762mm rifles
		["arifle_AK12_F", "75rnd_762x39_AK12_Mag_F", (round random [2, 3, 4])], 8, 			//AK-12
		[selectRandom ["arifle_MXM_F", "arifle_MX_F"], "30Rnd_65x39_caseless_mag", (round random [1, 2, 4])], 10, 						//BH rifles
		[selectRandom ["SMG_03C_TR_khaki", "SMG_03_TR_khaki"], "50Rnd_570x28_SMG_03", (round random [1, 2, 4])], 9 				//P90s
	];

	// Physical
	for "_i" from 1 to _totalItems do {
		private _item = selectRandomWeighted _lootTable;
		_lootSpawned append [[(_item select 0), 1]];
		if (!isNil {_item select 1;}) then {
			_lootSpawned append [[_item select 1, _item select 2]];
		};
		_lootSpawned append [[selectRandom ["optic_Arco_blk_F", "optic_MRCO", "optic_hamr"], 1]];
	};

	{
		_container addItemCargoGlobal _x;
	} forEach _lootSpawned;

	// Virtual
	private _totalItemsV = round random [3, 5, 8];
	private _lootSpawnedV = [];
	private _lootTableV = [
		["lockpick", (round random [10, 15, 20])], 48,
		["redgull", (round random [10, 15, 20])], 24,
		["bloodbag", (round random [10, 15, 20])], 24,
		["firstAidKit", (round random [10, 15, 20])], 24,
		["speedbomb", 1], 4
	];

	for "_i" from 1 to _totalItemsV do {
		private _itemV = selectRandomWeighted _lootTableV;
		_lootSpawnedV append [[(_itemV select 0), (_itemV select 1)]];
	};

	_container setVariable ["ga_vehOwners", [["76561198990000001", "Asylum"]], true];
	_container setVariable ["ga_vcap", 500, true];
	_container setVariable ["ga_vinv", [_lootSpawnedV, 1000], true];

	//waitUntil {uiSleep 1; (getPos _container select 2) <= 15};

	//_smoke = "SmokeShellRed" createVehicle [0, 0, 0];
	//_smoke attachTo [_container, [0, 0 ,0]];
	//_light = "Chemlight_red" createVehicle [0, 0, 0];
	//_light attachTo [_container, [0, 0, 0]];

	waitUntil {uiSleep 0.5; (getPos _container select 2) <= 2};

	detach _container;

	uiSleep 3600;

	if (!isNull _container) then {
		deleteVehicle _container;
	};
};

private _flagPole = createVehicle ["Flag_Burstkoke_inverted_F", _pos, [], 0, "CAN_COLLIDE"];

_flagPole allowDamage false;
_flagPole enableSimulation false;
_flagPole setVariable ["ga_cartelevent", true, true];
_flagPole setVariable ["ga_cartelevent_data", [-1, "Unknown", grpNull], true];
//_flagPole setFlagTexture "images\asylum_logo.jpg";

private _marker = createMarkerLocal ["CartelEvent2", _pos];
_marker setMarkerShapeLocal "ELLIPSE";
_marker setMarkerSizeLocal [150, 150];
_marker setMarkerTypeLocal "mil_dot";
_marker setMarkerBrushLocal "SolidBorder";
_marker setMarkerColor "ColorOrange";

_marker = createMarkerLocal ["CartelEvent1", _pos];
_marker setMarkerShapeLocal "ICON";
_marker setMarkerTypeLocal "mil_triangle";
_marker setMarkerColorLocal "ColorOrange";
_marker setMarkerText "Capture Point";


SRV_cartelEvent = [false, _flagPole];
publicVariable "SRV_cartelEvent";

["A capture point has been placed on your map and can be capped in 5 minutes! The capture point will be available for 30 minutes. Your gang will receive 1 point every 20 seconds when holding it. The gang that holds the point the longest wins!", "cartel_event"] remoteExec ["life_fnc_handleMessage", civilian];

uiSleep (5 * 60);

["The capture point can now be capped for the next 30 minutes! Your gang will receive 1 point every 20 seconds when holding it. The gang that holds the point the longest wins! ", "cartel_event"] remoteExec ["life_fnc_handleMessage", civilian];

format ["-CARTELEVENT- -LOGGED(%1)- Cartel Event started!", ASY_Server] call A3Log;

SRV_cartelEvent = [true, _flagPole];
publicVariable "SRV_cartelEvent";

private _cartelEventTimer = serverTime;

// INTEGER - Gang ID
// STRING - Gang Name
// INTEGER - Total points
private _cartelEventGangs = [];

uiSleep 20;

while {true} do {
	if (serverTime - _cartelEventTimer >= 1800) exitWith {}; // 30 minutes

	(_flagPole getVariable ["ga_cartelevent_data", [-1, "Unknown"]]) params [
	    ["_gangID", -1, [0]],
	    ["_gangName", "Unknown", [""]]
	];

	if (_gangID != -1) then {
		private _findGang = _cartelEventGangs findIf {_x param [0] isEqualTo _gangID};

		if(_findGang isEqualTo -1) then {
			_cartelEventGangs pushBack [_gangID, _gangName, 1];
		} else {
			private _gangArray = _cartelEventGangs select _findGang;
			_cartelEventGangs set [_findGang, [_gangID, _gangName, (_gangArray select 2) + 1]];
		};
	};

	uiSleep 20;
};

if((count _cartelEventGangs) != 0) then {
	private _winningGang = [-1, "Unknown", 0];
	{
		_x params ["_gangID", "_gangName", "_gangPoints"];
		if (_gangPoints > (_winningGang select 2)) then {
			_winningGang = _x;
		};
	} forEach _cartelEventGangs;

	_winningGang params ["_gangID", "_gangName", "_gangPoints"];

	if(_gangID isEqualTo -1) exitWith {};

	private _playerCount = count allPlayers;

	private _perPlayerBonus = 2000;
	if ((count _cartelEventGangs) isEqualTo 1) then {_perPlayerBonus = 1000;};

	private _perGangBonus = 40000;
	if (_playerCount < 70) then {_perGangBonus = 30000;};

	private _moneyPrice = (_perPlayerBonus * _playerCount) + (((count _cartelEventGangs) * _perGangBonus) - _perGangBonus);
	if (_moneyPrice > 350000) then {_moneyPrice = 350000;};

	[3, [_gangID, _flagPole, _moneyPrice, 0, 0, "Cartel"]] spawn TON_fnc_gangBank;

	private _winningGangMembers = [_gangID] call life_fnc_getOnlineMembers;
	[125, true] remoteExec ["life_fnc_addInfamy", _winningGangMembers];

	[format ["The Cartel Event was won by %1 with %2 points! They received $%3 to their gang bank. An airdrop has been requested at the location. It contains valuable loot to grab.", _gangName, _gangPoints, [_moneyPrice] call life_fnc_numberText], "cartel_event"] remoteExec ["life_fnc_handleMessage", civilian];
	format ["-CARTELEVENT- -LOGGED(%1)- Cartel Event ended. Winners: (%2)(%3)", ASY_Server, _gangID, _gangName] call A3Log;

	[_pos] spawn _spawnAirDrop;
};

uiSleep 5;

SRV_cartelEvent = nil;
publicVariable "SRV_cartelEvent";

deleteVehicle _flagPole;
{ deleteMarker _x } forEach ["CartelEvent1", "CartelEvent2"];