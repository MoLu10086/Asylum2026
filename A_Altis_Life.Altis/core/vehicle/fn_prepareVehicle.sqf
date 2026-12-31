// File: fn_prepareVehicle.sqf

params [
    ["_vehicle", objNull, [objNull]],
    ["_mods", [0, 0, 0, 0, 0, 0, 0, 0, 0], []],
    ["_color", -1, [0]],
    ["_customPlate", "", [""]],
    ["_vehWear", [0, 1], []],
    ["_isSwat", false, [false]],
    ["_isGang", false, [false]],
    ["_isFirefighter", false, [false]],
    ["_isSRT", false, [false]],
    ["_isMobileHQ", false, [false]],
    ["_isStrifeDominationVeh", false, [false]]
];

if (isNull _vehicle) exitWith {};
if !(_vehicle isKindOf "Air" || _vehicle isKindOf "Ship" || _vehicle isKindOf "LandVehicle") exitWith {};

_vehicle allowDamage true;
[_vehicle] call life_fnc_clearVehicleAmmo;
clearItemCargoGlobal _vehicle;
clearBackpackCargoGlobal _vehicle;

if (ASY_Server isEqualTo 1) then {
    [[_vehicle], "TON_fnc_igiInit", 2] spawn life_fnc_MP;
};

// Handle Vehicle Mods stuff
// Mod Array [alarm, vStorage, handling, hornID, nitrous, tracker, storage, lockpickResistance, qilin doors]

if (count _mods < 9) then {
	private _toAdd = 9 - (count _mods);
    for "_i" from 1 to _toAdd do {
		_mods pushBack 0;
	};
};

// Vehicle handling [2] 1/2
private _handling = _mods select 2;
if (_vehicle isKindOf "Car") then {
    if (_handling isEqualTo 1) then {_vehicle setMass ((getMass _vehicle) / 1.35)};
    if (_handling isEqualTo 2) then {_vehicle setMass ((getMass _vehicle) / 1.53)};
    if (_handling isEqualTo 3) then {(_vehicle setWaterLeakiness 0) && (_vehicle setMass ((getMass _vehicle) / 1.53))};

} else {
    // Helicopters need extra mass to become more agile.
    if (_handling isEqualTo 1) then {_vehicle setMass ((getMass _vehicle) * 1.075)};
    if (_handling isEqualTo 2) then {_vehicle setMass ((getMass _vehicle) * 1.15)};
    if (_handling isEqualTo 3) then {(_vehicle setWaterLeakiness 0) && (_vehicle setMass ((getMass _vehicle) * 1.15))};
};


// Custom Plate
if !(_customPlate isEqualTo "") then {
    _vehicle setPlateNumber _customPlate;
};

// Virtual item capacity [1] 50/75/100
private _virtualModCap = ["getVirtualStorage", [_mods select 1]] call life_fnc_vehicleModConfig;
private _virtualCap = (["getVirtCap", "", typeOf _vehicle] call life_fnc_vehicleConfig) + _virtualModCap;
_vehicle setVariable ["ga_vcap", _virtualCap, true];

// Nitrous [4] 1/2/3
private _nitrous = _mods select 4;
if (_nitrous > 0) then {
    _vehicle setVariable ["ga_nitro", _nitrous, true];
};

// tracker [5] 0/1
private _tracked = _mods select 5;

// Process Truck [6] 1/2
private _processTruck = _mods select 6;
if (_processTruck > 0) then {
    _vehicle setVariable ["ga_processTruck", true, true];
};

if (license_civ_union) then {
    _vehicle setVariable ["ga_unionOwned", true, true];
};

// Doors (qilin/prowler) [8] 0/1
private _showDoors = (_mods select 8) isEqualTo 1;

private _side = [] call life_fnc_sideString;
_vehicle setVariable ["ga_side", _side, true];
_vehicle setVariable ["ga_vinv", [[], 0], true];
_vehicle setVariable ["ga_defaultMass", getMass _vehicle, true];
if ((_mods findIf {_x isNotEqualTo 0}) isNotEqualTo -1) then {_vehicle setVariable ["ga_mods", _mods, true]};
if (_isSwat) then {_vehicle setVariable ["ga_isSwat", true, true];};
if (_isFirefighter) then {_vehicle setVariable ["ga_isFirefighter", true, true];};
if (_isSRT) then {_vehicle setVariable ["ga_isSRT", true, true];};

if (_isGang) then {
    private _vehicleOwnerArray = [[str (life_gang_data param [0, -1]), format ["%1 Gang Vehicle", (life_gang_data param [1, ""])]]];
    {
        _vehicleOwnerArray pushBack [(_x getVariable ["ga_playerid", getPlayerUID _x]), (_x getVariable ["ga_name", name _x])];
    } forEach ([life_gang_data param [0, -1]] call life_fnc_getOnlineMembers);
    _vehicle setVariable ["ga_vehOwners", _vehicleOwnerArray, true];
} else {
    _vehicle setVariable ["ga_vehOwners", [[getPlayerUID player, profileName]], true];
};

private _asy_dmg = _vehicle;

_vehicle disableTIEquipment true;
_asy_dmg setDamage (_vehWear select 0);
_vehicle setFuel (selectMax [0.1, _vehWear select 1]);

[[player, _vehicle, 1], "TON_fnc_keyManagement", 2] spawn life_fnc_MP;
if (_isMobileHQ) then {
    [_vehicle, 1800] call life_fnc_setVehicleIdle;
} else {
    [_vehicle, 900] call life_fnc_setVehicleIdle;
};
life_vehicles pushBack _vehicle;

