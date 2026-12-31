// File: fn_initGasStations.sqf
// Author: ObiWoki
// Description: Initialize gas stations

// 10 seconds marker check
[] spawn {
	while {true} do {
		{
			private _data = _x select 0;
			private _name = _x select 1;

			if ((_data select 2) != "") then {
				if ((markerText (_data select 11)) != "Ownable gas station - OWNED") then {
					(_data select 11) setMarkerText "Ownable gas station - OWNED";
				};
			} else {
				if ((markerText (_data select 11)) != "Ownable gas station - FOR RENT") then {
					(_data select 11) setMarkerText "Ownable gas station - FOR RENT";
				};
			};
		} forEach [[SRV_ownableGasStation_athira, "SRV_ownableGasStation_athira"], [SRV_ownableGasStation_pyrgos, "SRV_ownableGasStation_pyrgos"], [SRV_ownableGasStation_kavala, "SRV_ownableGasStation_kavala"]];

		uiSleep 10;
	};
};

//  60 seconds loop
while {true} do {
	private _count = count allPlayers;
	private _payoutPerMinute = switch (true) do {
		case (_count <= 15): {166};
		case (_count <= 30): {416};
		case (_count <= 50): {833};
		case (_count > 50): {1000};
		default {0};
	};

	{
		private _data = _x select 0;
		private _name = _x select 1;

		private _somethingChanged = false;
		private _ownerUID = _data select 2;

		if (_ownerUID == "") then {continue};

		// if raid is one minute ago close doors (i know this is not exactly one minute but idc could be lucky and have the vault open for 2 minutes who cares)
		// if ((_data select 7) < (serverTime - 60)) then {
		// 	_data set [5, false];
		// 	_data set [6, false];
		// 	_data set [8, ""];

		// 	private _door = _data select 9;
		// 	{_door animate [_x, 0] } forEach (animationNames _door);
		// 	private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
		// 	for "_i" from 1 to _numberOfDoors do {
		// 		_door animate [format ["door_%1_rot", _i], 0];
		// 		_door setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
		// 	};
		// };

		// player that owns it is online
		if ((allPlayers findIf {(getPlayerUID _x isEqualTo _ownerUID)}) != -1) then {
			if (_data select 1 > 0) then {
				_data set [1, 0];
			};

			// set moneyInPot
			_data set [3, (_data select 3) + _payoutPerMinute];

			// set Total Earned
			_data set [4, (_data select 4) + _payoutPerMinute];

		} else {
			// timeout player
			_data set [1, (_data select 1) + 1]; // set the timeout +1
			if ((_data select 1) > 10) then  { // player timedout for too long bye bye
				// reset the gas station for the next purchase (but keep the money in the vault that the person left)
				_data set [1, 0];
				_data set [2, ""];
				_data set [5, false];
				_data set [6, false];
				_data set [7, -1];
				_data set [8, ""];

				private _door = _data select 9;
				{_door animate [_x, 0] } forEach (animationNames _door);
				private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
				for "_i" from 1 to _numberOfDoors do {
					_door animate [format ["door_%1_rot", _i], 0];
					_door setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
				};
			};
		};
		publicVariable _name;


	} forEach [[SRV_ownableGasStation_athira, "SRV_ownableGasStation_athira"], [SRV_ownableGasStation_pyrgos, "SRV_ownableGasStation_pyrgos"], [SRV_ownableGasStation_kavala, "SRV_ownableGasStation_kavala"]];
	// buyTimeStamp, ownerTimeOut, ownerUID, moneyInSafe, moneyEarnedTotal, beingRaided, raidSucces, lastRaid, raider, door, vault, marker

	uiSleep 60;
};
