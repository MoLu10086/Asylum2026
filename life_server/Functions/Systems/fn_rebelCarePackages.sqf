//fn_rebelCarePackages.sqf
//Handles the spawning in of various rebel care packages

params [
	["_owner", objNull, [objNull]],
	["_type", "", [""]]
];

// Error check
if (isNull _owner) exitWith {};
// Care package config: [type, vehicleClass, displayName]
private _packages = [
	["ifrit", "O_MRAP_02_F", "Ifrit (Unarmed)"],
	["orca", "O_Heli_Light_02_unarmed_F", "Orca (Unarmed)"],
	["hummingbird", "B_Heli_Light_01_F", "Hummingbird (Unarmed)"],
	["boxtruck", "C_Van_01_box_F", "Box Truck"],
	["qilin", "O_T_LSV_02_unarmed_F", "Qilin (Unarmed)"],
	["ammo", "B_CargoNet_01_ammo_F", "Ammo Crate"],
	["weapDrop", "B_CargoNet_01_ammo_F", "MK-1 Crate"]
];

// Find matching package config
private _config = _packages select {_x select 0 isEqualTo _type};
if (_config isEqualTo []) exitWith {};

// Extract config data
(_config select 0) params ["_type", "_object", "_name"];

private _centerPoint = getPosATL _owner;

if !(({_centerPoint distance _x < 350} count [arms_flag, drug_flag, wongs_flag, oil_flag]) isEqualTo 0) then {
private _nearestLocation = text (nearestLocations [(_centerPoint), ["NameCityCapital", "NameCity"], 5000] select 0);

[format ["An informant has located a rebel calling in a %1 Drop near %2.", _name,_nearestLocation ], "basic"] remoteExec ["life_fnc_handleMessage", west];
};


[_centerPoint] spawn{

	params [
		["_centerPoint", [0, 0, 0], [[]]]
	];

	// Create flare and smoke
	private _signalPos = [_centerPoint select 0, _centerPoint select 1, 275];
	private _signal1 = "F_20mm_White" createVehicle _signalPos;
	private _signal2 = "SmokeShellRed" createVehicle _signalPos;
	_signal1 setVelocity [0,0,-50];

	// Create light
	private _lightFlare = "#lightpoint" createVehicle getPos _signal1;
	_lightFlare attachTo [_signal1, [0, 0, -0.2]];

	uiSleep 0.2;

	// Init light
	_lightFlare setLightColor [20, 20, 20];
	_lightFlare setLightBrightness 35;
	_lightFlare setLightAmbient [0.1, 0.1, 1];
	_lightFlare setLightAttenuation [300, 0, 1000, 20];
	_lightFlare setLightIntensity 3;
	_lightFlare setLightFlareSize 0.3;
	_lightFlare setLightFlareMaxDistance 300;
	_lightFlare setLightUseFlare true;
	_lightFlare setLightDayLight true;

	playSound3D ["a3\missions_f_beta\data\sounds\Showcase_Night\flaregun_4.wss", _signal1, false, _centerPoint, 5, 0.75, 1000];

	waitUntil {uiSleep 1; isNull _signal1};
	deleteVehicle _lightFlare;
};

[format ["A helicopter is on its way with your %1", _name ], "basic"] remoteExec ["life_fnc_handleMessage", _owner];

// Init
private _randomDirection = floor (random 360);
private _randomHeight = round random [200, 300, 400];
private _fixedDistance = 1750;

// Spawn airplane on path
private _airplane = [_centerPoint, _fixedDistance, _randomDirection, _randomHeight, "FULL", "O_Heli_Transport_04_medevac_F", civilian] call TON_fnc_ambientFlyOver;

[_airplane, 900] call TON_fnc_setCleanTime;
_airplane allowDamage false;

waitUntil {uiSleep 1; _airplane getVariable ["ga_atCenter", false] || isNull _airplane};
if (isNull _airplane) exitWith {
	[[0, 1], "The aircraft delivering your supplies has been shot down."] remoteExec ["life_fnc_broadcast", _owner];
};

// Spawn airdrop
private _supplyCrate = _object createVehicle [0, 0, 0];
clearWeaponCargoGlobal _supplyCrate;
clearMagazineCargoGlobal _supplyCrate;
clearBackpackCargoGlobal _supplyCrate;
clearItemCargoGlobal _supplyCrate;

[_airplane, _supplyCrate, _centerPoint] spawn{
	params [
		["_airplane", objNull, [objNull]],
		["_supplyCrate", objNull, [objNull]],
		["_centerPoint", [0, 0, 0], [[]]]
	];

	// Spawn parachute
	private _parachute = "B_Parachute_02_F" createVehicle [0, 0, 0];
	_supplyCrate setPos [_centerPoint select 0, _centerPoint select 1, ((getPos _airplane) select 2) - 50];
	_parachute setPos (getPos _supplyCrate);
	_parachute attachTo [_supplyCrate];

	uiSleep 1.5;
	detach _parachute;
	_supplyCrate attachTo [_parachute, [0, 0, 2.5]];
};

_supplyCrate setVariable ["ga_vehOwners", [[getPlayerUID _owner, name _owner]], true];
[_supplyCrate, _owner] remoteExec ["life_fnc_addVehicle2Chain", _owner];

_supplyCrate setVariable ["ga_Owner", _owner, true];
_supplyCrate setVariable ["ga_supplyDrop", true, true];
_supplyCrate allowDamage false;
_supplyCrate setobjecttexture  [0,"#(rgb,8,8,3)color(1,1,1,0.22,adshq)"];

if (_object in ["B_CargoNet_01_ammo_F"]) then {
	_supplyCrate allowDamage false;
};

	// ID - SIDE - NAME - PHYS ARRAY - VIRT ARRAY
	if (_type isEqualTo "ammo") then {
	private _lootArray =
		[0, civilian, "Ammo Drop",[["20Rnd_762x51_Mag", 75],["firstAidKit", 2]]];

			{
				_x params ["_classname", "_amount"];

				_supplyCrate addItemCargoGlobal [_classname, _amount];
			} forEach (_lootArray select 3);
};

if (_type isEqualTo "weapDrop") then {

	private _lootArray =
		[0, civilian, "Weapon Drop", [["srifle_DMR_03_khaki_F", 3], ["20Rnd_762x51_Mag", 15]]];

		{
			_x params ["_classname", "_amount"];

			_supplyCrate addItemCargoGlobal [_classname, _amount];
		} forEach (_lootArray select 3);
};

[_supplyCrate, 900] call TON_fnc_setCleanTime;

// Clean up AI
[_airplane] spawn{

	params [
		["_airplane", objNull, [objNull]]
	];
	private _crew = crew _airplane;
	waitUntil {uiSleep 1; isNull _airplane};
	{deleteVehicle _x} forEach _crew;
};

waitUntil {uiSleep 1; (getPosATL _supplyCrate select 2 < 1)};
uiSleep 1;

_supplyCrate setVectorUp [0, 0, 1];
_supplyCrate allowDamage true;