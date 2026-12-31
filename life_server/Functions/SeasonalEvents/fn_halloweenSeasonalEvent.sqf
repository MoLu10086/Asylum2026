// File: fn_halloWeenSeasonalEvent.sqf
// Author: ObiWoki & WitZ
// Description: A copy paste of the easter event but now with pumpkins

params [
	["_mode", "",[""]],
	["_pumpkinObject", objNull, [objNull]],
	["_playerObj", objNull, [objNull]]
];

switch (_mode) do {
	case "start": {
		uiSleep (selectRandom [1800, 2900, 3600, 4000]);

		if (life_seasonalEvent select 0) exitWith {};
		waitUntil {uiSleep 30; (count allPlayers >= 50)};

		// [inProgress, started, eventname]
		life_seasonalEvent = [true, false, "halloweenevent"];
		publicVariable "life_seasonalEvent";


		["<t color='#ff33cc' size='1.5' align='center'>HALLOWEEN EVENT</t><br/><br/>The Halloween event will start soon! <br/><br/>Jack-o'-lanterns will be distributed alongside Athira! Find them with your fellow civilian friends (or alone). Gather around Athira the hunting will begin in 5 minutes.", "event"] remoteExec ["life_fnc_handleMessage", civilian];
		uiSleep 120;

		["<t color='#ff33cc' size='1.5' align='center'>HALLOWEEN EVENT</t><br/><br/>The Halloween event will start soon! <br/><br/>Jack-o'-lanterns will be distributed alongside Athira! Find them with your fellow civilian friends (or alone). Gather around Athira the hunting will begin in 3 minutes.", "event"] remoteExec ["life_fnc_handleMessage", civilian];
		uiSleep 60;

		["<t color='#ff33cc' size='1.5' align='center'>HALLOWEEN EVENT</t><br/><br/>The Halloween event will start soon! <br/><br/>Jack-o'-lanterns will be distributed alongside Athira! Find them with your fellow civilian friends (or alone). Gather around Athira the hunting will begin in 2 minutes.", "event"] remoteExec ["life_fnc_handleMessage", civilian];
		uiSleep 60;

		["<t color='#ff33cc' size='1.5' align='center'>HALLOWEEN EVENT</t><br/><br/>The Halloween event will start soon! <br/><br/>Jack-o'-lanterns will be distributed alongside Athira! Find them with your fellow civilian friends (or alone). Gather around Athira the hunting will begin in 1 minute.", "event"] remoteExec ["life_fnc_handleMessage", civilian];
		uiSleep 50;

		// [inProgress, started, eventname]
		life_seasonalEvent = [true, true, "halloweenevent"];
		publicVariable "life_seasonalEvent";

		uiSleep 25; //uiSleep 10;
		["<t color='#ff33cc' size='1.5' align='center'>HALLOWEEN EVENT</t><br/><br/>The Halloween event has started! <br/><br/>The Jack-o'-lanterns have now been distributed over Athira go ahead and pick them up for rewards!<br/><br/>Make sure you have enough inventory space for the rewards!", "event"] remoteExec ["life_fnc_handleMessage", civilian];

		format ["-RANDOMEVENT- -LOGGED(%1)- Halloween Event Started", ASY_Server] call A3Log;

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

		profileNamespace setVariable ["SRV_halloweenEventLoot", _lootArray];

		// Configurations
		private _centerPosition = [14013.1,18725.2,0.00158119];
		private _circleSize = 150;

		private _halloweenEventMarker = createMarkerLocal ["SRV_MARKER_HW_EVENT", _centerPosition];
		_halloweenEventMarker setMarkerSizeLocal [_circleSize, _circleSize];
		_halloweenEventMarker setMarkerBrushLocal "SolidBorder";
		_halloweenEventMarker setMarkerColorLocal "ColorOrange";
		_halloweenEventMarker setMarkerShape "ELLIPSE";

		private _halloweenEventDot = createMarkerLocal ["SRV_MARKER_HW_EVENT_2", _centerPosition];
		_halloweenEventDot setMarkerShapeLocal "ICON";
		_halloweenEventDot setMarkerTypeLocal "mil_dot";
		_halloweenEventDot setMarkerColorLocal "ColorOrange";
		_halloweenEventDot setMarkerText "Halloween Event";

		private _pumpkins = [];

		// spawn a pumpkin for each loot item
		{
			private _pos = _halloweenEventMarker call BIS_fnc_randomPosTrigger;
			_pos = [_pos, 1, 5, 0.1, 0, 20] call BIS_fnc_findSafePos;

			while {((_pos distance2D _centerPosition) > _circleSize)} do {
				_pos = _halloweenEventMarker call BIS_fnc_randomPosTrigger;
				_pos = [_pos, 1, 5, 0.5, 0, 20] call BIS_fnc_findSafePos;

				uiSleep 0.01;
			};

			private _pumpkin = createVehicle ["Land_Pumpkin_01_halloween_F", _pos, [], 0, "NONE"];
			_pumpkin allowDamage false;
			_pumpkin enableSimulation false;
			_pumpkin setVariable ["hwPumpkinActive", true, true];

			_pumpkins pushBack _pumpkin;
		} forEach _lootArray;

		// just a safety check
		[_pumpkins] spawn {
			params ["_pumpkins"];
			while {life_seasonalEvent select 0} do {
				private _eventActive = false;

				{
					if !(_x isEqualTo objNull) then {
						_eventActive = true;
						if (_x getVariable ["hwPumpkinActive", false] == false) then {
							deleteVehicle _x;
						};
					};
				} forEach _pumpkins;

				if !(_eventActive) exitWith {
					life_seasonalEvent = [false, false, "halloweenevent"];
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
		} forEach _pumpkins;

		life_seasonalEvent = [false, false, "halloweenevent"];
		publicVariable "life_seasonalEvent";

		deleteMarker _halloweenEventMarker;
		deleteMarker _halloweenEventDot;
		["<t color='#ff33cc' size='1.5' align='center'>HALLOWEEN EVENT</t><br/><br/>The Halloween event has ended! <br/><br/>All the Jack-o'-lanterns have been picked up! Happy Halloween everyone!", "event"] remoteExec ["life_fnc_handleMessage", civilian];
	};

	case "pickupPumpkin": {
		// yes there is a change that 2 people do this at the same time and duplicate an item do I care NO let them have their fun.
		// IDK a better way to do this (a server localized lootpool) quickly but anyone that has a better braincapacity then me at 2AM trying to get this running can make it better

		if (_pumpkinObject == objNull) exitWith {};
		if (_playerObj == objNull) exitWith {};
		deleteVehicle _pumpkinObject;

		private _lootArray = profileNamespace getVariable ["SRV_halloweenEventLoot", []];
		if (_lootArray isEqualTo []) exitWith {};
		private _lootObj = _lootArray param [0];
		// systemChat format ["%1", _lootArray];

		_lootArray deleteAt 0;
		profileNamespace setVariable ["SRV_halloweenEventLoot", _lootArray];

		switch (_lootObj param [0]) do {
			case 1: {["giveVirtualItemReward", _lootObj] remoteExec ["life_fnc_halloweenSeasonalEventCL", _playerObj];};
			case 2: {["giveMoneyReward", _lootObj] remoteExec ["life_fnc_halloweenSeasonalEventCL", _playerObj];};
		};
	};
};
format ["-RANDOMEVENT- -LOGGED(%1)- Halloween Event Completed", ASY_Server] call A3Log;