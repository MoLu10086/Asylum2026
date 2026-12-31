// File: fn_ufoCrashSRV.sqf
// Author: Mr. Slick
// Description: Starts of with - waiting for night, then spawn ufos clientside, wait couple minutes, spawn crash and loot

private _createUfoBase = {
    params [["_ufoLocation", [], [[]]]];

    private _startPos = [_ufoLocation select 0, _ufoLocation select 1, (selectRandom [200, 250, 300, 325, 350])];
    private _baseLightObject = "Sign_Sphere200cm_Geometry_F" createVehicle [0, 0, 0];
    _baseLightObject setPosATL _startPos;
    _baseLightObject hideObjectGlobal true;

    // Move light around "Zig zag"
    [_baseLightObject] spawn{
        params ["_baseLightObject"];
        private _count = 16.6;
        while {_count > 0} do {
            private _randomPositionToMove = ([[[(getPosASL _baseLightObject), 50]],[]] call BIS_fnc_randomPos);
            private _randomZcoord = selectRandom [15, 25, 35, 40, 45, 50, 55, 65, 75, 80];
            _randomPositionToMove set [2, _randomZcoord];
            _baseLightObject setVelocityTransformation [
                (getPosASL _baseLightObject),
                _randomPositionToMove,
                [0,0,0],
                [0,0,0],
                [0,1,0],
                [0,1,0],
                [0,0,1],
                [0,0,1],
                0.05
            ];
            uiSleep 1.6;
            _count = _count - 1.6
        };
    };

    uiSleep 28;
    _baseLightObject setVelocity [0, 0, 500];
    uiSleep 4;
    deleteVehicle _baseLightObject;
};

// Delays handled in fn_handleEvents
//uiSleep (selectRandom [200, 1400, 2550]);

waitUntil {uiSleep 30; dayTime >= 18};

format ["-RANDOMEVENT- -LOGGED(%1)- UFO Event started", ASY_Server] call A3Log;

if (SRV_ufoCrash select 0) exitWith {};
if ((serverCycleLength - (serverTime - serverStartTime)) <= 1800) exitWith {};

private _serverMessage = format ["<t align='center' size='1.5' color='#fc00e5'>UFO Anomaly</t><br/><br/>Caution citizens of %1, unidentified flying objects have been seeing flying over the island!", worldName];
[_serverMessage, "event"] remoteExec ["life_fnc_handleMessage", -2];

private _randomLocation = selectRandom [
    [23714.1, 18566.2, 0], // Sofia salt field
    [24756.4, 23143, 0], // North of sofia
    [6928.69, 17371.9 ,0], // West of Dark Fungi
    [5968.04, 12638.8, 0], // East KV Mountains
    [11748.9, 18177.3, 0], // West of Athira
    [11613.9, 9615.42, 0], // Warzone Island
    [21165.3, 7557.02, 0], // Panagia
    [18956.3, 14728.8, 0] // NW of uranium mine
];

// Start clientside ufo sightings
[_randomLocation] remoteExec ["life_fnc_ufoCrash", -2];
[objNull, "ufoMessage", true] remoteExec ["life_fnc_playSound", -2];

// Ufos have started to fly
SRV_ufoCrash set [0, true];
SRV_ufoCrash set [3, _randomLocation];
publicVariable "SRV_ufoCrash";

[_createUfoBase, _randomLocation] spawn{
    params ["_createUfoBase", "_randomLocation"];
    while {SRV_ufoCrash select 0} do {
        if !(SRV_ufoCrash select 0) exitWith {};
        for "_i" from 1 to 3 do {
            [([[[_randomLocation, 300]],[]] call BIS_fnc_randomPos)] spawn _createUfoBase;
            uiSleep (random 3);
        };
        uiSleep 45;
    };
};

uiSleep 300; // 5 Minutes before we start actual crash

