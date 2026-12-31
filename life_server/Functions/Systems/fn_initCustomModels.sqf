// File: fn_initCustomModels.sqf
// Author: Fitz
// Description: Spawns in all of the physical custom models on the server

//ec_menu.p3d -> HQ Walls

{
    private _varName = format ["WallSpawn_%1", _x];
    private _varObject = missionNamespace getVariable [_varName, nil];
    private _wall = createSimpleObject [getMissionPath "dialog\ec_menu.p3d", [getPosASL _varObject select 0, getPosASL _varObject select 1, (getPosASL _varObject select 2) + 2]];
    _wall setDir getDir _varObject;
    _wall setVectorDirAndUp [vectorDir _varObject, vectorUp _varObject];
    _wall setObjectScale 1.0;
} forEach [23,30,31,32,33,34,35,36,37,38,39,40,41,42]; //WallSpawn_1-16 no longer exist in mission.sqm

//govVote.p3d -> HQ Building
//Kavala HQ  PoliceHQKavala
// private _KavHQ = createSimpleObject [getMissionPath "dialog\govVote.p3d", [getPosASL PoliceHQKavala select 0, getPosASL PoliceHQKavala select 1, (getPosASL PoliceHQKavala select 2) + 2.75]];
// _KavHQ setDir getDir PoliceHQKavala;
// _KavHQ setVectorDirAndUp [vectorDir PoliceHQKavala, vectorUp PoliceHQKavala];
// _KavHQ setObjectScale 1.0;

//Athira PoliceHQAthira
// private _AthHQ = createSimpleObject [getMissionPath "dialog\govVote.p3d", [getPosASL PoliceHQAthira select 0, getPosASL PoliceHQAthira select 1, (getPosASL PoliceHQAthira select 2) + 2.5]];
// _AthHQ setDir getDir PoliceHQAthira;
// _AthHQ setVectorDirAndUp [vectorDir PoliceHQAthira, vectorUp PoliceHQAthira];
// _AthHQ setObjectScale 1.0;

//Air Hq PoliceHQAir
private _AirHQ = createSimpleObject [getMissionPath "dialog\govVote.p3d", [getPosASL PoliceHQAir select 0, getPosASL PoliceHQAir select 1, (getPosASL PoliceHQAir select 2) + 3.15]];
_AirHQ setDir getDir PoliceHQAir;
_AirHQ setVectorDirAndUp [vectorDir PoliceHQAir, vectorUp PoliceHQAir];
_AirHQ setObjectScale 1.0;

//Pyrgos HQ PoliceHQPyrgos
// private _PyrgHQ = createSimpleObject [getMissionPath "dialog\govVote.p3d", [getPosASL PoliceHQPyrgos select 0, getPosASL PoliceHQPyrgos select 1, (getPosASL PoliceHQPyrgos select 2) + 3.2]];
// _PyrgHQ setDir getDir PoliceHQPyrgos;
// _PyrgHQ setVectorDirAndUp [vectorDir PoliceHQPyrgos, vectorUp PoliceHQPyrgos];
// _PyrgHQ setObjectScale 1.0;

// //Alpha  HQ PoliceHQAlpha
// private _PyrgHQ = createSimpleObject [getMissionPath "dialog\govVote.p3d", [getPosASL PoliceHQAlpha select 0, getPosASL PoliceHQAlpha select 1, (getPosASL PoliceHQAlpha select 2) + 3.2]];
// _PyrgHQ setDir getDir PoliceHQAlpha;
// _PyrgHQ setVectorDirAndUp [vectorDir PoliceHQAlpha, vectorUp PoliceHQAlpha];
// _PyrgHQ setObjectScale 1.0;

//Jewelry
private _Jewelry = createSimpleObject [getMissionPath "dialog\ticket.p3d", [(getPosASL MaldenJewelry select 0),(getPosASL MaldenJewelry select 1),(getPosASL MaldenJewelry select 2) + 7.55]];
_Jewelry setDir 127.563;

// TREES
private _tree1 = createSimpleObject ["a3\vegetation_f_exp\Tree\t_Cocos_small_F.p3d", [(getPosASL JewelryPalmTree_1 select 0),(getPosASL JewelryPalmTree_1 select 1),(getPosASL JewelryPalmTree_1 select 2) + 5.5]];
_tree1 setDir 90;
_tree1 setObjectScale 0.8;

