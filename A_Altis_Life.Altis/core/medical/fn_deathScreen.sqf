// File: fn_deathScreen.sqf
// Author: Tonic
// Modified by: Paratus
// Description: Handles stuff being displayed on the death screen while it is currently active.

disableSerialization;

private _medicsOnline = (findDisplay 7300) displayCtrl 7304;
private _medicsNear = (findDisplay 7300) displayCtrl 7305;

private _nearby = 999999;
private _distance = 999999;

// Client side feedback for medic nearby
waitUntil {
	// check all players if medic exists then closest medic
	_nearby = 99999;
	{
		if ((side _x isEqualTo independent || (("cop_medic" find str _x ) != -1)) && alive _x && !(_x isEqualTo player)) then {
			_distance = (getPosATL life_corpse) distance _x;
			if (_distance < _nearby) then {_nearby = _distance;};
		};
	} forEach allPlayers;

	// Get amount of medics online
	_medicsOnline ctrlSetText format ["Medics Online: %1", ({side _x isEqualTo independent} count allPlayers) + ({("cop_medic" find str _x) != -1} count allPlayers)];

	// Show medic distance to corpse
	if (_nearby isEqualTo 99999) then {
		_medicsNear ctrlSetText format ["Nearest Medic: None", _nearby];
	} else {
		_medicsNear ctrlSetText format ["Nearest Medic: %1m",[(round _nearby)] call life_fnc_numberText];
	};

	uiSleep 1;
	(isNull (findDisplay 7300))
};
