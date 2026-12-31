/// File: fn_updateMarkers.sqf
/// Author: Gnashes
/// Description: Changes settings of selected markers from the settings menu.

params[
	["_color",[],[[]]],
	["_value",1,[0]],
	["_isPlayerHouse", false]
];

{
	private _marker = _x;
	if ((getMarkerColor _x) in _color) then {
		if (["adminspawn_", "event_marker", "admin_tracker_"] findIf {(_marker find _x) isEqualTo 0} isEqualTo -1) then { //exclude admin event markers, they set their own visibility
			if (_x find "_USER_DEFINED" == -1) then { //exclude user markers
				if ((_x find "phouse_" == -1 && !_isPlayerHouse) || (_isPlayerHouse && "phouse_" in _x)) then { //exclude house markers when its not meant to be changed (Fuck you DMV)
					if (_x find "bounty_" == -1) then { //exclude bounty hunter markers
						_x setMarkerAlphaLocal _value;
					};
				};
			};
		};
	};
} forEach allMapMarkers;
