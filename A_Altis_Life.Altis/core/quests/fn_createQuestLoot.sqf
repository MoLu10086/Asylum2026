//	File: fn_createQuestLoot.sqf
//	Author: Mr. Slick
//  Desc: Spawns a local chest filled with a players earned rewards from a seasonal quest upon completetion

params [
	["_player", objNull, [objNull, []]],
	["_virtualArray", [], [[]]],
	["_PhysArray", [], [[]]],
	["_questID", -1, [0]],
	["_relog", false, [false]]
];

private _asy_pos = [];
if (_player isEqualType []) then {_player} else {

	// vars
	private _playerPos = getPosATL player;
	private _computedPosition = [];

	// default positioning system
	_computedPosition = [(_playerPos), 0, 80, 5, 0, 0.5, 0, [], [[15769.1,18534.7,0], [15769.1,18534.7,0]]] call BIS_fnc_findSafePos;

	// if the player is in the water
	if (surfaceIsWater (position player) || (vehicle player) isKindOf "Ship") then {
		// lets check different locations until we find land
		for "_i" from 0 to 10000 step 100 do {

			// direction loop
			for "_y" from 0 to 360 step 45 do {

				_computedPosition = [(_playerPos select 0) + (sin _y) * _i, (_playerPos  select 1) + (cos _y) * _i, 0];

				// if land is found, exit loop
				if !(surfaceIsWater _computedPosition) exitwith {};
			};

			// if land has been found, then why keep running?
			if (!(_computedPosition isequalto [])) exitwith {};
		};
	};
	// make a copy of the location...idk if it matters or not...staying safe.
	_asy_pos =+ _computedPosition;
};

private _lootChest = "Box_Syndicate_WpsLaunch_F" createVehicleLocal _asy_pos;
_lootChest allowDamage false;
//_lootChest enableSimulation false;
_lootChest setPos _asy_pos;
_lootChest setVariable ["ga_owner", player];

clearWeaponCargo _lootChest;
clearWeaponCargo _lootChest;
clearMagazineCargo _lootChest;
clearBackpackCargo _lootChest;
clearItemCargo _lootChest;

if !(_PhysArray isEqualTo []) then {
	{ _lootChest addItemCargo _x } forEach _PhysArray;
};
_lootChest setVariable ["ga_droppedItems", _virtualArray];
_lootChest setVariable ["ga_questloot", true];

life_questChestTask = player createSimpleTask ["Quest Chest"];
player setCurrentTask life_questChestTask;
life_questChestTaskPos = _asy_pos;
life_questChestTask setSimpleTaskDestination _asy_pos;
life_questChestTask setSimpleTaskDescription ["", "Quest Chest", ""];
life_questChestTaskWaypoint = (findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw","
	(_this select 0) drawLine [
		getPos player,
		life_questChestTaskPos,
		[0,0,1,1]
	];
"];

if !(_relog) then {
	private _restartTime = if (isNil "serverStartTime") then {round((14400 - serverTime) / 60)} else {round((serverCycleLength - (serverTime - serverStartTime)) / 60)};
	private _serverTime = if (_restartTime <= 25) then {5000} else {serverTime};
	profileNamespace setVariable ["ga_questChestLootArray", [ASY_SessionID, _asy_pos, _virtualArray, _PhysArray, _questID, _serverTime]];
};
private _lootDataSaved = profileNamespace getVariable ["ga_questChestLootArray", []];

private _marker = createMarkerLocal [format ["seasonal_quest_loot%1", (round random 999999)], _asy_pos];
_marker setMarkerShapeLocal "ICON";
_marker setMarkerTypeLocal "mil_dot";
_marker setMarkerColorLocal "ColorOrange";
_marker setMarkerTextLocal "Quest Chest";

[_relog, _lootDataSaved, _lootDataSaved select 5, _questID] spawn{
	params ["_relog", "_lootDataSaved", "_serverTime", "_questID"];
	uiSleep 5;
	[format ["<t color='#c154c1'><t size='1.5'><t align='center'>Quest Chest<br/><br/></t></t></t>Your Completetion of %1 has gave you rewards!<br/><br/>A Loot Chest has been spawned near you, it has also been marked on your map, it contains epic loot!<br/><br/>Quickly grab the loot! before its too late, you must act fast!<br/><br/>but don't worry! Only you can see the chest.", ((["getQuestRowByID", _questID] call life_fnc_questsCfg) select 8), ceil ((_serverTime - (serverTime - (25 * 60))) / 60)], "warning"] spawn life_fnc_handleMessage;
};

[_lootChest, _marker] spawn{
	params ["_chest", "_marker"];
	waitUntil {uiSleep 0.25; (((_chest getVariable ["ga_droppedItems", []]) isEqualTo []) && (((magazineCargo _chest) + (weaponCargo _chest) + (itemCargo _chest) + (weaponsItemsCargo _chest)) isEqualTo []))};
	deleteVehicle _chest;
	deleteMarkerLocal _marker;
	profileNamespace setVariable ["ga_questChestLootArray", []];
	(findDisplay 12 displayCtrl 51) ctrlRemoveEventHandler ["Draw", life_questChestTaskWaypoint];
	player removeSimpleTask life_questChestTask
};

_lootChest spawn{
	private _lootData = profileNamespace getVariable ["ga_questChestLootArray", []];
	private _virtualLoot = _this getVariable ["ga_droppedItems", []];
	private _physArray = ((magazineCargo _this) + (weaponCargo _this) + (itemCargo _this) + (weaponsItemsCargo _this));
	private _newPhysArray = [];
	{ _newPhysArray pushBack [_x, 1] } forEach _physArray;
	if (_lootData isEqualTo []) exitWith {};
	profileNamespace setVariable ["ga_questChestLootArray", [_lootData select 0, _lootData select 1, _virtualLoot, _newPhysArray, _lootData select 4, _lootData select 5]];
	uiSleep 0.15;
	profileNamespace setVariable ["ga_questChestLootArray", []];
};

/*
[_lootChest, _lootDataSaved select 5] spawn{
	params ["_lootChest", "_serverTime"];
	waitUntil {uiSleep 1; !(_serverTime > serverTime - 1500)};
	if !(isNull _lootChest) then {
		deleteVehicle _lootChest;
		profileNamespace setVariable ["ga_questChestLootArray", []];
		deleteMarkerLocal "seasonal_quest_loot";
		(findDisplay 12 displayCtrl 51) ctrlRemoveEventHandler ["Draw", life_questChestTaskWaypoint];
		player removeSimpleTask life_seasonalTask
	};
};
*/
