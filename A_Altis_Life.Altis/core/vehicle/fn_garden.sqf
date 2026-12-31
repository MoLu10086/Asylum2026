// File: fn_garden.sqf
// Author: Fitz
// Description: Augmented gathering of bushes with continuous processing

params [
    ["_vehicle", objNull, [objNull]]
];

if !(isEngineOn _vehicle) exitWith {["The vehicle must be turned on.", "basic"] spawn life_fnc_handleMessage;};
if ((fuel _vehicle) isEqualTo 0) exitWith {["The vehicle is out of fuel.", "basic"] spawn life_fnc_handleMessage;};
if !((vehicle player) isEqualTo _vehicle) exitWith {["You must be in the vehicle to operate the gathering device.", "basic"] spawn life_fnc_handleMessage;};
if (life_combineGathering) exitWith {["You can only operate one gathering device at a time.", "basic"] spawn life_fnc_handleMessage;};
if (((_vehicle distance (getMarkerPos "city")) < 1000) ||
    ((_vehicle distance (getMarkerPos "civ_spawn_3")) < 500) ||
    ((_vehicle distance (getMarkerPos "civ_spawn_4")) < 500) ||
    ((_vehicle distance (getMarkerPos "civ_spawn_2")) < 500) ||
    ((_vehicle distance (getMarkerPos "donor_town")) < 500)) exitWith {
    ["You cannot cut down a bush within city limits.", "basic"] spawn life_fnc_handleMessage;
};
if (isNull objectParent player) exitWith {["You cannot gather from outside your vehicle.", "basic"] spawn life_fnc_handleMessage;};

