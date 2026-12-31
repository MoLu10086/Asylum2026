// File: fn_impoundAction.sqf
// Author: Tonic
// Description: Impounds the vehicle

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_seize", false, [false]],
	["_vehicle", objNull, [objNull]]
];

if (_vehicle getVariable ["ga_impounding",false]) exitWith {["This is already being impounded", "basic"] spawn life_fnc_handleMessage;};
if (isNull _vehicle || !(alive _vehicle || _vehicle isKindOf "Car" || _vehicle isKindOf "Air" || _vehicle isKindOf "Ship")) exitWith {};
if (playerSide isEqualTo independent && typeOf _vehicle in ["I_MRAP_03_F"] && !(_vehicle getVariable ["ga_side", "civ"] isEqualTo "med")) exitWith {["You can only impound Medic Striders.", "basic"] spawn life_fnc_handleMessage;};

if (typeOf _vehicle in ["O_MRAP_02_F","I_MRAP_03_F","I_C_Offroad_02_LMG_F","O_LSV_02_armed_F","B_G_Offroad_01_armed_F","B_Boat_Armed_01_minigun_F"] && (_vehicle getVariable ["ga_side", "civ"] isEqualTo "civ")) then {
	_seize = true;
};

private _aggressive = allPlayers param [allPlayers findIf {_x getVariable ["ga_aggressive", -300] > (time - 60)}, objNull];
if (!(isNull _aggressive) && !({(position player) inPolygon (life_police_hq_polys select _x)} count [0,1,2,3,4,5] > 0)) exitWith {["You are in (or have recently been in) combat and the garage clerk cowers in fright! Wait a few minutes and try again!", "basic"] spawn life_fnc_handleMessage;};

if (_seize && ((typeOf _vehicle) isEqualTo "B_MRAP_01_F") && !(call life_copLevel >= 3)) exitWith {["You must be at least a Corporal to seize this.", "basic"] spawn life_fnc_handleMessage;};

if ((_vehicle getVariable ["ga_mentalTruck", false]) && (SRV_mentalAsylumData param [4, false])) exitWith {["The Mental Asylum Truck can't be impounded/seized whilst the tomb is locked, slacker!", "basic"] spawn life_fnc_handleMessage;};

[getItemCargo _vehicle, getWeaponCargo _vehicle, getMagazineCargo _vehicle, getBackpackCargo _vehicle] params [
	"_vehItem", "_vehWeapon", "_vehAmmo", "_vehBackpack"
];

private _countWeapons1 = count (_vehWeapon select 0);
private _countAmmo1 = count (_vehAmmo select 0);

private _exit = false;
private _sideVehicle = _vehicle getVariable ["ga_side",""];

if (_sideVehicle isEqualTo "cop") then {
	if !((_vehItem select 0) findIf {_x != "Toolkit" && _x != "FirstAidKit"} isEqualTo -1) then {_exit = true};
	if (_vehicle getVariable ["ga_vinv", [[], 0]] select 1 > 0 || !((_countWeapons1 + _countAmmo1) isEqualTo 0)) then {_exit = true};
	if !((_vehBackpack select 0) findIf {_x find "Parachute" isEqualTo -1 && _x != "B_AssaultPack_cbr"} isEqualTo -1) then {_exit = true};
	_seize = false;
};

if (_seize && playerSide isEqualTo independent) exitWith {};

if (_exit) exitWith { ["You cannot impound a police vehicle which contains equipment. Empty the vehicle first!", "basic"] spawn life_fnc_handleMessage; };
if (player distance cursorTarget > 6) exitWith {};

// NOTE: this covers ANY vehicle with no ga_vehOwners, not only drones. Today that means APD drones
// (TON_fnc_spawnDrone) and admin-spawned vehicles (TON_fnc_createAdminVeh) - both are built with a
// bare createVehicle and never passed through life_fnc_prepareVehicle, so neither carries owner
// data. Anything else spawned the same way is covered by the same branch.
//
// They used to fall straight into deleteVehicle here, so they vanished on the spot with no
// confirmation, no progress bar and no log. There is nothing to store for them - no garage row - but
// taking one off the field should cost the same time as any other vehicle, so they now run the full
// impound and are destroyed at the end instead.
private _vehicleData = _vehicle getVariable ["ga_vehOwners", []];
private _unowned = _vehicleData isEqualTo [];
private _ownerName = if (_unowned) then {"Unregistered"} else {(_vehicleData select 0) select 1};

private _vehicleName = getText (configFile >> "CfgVehicles" >> typeOf _vehicle >> "displayName");

private _text = "";
private _rank = if (playerSide isEqualTo west) then {"APD Officer "} else {"AFD Medic "};

private _prompt = if (_seize) then {"seize"} else {"impound"};

private _target = if (_unowned) then {format ["this %1", _vehicleName]} else {format ["%1's %2", _ownerName, _vehicleName]};

