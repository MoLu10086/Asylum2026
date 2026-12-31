#include "..\..\macro.h"
// File: fn_adminMenu.sqf
// Author: Tonic
// Description: Opens the admin menu, sorry nothing special in here. Take a look for yourself.

if ((call life_adminLevel) <= 1) exitWith {closeDialog 0;};

disableSerialization;
waitUntil {!isNull (findDisplay 12900)};
private _display = findDisplay 12900;
private _playerList = _display displayCtrl 12901;
private _vehicleList = _display displayCtrl 12943;

// CUSTOMISATIONS OF THE MENU BASED ON ADMIN LEVEL
private _adminlevel = call life_adminLevel;

// CUSTOM HEADER TEXT PER ADMIN
private _headerText = _display displayCtrl 12946;
private _newText = switch (_adminlevel) do {
	case 2: {" Asylum Moderator Menu"};
	case 3: {" Asylum Admin Menu"};
	case 4: {" Asylum Developer Menu"};
	case 5: {" Asylum Owner Menu"};
};
_headerText ctrlSetText _newText;

// CUSTOM COLOR PER ADMIN MENU
private _newColor = switch (_adminlevel) do {
	case 2: {[0.317, 1, 0.184, 0.7]};
	// case 3: {};
	case 4: {[ 0.07, 0.28, 0.82, 0.7]};
	// case 5: {};
	default {[]};
};

if !(_newColor isEqualTo []) then {
	{
		(_display displayCtrl _x) ctrlSetBackgroundColor _newColor;
	} forEach [12946, 12947, 12948, 12949, 12950, 12951, 12952, 12953, 12954, 12955, 12957, 12958, 12965, 12967];
};

// DISABLE GODMODE - no idea why this button still in the game if its disabled for everyone
(_display displayCtrl 2904) ctrlEnable false;

// ENABLE AND DISABLE BASED ON RANK

// IF MODERATOR
if (_adminlevel < 3) then {
	// DISABLE
	{
		(_display displayCtrl _x) ctrlEnable false;
	} forEach [12951, 12952, 12953, 12954, 12919, 12926, 12930, 12931, 12932, 12933, 12934, 12935, 12936,
	12937, 12941, 12942, 12959, 12961, 12966];
	// HIDE
	{
		(_display displayCtrl _x) ctrlShow false;
	} forEach [12967, 12968];

};
// IF ADMIN
if (_adminlevel < 4) then {
	// DISABLE
	{
		(_display displayCtrl _x) ctrlEnable false;
	} forEach [12951, 12963, 12964, 12965];
	// HIDE
	{
		(_display displayCtrl _x) ctrlShow false;
	} forEach [12951, 12963, 12964, 12965];

};

// Hide chat
showChat false;

lbClear _playerList;
lbClear _vehicleList;

// Separate players by faction/role for organized display
private _cops = [];
private _civilians = [];
private _medics = [];

// Populate faction arrays and sort alphabetically within each
{
	switch (side _x) do {
		case west: { _cops pushBack _x };
		case civilian: { _civilians pushBack _x };
		case independent: { _medics pushBack _x };
	};
} forEach allPlayers;

private _index = -1;
private _addPlayerFunc = {
	params ["_pList", "_player"];
	(switch (side _player) do {
		case civilian: {[[0.7,0,1,1], (group _player) getVariable ["ga_grpTag", ""]]};
		case west: {[[0,0.5,1,1], _player getVariable ["ga_copLevel", 0]]};
		case independent: {[[0,0.5,0,1], _player getVariable ["ga_medLevel", 0]]};
		default {[[1,1,1,1], ""]};
	}) params ["_color", "_tag"];

	if (side _player isEqualTo west) then {
		_tag = switch (_tag) do {
			case 1: {"[Cadet] "};
			case 2: {"[Constable] "};
			case 3: {"[Corporal] "};
			case 4: {"[Sergeant] "};
			case 5: {"[Lieutenant] "};
			case 6: {"[Captain] "};
			case 7: {"[Chief of Police] "};
			default {""};
		};
	};

	if (side _player isEqualTo independent) then {
		_tag = switch (_tag) do {
			case 1: {"[EMR]"};
			case 2: {"[EMT]"};
			case 3: {"[AEMT]"};
			case 4: {"[Paramedic]"};
			case 5: {"[Asst. Chief]"};
			case 6: {"[Chief]"};
			default {""};
		};
	};

	_index = _pList lbAdd format ["%1 %2", name _player, _tag];
	_pList lbSetColor [_index, _color];
	_pList lbSetPictureRight [_index, if (isNull objectParent _player) then {""} else {getText (configfile >> "CfgVehicles" >> typeOf (vehicle _player) >> "picture")}];
	_pList lbSetData [_index, str _player];
};

