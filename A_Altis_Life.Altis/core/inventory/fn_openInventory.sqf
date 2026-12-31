#include "..\..\macro.h"
if (scriptAvailable(2)) exitWith {["Wait a bit before attempting to open the inventory again."] spawn life_fnc_handleMessage};
// File: fn_openInventory.sqf
// Author: Tonic
// Modified by: Kurt
// Description: Starts the initialization of vehicle virtual inventory menu.

if !(isNull (findDisplay 4500)) exitWith {};
if !(isNull (findDisplay 3000)) exitWith {};

disableSerialization;

params [
	["_vehicle", objNull, [objNull]],
	["_isadmin", false, [false]],
	["_isCrate", false, [false]]
];

// Check to make sure the object is of the correct type

private _crates = ["Land_TentA_F", "Land_TentDome_F", "C_IDAP_CargoNet_01_supplies_F", "B_CargoNet_01_ammo_F", "Box_FIA_Ammo_F", "VirtualReammoBox_F", "VirtualReammoBox_small_F", "I_E_CargoNet_01_ammo_F", "I_E_CargoNet_01_ammo_F", "Land_Pod_Heli_Transport_04_covered_black_F"];

// Shop robbery vaults are ordinary map props, so they opt in with a variable rather than a type. Set and cleared by fn_shopRobberySRV.
private _shopVault = _vehicle getVariable ["ga_shopVault", ""];

// Some of those props inherit House_F, and none of the housing rules below should touch them.
private _isHouse = (_vehicle isKindOf "House_F") && {_shopVault isEqualTo ""};

// life_jewerlyContainer is a server-side global and always objNull here, so the two vehicle variables identify the jewelry car instead.
if (_vehicle getVariable ["ga_jewelryCar", false] && {_vehicle getVariable ["ga_invDisable", false]}) exitWith {["Use the scroll option to add the jewelry bags to the vehicle.", "basic"] spawn life_fnc_handleMessage;};
if (isNull _vehicle || !(_vehicle isKindOf "Car" || _vehicle isKindOf "Air" || _vehicle isKindOf "Ship" || (typeOf _vehicle) in life_houseTypes || _vehicle getVariable ["ga_supplyPlane", false] || (typeOf _vehicle) in _crates || _shopVault isNotEqualTo "")) exitWith {};

if (_isCrate && {!((typeOf _vehicle) in _crates)}) exitWith {};

// Shop robbery vault -- the APD have their own scroll option to lock it back up, so keep them out of the loot
if (_shopVault isNotEqualTo "" && {!(playerSide isEqualTo civilian)}) exitWith {["Only the robbers can get into this vault.", "basic"] spawn life_fnc_handleMessage;};
if (_shopVault isNotEqualTo "" && {(player distance _vehicle) > 6}) exitWith {["You're too far away!", "basic"] spawn life_fnc_handleMessage;};
if (_shopVault isNotEqualTo "" && {!(isNull objectParent player)}) exitWith {["You cannot do this from within a vehicle.", "basic"] spawn life_fnc_handleMessage;};

if (_isHouse && !(isNull objectParent player)) exitWith {["You can not access your house inventory from within a vehicle...", "basic"] spawn life_fnc_handleMessage; closeDialog 0};
if (_isHouse && {(call life_adminLevel) < 3 && {playerSide isEqualTo independent || {playerSide isEqualTo west && (call life_copLevel) < 5}}}) exitWith {["You cannot access this house inventory.", "basic"] spawn life_fnc_handleMessage; closeDialog 0};
if (_isHouse && (SRV_dominationEvent select 0) && (Player inPolygon life_polygonDomination)) exitWith {["You can not access this house inventory while domination is active", "basic"] spawn life_fnc_handleMessage; closeDialog 0};

if (_vehicle getVariable ["ga_seizing", false]) exitWith {["This vehicle is being seized.", "basic"] spawn life_fnc_handleMessage; closeDialog 0};

// Init house inventory when accessing inventory for the first time that restart
if (_isHouse && (isNil {_vehicle getVariable "ga_vinv"} || isNil {_vehicle getVariable "ga_pinv"})) then {
	private _exitTime = time + 5;
	[[_vehicle, _vehicle getVariable ["ga_houseID", -1]], "TON_fnc_initHouseInventory", 2] call life_fnc_MP;
	waitUntil {uiSleep 0.1; time > _exitTime || (!isNil {_vehicle getVariable "ga_vinv"} || !isNil {_vehicle getVariable "ga_pinv"})};
};