private _tree2 = createSimpleObject ["a3\vegetation_f_exp\Tree\t_Cocos_small_F.p3d", [(getPosASL JewelryPalmTree_2 select 0),(getPosASL JewelryPalmTree_2 select 1),(getPosASL JewelryPalmTree_2 select 2) + 5.5]];
_tree2 setObjectScale 0.8;

_tree3 = createSimpleObject ["a3\vegetation_f_exp\Tree\t_Cocos_small_F.p3d", [(getPosASL JewelryPalmTreeSmall_1 select 0),(getPosASL JewelryPalmTreeSmall_1 select 1),(getPosASL JewelryPalmTreeSmall_1 select 2) + 5]];
_tree3 setDir 60;
_tree3 setObjectScale 0.7;

_tree4 = createSimpleObject ["a3\vegetation_f_exp\Tree\t_Cocos_small_F.p3d", [(getPosASL JewelryPalmTreeSmall_2 select 0),(getPosASL JewelryPalmTreeSmall_2 select 1),(getPosASL JewelryPalmTreeSmall_2 select 2) + 5]];
_tree4 setDir 30;
_tree4 setObjectScale 0.7;

//Mental
private _buildingMental = createSimpleObject [getMissionPath "dialog\propertyKeys.p3d", [getPosASL Mental_Building select 0, getPosASL Mental_Building select 1, (getPosASL Mental_Building select 2) + 7]];
_buildingMental setDir getDir Mental_Building;
_buildingMental setObjectScale 0.5;

life_mentalGate2 setVariable ["bis_disabled_Door_1", 1, true];
life_mentalGate2 animate ["door_1_rot", 0];
/*
//Wall
{
private _varName = format ["Wall_%1", _x];
private _varObject = missionNamespace getVariable [_varName, nil];
_wall = createSimpleObject [getMissionPath "dialog\lockpick.p3d", [(getPosASL _varObject select 0), (getPosASL _varObject select 1), (getPosATL _varObject select 2) + 15]];
//_varObject setDir getDir _varObject;
_wall setDir getDir _varObject;
_wall setObjectScale 0.5;


} forEach [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47];

_Wall = createSimpleObject [getMissionPath "dialog\lockpick.p3d", [(getPosASL Wall select 0), (getPosASL Wall select 1), (getPosATL Wall select 2) + 15]];
_Wall setDir getDir Wall;
_Wall setObjectScale 0.5;

_Wallgate = createSimpleObject [getMissionPath "dialog\broadcast.p3d", [(getPosASL WallGate select 0), (getPosASL WallGate select 1), (getPosATL WallGate select 2) + 15]];
_Wallgate setDir getDir WallGate;
_Wallgate setObjectScale 0.5;

_Wallgate2 = createSimpleObject [getMissionPath "dialog\broadcast.p3d", [(getPosASL WallGate2 select 0), (getPosASL WallGate2 select 1), (getPosATL WallGate2 select 2) + 15]];
_Wallgate2 setDir getDir WallGate2;
_Wallgate2 setObjectScale 0.5;

_wallUnfinished = createSimpleObject [getMissionPath "dialog\common.p3d", [(getPosASL WallUnfinished select 0), (getPosASL WallUnfinished select 1), (getPosATL WallUnfinished select 2) + 15]];
_wallUnfinished setDir getDir WallUnfinished;
_wallUnfinished setObjectScale 0.5;
*/

// _hotel = createSimpleObject [getMissionPath "dialog\HotelResort3.p3d", [21205.383, 16873.289, 41]];
// _hotel setDir 55.312;
// _hotel setObjectScale 0.66;

// _palace = createSimpleObject [getMissionPath "dialog\GrandPalaceV4.p3d",[21138.912, 16842.797, 38]];
// _palace setDir 235.312;
// _palace setObjectScale 0.2;


_SevenEleven = createSimpleObject [getMissionPath "dialog\SevenElevenMesh.p3d", [19964.36, 11423.462, 62.33]];
_SevenEleven setDir 240.686;
_SevenEleven setObjectScale 2.3;


//Paros

private _basePath = getMissionPath "dialog\";

if (isNil "ParosPalm1_Array") then { ParosPalm1_Array = []; };
if (isNil "ParosBushA_Array") then { ParosBushA_Array = []; };
if (isNil "ParosBushB_Array") then { ParosBushB_Array = []; };