life_combineGathering = true;
_vehicle setVariable ["ga_mining", player, true];
private _dbInfo = _vehicle getVariable ["ga_dbInfo", []];
private _maxWeight = _vehicle getVariable ["ga_vcap", 900];
private _totalGathered = 0;
private _bushesNearby = [];
_vehicle setCruiseControl [10,true];
while {life_combineGathering} do {
    if (isNull objectParent player) exitWith {["You cannot gather from outside your vehicle.", "basic"] spawn life_fnc_handleMessage;};
    if !(isEngineOn _vehicle) exitWith {["The vehicle must be turned on.", "basic"] spawn life_fnc_handleMessage;};
    if (speed _vehicle <=1) exitWith {["The vehicle must be moving.", "basic"] spawn life_fnc_handleMessage;};

    if ((player distance (getMarkerPos "cotton_1") < 300) || (player distance (getMarkerPos "cotton_3") < 300) || (player distance (getMarkerPos "cotton_4") < 300) ||  (player distance (getMarkerPos "tobacco_1") < 300) || (player distance (getMarkerPos "tobacco_2") < 300) || (player distance (getMarkerPos "tobacco_3") < 300)) then {
     _bushesNearby = nearestObjects [getPos _vehicle, ["UserTexture_1x2_F"], 50];} else {
    // Detect bushes around the vehicle within a 50-meter radius
     _bushesNearby = nearestTerrainObjects [getPos _vehicle, [], 50] select {
        private _bushType = ((getModelInfo _x) select 0);
        (alive _x) && (_bushType in [
            "b_neriumo2d_f.p3d",
            "b_neriumo_f.p3d",
            "b_arundod2s_f.p3d",
            "b_ficusc1s_f.p3d"
        ])
    };
};

    // Exit loop if no bushes are detected within 50 meters
    if (count _bushesNearby == 0) exitWith {
        titleText ["No bushes detected nearby. Stopping gathering.", "PLAIN DOWN"];
        life_combineGathering = false;
    };

    // Find bushes under the vehicle within a 15-meter radius
    private _bushesUnderTruck = _bushesNearby select {
        _x distance2D (getPos _vehicle) <= 5
    };

    // If no bushes are under the vehicle, wait and continue
    if (count _bushesUnderTruck == 0) then {
        uiSleep 0.5;
        continue;
    };
    private _bush = "";
    // Select the first bush under the truck
     _bush = _bushesUnderTruck select 0;
    private _pile = "berry";
        if !((player distance (getMarkerPos "cotton_1") < 300) || (player distance (getMarkerPos "cotton_3") < 300) || (player distance (getMarkerPos "cotton_4") < 300) ||  (player distance (getMarkerPos "tobacco_1") < 300) || (player distance (getMarkerPos "tobacco_2") < 300) || (player distance (getMarkerPos "tobacco_3") < 300)) then {
        private _bushType = ((getModelInfo _bush) select 0);
        _pile = switch (_bushType) do {
        case "b_neriumo2d_f.p3d": {"barley"};
        case "b_neriumo_f.p3d": {"berry"};
        case "b_arundod2s_f.p3d": {"rye"};
        case "b_ficusc1s_f.p3d": {"corn"};
        default {"unknown"};
    };
     // Remove the bush
    _bush setDamage 1;
    _bushesNearby deleteAt (_bushesNearby find _bush);

} else {
        _pile = switch (true) do {
        case (_vehicle distance (getMarkerPos "cotton_1") < 150) :{"cottonR"};
        case (_vehicle distance (getMarkerPos "cotton_3") < 150) :{"cottonR"};
        case (_vehicle distance (getMarkerPos "cotton_4") < 150) :{"cottonR"};

        case (_vehicle distance (getMarkerPos "tobacco_1") < 150) : {"tobacco"};
        case (_vehicle distance (getMarkerPos "tobacco_2") < 150) : {"tobacco"};
        case (_vehicle distance (getMarkerPos "tobacco_3") < 150) : {"tobacco"};

    };


private _nearestObject = _bushesNearby select 0;
private _objectsToDelete = _bushesNearby select {((_nearestObject) distance _x) < 0.1};

{
	deleteVehicle _x;
	life_spawnedGatherObjects = life_spawnedGatherObjects - [_x];
} forEach _objectsToDelete;
};

    // Add the item to the vehicle's inventory - weighted chance of a bonus yield per bush
    private _pileSize = selectRandomWeighted [1, 70, 2, 20, 3, 10];

    // Get current inventory
    private _vehInv = _vehicle getVariable ["ga_vinv", [[], 0]];
    private _items = _vehInv select 0;
    private _weight = _vehInv select 1;

    // Calculate new weight
    private _itemWeight = (["getItemWeight", _pile] call life_fnc_virtItemCfg) * _pileSize;
    private _newWeight = _weight + _itemWeight;

    // Check if vehicle has enough capacity
    if (_newWeight > _maxWeight) exitWith {
        titleText ["The vehicle is full.", "PLAIN DOWN"];
        life_combineGathering = false;
        _vehicle engineOn false;
    };

    if (((_pile in ["cottonR"]) && !({_vehicle distance getMarkerPos format ["cotton_%1", _x] < 170} count [1, 3, 4] > 0) || ((_pile in ["tobacco"]) && !({_vehicle distance getMarkerPos format ["tobacco_%1", _x] < 170} count [1, 3, 2] > 0)))) exitWith {};
    if (isNull objectParent player) exitWith {["You cannot gather from outside your vehicle.", "basic"] spawn life_fnc_handleMessage;};

    // Add item to inventory
    private _index = _items findIf {(_x select 0) isEqualTo _pile};
    if (_index == -1) then {
        _items pushBack [_pile, _pileSize];
    } else {
        (_items select _index) set [1, ((_items select _index) select 1) + _pileSize];
    };

    // Update vehicle inventory
    _vehicle setVariable ["ga_vinv", [_items, _newWeight], true];

    // Update total gathered
    _totalGathered = _totalGathered + _pileSize;

    // Notify the player
    titleText [format ["Gathered %1 from a %1 bush.", (["getName", _pile] call life_fnc_virtItemCfg)], "PLAIN DOWN"];

    // Delay before gathering the next bush
    uiSleep 1.0;
};

titleText ["Finished gathering bushes.", "PLAIN DOWN"];

life_combineGathering = false;

if ((_totalGathered > 0) && (_dbInfo isNotEqualTo [])) then {
    _dbInfo params ["_ownerPID", "_plate"];
    _keychainUIDs = _vehicle getVariable ["ga_vehOwners", []];

    [["-GATHERDEVICE-", player, profileName, format [
        "Gathered a total of %1 items with a garden device at position %2. Plate: %3. OwnerUID: %4. Keychain: %5",
        _totalGathered,
        getPosATL player,
        _plate,
        _ownerPID,
        _keychainUIDs
    ]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
};

if !(player isEqualTo (_vehicle getVariable ["ga_mining", objNull])) exitWith {};
_vehicle setVariable ["ga_mining", objNull, true];