if (_isHouse && {(_vehicle getVariable ["ga_house_tax", [false]]) select 0}) exitWith { ["houseTaxAccess"] call life_fnc_manageHouseTax; };

if (_vehicle getVariable ["ga_jewelryCar", false] && (player distance (getMarkerPos "warlord") > 20)) exitWith {["You can only open the trunk near the African warlord at ownable gas stations.", "basic"] spawn life_fnc_handleMessage;};

private _adminCrate = _vehicle getVariable ["ga_adminCrateSide", sideUnknown];
if (_adminCrate != sideUnknown && {_adminCrate != (side player)}) exitWith {["You cannot open this crate!", "basic"] spawn life_fnc_handleMessage;};

// Make sure the trunk isnt in use
private _activeTrunk = _vehicle getVariable ["ga_activeTrunk", objNull];
if ((_activeTrunk isNotEqualTo objNull) && (_activeTrunk isNotEqualTo player)) exitWith {["This vehicle's trunk is in use, only one person can use it at a time.", "basic"] spawn life_fnc_handleMessage; life_action_in_use = false;};

if (_vehicle getVariable ["ga_aging", false]) exitWith {["Your spirits are being aged right now, please try again in a few minutes.", "basic"] spawn life_fnc_handleMessage; life_action_in_use = false;};

// Is an admin accessing?
private _exit = false;
if (!(_vehicle in life_vehicles) && _isadmin && ((call life_adminLevel) >= 3) && !(_vehicle getVariable ["ga_owner", objNull] isEqualTo player)) then {
	private _action = [
		format ["Are you sure you want to force yourself into the inventory? This feature is intended for compensation purposes. Misuse of this feature will result in administrative action."],
		"Confirmation",
		"Yes",
		"No"
	] call BIS_fnc_guiMessage;

	waitUntil {!isNil "_action"};
	if (_action) then {
		// Proceed as normal
		life_adminForce = true;
	} else {
		_exit = true;
		life_action_in_use = false;
		life_adminForce = false;
		_vehicle setVariable ["ga_activeTrunk", nil, true];
	};
};
if (_exit) exitWith {};

// Event Check
if (life_inEvent) exitWith {["You cannot access inventories during an admin event", "basic"] spawn life_fnc_handleMessage;};
if (player inPolygon life_polygonDomination) exitWith {["Sorry but this function is unavailable whilst you are in the domination zone."] spawn life_fnc_handleMessage;};

// Lagswitch Check
life_didServerRespond = false;
private _maxDelayTime = time + 5;
[[player], "TON_fnc_lagCheck", false, false] spawn life_fnc_MP;
waitUntil {time > _maxDelayTime || life_didServerRespond};
if (time > _maxDelayTime) exitWith {["Inventory opening failed... Try again.", "basic"] spawn life_fnc_handleMessage; life_adminForce = false;};

// Locked airdrop checks
if (((_vehicle getVariable ["ga_rebelAirDrop", false] || _vehicle getVariable ["ga_supplyPlane", false] || _vehicle getVariable ["ga_ufoLoot", false] || _vehicle getVariable ["ga_santaLoot", false]) && ((player distance _vehicle) > 6))) exitWith {["You're too far away!", "basic"] spawn life_fnc_handleMessage;};

if ((_vehicle getVariable ["ga_rebelAirDrop", false]) && (life_airDrop_last > serverTime - 600)) exitWith {
	[format ["The crate is still locked for another %1 minutes. Check back frequently!", ceil (((life_airDrop_last + 600) - serverTime) / 60)], "basic"] spawn life_fnc_handleMessage;
};

if ((_vehicle getVariable ["ga_ufoLoot", false]) && ((SRV_ufoCrash select 2) > serverTime - 600)) exitWith {
	[format ["This radiated loot is unstable right now. Try in another %1 minutes. Check back frequently!", ceil ((((SRV_ufoCrash select 2) + 600) - serverTime) / 60)], "basic"] spawn life_fnc_handleMessage;
};
if ((_vehicle getVariable ["ga_lockdownLoot", false]) && ((SRV_lockdown select 3) > serverTime - 600)) exitWith {
	[format ["Our techs are working to disable the rebel-locking virus. Try in another %1 minutes. Check back frequently!", ceil ((((SRV_lockdown select 3) + 600) - serverTime) / 60)], "basic"] spawn life_fnc_handleMessage;
};
if ((_vehicle getVariable ["ga_disableVehicle", false]) && (SRV_disableVehicle)) exitWith {
	["This has not yet been secured, wait until you have control of the area","basic"] spawn life_fnc_handleMessage;
};