// Add cops, then civilians, then medics
{[_playerList, _x] call _addPlayerFunc;} forEach _cops;
{[_playerList, _x] call _addPlayerFunc;} forEach _civilians;
{[_playerList, _x] call _addPlayerFunc;} forEach _medics;

lbSort _playerList;
if ((call life_adminLevel) <= 1) exitWith {closeDialog 0;};

private _waterVeh = [
	["Boat | Rescue Boat","B_Lifeboat"],
	["Boat | Motorboat","C_Boat_Civil_01_F"],
	["Boat | SDV","B_SDV_01_F"],
	["Boat | RHIB","C_Boat_Transport_02_F"],
	["Boat | Jetski","C_Scooter_Transport_01_F"],
	["Boat | Assault Boat","B_Boat_Transport_01_F"]
];

private _landVeh = [
	["Kart | Random","C_Kart_01_F"],
	["Auto | Quadbike","B_Quadbike_01_F"],
	["Auto | Hatchback","C_Hatchback_01_F"],
	["Auto | Hatchback Sport","C_Hatchback_01_sport_F"],
	["Auto | SUV","C_SUV_01_F"],
	["Auto | Qilin","O_T_LSV_02_unarmed_F"],
	["Auto | Prowler","B_T_LSV_01_unarmed_F"],
	["Auto | Offroad","B_G_Offroad_01_F"],
	["Auto | Offroad (Comms)","C_Offroad_01_comms_F"],
	["Auto | 4WD Offroad","C_Offroad_02_unarmed_F"],
	["Auto | Box Truck","C_Van_01_box_F"],
	["Auto | Fuel Truck","C_Van_01_fuel_F"],
	["Auto | Van Cargo", "B_G_Van_02_vehicle_F"],
	["Auto | Van Transport", "B_G_Van_02_transport_F"],
	["Auto | Tractor", "C_Tractor_01_F"],
	["Truck | HEMTT Transport","B_Truck_01_transport_F"],
	["Truck | HEMTT Fuel","B_Truck_01_fuel_F"],
	["Truck | HEMTT Box","B_Truck_01_box_F"],
	["Truck | Tempest Transport","O_Truck_03_transport_F"],
	["Truck | Tempest Covered","O_Truck_03_covered_F"],
	["Truck | Tempest Fuel","O_Truck_03_fuel_F"],
	["Truck | Tempest Device","O_Truck_03_device_F"],
	["Truck | Zamak Transport","O_Truck_02_transport_F"],
	["Truck | Zamak Covered","O_Truck_02_covered_F"],
	["Truck | Zamak Fuel","I_Truck_02_fuel_F"],
	["Armored | Hunter","B_MRAP_01_F"],
	["Armored | Ifrit","O_MRAP_02_F"],
	["Armored | Strider","I_MRAP_03_F"]
];

private _airVeh = [
	["Heli | MH-9 Hummingbird","B_Heli_Light_01_F"],
	["Heli | M-900 Civilian","C_Heli_Light_01_civil_F"],
	["Heli | Hellcat","I_Heli_light_03_unarmed_F"],
	["Heli | Orca","O_Heli_Light_02_unarmed_F"],
	["Heli | Mohawk","I_Heli_Transport_02_F"],
	["Heli | Taru Sling","O_Heli_Transport_04_F"],
	["Heli | Taru Open Bench","O_Heli_Transport_04_bench_F"],
	["Heli | Taru Enclosed Bench","O_Heli_Transport_04_covered_F"],
	["Heli | Huron","B_Heli_Transport_03_unarmed_F"],
	["Plane | Caesar BTT","C_Plane_Civil_01_F"],
	["Plane | A-143 Buzzard","I_Plane_Fighter_03_CAS_F"],
	["Plane | A-149 Gryphon","I_Plane_Fighter_04_F"],
	["Plane | F/A-181 Black Wasp II","B_Plane_Fighter_01_F"],
	["Plane | Blackfish infantry","B_T_VTOL_01_infantry_F"],
	["Plane | Blackfish vehicle","B_T_VTOL_01_vehicle_F"]
];

