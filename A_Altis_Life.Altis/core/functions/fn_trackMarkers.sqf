// File: fn_trackMarkers.sqf
// Author: Paratus
// Description: Track objects. Only initializes when the actual map is open.

private _markers = [];
private _deadUnits = [];
private _marker = "";
private _name = "";
private _down = false;
private _vehicleName = "";

addMissionEventHandler ["Map", {
	params ["_mapIsOpened", "_mapIsForced"];

	private _isDomActive = call life_fnc_isDominationActive;

	if (_mapIsOpened) then {
		life_mapMarkers = [];
		_markers = life_mapMarkers;

		{
			if !(isNull _x) then {
				_vehicleName = getText (configFile >> "CfgVehicles" >> typeOf _x >> "displayName");
				_marker = createMarkerLocal [format ["%1_marker", _x], getPosATL _x];
				_marker setMarkerColorLocal "ColorGreen";
				_marker setMarkerTypeLocal "Mil_destroy";
				_marker setMarkerTextLocal format ["%1", _vehicleName];
				_markers pushBack [_marker, _x];
			};
		} forEach life_tracked;

		// Show marker for owned vehicles if less than 10 minutes after restart
		if (((serverTime - serverStartTime) < 600) && !(_isDomActive)) then {
			{
				if !(_x in life_tracked) then {
					_vehicleName = getText (configFile >> "CfgVehicles" >> typeOf _x >> "displayName");
					_marker = createMarkerLocal [format ["%1_marker", _x], getPosATL _x];
					_marker setMarkerColorLocal "ColorGreen";
					_marker setMarkerTypeLocal "mil_dot";
					_marker setMarkerTextLocal format ["%1%2", "Owned Vehicle - ", _vehicleName];
					_markers pushBack [_marker, _x];
				};
			} forEach (life_vehicles select {!isNull _x && {alive _x && (_x isKindOf "Car" || _x isKindOf "Air" || _x isKindOf "Ship")}});
		};

		if (playerSide isEqualTo west && {life_coprole in ["medic", "all"]}) then {
			_deadUnits = allDeadMen select {_x getVariable ["ga_revivable", false] && !(isNil {_x getVariable "ga_name"})};
			{
				_marker = createMarkerLocal [format ["%1_dead_marker", _x], visiblePosition _x];
				_marker setMarkerColorLocal "ColorRed";
				_marker setMarkerTypeLocal "loc_Hospital";
				_marker setMarkerTextLocal format ["%1 Unconscious", _x getVariable ["ga_name", "Unknown Player"]];
				_markers pushBack [_marker, _x];
			} forEach _deadUnits;
		};

		// Parole violators - last position their tracking bracelet reported
		if (playerSide isEqualTo west) then {
			{
				_x params ["_paroleUID", "_paroleName", "_parolePos", "_paroleTime"];

				_marker = createMarkerLocal [format ["parole_track_%1", _paroleUID], _parolePos];
				_marker setMarkerColorLocal "ColorOrange";
				_marker setMarkerTypeLocal "mil_warning";
				_marker setMarkerTextLocal format ["Parole Violator %1 (%2s ago)", [_paroleName] call life_fnc_cleanName, round (serverTime - _paroleTime)];
				// No object is passed with the marker, it stays put until the next ping
				_markers pushBack [_marker];
			} forEach (missionNamespace getVariable ["SRV_paroleTracking", []]);

			// Keep the ping age honest, and jump the marker when a new ping lands
			[] spawn {
				while {visibleMap} do {
					{
						_x params ["_paroleUID", "_paroleName", "_parolePos", "_paroleTime"];

						private _marker = format ["parole_track_%1", _paroleUID];

						if !(getMarkerColor _marker isEqualTo "") then {
							_marker setMarkerPosLocal _parolePos;
							_marker setMarkerTextLocal format ["Parole Violator %1 (%2s ago)", [_paroleName] call life_fnc_cleanName, round (serverTime - _paroleTime)];
						};
					} forEach (missionNamespace getVariable ["SRV_paroleTracking", []]);

					if !(visibleMap) exitWith {};
					uiSleep 4;
				};
			};
		};

		//Union tracking for stolen cars
		if (playerSide isEqualTo west) then {
				_unionVehicles = SRV_unionTracking select {_x getVariable ["ga_unionStolen", false]};
				{
					_vehicleName = getText (configFile >> "CfgVehicles" >> typeOf _x >> "displayName");
					_marker = createMarkerLocal [format ["%1_marker", _x], getPosATL _x];
					_marker setMarkerColorLocal "ColorRed";
					_marker setMarkerTypeLocal "mil_dot";
					_marker setMarkerTextLocal format ["Stolen: %1", _vehicleName];
					_markers pushBack [_marker, _x];
				} forEach _unionVehicles;
			};
		// Dead group members
		if (playerSide isEqualTo civilian ) then {
			{
				if ((_x getVariable ["ga_group", grpNull]) isEqualTo group player) then {
					_marker = createMarkerLocal [format ["%1_groupDead_marker", _x], visiblePosition _x];
					_marker setMarkerColorLocal "ColorRed";
					_marker setMarkerTypeLocal "loc_Hospital";
					_marker setMarkerTextLocal format ["%1 Unconscious", _x getVariable ["ga_name", "Unknown Player"]];
					_markers pushBack [_marker, _x];
				};
			} forEach allDeadMen;
		};

		if !(_isDomActive) then {
			{
				if (_x isEqualTo player) then {
					_marker = createMarkerLocal [format ["%1_marker", _x], getPosWorld _x];
					_marker setMarkerColorLocal "ColorBlue";
					_marker setMarkerTypeLocal "mil_arrow2";
					_marker setMarkerTextLocal "YOU";
					_marker setMarkerDirLocal (getDir _x);
					_markers pushBack [_marker, _x];
				} else {
					if (playerSide isEqualTo west && side _x isEqualTo west && !(_x getVariable ["ga_blinded",false])) then {
						_marker = createMarkerLocal [format ["%1_marker", _x], getPosWorld _x];
						_marker setMarkerColorLocal "ColorBlue";
						_marker setMarkerTypeLocal "Mil_dot";
						_marker setMarkerTextLocal format ["%1", name _x];
						_markers pushBack [_marker, _x];
					};
					if (!(playerSide isEqualTo west) && !(side _x isEqualTo west) && !(_x getVariable ["ga_blinded",false]) && !(_x getVariable ["ga_restrained",false]) && !life_inEvent) then {
						if (!isNull (group player)) then {
							if (group player isEqualTo group _x) then {
								_marker = createMarkerLocal [format ["%1_marker", _x], getPosWorld _x];
								_marker setMarkerColorLocal "ColorBlue";
								_marker setMarkerTypeLocal "Mil_dot";
								_marker setMarkerTextLocal format ["%1", name _x];
								_markers pushBack [_marker, _x];
							};
						};
						if !(life_gang_data isEqualTo [] && !life_inEvent) then {
							if !(_x getVariable ["gang_data",[]] isEqualTo []) then {
								if ((life_gang_data select 0) isEqualTo ((_x getVariable ["gang_data",[]]) select 0)) then {
									_marker = createMarkerLocal [format ["%1_marker", _x], getPosWorld _x];
									_marker setMarkerColorLocal "ColorBlue";
									_marker setMarkerTypeLocal "Mil_dot";
									_marker setMarkerTextLocal format ["%1", name _x];
									_markers pushBack [_marker, _x];
								};
							};
						};
					};
				};
			} forEach allPlayers;
		};

		// Weed legal marker
		if (SRV_governorData param [3, false]) then {
			"weed_1" setMarkerColorLocal "ColorGreen";
			"weed_2" setMarkerColorLocal "ColorGreen";
			"Weed_p_2" setMarkerAlphaLocal 1;
			"process_area_weed" setMarkerColorLocal "ColorGreen";
			"weed_pro_area" setMarkerColorLocal "ColorGreen";

			// hide illegal weed field zone marker
			"weed_1Circle" setMarkerAlpha 0;

		} else {
			"weed_1" setMarkerColorLocal "ColorRed";
			"weed_2" setMarkerColorLocal "ColorRed";
			"Weed_p_2" setMarkerAlphaLocal 0;
			"process_area_weed" setMarkerColorLocal "ColorRed";
			"weed_pro_area" setMarkerColorLocal "ColorRed";

			if (getMarkerColor "weed_1Circle" == "") then {
				createMarkerLocal ["weed_1Circle", position Player];

				"weed_1Circle" setMarkerShapeLocal "ELLIPSE";
				"weed_1Circle" setMarkerSize [300, 300];
				"weed_1Circle" setMarkerColorLocal "ColorRed";
				"weed_1Circle" setMarkerPosLocal (getmarkerPos "weed_1");
				"weed_1Circle" setMarkerBrush "Border";
			};

			// set the market to be visible regardless of time created
			"weed_1Circle" setMarkerAlpha 0.8;

		};

		[] spawn{
			while {visibleMap} do {
				{
					_x getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] params [
						["_gangID",-1,[0]],
						["_gangName","Unknown",[""]],
						["_active",false,[false]]
					];

					private _countLabel = "";
					private _marker = format ["turf_label_%1", _x];
					private _markerPos = getMarkerPos _marker;

					if ((life_gang_data select 0) isEqualTo _gangID) then {
						private _inTurf = allPlayers select {_x distance _markerPos < 750};
						_countLabel = format [" (%1)", count _inTurf];
					};

					if !(_gangID isEqualTo -1) then {
						_marker setMarkerTextLocal format ["Turf of %1%2", _gangName, _countLabel];
						private _markerColor = if (_active) then {"ColorRed"} else {"ColorUNKNOWN"};
						_marker setMarkerColorLocal _markerColor;
						(format ["turf_area_%1", _x]) setMarkerColorLocal _markerColor;
					} else {
						_marker setMarkerTextLocal "Uncontrolled";
					};
				} forEach [rodo_flag, syrta_flag, panagia_flag, zaros_flag];
				if !(visibleMap) exitWith {};
				uiSleep 4;
			};
		};

		//[] spawn{
		//	while {visibleMap} do {
		///		{
		//			_x getVariable ["ga_turf_data", [-1, "Unknown", false, "Unknown"]] params [
			//			["_gangID",-1,[0]],
			//			["_gangName","Unknown",[""]],
			//			["_active",false,[false]]
			//		];

			//		private _countLabel = "";
			//		private _marker = format ["turf_label_%1", _x];
			//		private _markerPos = getMarkerPos _marker;

			//		if ((life_gang_data select 0) isEqualTo _gangID) then {
			//			private _inTurf = allPlayers select {_x distance _markerPos < 750};
			///			_countLabel = format [" (%1)", count _inTurf];
			//		};

			//		if !(_gangID isEqualTo -1) then {
			//			_marker setMarkerTextLocal format ["%1%2", _gangName, _countLabel];
			//			private _markerColor = if (_active) then {"ColorRed"} else {"ColorUNKNOWN"};
			//			_marker setMarkerColorLocal _markerColor;
			//			(format ["turf_area_%1", _x]) setMarkerColorLocal _markerColor;
			//		} else {
			//			_marker setMarkerTextLocal "Uncontrolled";
			//		};
			//	} forEach [pstash_flag, astash_flag, kstash_flag];
			//	if !(visibleMap) exitWith {};
			//	uiSleep 4;
			//};
		//};


		[] spawn{
			while {visibleMap} do {
				{
					_x getVariable ["ga_boatflag_data", ["", -1, "Uncontrolled"]] params [
						["_captureTarget", "", [""]],
						["_gangID", -1, [0]],
						["_gangName", "Uncontrolled", [""]]
					];

					private _countLabel = "";
					private _marker = format["boat_capture_label_%1", _captureTarget];

					if !(_gangID isEqualTo -1) then {
						if ((life_gang_data select 0) isEqualTo _gangID) then {
							_marker setMarkerColorLocal "ColorGreen";
						} else {
							_marker setMarkerColorLocal "ColorRed";
						};
						_marker setMarkerTextLocal format["%1 - %2", _captureTarget, _gangName];
					} else {
						_marker setMarkerTextLocal format["%1 - Uncontrolled", _captureTarget];
					};
				} forEach (SRV_gangBoatFortressData select 1);
				if !(visibleMap) exitWith {};
				uiSleep 4;
			}
		};

		[] spawn{
			while {visibleMap} do {
				// Gang Fort
				if (!isNil "gang_fortress_flag") then {
					(gang_fortress_flag getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) params [
						["_gangID", -1, [0]],
						["_gangName", "Unknown", [""]],
						["_active", false, [false]]
					];

					// If we own it
					if (!_active && (_gangID isEqualTo (life_gang_data param [0, -1])) && (life_gang_data isNotEqualTo [])) then {
						"gang_fortress_marker" setMarkerTextLocal (format ["Gang Fortress - %1 (%2)", _gangName, count (allPlayers select {(_x distance2D (getMarkerPos "gang_fortress_marker") <= 400) && (alive _x)})]);
					} else {
						private _markerText = format ["Gang Fortress - %1", _gangName];
						if (markerText "gang_fortress_marker" != _markerText) then {
							"gang_fortress_marker" setMarkerTextLocal _markerText;
						};
					};
				};

				if (!isNil "life_gangBoatFortressObject") then {
					// Gang Boat
					(life_gangBoatFortressObject getVariable ["ga_gang_fortress_data", [-1, "Unknown", false]]) params [
						["_gangID2", -1, [0]],
						["_gangName2", "Unknown", [""]],
						["_active2", false, [false]]
					];

					// If we own it
					if (!_active2 && (_gangID2 isEqualTo (life_gang_data param [0, -1])) && (life_gang_data isNotEqualTo [])) then {
						"gangboat_label" setMarkerTextLocal (format ["Gang Boat - %1 (%2)", _gangName2, count (allPlayers select {(_x distance2D (getMarkerPos "gangboat_label") <= 200) && (alive _x)})]);
					} else {
						private _markerText = format ["Gang Boat - %1", _gangName2];
						if (markerText "gangboat_label" != _markerText) then {
							"gangboat_label" setMarkerTextLocal _markerText;
						};
					};
				};

				if !(visibleMap) exitWith {};
				uiSleep 4;
			};
		};

		[] spawn{
			while { !(life_mapMarkers isEqualTo []) } do {
				{
					_x params ["_marker", "_veh"];
					if !(isNil "_veh") then {
						if !(isNull _veh) then {
							_marker setMarkerPosLocal (getPosWorld _veh);
							_marker setMarkerDirLocal (getDir _veh);
						};
					};
				} forEach life_mapMarkers;
				uiSleep 0.025;
			};
		};
	} else {
		if !(life_mapMarkers isEqualTo []) then {
			{deleteMarkerLocal (_x select 0)} forEach life_mapMarkers;
			life_mapMarkers = [];
		};
	};
}];
