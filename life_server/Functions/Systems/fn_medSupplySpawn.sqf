// File: fn_medSupplySpawn.sqf
// Author: Henry
// Description: Call in a helicopter to drop a medical shop crate

params [
	["_owner", objNull, [objNull]]
];

// Error check
if (isNull _owner) exitWith {};

private _centerPoint = getPosATL _owner;

// Create signal flare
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

[[0, 1], "A helicopter is incoming to drop off your medical supplies."] remoteExec ["life_fnc_broadcast", _owner];

// Init
private _randomDirection = floor (random 360);
private _randomHeight = round random [200, 300, 400];
private _fixedDistance = 1750;

// Spawn airplane on path
private _airplane = [_centerPoint, _fixedDistance, _randomDirection, _randomHeight, "FULL", "O_Heli_Transport_04_medevac_F", civilian] call TON_fnc_ambientFlyOver;

[_airplane, 900] call TON_fnc_setCleanTime;
_airplane allowDamage false;

for "_i" from 1 to 4 do {
	_airplane setObjectTextureGlobal [(_i - 1), format ["images\med_heli_taruext%1.jpg", _i]];
};

waitUntil {uiSleep 1; _airplane getVariable ["ga_atCenter", false] || isNull _airplane};
if (isNull _airplane) exitWith {
	[[0, 1], "The pilot got lost and is unable to provide the supplies!"] remoteExec ["life_fnc_broadcast", _owner];
};

// Spawn airdrop
private _supplyCrate = "C_IDAP_supplyCrate_F" createVehicle [0, 0, 0];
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
	_supplyCrate attachTo [_parachute, [0, 0, 1]];
};

_supplyCrate setVariable ["ga_vehOwners", [[getPlayerUID _owner, name _owner]], true];
_supplyCrate setVariable ["ga_Owner", _owner, true];
_supplyCrate setVariable ["ga_medSupply", true, true];
_supplyCrate setMass 300000;
[_supplyCrate, 900] call TON_fnc_setCleanTime;
_supplyCrate allowDamage false;

// Clean up AI
[_airplane] spawn{

	params [
		["_airplane", objNull, [objNull]]
	];
	private _crew = crew _airplane;
	waitUntil {uiSleep 1; isNull _airplane};
	{deleteVehicle _x} forEach _crew;
};

waitUntil {uiSleep 1; ((getPosATL _supplyCrate) select 2) < 70};

// Attach smoke1 and flare1
private _flare1 = "F_20mm_White" createVehicle [0, 0, 0];
_flare1 attachTo [_supplyCrate, [0, 0, 1.5]];
private _smoke1 = "SmokeShellRed" createVehicle [0, 0, 0];
_smoke1 attachTo [_supplyCrate, [0, 0, 1]];

waitUntil {uiSleep 1; (getPosATL _supplyCrate select 2 < 15)};

// Attach smoke2 and flare2
private _flare2 = "F_20mm_White" createVehicle [0, 0, 0];
_flare2 attachTo [_supplyCrate, [0, 0, 1.5]];
private _smoke2 = "SmokeShellRed" createVehicle [0, 0, 0];
_smoke2 attachTo [_supplyCrate, [0, 0, 1]];

// Update variable
SRV_lastMedSupply = serverTime;
publicVariable "SRV_lastMedSupply";
