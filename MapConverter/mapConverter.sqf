// Version: 1.1
all3DENEntities params ["_objects", "_groups", "_triggers", "_systems", "_waypoints", "_markers", "_layers", "_comments"];

private _lineBreak = toString [13, 10];
private _indent = "    ";
private _objectsToDelete = [];
private _mapConfig = [];

{
    private _object = _x;
    private _initField = (_object get3DENAttribute "Init") select 0;
    private _isPlayable = (_object get3DENAttribute "ControlMP") select 0;

    if ("missionObject" in _initField) then {
        // Delete temp objects used for object alignment
        if ("plsDeleteThis" in _initField) then {
            _objectsToDelete pushBack _object;
        }
    } else {
        if !(_object isKindOf "CAManBase" && _isPlayable) then {
            private _className = (_x get3DENAttribute "itemClass") select 0;
            private _position = getPosATL _object;
			private _vectorDirAndUp = [vectorDir _object, vectorUp _object];
            private _isServerObject = "serverObject" in _initField;

            if ("this" in _initField) then {
				private _initFixed = "";

				while {true} do {
					private _index = _initField find "this";

					private _initArray = toArray _initField;
					private _tmp = toArray _initField;

					_tmp deleteRange [_index, (count _tmp) + 3];
					_initFixed = _initFixed + format ["%1_this", toString _tmp];

					_initArray deleteRange [0, _index + 4];
					_initField = toString _initArray;

					if !("this" in _initField) exitWith {
						_initFixed = _initFixed + format ["%1", _initField];
						_initField = _initFixed;
					};
				};
			};

            _mapConfig pushBack [_classname, _position, _vectorDirAndUp, _initField, _isServerObject];
            _objectsToDelete pushBack _object;
        };
    };
} forEach _objects;

private _formattedMapConfig = "allLocalMapEntities = [" + _lineBreak;

{
    private _objectArray = _x;
    private _isLastIndex = _forEachIndex isEqualTo (count _mapConfig - 1);
    private _comma = if !(_isLastIndex) then {","} else {""};

    _formattedMapConfig = _formattedMapConfig + _indent + str _objectArray + _comma + _lineBreak;
} forEach _mapConfig;

_formattedMapConfig = _formattedMapConfig + "];";

copyToClipboard _formattedMapConfig;

delete3DENEntities _objectsToDelete;