// Create main ufo object
private _ufoObject = "Land_SM_01_reservoirTower_F" createVehicle _randomLocation;
waitUntil {!isNil "_ufoObject" && {!isNull _ufoObject}};
_ufoObject allowDamage false;
_ufoObject enableSimulation false;
_ufoObject hideObjectGlobal true;
_ufoObject setVectorDirAndUp [[0,1,0], [-0.118179,0,0.992992]];
_ufoObject setPosATL [_randomLocation select 0, _randomLocation select 1, -21.9];
[_ufoObject, 14400] spawn TON_fnc_setCleanTime;

uiSleep 50; // Takes 50 seconds for object to setup correctly serverside? idk arma bs

// Start crash
private _ufoBomb = "Bo_Mk82" createVehicle [0, 0, 9999];
_ufoBomb setPosATL _randomLocation;
_ufoBomb setVelocity [100, 0, 0];

_ufoObject hideObjectGlobal false;

// Crash started
SRV_ufoCrash set [1, true];
publicVariable "SRV_ufoCrash";

// Create brief cases
private _ufoBriefcase1 = createSimpleObject ["Land_Suitcase_F", _randomLocation];
private _ufoBriefcase2 = createSimpleObject ["Land_Suitcase_F", _randomLocation];
private _ufoBriefcase3 = createSimpleObject ["Land_Suitcase_F", _randomLocation];
private _ufoBriefcase4 = createSimpleObject ["Land_Suitcase_F", _randomLocation];

private _ufoCrate = "Box_FIA_Ammo_F" createVehicle _randomLocation;
waitUntil {!isNil "_ufoCrate" && {!isNull _ufoCrate}};
_ufoCrate allowDamage false;
_ufoCrate enableSimulation false;

{ _x setVariable ["ga_ufoLoot", true, true] } forEach [_ufoBriefcase1, _ufoBriefcase2, _ufoBriefcase3, _ufoBriefcase4, _ufoCrate];

private _lootArray = [
    ["uraniump", round random [7, 12, 25]],
    // ["bluemeth", round random [2, 4, 8]],
    // ["cokebrick", round random [2, 4, 8]],
    ["redgull", round random [2, 3, 5]],
    ["money", round random [5000, 10000, 20000]]
];

private _physicalLootChosen = [];
if ((random 100) <= 6) then { _physicalLootChosen pushBack ["LMG_Zafir_F", 1]; _physicalLootChosen pushBack ["150Rnd_762x54_Box", 2]; };
if ((random 100) <= 30) then { _physicalLootChosen pushBack ["RPG7_F", 1]; _physicalLootChosen pushBack ["launch_RPG7_F", 1]; };
if ((random 100) <= 25) then { _physicalLootChosen pushBack ["V_HarnessOGL_brn", 1]; };
if ((random 100) <= 50) then { _physicalLootChosen pushBack ["arifle_RPK12_arid_F", 1]; _physicalLootChosen pushBack ["75rnd_762x39_AK12_Arid_Mag_F", 2]; };
if ((random 100) <= 50) then { _physicalLootChosen pushBack ["MG_Mk200_F", 1]; _physicalLootChosen pushBack ["200Rnd_65x39_cased_Box", 6]; };

{ _physicalLootChosen pushBack [_x, 3] } forEach ["optic_Arco_blk_F"];
{ _physicalLootChosen pushBack [_x, 1] } forEach ["HandGrenade"];
{ _physicalLootChosen pushBack [_x, 5] } forEach ["HandGrenade"];

{
    _x params ["_xObject", "_xAttach", "_xVector"];
    _xObject setVectorDirAndUp _xVector;
    _xObject setPosATL (ASLToATL (AGLToASL (_ufoObject modelToWorld _xAttach)));
    if !(_xObject isEqualTo _ufoCrate) then {
        _xObject setVariable ["ga_droppedItems", _lootArray, true];
    };
    [_xObject, 14400] spawn TON_fnc_setCleanTime;
} forEach [
    [_ufoBriefcase1, [8.20703,-2.53613,10.6423], [[0.739,-0.674,0],[0,0,1]]],
    [_ufoBriefcase2, [8.14063,2.72754,10.6504], [[0.587,0.809,0],[0,0,1]]],
    [_ufoBriefcase3, [14.793,1.7627,9.85864], [[0.506,-0.863,0],[0,0,1]]],
    [_ufoBriefcase4, [16.459,-3.39648,9.66064], [[-0.638,-0.77,0],[0,0,1]]],
    [_ufoCrate, [11.1973,-1.08594,10.2942], [[0.088,-0.996,0],[0,0,1]]]
];