if !(_color isEqualTo -1) then {
    if (_color == 51 && (typeOf _vehicle) in ["O_MRAP_02_F"]) then {
        private _cyberifrit = createSimpleObject [getMissionPath "images\craterewards\futuristic\CyberIfritMesh.p3d", getPosASL _vehicle, false];

        // Repeated setDir calls avoid an inconsistent attach position that otherwise teleports off the body of the Ifrit
        _cyberifrit setDir (getDir _vehicle);
        _cyberifrit setDir (getDir _vehicle);
        _cyberifrit setDir (getDir _vehicle);
        _cyberifrit setDir (getDir _vehicle);
        _cyberifrit setDir (getDir _vehicle);

        _cyberifrit attachTo [_vehicle, [0, 0.72, 0.93]];

    };
    // Dont apply the skin when gang sub expired or left gang
    if (_color >= 500 && {!(["checkGangSkin", typeOf _vehicle, _color] call life_fnc_vehicleTextures)}) exitWith {};
	[[_vehicle, _color], "life_fnc_colorVehicle", 0] call life_fnc_MP;
};

if ((typeOf _vehicle) in ["B_Truck_01_fuel_F","C_Truck_02_fuel_F","C_Van_01_fuel_F"]) then {
	_vehicle setFuelCargo 0;
};

if (playerSide isEqualTo civilian) then {
    [_vehicle] spawn {
        params["_vehicle"];

        sleep 1;

    	_vehicle addItemCargoGlobal ["ToolKit", 2];
        _vehicle addItemCargoGlobal ["FirstAidKit", 2];
    	_vehicle addBackpackCargoGlobal ["B_AssaultPack_cbr", 1];
    };
};


if (_vehicle isKindOf "Air" && (playerSide in [west, independent,civilian])) then {
	private _num = if ("Heli_Light_01" in (typeOf _vehicle)) then {4} else {count (fullCrew [_vehicle, "", true])};
	if ((backpackCargo _vehicle) findIf {_x isEqualTo "B_AssaultPack_cbr"} isEqualTo -1) then {_vehicle addBackpackCargoGlobal ["B_AssaultPack_cbr", 1]};
	_vehicle addBackpackCargoGlobal ["B_Parachute", _num];
};

if (((typeOf _vehicle) in ["O_MRAP_02_F", "I_MRAP_03_F"]) && (SRV_dominationEvent select 0) && (player inPolygon life_polygonDomination)) then {
	_vehicle setVehicleAmmoDef 0.5;
};

/*
_vehicle removeMagazinesTurret ["SmokeLauncherMag", [-1]];
_vehicle removeMagazinesTurret ["SmokeLauncherMag", [0]];
_vehicle removeMagazinesTurret ["SmokeLauncherMag", [1]];
_vehicle removeMagazinesTurret ["SmokeLauncherMag", [0,0]];
*/

// INFAMY - Smoke's Grace, an extra smoke launcher magazine on Ifrits
if (_vehicle isKindOf "O_MRAP_02_F" && 14 in life_infamy_talents && license_civ_rebel) then {
    _vehicle addMagazineTurret ["SmokeLauncherMag", [-1]];
};


_vehicle addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];

_vehicle enableRopeAttach false;

[typeOf _vehicle, _vehicle, true, _color, _mods] spawn life_fnc_vehicleAnimate;

_vehicle allowDamage true;
_vehicle lock true;

if ((_vehicle isKindOf "Air") || _tracked IsEqualTo 1 || (playerSide isEqualTo west && 24 in life_cop_talents)) then {
	life_tracked pushBackUnique _vehicle;
	_vehicle setVariable ["ga_tracked", [[playerSide, getPlayerUID player]], true];
};

if (playerSide isEqualTo west ) then {
    _vehicle setVariable ["ga_alarm_notify", true, true];

    private _textureName = ["specific", typeOf _vehicle, _color] call life_fnc_vehicleTextures;
    private _textureAddress = _textureName select 11;
    _textureAddress = _textureAddress select 0;
    private _policeMarked = "police" in str _textureAddress;
    private _hasPositions = ([_vehicle] call life_fnc_copVehObjLoc) select 2;

    //only add to land vehicles that have positions for objects and for non UC cops
    if (_vehicle isKindOf "LandVehicle" && _hasPositions == true && _policeMarked == true) then {

        _createfnc = {

            params ["_vehicle"];

            uisleep 2;
            if !(isNull _vehicle) then {[_vehicle] remoteExec ["TON_fnc_createP3DObjects", 2, false]};
        };

        [_vehicle] spawn _createfnc;
    };
};



// Slingload safety parachute
if (((playerSide in [west, independent,civilian])) && _vehicle isKindOf "Air") then {
	_vehicle addEventHandler ["RopeBreak", {_this spawn life_fnc_slingParachute;}];
};

if ((typeOf _vehicle) in ["B_Heli_Attack_01_F"]) then {
    _vehicle enableVehicleSensor ["ActiveRadarSensorComponent", false];
};

if (_isStrifeDominationVeh) then {
    ["addVehicle", _vehicle] remoteExec ["TON_fnc_SRVHandleStrifeVehicles", 2];
};

if ((SRV_dominationEvent select 0) && ([_vehicle] call life_fnc_inDomSafezone)) then {
    player moveInDriver _vehicle;
};
