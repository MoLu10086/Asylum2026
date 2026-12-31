// File: fn_shipwreck.sqf

private _centerPositions = [
    [6499.61,9442.43,0],
    [7747.03,8412.22,0],
    [15224,12914.6,0],
    [14735.4,14135.1,0],
    [16150.4,14420.6,0],
    [21084.2,3907.55,0],
    [23144.6,4329.56,0],
    [23231.5,5682.48,0],
    [2572.61,10752,0],
    [1430.7,11906.3,0],
    [1902.36,12862,0],
    [2082.33,13507.5,0],
    [2367.81,14692.8,0]
];

private _relativeWreckPositions = [
    [
        // Front wreck
        [-2.82324,-9.02539,-4.89641],
        [-6.3418,1.44141,-4.89641],
        [0.643555,-19.8086,-4.89641],
        [10.0039,-14.8066,-4.89641]
    ], [
        // Back
        [9.00586,-16.5215,52.6924],
        [-1.19043,-13.7822,55.3597],
        [3.09473,4.52051,57.4615]
    ]
];

private _lootTable = [
    // Per briefcase: item, max amount, spawn chance in percentage
    ["diamond",    21, 100],
    ["diamondc",   25, 100],
    ["diamondf",   20, 100],
    ["doubloon",   16, 100],
    ["goldbar",     1,   5],
    ["pearl",      15, 100],
    ["ruby",       12, 100],
    ["treasuremap", 1,   5]
];

private _spawnDelay = round (random [900,1200,1500]);
if (count allPlayers <= 25) exitWith {};

format ["-RANDOMEVENT- -LOGGED(%1)- Ship Wreck Event started", ASY_Server] call A3Log;

for "_i" from 1 to 2 do {
    uiSleep _spawnDelay;

    ["You receive information that a shipwreck is located at the bottom of the ocean. The general area has been marked on your map. Bring your diving gear to find the valuables that were aboard.", "basic"] remoteExec ["life_fnc_handleMessage", civilian];

    private _selectedPosition = selectRandom _centerPositions;
    _centerPositions deleteAt (_centerPositions find _selectedPosition);

    private _frontPosition = [_selectedPosition, 1, 300, 1, 2, 0, 0] call BIS_fnc_findSafePos;
    private _backPosition = [_frontPosition, 30, 45, 1, 2, 0, 0] call BIS_fnc_findSafePos;
    private _wreckFront = createVehicle ["Land_Wreck_Traw_F", [_frontPosition select 0, _frontPosition select 1, 0], [], 0, "NONE"];
    private _wreckBack = createVehicle ["Land_Wreck_Traw2_F", [_backPosition select 0, _backPosition select 1, 0], [], 0, "NONE"];

    private _markerCenter = _wreckFront getPos [[1, 100] call BIS_fnc_randomInt, [0, 359] call BIS_fnc_randomInt];
    private _marker = createMarkerLocal [format ["shipwreck_%1", round random 9999], _markerCenter];
    _marker setMarkerShapeLocal "ELLIPSE";
    _marker setMarkerSizeLocal [150, 150];
    _marker setMarkerTypeLocal "mil_dot";
    _marker setMarkerBrushLocal "DiagGrid";
    _marker setMarkerColorLocal "ColorYellow";
    _marker setMarkerText "Shipwreck Area";

    private _markerIcon = createMarkerLocal [format ["%1_2", _marker], _markerCenter];
    _markerIcon setMarkerShapeLocal "ICON";
    _markerIcon setMarkerTypeLocal "c_ship";
    _markerIcon setMarkerSizeLocal [1.3, 1.3];
    _markerIcon setMarkerColorLocal "ColorBlack";
    _markerIcon setMarkerText "Shipwreck Area";

    {
        private _wreckpart = if (_forEachIndex isEqualTo 0) then {_wreckFront} else {_wreckBack};
        private _positions = _x;

        {
            private _items = [];
            private _briefcasePos = ASLToATL (AGLToASL (_wreckpart modelToWorld _x));
            _briefcasePos set [2, 0];

            {
                _x params ["_item", "_maxAmount", "_chance"];

                if (random 100 < _chance) then {
                    _items pushBack [_item, ceil (random [0, _maxAmount / 2, _maxAmount])];
                };
            } forEach _lootTable;

            private _object = createSimpleObject ["Land_Suitcase_F", ATLToASL _briefcasePos];
            _object setVariable ["ga_droppedItems", _items, true];
            [_object, 14400] spawn TON_fnc_setCleanTime;
        } forEach _positions;
    } forEach _relativeWreckPositions;
};
format ["-RANDOMEVENT- -LOGGED(%1)- Ship Wreck Event Completed", ASY_Server] call A3Log;