// All four briefcases share one _lootArray reference, so the fragment goes on a copy held by a single case.
// dropChanceMultiplier in CfgBlueprints scales every blueprint source, this one included; 0 switches them all off
private _fragmentChance = 40 * (getNumber (missionConfigFile >> "CfgBlueprints" >> "dropChanceMultiplier"));
if (_fragmentChance > 0 && {(random 100) <= _fragmentChance}) then {
    private _fragmentCase = selectRandom [_ufoBriefcase1, _ufoBriefcase2, _ufoBriefcase3, _ufoBriefcase4];
    private _fragment = selectRandom ["bp_huronF1", "bp_huronF2", "bp_huronF3"];

    // Copy first -- pushBack on _lootArray itself would put a fragment in all four cases
    private _caseLoot = +_lootArray;
    _caseLoot pushBack [_fragment, 1];

    _fragmentCase setVariable ["ga_droppedItems", _caseLoot, true];
};

// Init crate
clearWeaponCargoGlobal _ufoCrate;
clearMagazineCargoGlobal _ufoCrate;
clearBackpackCargoGlobal _ufoCrate;
clearItemCargoGlobal _ufoCrate;
_ufoCrate enableRopeAttach false;
{ _ufoCrate addItemCargoGlobal _x; } forEach _physicalLootChosen;

_ufoCrate setVariable ["ga_vehOwners", [["76561198990000001", "Asylum"]], true];
_ufoCrate setVariable ["ga_vcap", 1000, true];
_ufoCrate setVariable ["ga_vinv", [[["element115", 2], ["arsonistkit", 1]], 1000], true];

// Create redzone and marker
createMarker ["ufo_crash1", _randomLocation];
"ufo_crash1" setMarkerShapeLocal "ICON";
"ufo_crash1" setMarkerTypeLocal "mil_dot";
"ufo_crash1" setMarkerSizeLocal [1, 1];
"ufo_crash1" setMarkerColorLocal "ColorPink";
"ufo_crash1" setMarkerText "UFO Crash Site";

createMarker ["ufo_crash2", _randomLocation];
"ufo_crash2" setMarkerSizeLocal [300, 300];
"ufo_crash2" setMarkerBrushLocal "Border";
"ufo_crash2" setMarkerColorLocal "ColorPink";
"ufo_crash2" setMarkerShapeLocal "ELLIPSE";
"ufo_crash2" setMarkerText "UFO Crash Site";

// Create crash objects
private _crashObject1 = createSimpleObject ["Land_SharpStone_02", _randomLocation];
private _crashObject2 = createSimpleObject ["Land_SharpStone_02", _randomLocation];
private _crashObject3 = createSimpleObject ["Land_SharpStone_02", _randomLocation];
private _crashObject4 = createSimpleObject ["Land_SharpStone_02", _randomLocation];
private _crashObject5 = createSimpleObject ["Land_SharpStone_02", _randomLocation];
private _crashObject6 = createSimpleObject ["Land_SharpStone_02", _randomLocation];
private _crashObject7 = createSimpleObject ["Land_SharpStone_02", _randomLocation];
private _crashObject8 = createSimpleObject ["Sign_Sphere200cm_Geometry_F", _randomLocation];
private _crashObject9 = createSimpleObject ["Land_StoneWall_01_s_d_F", _randomLocation];
private _crashObject10 = createSimpleObject ["Land_StoneWall_01_s_d_F", _randomLocation];
private _crashObject11 = createSimpleObject ["Land_StoneWall_01_s_d_F", _randomLocation];
private _crashObject12 = createSimpleObject ["Land_StoneWall_01_s_d_F", _randomLocation];
private _crashObject13 = createSimpleObject ["Land_StoneWall_01_s_d_F", _randomLocation];
private _crashObject14 = createSimpleObject ["Land_StoneWall_01_s_d_F", _randomLocation];
private _crashObject15 = createSimpleObject ["Land_StoneWall_01_s_d_F", _randomLocation];
private _crashObject16 = "Reflector_Cone_01_wide_green_F" createVehicle _randomLocation;
private _crashObjects = [_crashObject16];

