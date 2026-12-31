// File: fn_setGangHouseForMembers.sqf

params [
    ["_house", objNull, [objNull]],
    ["_gangID", -1, [0]]
];

if (isNull _house || !(_gangID isEqualTo (life_gang_data param [0, -5]))) exitWith {};

life_gangBuilding = [_house, getPosATL _house];
life_gang_data set [3, getPosATL _house];

deleteMarkerLocal life_gangBldgMark;

private _marker = createMarkerLocal [format ["phouse_%1%2", _gangID, _house getVariable ["ga_homeOwner", ""]], getPosATL _house];
_marker setMarkerTextLocal "Gang Building";
_marker setMarkerColorLocal "ColorGreen";
_marker setMarkerTypeLocal "mil_end";
life_gangBldgMark = _marker;

["Your gang leader has set a gang house.", "basic"] spawn life_fnc_handleMessage;
