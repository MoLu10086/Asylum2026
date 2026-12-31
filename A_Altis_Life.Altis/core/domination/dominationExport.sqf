// 1. Export all zone locations near a flag || run in EDEN (fn_dynamicMapCfg.sqf)
private _zoneBuilder = [];
private _index = 0;
private _radius = 500;
{
    private _object = _x;
    private _className = (_x get3DENAttribute "itemClass") param [0, ""];

    if (_className isEqualTo "Flag_Burstkoke_inverted_F") then {
        _index = _index + 1;
        _zoneBuilder pushBack [(getPosATL _object), _radius, format ["zone%1", _index]];
    };
} forEach (all3DENEntities param [0, []]);
_zoneBuilder



// 2. Export markers || run IN-GAME --> fn_mapDataXXX.sqf
private _markerBuilder = [];
{
    _markerBuilder pushBack [_x, markerText _x, getMarkerType _x, getMarkerPos _x, markerSize _x, markerDir _x, markerShape _x, markerBrush _x, markerColor _x, markerAlpha _x];
} forEach allMapMarkers;
_markerBuilder



// 3. Export flag positions || run in EDEN && DELETES FALGS
private _flagPosBuilder = [];
private _objectsToDelete = [];
{
    private _object = _x;
    private _className = (_x get3DENAttribute "itemClass") param [0, ""];

    if (_className isEqualTo "Flag_Burstkoke_inverted_F") then {
        _flagPosBuilder pushBack (getPosATL _x);
        _objectsToDelete pushBack _object;
    };
} forEach (all3DENEntities param [0, []]);
delete3DENEntities _objectsToDelete;
_flagPosBuilder



// 4. For exporting objects to use || see fn_dominationMission.sqf for bunker usage
private _centerObj = carrier;
[p1, p2, p3, p4, p5, p6, p7, p8, p9] apply {[typeOf _x, _centerObj worldToModel (ASLToAGL getPosASL _x), 360 - (getDir _centerObj - getDir _x), [vectorDir _x, vectorUp _x]]};



// 5. Export objects  || run in 3DEN Debug (dosen't delete any objects)
all3DENEntities params ["_objects", "_groups", "_triggers", "_systems", "_waypoints", "_markers", "_layers", "_comments"];
private _lineBreak=toString[13,10];private _indent="";private _objectsToDelete=[];private _mapConfig=[];{private _object=_x;private _initField=(_object get3DENAttribute "Init")select 0;private _isPlayable=(_object get3DENAttribute "ControlMP")select 0;if("missionObject" in _initField)then{}else{if !(_object isKindOf "CAManBase" && _isPlayable)then{private _className=(_x get3DENAttribute "itemClass")select 0;private _position=getPosATL _object;private _vectorDirAndUp=[vectorDir _object,vectorUp _object];private _isServerObject="serverObject" in _initField;if("this" in _initField)then{private _initFixed="";while{true}do{private _index=_initField find "this";private _initArray=toArray _initField;private _tmp=toArray _initField;_tmp deleteRange[_index,(count _tmp)+3];_initFixed=_initFixed+format["%1_this",toString _tmp];_initArray deleteRange[0,_index+4];_initField=toString _initArray;if !("this" in _initField)exitWith{_initFixed=_initFixed+format["%1",_initField];_initField=_initFixed;};};};_mapConfig pushBack[_classname,_position,_vectorDirAndUp,_initField,_isServerObject];_objectsToDelete pushBack _object;};};}forEach _objects;private _formattedMapConfig="allLocalMapEntities=["+_lineBreak;{private _objectArray=_x;private _isLastIndex=_forEachIndex isEqualTo(count _mapConfig-1);private _comma=if !(_isLastIndex)then{","}else{""};_formattedMapConfig=_formattedMapConfig+_indent+str _objectArray+_comma+_lineBreak;}forEach _mapConfig;_formattedMapConfig=_formattedMapConfig+"];";copyToClipboard _formattedMapConfig;

delete3DENEntities _objectsToDelete;


