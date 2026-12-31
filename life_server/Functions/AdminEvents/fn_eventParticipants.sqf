// File: fn_eventParticipants.sqf

params [
    ["_add", true, [true]],
    ["_player", objNull, [objNull, []]]
];

SRV_eventParticipants deleteAt (SRV_eventParticipants find objNull);
if (_player isEqualType objNull && {isNull _player}) exitWith {};
if (_player isEqualType [] && {_player isEqualTo []}) exitWith {};

if (_add) then {

    // Delete duplicates
    private _findPlayerIDX = SRV_eventParticipants findIf {_x isEqualTo _player};
    if !(_findPlayerIDX isEqualTo -1) then {
      SRV_eventParticipants deleteAt _findPlayerIDX;
    };

    if (_player isEqualType objNull) then {
        SRV_eventParticipants pushBack _player;
    } else {
        SRV_eventParticipants append _player;
    };
} else {
    if (_player isEqualType objNull) then {
        SRV_eventParticipants deleteAt (SRV_eventParticipants find _player);
    } else {
        {
            SRV_eventParticipants deleteAt (SRV_eventParticipants find _x);
        } forEach _player;
    };
};
