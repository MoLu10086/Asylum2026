// File: fn_initGang

if !(playerSide isEqualTo civilian) exitWith {};
if (life_gang_data isEqualTo []) exitWith {};

// Loop through to make sure there is not a group already created with the gang.
private _group = allGroups param [allGroups findIf {_x getVariable ["gang_id", -1] isEqualTo (life_gang_data select 0)}, grpNull];

if !(isNull _group) then {
	[player] join _group;
	if ((life_gang_data select 2) isEqualTo 1) then {
		_group selectLeader player;
		[[player, _group], "life_fnc_setGangGrpLdr", units _group] spawn life_fnc_MP;
	};
} else {
	[player] join grpNull;
	uiSleep 0.35;
	_group = group player;
	_group setVariable ["gang_id", life_gang_data select 0, true];
	_group setVariable ["gang_name", life_gang_data select 1, true];

	[[life_gang_data select 0, "", _group], "TON_fnc_setGangTagSRV", 2] spawn life_fnc_MP;
};

life_action_in_use = false;

if !((life_gang_data param [3, [0,0,0]]) isEqualTo [0,0,0]) then {
	[] spawn{
		private _building = [life_gang_data select 3] call life_fnc_getHouseAtPosition;

		if !(isNull _building) then {
			waitUntil {uiSleep 1; !(isNil {_building getVariable "ga_house_gang"})};

			private _gangID = _building getVariable ["ga_house_gang", -1];
			private _gangOwner = _building getVariable ["ga_homeOwner", ""];
			private _houseTypes = ["getHouses"] call life_fnc_houseConfig;

			if (_gangID isEqualTo -1 || _gangOwner isEqualTo "") exitWith {};
			if !((typeOf _building) in _houseTypes) exitWith {};

			life_gangBuilding = [_building, getPosATL _building];

			// Check if this is my house? Don't make 2 map markers...
			if (_gangOwner isEqualTo (getPlayerUID player)) exitWith {};
			private _marker = createMarkerLocal [format ["phouse_%1%2", _gangID, _gangOwner], getPosATL _building];
			_marker setMarkerTextLocal "Gang Building";
			_marker setMarkerColorLocal "ColorGreen";
			_marker setMarkerTypeLocal "mil_end";
			life_gangBldgMark = _marker;
		};
	};
};

private _units = (units group player) apply {getPlayerUID _x};
[["-GANGGRP-", player, profileName, format ["joined the gang group: %1 (%3). Members: %2", life_gang_data select 1, _units, life_gang_data select 0]], "TON_fnc_logIt", 2] call life_fnc_MP;