private _armedVeh = [
	["Boat | Minigun Speedboat","B_Boat_Armed_01_minigun_F"],
	["Auto | Offroad (Armed)","B_G_Offroad_01_armed_F"],
	["Auto | Jeep (Armed)","I_C_Offroad_02_LMG_F"],
	["Auto | Ifrit (Armed)","O_MRAP_02_hmg_F"],
	["Other | Mortar (Armed)","I_E_Mortar_01_F"],
	["Heli | Huron (Armed)","B_Heli_Transport_03_F"],
	["Heli | Ghosthawk (Armed)","B_Heli_Transport_01_F"],
	["Heli | Hellcat (Armed)","I_Heli_light_03_F"],
	["Heli | Orca (Armed)","O_Heli_Light_02_F"],
	["Heli | AH-9 Pawnee (Armed)","B_Heli_Light_01_armed_F"],
	["Plane | Wipeout (Armed)","B_Plane_CAS_01_dynamicLoadout_F"],
	["Plane | Blackfish (Armed)","B_T_VTOL_01_armed_F"],
	["Plane | Y-32 Xi'an (Armed) infantry","O_T_VTOL_02_infantry_F"],
	["Plane | Y-32 Xi'an (Armed) vehicle","O_T_VTOL_02_vehicle_F"]
];

// ["Vehicle Name","Vehicle ClassName", ["WeaponName1", "WeaponName2"]]
private _specialVeh = [
	["Plane | Caesar BTT (Armed)","C_Plane_Civil_01_racing_F", ["M134_minigun", "HMG_static"]],
	["Plane | A-149 Gryphon (Armed)","I_Plane_Fighter_04_F", ["weapon_Fighter_Gun20mm_AA", "Laserdesignator_pilotCamera", "weapon_BIM9xLauncher", "weapon_AGM_65Launcher"]],
	["Plane | A-143 Buzzard (Armed)","I_Plane_Fighter_03_CAS_F", ["Twin_Cannon_20mm", "missiles_SCALPEL", "missiles_ASRAAM", "GBU12BombLauncher_Plane_Fighter_03_F"]],
	["Plane | F/A-181 Black Wasp II","B_Plane_Fighter_01_F", ["weapon_Fighter_Gun20mm_AA","Laserdesignator_pilotCamera","CMFlareLauncher_Singles","weapon_AMRAAMLauncher","weapon_AGM_65Launcher","weapon_BIM9xLauncher","weapon_GBU12Launcher"]],
	["Kart | Kart (Armed)","C_Kart_01_F", ["M134_minigun"]],
	["Auto | Quadbike (Armed)","B_Quadbike_01_F", ["M134_minigun"]],
	["Auto | Hatchback Sport (Armed)","C_Hatchback_01_sport_F", ["M134_minigun"]],
	["Loadout Truck","Land_Pod_Heli_Transport_04_medevac_F"]

];

if (_adminlevel >= 5) then {
	_armedVeh append [
		["ZSU-39 Tigris","O_APC_Tracked_02_AA_F"],
		["T-100 Varsuk","O_MBT_02_cannon_F"]
	];
};

{
	_x params ["_vehicles", "_text"];
	_vehicleList lbAdd _text;

	{
		private _index = _vehicleList lbAdd (_x select 0);
		_vehicleList lbSetData [_index, str [_x select 1, _x param [2, []]]];
	} forEach _vehicles;

	_vehicleList lbAdd "";
} forEach [[_waterVeh, "- Water Vehicles -"], [_landVeh, "- Ground Vehicles -"], [_airVeh, "- Air Vehicles -"], [_armedVeh, "- Armed Vehicles -"], [_specialVeh, "- Special Vehicles -"]];

// Initialize Event Tools
private _eventList = _display displayCtrl 3901;
lbClear _eventList;
private _eventData = ["getEvents"] call life_fnc_eventCfg;
private _eventIndex = -1;
{
	if (_x select 4 && (call life_adminLevel) < 4) then { Continue };
	_eventIndex = _eventList lbAdd format ["%1", _x select 1];
	_eventList lbSetData [_eventIndex, str (_x select 0)];
} forEach _eventData;

// Initialize tabs
private _tabIDs = [13001, 13003, 13004, 13005];
private _panelIDs = [13100, 13102, 13103, 13104];
private _inactiveColor = [0.15, 0.15, 0.15, 0.7];
private _activeColor = [0.5, 0, 0, 0.7];

{
	private _tab = _display displayCtrl _x;
	private _panel = _display displayCtrl (_panelIDs select _forEachIndex);

	if (_forEachIndex isEqualTo 0) then {
		_tab ctrlSetBackgroundColor _activeColor;
		_panel ctrlShow true;
		_playerList ctrlShow true;
	} else {
		_tab ctrlSetBackgroundColor _inactiveColor;
		_panel ctrlShow false;
	};
} forEach _tabIDs;

// Initialize the restart type selection (defaults to a soft restart)
if (_adminlevel > 2) then {
	["type", missionNamespace getVariable ["life_srvCycType", 0]] call life_fnc_srvCycAdjust;
};

[["-ADMINACTION-", player, (profileName), format ["accessed the admin menu."]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

waitUntil {isNull _display};

// Enable chat
showChat true;
