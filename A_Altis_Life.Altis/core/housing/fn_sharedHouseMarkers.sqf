// File: fn_sharedHouseMarkers.sqf
// Author: WitZ
// Description: Add markers on map for shared houses.

params [
	["_mode", -1, [0]],
	["_dataArray", [], [[]]]
];

switch (_mode) do {
	case 1: {
		_dataArray params [
			["_pid", "", [""]],
			["_housePosArray", [], [[]]]
		];

		if (_pid isNotEqualTo (getPlayerUID player)) exitWith {};

		{ deleteMarkerLocal _x; } forEach life_sharedHouseMarkerArray;

		life_sharedHouseMarkerArray = [];

		{
			private _position = _x;
			private _house = [_position] call life_fnc_getHouseAtPosition;

			if !(isNull _house) then {
				private _houseName = getText (configFile >> "CfgVehicles" >> typeOf _house >> "displayName");
				private _marker = createMarkerLocal [format ["shouse_%1", _x select 2], _position];

				_marker setMarkerTextLocal _houseName;
				_marker setMarkerColorLocal "ColorOrange";
				_marker setMarkerTypeLocal "mil_end";

				life_sharedHouseMarkerArray pushBack _marker;
			};
		} forEach _housePosArray;
	};

	default {};
};