{
    _x params ["_xObject", "_xAttach", "_xVector"];
    _xObject setVectorDirAndUp _xVector;
    _xObject setPosATL (ASLToATL (AGLToASL (_ufoObject modelToWorld _xAttach)));
    _crashObjects pushBack _xObject;
} forEach [
    [_crashObject1, [2.55078,-4.27148,11.3706], [[-0.373,0.928,0],[0,0,1]]],
    [_crashObject2, [3.73242,-3.07129,11.2305], [[0.942,-0.335,0],[0,0,1]]],
    [_crashObject3, [4.4375,-1.48438,11.1465], [[0.963,-0.271,0],[0,0,1]]],
    [_crashObject4, [4.61426,1.62695,11.1256], [[0.704,0.71,0],[0,0,1]]],
    [_crashObject5, [3.44531,3.60742,11.2645], [[0.557,0.831,0],[0,0,1]]],
    [_crashObject6, [4.94824,-0.143555,11.0856], [[0.912,0.411,0],[0,0,1]]],
    [_crashObject7, [1.68457,4.85156,11.4745], [[-0.239,0.971,0],[0,0,1]]],
    [_crashObject8, [0.370117,0.470703,12.167], [[0,1,0],[-0.118,0,0.993]]],
    [_crashObject9, [4.2207,5.85254,11.0895], [[-0.131,0.991,0],[0,0,1]]],
    [_crashObject10, [7.26465,-4.75098,10.7266], [[-0.131,0.991,0],[0,0,1]]],
    [_crashObject11, [12.3242,5.38672,10.1245], [[0.164,0.986,0.02],[-0.006,-0.02,1]]],
    [_crashObject12, [15.334,-5.76367,9.7666], [[0.354,0.935,0],[0,0,1]]],
    [_crashObject13, [8.93457,-0.511719,10.5286], [[0.122,0.993,0],[0,0,1]]],
    [_crashObject14, [17.1855,-0.466797,9.54651], [[-0.281,0.96,0],[0,0,1]]],
    [_crashObject15, [19.8721,3.90332,9.22644], [[0.164,0.986,0.02],[-0.006,-0.02,1]]]
];

_crashObject16 setDir (_crashObject12 getDir _ufoObject);
_crashObject16 setPos (getPos _crashObject12);

SRV_ufoCrash = [true, true, serverTime, _randomLocation];
publicVariable "SRV_ufoCrash";

[_ufoObject] spawn {
    params ["_ufoObject"];
    uiSleep 10;
    [_ufoObject, "ufoSmoke"] spawn TON_fnc_srvObjectMonitor;
    [objNull, "ufoMessage", true] remoteExec ["life_fnc_playSound", -2];
};

private _serverMessage = format ["<t align='center' size='1.5' color='#fc00e5'>UFO Crash</t><br/><br/>It appears a UFO has crash landed on %1!<br/><br/>Radiation has been seen leaking from the scene. Suit up and explore the desolate wasteland and find some exotic loot!<br/><br/>Watch out for the extraterrestrials seen flying above the crashsite!<br/><br/>The radioactive elements present at the site, will be stable in 10 minutes!", worldName];
[_serverMessage, "event"] remoteExec ["life_fnc_handleMessage", -2];

uiSleep 2700;

SRV_ufoCrash = [false, false, serverTime, [0, 0, 0]];
publicVariable "SRV_ufoCrash";

{ deleteVehicle _x } forEach [_ufoObject, _ufoBriefcase1, _ufoBriefcase2, _ufoBriefcase3, _ufoBriefcase4, _ufoCrate];
{ deleteVehicle _x } forEach _crashObjects;
{ deleteMarker _x } forEach ["ufo_crash1", "ufo_crash2"];
format ["-RANDOMEVENT- -LOGGED(%1)- UFO Event Completed", ASY_Server] call A3Log;