private _action = [
	format ["Are you sure you want to %1 %2?", _prompt, _target],
	"Impound/Seize Vehicle",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if (_action) then {
	// Nothing to announce for an unowned vehicle - the broadcast addresses an owner by name.
	if (_seize) then {
		if !(_unowned) then {
			[[0, format ["%1 your %2 is being seized by %3%4.", _ownerName, _vehicleName, _rank, profileName]], "life_fnc_broadcast",-2, false, false] spawn life_fnc_MP;
		};
		_text = "Seizing Vehicle";
	} else {
		if !(_unowned) then {
			[[0, format ["%1 your %2 is being impounded by %3%4.", _ownerName, _vehicleName, _rank, profileName]], "life_fnc_broadcast",-2, false, false] spawn life_fnc_MP;
		};
		_text = "Impounding Vehicle";
	};

	_vehicle setVariable ["ga_impounding", true, true];
	// Create the progress bar
	disableSerialization;
	private _control_group = [] call life_fnc_createProgressBar;
	private _progress = _control_group controlsGroupCtrl 100;
	private _pgText = _control_group controlsGroupCtrl 200;
	_pgText ctrlSetText format ["%2 (1%1)...","%", _text];
	_progress progressSetPosition 0.01;
	private _cP = 0.01;

	life_action_in_use = true;
	private _success = false;

	for "_i" from 0 to 1 step 0 do {
		uiSleep 0.09;
		_cP = _cP + 0.01;
		_progress progressSetPosition _cP;
		_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
		if (player distance _vehicle > 7) exitWith {};
		if !(alive player) exitWith {};
		if !(life_action_in_use) exitWith {};
		if (_cp >= 1) exitWith {_success = true;};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	life_action_in_use = false;
	_vehicle setVariable ["ga_impounding", false, true];
	if !(_success) exitWith {};

	// Only actual players block an impound. Drones are spawned with createVehicleCrew, so an AI UAV
	// crew would otherwise make them impossible to take off the field.
	if ((crew _vehicle findIf {isPlayer _x}) isNotEqualTo -1) exitWith { ["The vehicle isn't empty of people!", "basic"] spawn life_fnc_handleMessage; };

	// Unowned vehicles have no garage row and no ga_side, so they're destroyed here rather than falling through to the store/seize paths below.
	if (_unowned) exitWith {
		{deleteVehicle _x} forEach (crew _vehicle);
		deleteVehicle _vehicle;

		[format ["You have impounded an unregistered %1.", _vehicleName], "basic"] spawn life_fnc_handleMessage;
		[["-VEHIMPOUND-", player, profileName, format ["impounded an unregistered %1.", _vehicleName]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};

	private _type = getText (configFile >> "CfgVehicles" >> (typeOf _vehicle) >> "displayName");
	private _price = if (_vehicle isKindOf "Car") then {100} else {200};

	private _side = switch (_vehicle getVariable ["ga_side", -1]) do {
		case "civ": {0};
		case "cop": {1};
		case "med": {2};
	};

	(_vehicle getVariable ["ga_dbInfo", []]) params [
		["_uid", "", [""]],
		["_plate", 0, [0]],
		["_isGang", false, [false]]
	];

	if ((_vehicle getVariable ["ga_isSwat", false]) || (_vehicle getVariable ["ga_isFirefighter", false])) exitWith {
		deleteVehicle _vehicle;
		[["-VEHIMPOUND-", player, profileName, format ["impounded a %1 (%2) owned by %3.", _vehicleName, _plate, _ownerName]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	};

	if (_seize) then {
		private _multiplier = 1.3;

		private _vehicleOwners = _vehicle getVariable ["ga_vehOwners", [[getPlayerUID player, profileName]]];
		private _evidenceTruck = (typeOf _vehicle isEqualTo "O_Truck_03_covered_F") && (((_vehicleOwners param [0, ["123", "yes"]]) param [0, "123"]) isEqualTo "000000000");
		private _vehRow = ["getVehicleRow", "", typeOf _vehicle] call life_fnc_vehicleConfig;
		private _price = if ((_vehRow select 7) isEqualType []) then {
			((_vehRow select 7) select _side) * 0.25;
		} else {
			(_vehRow select 7) * 0.25;
		};

		if (typeOf _vehicle in ["O_MRAP_02_F", "I_C_Offroad_02_LMG_F", "O_LSV_02_armed_F", "B_G_Offroad_01_armed_F"," B_T_Truck_01_ammo_F", "B_T_Truck_01_box_F", "O_T_Truck_03_repair_ghex_F", "O_T_LSV_02_armed_black_F"]) then {
			[floor (_price / 25 * _multiplier)] spawn life_fnc_earnPrestige;
		};


		[format ["You have seized a %1", _type], "basic"] spawn life_fnc_handleMessage;

		[["-VEHSEIZE-", player, profileName, format ["seized a %1 (%2) owned by %3.", _vehicleName, _plate, _ownerName]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		[[player, _price], "TON_fnc_copSplit", 2] spawn life_fnc_MP;
		[[_vehicle], "TON_fnc_vehicleDead", 2] spawn life_fnc_MP;
	} else {
		life_impound_inuse = true;

		// find objects
		_objects = attachedObjects _vehicle;

		// check if vehicle has objects or not

		{
			// delete those objects
			deleteVehicle _x;
		} forEach _objects;

		_vehicle setVariable ["ga_impounding",false,true];

		if (_isGang) then {
			[[_uid, _vehicle, player, getPlayerUID player, true], "TON_fnc_gangGarageStore", 2] spawn life_fnc_MP;
		} else {
			[[_vehicle, true, player, _uid, _plate], "TON_fnc_vehicleStore", 2] spawn life_fnc_MP;
		};

		// HandleQuestActions (Search me to find all handlers)
		["action", "impound", 1] call life_fnc_handleQuest;

		waitUntil {!life_impound_inuse};

		[format ["You have impounded a %1. You have received $%2 for cleaning up the streets!", _type, _price], "basic"] spawn life_fnc_handleMessage;
		[["-VEHIMPOUND-", player, profileName, format ["impounded a %1 (%2) owned by %3.", _vehicleName, _plate, _ownerName]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		life_atmcash = (round(life_atmcash + _price)) max 0;
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[1] call life_fnc_ClupdatePartial;
	};
};