// Winter event
private _winterEventCrate = _vehicle getVariable ["ga_santaLoot", false];
if (_winterEventCrate && {playerSide != civilian}) exitWith {["You cannot access this crate.", "basic"] spawn life_fnc_handleMessage;};
if (_winterEventCrate && playerSide isEqualTo civilian && {(SRV_winterEvent select 1) > serverTime - 600}) exitWith {
	[format ["The crate is still locked for another %1 minutes. Check back frequently!", ceil ((((SRV_winterEvent select 1) + 600) - serverTime) / 60)], "basic"] spawn life_fnc_handleMessage;
};

// Locked Mental Asylum crate
if ((typeOf _vehicle isEqualTo "VirtualReammoBox_F") && (SRV_mentalAsylumData param [4, false])) exitWith {
	["The Patient's Tomb is still locked! You must first unlock the door!", "basic"] spawn life_fnc_handleMessage;
};

if (_isHouse && (isNil {_vehicle getVariable "ga_vinv"} || isNil {_vehicle getVariable "ga_pinv"})) exitWith {closeDialog 0; ["Could not load house inventory. Please try again.", "basic"] spawn life_fnc_handleMessage};

// Set the trunk in use and open the dialog
_vehicle setVariable ["ga_activeTrunk", player, true];
life_trunk_vehicle = _vehicle;
while {dialog} do {closeDialog 0};
["TrunkMenu"] call life_fnc_createDialog;
if !(_isHouse || _shopVault isNotEqualTo "") then {[_vehicle, 900] call life_fnc_setVehicleIdle;};

// Fixes exploit for multiple people opening the trunk
[_vehicle, _shopVault] spawn{
	params ["_vehicle", "_shopVault"];
	while {!(isNull (findDisplay 4500))} do {
		uiSleep 0.25;
		if (isNull _vehicle) exitWith {while {dialog} do {closeDialog 0; };};
		// Cleared by fn_shopRobberySRV the moment a cop secures the vault or the gate re-locks
		if (_shopVault isNotEqualTo "" && {(_vehicle getVariable ["ga_shopVault", ""]) isEqualTo ""}) exitWith {while {dialog} do {closeDialog 0;}; ["The vault has been locked back up!", "basic"] spawn life_fnc_handleMessage; life_adminForce = false; life_action_in_use = false;};
		if ((_vehicle getVariable ["ga_activeTrunk", objNull] isNotEqualTo player) && (_vehicle getVariable ["ga_activeTrunk", objNull] isNotEqualTo objNull)) exitWith {["Someone else has somehow opened the trunk, only one player may use the trunk at a time.", "basic"] spawn life_fnc_handleMessage; while {dialog} do {closeDialog 0;}; life_adminForce = false; life_action_in_use = false;};
		if (_vehicle getVariable ["ga_activeTrunk", objNull] isEqualTo objNull) exitWith {while {dialog} do {closeDialog 0;};life_adminForce = false;life_action_in_use = false;};
		if (_vehicle getVariable ["ga_trunkLock", false]) exitWith {while {dialog} do {closeDialog 0;}; _vehicle setVariable ["ga_activeTrunk",nil,true]; ["Inventory is being saved, you cannot access it.", "basic"] spawn life_fnc_handleMessage; life_adminForce = false; life_action_in_use = false;};
		if (_vehicle getVariable ["ga_aging", false]) exitWith {while {dialog} do {closeDialog 0;}; _vehicle setVariable ["ga_activeTrunk",nil,true]; ["Your spirits are being aged, please try again in a few minutes.", "basic"] spawn life_fnc_handleMessage; life_adminForce = false; life_action_in_use = false;};
		if (player getVariable ["ga_restrained",false]) exitWith {while {dialog} do {closeDialog 0;}; _vehicle setVariable ["ga_activeTrunk",nil,true]; life_adminForce = false; life_action_in_use = false;};
		if (player getVariable ["ga_downed", false]) exitWith {while {dialog} do {closeDialog 0;}; _vehicle setVariable ["ga_activeTrunk",nil,true]; life_adminForce = false; life_action_in_use = false;};
		if !(isNull(findDisplay 49)) exitWith {closeDialog 0; life_adminForce = false; life_action_in_use = false;};
		//if !(isNil "serverCycleLength") then {
		//if ((round((serverCycleLength - (time - serverStartTime)) / 60)) < 4) exitWith {while {dialog} do {closeDialog 0;}; _vehicle setVariable //["ga_activeTrunk",nil,true]; ["Inventory is being saved, you cannot access it.", "basic"] spawn life_fnc_handleMessage; life_action_in_use = false;};
		//};
	};
};