// PLANT CONFIGURATION
// Format: [Prefix, Model Path, Z Offset, Min Scale, Max Scale, Random Direction (true/false)]

_plantConfigs = [
    ["ParosPalmTree", "a3\vegetation_f_exp\Tree\t_Cocos_small_F.p3d", 6, 0.8, 1, true],
    ["ParosSkinnyTree", "a3\plants_f\tree\t_populusn3s_f.p3d", 6, 0.4, 0.4, true],
    ["ParosBigTree", "a3\plants_f\tree\t_fraxinusav2s_f.p3d", 9.2, 0.8, 0.8, false],
    ["ParosPineTree", "a3\plants_f\tree\t_pinuss2s_f.p3d", 7, 1, 1.2, true],
    ["ParosPineTree2", "a3\plants_f\tree\t_pinuss2s_b_f.p3d", 7.2, 1, 1.2, true],
    ["ParosBabyPine", "a3\plants_f\tree\t_pinuss1s_f.p3d", 3, 1, 1, true],
    ["ParosSmallTree", "a3\plants_f\tree\t_oleae2s_f.p3d", 5.2, 1, 1, false],


    ["ParosBushA", "a3\plants_f\bush\b_neriumo2d_f.p3d", 0.7, 0.7, 1, true],
    ["ParosBushB", "a3\plants_f\bush\b_ficusc1s_f.p3d", 0.4, 1, 1.2, true],
    ["PrisonPalmTree", "a3\vegetation_f_exp\Tree\t_Cocos_small_F.p3d", 6.5, 0.8, 1.1, true],
    ["PrisonSkinnyTree", "a3\plants_f\tree\t_populusn3s_f.p3d", 8.7, 0.5, 0.6, true],
    ["PrisonBigTree", "a3\plants_f\tree\t_fraxinusav2s_f.p3d", 9.2, 0.8, 0.8, false],
    ["PrisonPineTree", "a3\plants_f\tree\t_pinuss2s_f.p3d", 6.5, 1, 0.9, true],
    ["PrisonPineTree2", "a3\plants_f\tree\t_pinuss2s_b_f.p3d", 6.8, 0.9, 1, true],
    ["PrisonBabyPine", "a3\plants_f\tree\t_pinuss1s_f.p3d", 3, 1, 1, true],
    ["PrisonSmallTree", "a3\plants_f\tree\t_oleae2s_f.p3d", 5.2, 1, 1, false],

    ["PrisonBushA", "a3\plants_f\bush\b_ficusc1s_f.p3d", 0.7, 0.7, 1, true],
    ["PrisonBushB", "a3\plants_f\bush\b_neriumo2d_f.p3d", 0.4, 1, 1.2, true],
    ["GSPalmTree", "a3\vegetation_f_exp\Tree\t_Cocos_small_F.p3d", 6.5, 0.8, 1.1, true]

    // CASINO TABLE
    //["ParosCasinoTable", _basePath + "CasinoTable.p3d", 0.5, 1, 1, false]
];

// PLANT SPAWN

{
    _prefix = _x select 0;        // Variable prefix for referencing
    _model = _x select 1;         // Model path
    _offset = _x select 2;        // Z-offset
    _scaleMin = _x select 3;      // Minimum scale
    _scaleMax = _x select 4;      // Maximum scale
    _randomDir = _x select 5;     // Whether direction should be randomized

    _arrayName = format ["%1_Array", _prefix];
    if (isNil _arrayName) then {
        missionNamespace setVariable [_arrayName, []];
    };
    _arr = missionNamespace getVariable _arrayName;

    _counter = 1;
    while {true} do {
        _objName = format ["%1_%2", _prefix, _counter];
        _obj = missionNamespace getVariable [_objName, objNull];
        if (isNull _obj) exitWith {};
        _arr pushBack _obj;
        _counter = _counter + 1;
    };

    {
        _pos = getPosASL _x;
        _plant = createSimpleObject [_model, [_pos#0, _pos#1, _pos#2 + _offset]];
        if (_randomDir) then {
            _plant setDir (random 360);
        } else {
            _plant setDir getDir _x;
        };
        _plant setObjectScale (_scaleMin + random (_scaleMax - _scaleMin));
    } forEach _arr;

} forEach _plantConfigs;