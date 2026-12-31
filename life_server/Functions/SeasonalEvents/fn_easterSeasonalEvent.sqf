// Author: ObiWoki
// File: fn_easterEvent.sqf
// Description: Its an event my guy

params [
	["_mode", "",[""]],
	["_easterBunnyObject", objNull, [objNull]],
	["_playerObj", objNull, [objNull]]
];

switch (_mode) do {
	case "start": {
		uiSleep (selectRandom [1800, 2900, 3600, 4000]);

		if (life_seasonalEvent select 0) exitWith {};
		waitUntil {uiSleep 30; (count allPlayers >= 75)};

		// [inProgress, started, eventname]
		life_seasonalEvent = [true, false, "easterevent"];
		publicVariable "life_seasonalEvent";

		// Ask players to join
		["<t color='#ff33cc' size='1.5' align='center'>EASTER EVENT</t><br/><br/>The easter event will start soon! <br/><br/>This year bunnies will be distributed alongside Athira! Hunt them down with your fellow civilian friends (or alone). Gather around Athira the hunting will begin in 5 minutes", "event"] remoteExec ["life_fnc_handleMessage", civilian];
		uiSleep 120;

		// Ask players to join
		["<t color='#ff33cc' size='1.5' align='center'>EASTER EVENT</t><br/><br/>The easter event will start soon! <br/><br/>This year bunnies will be distributed alongside Athira! Hunt them down with your fellow civilian friends (or alone). Gather around Athira the hunting will begin in 3 minutes", "event"] remoteExec ["life_fnc_handleMessage", civilian];
		uiSleep 60;

		// Ask players to join
		["<t color='#ff33cc' size='1.5' align='center'>EASTER EVENT</t><br/><br/>The easter event will start soon! <br/><br/>This year bunnies will be distributed alongside Athira! Hunt them down with your fellow civilian friends (or alone). Gather around Athira the hunting will begin in 2 minutes", "event"] remoteExec ["life_fnc_handleMessage", civilian];
		uiSleep 60;

		// Ask players to join
		["<t color='#ff33cc' size='1.5' align='center'>EASTER EVENT</t><br/><br/>The easter event will start soon! <br/><br/>This year bunnies will be distributed alongside Athira! Hunt them down with your fellow civilian friends (or alone). Gather around Athira the hunting will begin in 1 minutes", "event"] remoteExec ["life_fnc_handleMessage", civilian];
		uiSleep 50;

		// [inProgress, started, eventname]
		life_seasonalEvent = [true, true, "easterevent"];
		publicVariable "life_seasonalEvent";

		uiSleep 10;
		["<t color='#ff33cc' size='1.5' align='center'>EASTER EVENT</t><br/><br/>The easter event has started! <br/><br/>The 75 bunnies have now been distributed over Athira go ahead and pick them up for rewards!<br/><br/>Make sure you have enough inventory space for the rewards!", "event"] remoteExec ["life_fnc_handleMessage", civilian];

		// SCALAR Type (1,2,3) 1 = virtual item, 2 = money 3 = W.i.p. (DO NOT USE 3 YET)
		private _lootArray = [
			[1, "goldbar",      1],
			[1, "arsonistkit",  1],
			[1, "arsonistkit",  1],
			[1, "treasure",     1],
			[1, "treasuremap",  1],
			[1, "ignitionbomb", 1],
			[1, "goldnugget",   1],
			[1, "element115",   1],
			[1, "diamond",   round random  [10, 15, 20]],
			[1, "diamond",   round random  [10, 15, 20]],
			[1, "diamondc",   round random [10, 15, 20]],
			[1, "diamondc",   round random [10, 15, 20]],
			[1, "silverpiece",round random [10, 15, 20]],
			[1, "silverpiece",round random [10, 15, 20]],
			[1, "doubloon",   round random [10, 15, 20]],
			[1, "doubloon",   round random [10, 15, 20]],
			[1, "diamondf",   round random [10, 15, 20]],
			[1, "diamondf",   round random [10, 15, 20]],
			[1, "marijuana",  round random [7,  13, 15]],
			[1, "marijuana",  round random [7,  13, 15]],
			[1, "cocainep",   round random [3, 7, 15]],
			[1, "cocainep",   round random [3, 7, 15]],
			[1, "uraniump",   round random [3, 7, 15]],
			[1, "uraniump",   round random [3, 7, 15]],
			[1, "heroinp",    round random [3, 7, 15]],
			[1, "heroinp",    round random [3, 7, 15]],
			[1, "rubber",     round random [3, 7, 15]],
			[1, "rubber",     round random [3, 7, 15]],
			[1, "pcp",        round random [3, 7, 15]],
			[1, "pcp",        round random [3, 7, 15]],
		    [1, "diamondf",   round random [3, 5, 7]],
		    [1, "diamondf",   round random [3, 5, 7]],
			// [1, "cokebrick",  round random [3, 5, 7]],
			// [1, "cokebrick",  round random [3, 5, 7]],
			[1, "moonshinep", round random [3, 5, 7]],
			[1, "moonshinep", round random [3, 5, 7]],
			// [1, "bluemeth",   round random [3, 5, 7]],
			// [1, "bluemeth",   round random [3, 5, 7]],
			[1, "crankp",     round random [3, 5, 7]],
			[1, "crankp",     round random [3, 5, 7]],
			[2, "money", 1000],
			[2, "money", 1000],
			[2, "money", 1000],
			[2, "money", 1000],
			[2, "money", 1000],
			[2, "money", 1000],
			[2, "money", 1000],
			[2, "money", 1000],
			[2, "money", 1000],
			[2, "money", 1000],
			[2, "money", 2500],
			[2, "money", 2500],
			[2, "money", 2500],
			[2, "money", 2500],
			[2, "money", 2500],
			[2, "money", 2500],
			[2, "money", 2500],
			[2, "money", 2500],
			[2, "money", 2500],
			[2, "money", 2500],
			[2, "money", 7500],
			[2, "money", 7500],
			[2, "money", 7500],
			[2, "money", 7500],
			[2, "money", 7500],
			[2, "money", 10000],
			[2, "money", 10000],
			[2, "money", 15000],
			[2, "money", 15000],
			[2, "money", 20000],
			[2, "money", 25000]
		];

		_lootArray = _lootArray call BIS_fnc_arrayShuffle;

		profileNamespace setVariable ["SRV_easterEventLoot", _lootArray];

		// Configurations
		private _centerPosition = [14013.1,18725.2,0.00158119];
		private _circleSize = 150;

		private _easterEventMarker = createMarkerLocal ["SRV_MARKER_EASTER_EVENT", _centerPosition];
		_easterEventMarker setMarkerSizeLocal [_circleSize, _circleSize];
		_easterEventMarker setMarkerBrushLocal "SolidBorder";
		_easterEventMarker setMarkerColorLocal "ColorOrange";
		_easterEventMarker setMarkerShape "ELLIPSE";

		private _easterEventDot = createMarkerLocal ["SRV_MARKER_EASTER_EVENT_2", _centerPosition];
		_easterEventDot setMarkerShapeLocal "ICON";
		_easterEventDot setMarkerTypeLocal "mil_dot";
		_easterEventDot setMarkerColorLocal "ColorOrange";
		_easterEventDot setMarkerText "Easter Event";

		private _bunnies = [];

		// spawn a bunny for each loot item
		{
			private _pos = _easterEventMarker call BIS_fnc_randomPosTrigger;
			_pos = [_pos, 1, 5, 0.1, 0, 20] call BIS_fnc_findSafePos;

			while {((_pos distance2D _centerPosition) > _circleSize)} do {
				_pos = _easterEventMarker call BIS_fnc_randomPosTrigger;
				_pos = [_pos, 1, 5, 0.5, 0, 20] call BIS_fnc_findSafePos;
			};

			// systemChat format["%1", _pos];

			private _rabbit = createAgent ["Rabbit_F", _pos, [], 0, "NONE"];
			_rabbit allowDamage false;
			_rabbit enableSimulation false;
			_rabbit setVariable ["easterRabbitActive", true, true];
			_rabbit setVariable ["BIS_fnc_animalBehaviour_disable", true];
			_rabbit playMove "Rabbit_Stop";

			_bunnies pushBack _rabbit;
		} forEach _lootArray;

		// just a safety check
		[_bunnies] spawn {
			params ["_bunnies"];
			while {life_seasonalEvent select 0} do {
				private _eventActive = false;

				{
					if !(_x isEqualTo objNull) then {
						_eventActive = true;
						if (_x getVariable ["easterRabbitActive", false] == false) then {
							deleteVehicle _x;
						};
					};
				} forEach _bunnies;

				if !(_eventActive) exitWith {
					life_seasonalEvent = [false, false, "easterevent"];
					publicVariable "life_seasonalEvent";
				};
				uiSleep 3;
			};
		};

		// wait half an hour
		private _initialTime = serverTime;
		waitUntil {uiSleep 10; (_initialTime < serverTime - 1800) || !(life_seasonalEvent select 0)};

		{
			if !(_x isEqualTo objNull) then {
				deleteVehicle _x;
			};
		} forEach _bunnies;

		life_seasonalEvent = [false, false, "easterevent"];
		publicVariable "life_seasonalEvent";

		deleteMarker _easterEventMarker;
		deleteMarker _easterEventDot;
		["<t color='#ff33cc' size='1.5' align='center'>EASTER EVENT</t><br/><br/>The easter event has ended! <br/><br/>All the bunnies have been picked up or have fled the scene! Happy easter everyone!", "event"] remoteExec ["life_fnc_handleMessage", civilian];
	};

	case "pickupEasterBunny": {
		// yes there is a change that 2 people do this at the same time and duplicate an item do I care NO let them have their fun.
		// IDK a better way to do this (a server localized lootpool) quickly but anyone that has a better braincapacity then me at 2AM trying to get this running can make it better

		if (_easterBunnyObject == objNull) exitWith {};
		if (_playerObj == objNull) exitWith {};
		deleteVehicle _easterBunnyObject;

		private _lootArray = profileNamespace getVariable ["SRV_easterEventLoot", []];
		if (_lootArray isEqualTo []) exitWith {};
		private _lootObj = _lootArray param [0];
		// systemChat format ["%1", _lootArray];

		_lootArray deleteAt 0;
		profileNamespace setVariable ["SRV_easterEventLoot", _lootArray];

		switch (_lootObj param [0]) do {
			case 1: {["giveVirtualItemReward", _lootObj] remoteExec ["life_fnc_easterSeasonalEventCL", _playerObj];};
			case 2: {["giveMoneyReward", _lootObj] remoteExec ["life_fnc_easterSeasonalEventCL", _playerObj];};
		};
	};
};
format ["-RANDOMEVENT- -LOGGED(%1)- Easter Event Completed", ASY_Server] call A3Log;