// Initialize switch text and variables
life_is_virtual = true;
((findDisplay 4500) displayCtrl 4518) ctrlSetText "Switch to Physical Inventory";

// Set some variables depending on the type of storage container
private _vehData = [0, 0]; // Initialize the storage in the house. 0: Max capacity, 1: Current capacity

//Player Inventory Fetch Function
private _get_inv = {
	private _array = [];
	private _val = 0;
	{
		_val = missionNamespace getVariable format ["life_inv_%1",_x];
		if ((_val) > 0) then {_array pushBack [_x, _val];};
	} forEach ([2] call life_fnc_virtItemCfg);
	_array;
};

if (_isHouse) then {
	[["-HOUSEINV-", player, (profileName), format ["opened house storage. (ID: %1 | Owner: %2 | Position: %7), House Virtual Inventory: %3, House Physical Inventory: %4, Player Virtual Inventory: %5, Player Physical Inventory: %6",
	_vehicle getVariable ["ga_houseID", -1], _vehicle getVariable ["ga_homeOwner", "NoPidVar"], _vehicle getVariable ["ga_vinv", [[],0]], _vehicle getVariable ["ga_pinv", [[],0]], [] call _get_inv, getUnitLoadout player, getPosATL _vehicle]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
} else {
	if (_shopVault isNotEqualTo "") then {
		[["-SHOPVAULT-", player, (profileName), format ["opened the %1 vault. Vault Virtual Inventory: %2, Vault Physical Inventory: %3, Player Virtual Inventory: %4, Player Physical Inventory: %5",
		_shopVault, _vehicle getVariable ["ga_vinv", [[],0]], _vehicle getVariable ["ga_pinv", [[],0]], [] call _get_inv, getUnitLoadout player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	} else {
		[["-VEHINV-", player, (profileName), format ["opened vehicle trunk. (Vehicle: %1 | Owner: %2 | Position: %5) Virtual Inventory: %3, Player Virtual Inventory: %4",
		typeOf _vehicle, _vehicle getVariable ["ga_dbInfo", "NoVehData"], _vehicle getVariable ["ga_vinv", [[],0]], [] call _get_inv, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};
};

if (life_adminForce) then {
	[["-ADMINACTION-", player, (profileName), format ["force opened inventory of %1.", typeOf _vehicle]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
};

// maybe for later
// private _asy_display = findDisplay 4500;
// (_asy_display displayCtrl 4502) ctrlSetEventHandler ["LBDblClick", "[4502, 4505, true, !life_is_virtual] call life_fnc_doubleClickItem;"];
// (_asy_display displayCtrl 4503) ctrlSetEventHandler ["LBDblClick", "[4503, 4506, false, !life_is_virtual] call life_fnc_doubleClickItem;"];
// (_asy_display displayCtrl 4518) ctrlSetEventHandler ["LBDblClick", "if (life_is_virtual) then {((findDisplay 4500) displayCtrl 4518) ctrlSetText ""Switch to Virtual Inventory""; ctrlShow [4509, false]; life_is_virtual = false;	if !(life_adminForce) then {[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshInventory;} else {[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshAdminInventory;}; ctrlEnable[4518,false];	[]spawn{uiSleep 0.5;ctrlEnable[4518,true];};} else {((findDisplay 4500) displayCtrl 4518) ctrlSetText ""Switch to Physical Inventory""; ctrlShow [4509, true]; life_is_virtual = true; if !(life_adminForce) then {[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshInventory;} else {[life_trunk_vehicle,life_is_virtual] call life_fnc_refreshAdminInventory;}; ctrlEnable[4518,false]; []spawn{uiSleep 0.5;ctrlEnable[4518,true];};};"];
// (_asy_display displayCtrl 4519) ctrlSetEventHandler ["ButtonClick", "[life_is_virtual, true] call life_fnc_moveItemInventory;"];
// (_asy_display displayCtrl 4520) ctrlSetEventHandler ["ButtonClick", "[life_is_virtual, false] call life_fnc_moveItemInventory;"];
// (_asy_display displayCtrl 4521) ctrlSetEventHandler ["ButtonClick", "[] spawn life_fnc_dropTrunkInventory;"];
// (_asy_display displayCtrl 4507) ctrlSetEventHandler ["ButtonClick", "[] call life_fnc_takeInventory; ctrlEnable[4507,false];ctrlEnable[4508,false];ctrlEnable[4522,false];ctrlEnable[4521,false];[]spawn{uiSleep 0.5; ctrlEnable[4507,true];ctrlEnable[4508,true];};"];
// (_asy_display displayCtrl 4522) ctrlSetEventHandler ["ButtonClick", "[] spawn life_fnc_dropTrunkInventory;"];
// (_asy_display displayCtrl 4508) ctrlSetEventHandler ["ButtonClick", "[] call life_fnc_storeInventory; ctrlEnable[4507,false];ctrlEnable[4508,false];ctrlEnable[4522,false];ctrlEnable[4521,false];[]spawn{uiSleep 0.5; ctrlEnable[4507,true];ctrlEnable[4508,true];if !(life_is_virtual) then {ctrlEnable[4522,true];ctrlEnable[4521,true];};};"];
// (_asy_display displayCtrl 4509) ctrlSetEventHandler ["ButtonClick", "[] call life_fnc_vehSwapItem;"];


if (_isHouse) then {
	//Switch buttons depending on whether or not a cop is searching
	if (playerSide isEqualTo west && !(life_adminForce)) then {
		((findDisplay 4500) displayCtrl 4507) ctrlSetText "Seize";
		((findDisplay 4500) displayCtrl 4507) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4508) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4505) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4506) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4519) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4520) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4521) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4522) ctrlEnable false;
	} else {
		((findDisplay 4500) displayCtrl 4507) ctrlSetText "Take";
		((findDisplay 4500) displayCtrl 4507) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4508) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4519) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4520) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4521) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4522) ctrlEnable false;
	};

	// Set the text at the top to show the type of house
	ctrlSetText [4501, format [("House Storage") + " - %1", getText(configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")]];

	// Get the storage capacities for the house
	if (life_is_virtual) then {
		_vehData = [(_vehicle getVariable ["ga_vcap", 100]), (_vehicle getVariable ["ga_vinv", [[], 0]]) select 1];
	} else {
		_vehData = [(_vehicle getVariable ["ga_phys_cap", 100]), (_vehicle getVariable ["ga_pinv", [[], 0]]) select 1];
	};

	// Set the text at the top to show the weight of the house
	ctrlSetText [4504, format ["Weight: %1/%2", _vehdata select 1, _vehdata select 0]];

} else {
	if (_shopVault isNotEqualTo "") then { // Shop robbery vault

		// Take only, so no storing, no moving and no dropping into it.
		private _physCap = _vehicle getVariable ["ga_phys_cap", 0];
		private _virtCap = _vehicle getVariable ["ga_vcap", 0];

		// A vault stocks one side or both, so the switch button only appears when it has both
		if (_virtCap isEqualTo 0) then {life_is_virtual = false};
		ctrlShow [4518, _physCap > 0 && {_virtCap > 0}];
		ctrlShow [4509, false];

		((findDisplay 4500) displayCtrl 4507) ctrlSetText "Take";
		((findDisplay 4500) displayCtrl 4507) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4508) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4519) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4520) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4521) ctrlEnable false;
		((findDisplay 4500) displayCtrl 4522) ctrlEnable false;

		ctrlSetText [4501, format ["Vault - %1", (["getConfig", [_shopVault]] call life_fnc_shopRobbery) param [0, "Shop"]]];

		if (life_is_virtual) then {
			_vehData = [(_vehicle getVariable ["ga_vcap", 100]), (_vehicle getVariable ["ga_vinv", [[], 0]]) select 1];
		} else {
			_vehData = [_physCap, (_vehicle getVariable ["ga_pinv", [[], 0]]) select 1];
		};

		ctrlSetText [4504, format ["Weight: %1/%2", _vehdata select 1, _vehdata select 0]];

	} else { // Vehicle
		ctrlShow [4518, false];
		// Set the text at the top to show the type of vehicle
		ctrlSetText [4501, format [("Vehicle Trunk") + " - %1", getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName")]];

		// handled by life_fnc_refreshInventory
		// private _weight = [_vehicle] call life_fnc_vehicleWeight;
		// _vehData = [_weight select 1, _weight select 0];
		// ctrlSetText [4504, format["Weight: %1/%2", _vehData select 0, _vehData select 1]];
	};
};

// Refresh the inventory (always open the virtual inventory first)
if !(life_adminForce) then {
	[_vehicle, life_is_virtual] call life_fnc_refreshInventory;
} else {
	[_vehicle, true] call life_fnc_refreshAdminInventory;
};

// Begin animation if they start accessing the house
if ((currentWeapon player == "Binocular" || currentWeapon player == "Rangefinder") && (vehicle player) isEqualTo player) then {
	player action ["SwitchWeapon", player, player, 100];
	uiSleep 1;
	player switchCamera cameraView;
	player playActionNow "Gear";
} else {
	player playActionNow "Gear";
};

// Spawn a thread to wait until the user has left the interface
[_vehicle, _shopVault] spawn{
	params ["_object", "_shopVault"];

	private _oldVirt = +(_object getVariable ["ga_vinv", [[], 0]]);
	private _oldPhys = +(_object getVariable ["ga_pinv", [[], 0]]);

	// Wait until the user kills the dialog
	waitUntil {isNull (findDisplay 4500)};

	// Reset the trunk in use
	life_trunk_vehicle setVariable ["ga_activeTrunk", nil, true];
	life_action_in_use = false;

	// Did the person take or store something?
	if (life_inventoryInteraction) then {
		[true] call life_fnc_saveGear;
		life_inventoryInteraction = false;
	};

	// Did they decide to move something around?
	if (life_movedItem) then {
		life_trunk_vehicle setVariable ["ga_vinv", (life_trunk_vehicle getVariable "ga_vinv"), true];
		life_trunk_vehicle setVariable ["ga_pinv", (life_trunk_vehicle getVariable "ga_pinv"), true];
		life_movedItem = false;
	};

	// Add vehicle mass if gold & disable slingloading if oil/gold. Pointless on a shop vault, which is a static prop.
	if (_shopVault isEqualTo "") then {[_object] call TON_fnc_slingAndMass;};

	private _get_inv = {
		private _array = [];
		private _val = 0;
		{
			_val = missionNamespace getVariable format ["life_inv_%1", _x];
			if ((_val) > 0) then {_array pushBack [_x, _val];};
		} forEach ([2] call life_fnc_virtItemCfg);
		_array;
	};

	private _newVirt = _object getVariable ["ga_vinv", [[], 0]];
	private _newPhys = _object getVariable ["ga_pinv", [[], 0]];

	if (_object isKindOf "House_F" && {_shopVault isEqualTo ""}) then {
		[["-HOUSEINV-", player, (profileName), format ["closed storage of house (HouseID: %1 | Owner: %2 | Position: %3). Virtual change: %4, Physical change: %5, Player Virtual Inventory: %6, Player Physical Inventory: %7",
		_object getVariable ["ga_houseID", -1], _object getVariable ["ga_homeOwner", "NoPidVar"], getPosATL _object, [_oldVirt, _newVirt] call life_fnc_inventoryDifference, [_oldPhys, _newPhys] call life_fnc_inventoryDifference, [] call _get_inv, getUnitLoadout player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	} else {
		if (_shopVault isNotEqualTo "") then {
			[["-SHOPVAULT-", player, (profileName), format ["closed the %1 vault. Virtual change: %2, Physical change: %3, Player Virtual Inventory: %4, Player Physical Inventory: %5",
			_shopVault, [_oldVirt, _newVirt] call life_fnc_inventoryDifference, [_oldPhys, _newPhys] call life_fnc_inventoryDifference, [] call _get_inv, getUnitLoadout player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		} else {
			[["-VEHINV-", player, (profileName), format ["closed vehicle trunk (Vehicle: %1 | Owner: %2 | Position: %5). Virtual change: %3, Player Virtual Inventory: %4",
			typeOf _object, _object getVariable ["ga_dbInfo", "NoVehData"], [_oldVirt, _newVirt] call life_fnc_inventoryDifference, [] call _get_inv, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
		};
	};

	life_trunk_vehicle = objNull;

	// Switch on building type
	if (_object isKindOf "House_F" && {_shopVault isEqualTo ""}) then {
		// Update the house
		[[player, _object], "TON_fnc_updateHouseTrunk", false, false] spawn life_fnc_MP;
	};
};
