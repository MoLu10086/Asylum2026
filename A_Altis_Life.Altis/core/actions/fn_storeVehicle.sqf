// File: fn_storeVehicle.sqf
// Author: Tonic
// Description: Stores the vehicle in the garage.

private "_vehicle";

if !(isNull objectParent player) then {
	_vehicle = objectParent player;
} else {
	private _nearVehicles = nearestObjects [getPos (_this select 0), ["Car", "Air", "Ship"], 50];
	_vehicle = _nearVehicles param [_nearVehicles findIf {((((_x getVariable ["ga_vehOwners", [[]]] select 0) select 0) isEqualTo getPlayerUID player) || (((_x getVariable ["ga_dbInfo", ["", 0, false]]) param [0, ""]) isEqualTo (str (life_gang_data param [0, -1])))) && alive _x && !(_x getVariable ["ga_mobileHeadQuartersTruckLocked", false])}, objNull]
};

if (isNil "_vehicle" || {isNull _vehicle}) exitWith {["There isn't a vehicle near the NPC.", "basic"] spawn life_fnc_handleMessage};

private _aggressive = allPlayers param [allPlayers findIf {_x getVariable ["ga_aggressive", -300] > (time - 60)}, objNull];
if ((!isNull _aggressive) && !([player] call life_fnc_inDomSafezone)) exitWith {["You are in (or have recently been in) combat and the garage clerk cowers in fright! Wait a few minutes and try again!", "basic"] spawn life_fnc_handleMessage;};

[getItemCargo _vehicle, getWeaponCargo _vehicle, getMagazineCargo _vehicle, getBackpackCargo _vehicle] params [
	"_vehItem", "_vehWeapon", "_vehAmmo", "_vehBackpack"
];

private _countWeapons1 = count (_vehWeapon select 0);
private _countAmmo1 = count (_vehAmmo select 0);
private _vehicleDisplayName = [configFile >> "CfgVehicles" >> typeOf _vehicle] call BIS_fnc_displayName;

private _exit = false;

if !((_vehItem select 0) findIf {_x != "Toolkit" && _x != "FirstAidKit"} isEqualTo -1) then {_exit = true};
if (_vehicle getVariable ["ga_vinv", [[], 0]] select 1 > 0 || !((_countWeapons1 + _countAmmo1) isEqualTo 0)) then {_exit = true};
if !((_vehBackpack select 0) findIf {_x find "Parachute" isEqualTo -1 && _x != "B_AssaultPack_cbr"} isEqualTo -1) then {_exit = true};

(_vehicle getVariable ["ga_dbInfo", []]) params [
	["_uid", "", [""]],
	["_plate", 0, [0]],
	["_isGang", false, [false]]
];

life_gang_data params [
	["_myGangID", -1, [0]],
	["_myGangName", "", [""]],
	["_myGangRank", -1, [0]]
];

private _gangExit = false;
if (_isGang) then {
	private _action = [
		format ["You are about to store %1's %2. Are you sure you want to store this vehicle?", _myGangName, _vehicleDisplayName],
		format ["%1's Gang Vehicle", _myGangName],
		"Yes",
		"No"
	] call BIS_fnc_GUIMessage;
	if !(_action) exitWith {_gangExit = true};
};
if (_gangExit) exitWith {};

if (_exit) exitWith {
	if !(playerSide isEqualTo west) then {
		private _action = ["It appears you have some items in the trunk or vehicle inventory which will be removed upon storing. Continue anyway?","Inventory Present Alert","Yes","No"] call BIS_fnc_GUIMessage;
		if (_action) then {
			if (_isGang) then {
				[[_myGangID, _vehicle, player, getPlayerUID player], "TON_fnc_gangGarageStore", 2] spawn life_fnc_MP;
				["The server is trying to store the gang vehicle please wait...", "basic"] spawn life_fnc_handleMessage;
			} else {
				[[_vehicle, false, _this select 1, _uid, _plate], "TON_fnc_vehicleStore", 2] spawn life_fnc_MP;
				["The server is trying to store the vehicle...", "basic"] spawn life_fnc_handleMessage;
			};
			life_garage_store = true;
		};
	} else {
		["You cannot store a police vehicle which contains equipment. Empty the vehicle first!", "basic"] spawn life_fnc_handleMessage;
	};
};

// on storing a vehicle check to see if the vehicle has added Objects run after checks before storing
if (_isGang) then {
	[[_myGangID, _vehicle, player, getPlayerUID player], "TON_fnc_gangGarageStore", 2] spawn life_fnc_MP;
	["The server is trying to store the gang vehicle please wait...", "basic"] spawn life_fnc_handleMessage;
} else {
	[[_vehicle, false, _this select 1, _uid, _plate], "TON_fnc_vehicleStore", 2] spawn life_fnc_MP;
	["The server is trying to store the vehicle...", "basic"] spawn life_fnc_handleMessage;
};

life_garage_store = true;
