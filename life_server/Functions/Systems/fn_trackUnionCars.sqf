//fn_trackUnionCars
//Handles the addition and subtraction of stolen union cars from the APD tracking array

params [
    ["_add", true, [true]],
    ["_vehicle", objNull, [objNull, []]]
];

SRV_unionTracking deleteAt (SRV_unionTracking find objNull);
if (_vehicle isEqualType objNull && {isNull _vehicle}) exitWith {};
if (_vehicle isEqualType [] && {_vehicle isEqualTo []}) exitWith {};

if (_add) then {

    // Delete duplicates
    private _findPlayerIDX = SRV_unionTracking findIf {_x isEqualTo _vehicle};
    if !(_findPlayerIDX isEqualTo -1) then {
      SRV_unionTracking deleteAt _findPlayerIDX;
    };

    if (_vehicle isEqualType objNull) then {
        SRV_unionTracking pushBack _vehicle;
		publicVariable "SRV_unionTracking";
    } else {
        SRV_unionTracking append _vehicle;
		publicVariable "SRV_unionTracking";
    };
} else {
    if (_vehicle isEqualType objNull) then {
        SRV_unionTracking deleteAt (SRV_unionTracking find _vehicle);
		publicVariable "SRV_unionTracking";
    } else {
        {
            SRV_unionTracking deleteAt (SRV_unionTracking find _x);
        } forEach _vehicle;
		publicVariable "SRV_unionTracking";
    };
};
