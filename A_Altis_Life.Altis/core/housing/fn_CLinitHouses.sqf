// Author: Tonic
// Description: Initializes the players houses, mainly throwing down markers.

if (life_houses isEqualTo []) exitWith {};

{
	private _position = parseSimpleArray (_x select 0);
	private _house = [_position] call life_fnc_getHouseAtPosition;

	if !(isNull _house) then {
		private _houseName = getText (configFile >> "CfgVehicles" >> typeOf _house >> "displayName");
		private _marker = createMarkerLocal [format ["phouse_%1", _x select 2], _position];
		_marker setMarkerTextLocal _houseName;
		_marker setMarkerColorLocal "ColorBlue";
		_marker setMarkerTypeLocal "mil_end";
	};
} forEach life_houses;
