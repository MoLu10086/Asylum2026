// File: fn_handleEvents.sqf
// Author: Jesse "tkcjesse" & WitZ
// Description: Handle random events across the server in one place.
if (ASY_Server isEqualTo 2) exitWith {};

// INTEGER - 1 = Common, 2 = Uncommon, 3 = Rare
// STRING - Event name
// STRING - Script
private _eventArray = [
	[1, "earthquake", "[] spawn TON_fnc_earthquakeSRV;"],
	[2, "shipwreck" ,"[] spawn TON_fnc_shipwreck;"],
	//[2, "disableVehicle", "[] spawn TON_fnc_disabledVehicle;"],
	[2, "planecrash", "[] spawn TON_fnc_planeCrash;"],
	[2, "vehicleairdrop", "[] spawn TON_fnc_vehicleAirdrop;"],
	[2, "drugcontainer", "[] spawn TON_fnc_drugContainers;"],
	[2, "ufocrash", "[] spawn TON_fnc_ufoCrashSRV;"]
];

private _prevEvents = [];

//uiSleep (selectRandom [1800, 2100, 2700]);  // Wait a bit.
uiSleep 1300;

private _playerCount = count allPlayers;
private _totalEvents = 15;

if (_playerCount <= 45) then {_totalEvents = 10;};

for "_i" from 1 to _totalEvents do {
	_playerCount = count allPlayers;

	private _decideRarity = call {
		if (_playerCount >= 20) exitWith { (round random [1, 2, 3])}; // TEMP: original = 70
		if (_playerCount >= 5) exitWith { (round random [1, 2, 2])}; // TEMP: original = 50
		if (_playerCount >= 1)  exitWith { (round random [1, 1, 1])}; // TEMP: original = 30
		if (true) exitWith {0};
	};

	private _selectedEvents = _eventArray select {_x param [0] <= _decideRarity && !( _x param [1] in _prevEvents)};

	if ((count _selectedEvents) > 0) then {
		private _selectEvent = selectRandom _selectedEvents;

		_selectEvent params ["_eventRarity", "_eventName", "_eventScript"];

		[] call compile _eventScript;

		if !(_eventName isEqualTo "disableVehicle") then {_prevEvents pushBack _eventName;};
	};

	if (_i isEqualTo _totalEvents) exitWith {};

	uiSleep 1800;
	//if (_i isEqualTo 2) then {
	//	uiSleep (selectRandom [1800, 2700]);
	//	} else {
	//	uiSleep (selectRandom [2700, 3600, 4200]);
};
