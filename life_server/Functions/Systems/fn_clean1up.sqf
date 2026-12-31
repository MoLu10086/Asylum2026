// File: fn_clean1up.sqf
// Author: Tonic
// Description: Server-side cleanup script on vehicles.

private _keyHolderNearby = {
	params [["_vehicle", objNull, [objNull]]];
	private _keyHolderPIDs = _vehicle getVariable ["ga_vehOwners", []] apply {_x select 0};
	private _nearbyKeyHolders = allPlayers select {(alive _x) && (getPlayerUID _x in _keyHolderPIDs) && (_x distance2D _vehicle <= 10)};
	(_nearbyKeyHolders isNotEqualTo [])
};

[] spawn {
	private _deleted = false;
	private _dbInfo = [];
	private _units = [];
	private _query = "";

	while {true} do {
		uiSleep (60 * 60);

		{
			private _veh = _x;
			private _inCleanUpArray = SRV_cleanUpArray findIf {(_x select 0) isEqualTo _veh} isNotEqualTo -1;
			private _vehicleClass = getText (configFile >> "CfgVehicles" >> typeOf _veh >> "vehicleClass");

			if (_vehicleClass in ["Car", "Air", "Ship", "Armored", "Submarine"] && !(_inCleanUpArray)) then {
				_dbInfo = _veh getVariable ["ga_dbInfo", []];
				_units = {_x distance _veh < 300} count playableUnits;

				_deleted = switch (true) do {
					case ((_x getHitPointDamage "HitEngine") > 0.7 && _units isEqualTo 0): {true};
					case ((_x getHitPointDamage "HitLFWheel") > 0.98 && _units isEqualTo 0): {true};
					case ((_x getHitPointDamage "HitLF2Wheel") > 0.98 && _units isEqualTo 0): {true};
					case ((_x getHitPointDamage "HitRFWheel") > 0.98 && _units isEqualTo 0): {true};
					case ((_x getHitPointDamage "HitRF2Wheel") > 0.98 && _units isEqualTo 0): {true};
					case (_units isEqualTo 0): {true};
					default {false};
				};

				if (_deleted) then {
					deleteVehicle _veh;
					waitUntil {uiSleep 0.002; isNull _veh};
					_deleted = false;
				};

				if (isNull _veh) then {
					if (_dbInfo isNotEqualTo []) then {

						(_veh getVariable ["ga_dbInfo", []]) params [
							["_uid", "", [""]],
							["_plate", 0, [0]],
							["_isGang", false, [false]]
						];

						if (_uid isEqualTo "" && _plate isEqualTo 0) exitWith {};

						if (_isGang) then {
							_query = format ["UPDATE vehicles SET active='0', persistentServer='0' WHERE gangid='%1' AND plate='%2'", _uid, _plate];
							[_query, 1] call RDB_fnc_asyncCall;
						} else {
							_query = format ["UPDATE vehicles SET active='0', persistentServer='0' WHERE pid='%1' AND plate='%2'", _uid, _plate];
							[_query, 1] call RDB_fnc_asyncCall;
						};
					};
				};
			};
		} forEach vehicles;
	};
};

uiSleep random(3);

[] spawn {
	private _multiplier = switch (true) do {
		case (ASY_Server isEqualTo 2): {0.1};
		default {12};
	};
	private _lastMultiplyer = -1;

	while {true} do {
		uiSleep 120;

		{
			if (units _x isEqualTo [] && local _x && isNil {_x getVariable "gang_id"}) then {
				deleteGroup _x;
			};
		} forEach allGroups;

		uiSleep 2;

		{
			private _revive = _x getVariable ["ga_revivable", nil];

			if ((isNil "_revive") && !(_x getVariable ["ga_dominationJug", false])) then {
				deleteVehicle _x;
			};
		} forEach allDeadMen;

		uiSleep 2;

		private _multiplier = switch (true) do {
			case (SRV_ufoCrash select 0): {25};
			case ((sunOrMoon < 1) && (ASY_Server isEqualTo 1)): {48};
			case (ASY_Server isEqualTo 2): {0.1};
			default {12};
		};
		_lastMultiplyer = -1;

		if (_lastMultiplyer isNotEqualTo _multiplier) then {
			setTimeMultiplier _multiplier;
			_lastMultiplyer = _multiplier;
		};

		10 setFog 0;
	};
};

// Cleanup abandoned vehicles / objects / weapons and other leftovers
[] spawn {
	private _dbInfo = [];
	private _query = "";

	while {true} do {
		uiSleep 15;

		waitUntil {uiSleep 15; (SRV_cleanUpArray isNotEqualTo [])};

		{
			_x params ["_object", "_time"];
			if (_time <= serverTime || isNull _object) then {
				if !(isNull _object) then {
					if (crew _object isEqualTo []) then {
						_dbInfo = _object getVariable ["ga_dbInfo", []];

						if (_dbInfo isNotEqualTo []) then {
							_dbInfo params [
								["_uid", "", [""]],
								["_plate", 0, [0]],
								["_isGang", false, [false]]
							];

							if (_isGang) then {
								_query = format ["UPDATE vehicles SET active='0', persistentServer='0' WHERE gangid='%1' AND plate='%2'", _uid, _plate];
								[_query, 1] call RDB_fnc_asyncCall;
							} else {
								_query = format ["UPDATE vehicles SET active='0', persistentServer='0' WHERE pid='%1' AND plate='%2'", _uid, _plate];
								[_query, 1] call RDB_fnc_asyncCall;
							};
						};

						private _vehicleCopObjects = attachedObjects _object;
						private _vehicleHasCopObjects = _vehicleCopObjects isNotEqualTo [];

						if (_vehicleHasCopObjects) then {
							private _objects = attachedObjects _object;

							{
								deleteVehicle _x;

							} forEach _objects;
						};

						deleteVehicle _object;
					};
				};
				SRV_cleanUpArray = SRV_cleanUpArray - [_x];
			};
			uiSleep 0.5;
		} forEach SRV_cleanUpArray;
	};
};


// 3 minute loop to delete dead vehicles
[] spawn {
	while {uiSleep 180; true} do {
		{
			private _vehicle = _x;
			if ((_vehicle isKindOf "LandVehicle" || _vehicle isKindOf "Air" || _vehicle isKindOf "Ship") && !(alive _vehicle)) then {
				private _dbInfo = _vehicle getVariable ["ga_dbInfo", []];
				private _inDomZone = (SRV_dominationEvent select 0) && {getPosATL _vehicle inPolygon (SRV_dominationEvent select 4)};

				// Move out dead crew if there is any
				if (crew _vehicle isNotEqualTo []) then {
					{
						_x moveOut _vehicle;
					} forEach (crew _x);
					uiSleep 2;
				};

				if (_dbInfo isNotEqualTo []) then {
					(_vehicle getVariable ["ga_dbInfo", []]) params [
						["_uid", "", [""]],
						["_plate", 0, [0]],
						["_isGang", false, [false]]
					];

					if (_uid isNotEqualTo "" && _plate isNotEqualTo 0) then {
						if (_inDomZone) then {
							// Vehicle destroyed in domination, don't count it as a permanent loss, allow to be pulled again.
							if (_isGang) then {
								_query = format ["UPDATE vehicles SET alive='1', active='0' WHERE gangid='%1' AND plate='%2'", _uid, _plate];
								[_query, 1] call RDB_fnc_asyncCall;
							} else {
								_query = format ["UPDATE vehicles SET alive='1', active='0' WHERE pid='%1' AND plate='%2'", _uid, _plate];
								[_query, 1] call RDB_fnc_asyncCall;
							};
						} else {
							private _ownerCol = if (_isGang) then {"gangid"} else {"pid"};

							/*
								Insurance. A destroyed vehicle the owner paid to cover goes back to the garage
								repaired and refuelled instead of dying, and the cover is spent.

								This is the ONLY place cover pays out. Chopping deletes the vehicle while it is
								still alive and claiming moves the row to the new owner, so neither can hand the
								old owner their vehicle back. Both clear the flag as well.

								The flag is read from the database rather than the object: by now the object is a
								wreck, and the garage sets cover on a row with no vehicle spawned at all.
							*/
							private _insured = ([format ["SELECT insured FROM vehicles WHERE %1='%2' AND plate='%3'", _ownerCol, _uid, _plate], 2] call RDB_fnc_asyncCall) param [0, 0];

							if (_insured isEqualTo 1) then {
								// [damage, fuel, armour] -- the same "as new" triple fn_vehicleRepairSRV writes.
								_query = format ["UPDATE vehicles SET alive='1', active='0', insured='0', vehwear='%1' WHERE %2='%3' AND plate='%4'", [0, 1, 1], _ownerCol, _uid, _plate];
								[_query, 1] call RDB_fnc_asyncCall;

								if !(_isGang) then {
									private _owner = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _uid}, objNull];
									if !(isNull _owner) then {
										["Your insurance covered the loss -- the vehicle is back in your garage, fully repaired. It is no longer insured.", "basic"] remoteExec ["life_fnc_handleMessage", owner _owner];
									};
								};
							} else {
								if (_isGang) then {
									_query = format ["UPDATE vehicles SET alive='0' WHERE gangid='%1' AND plate='%2'", _uid, _plate];
									[_query, 1] call RDB_fnc_asyncCall;
								} else {
									_query = format ["UPDATE vehicles SET alive='0', active='0' WHERE pid='%1' AND plate='%2'", _uid, _plate];
									[_query, 1] call RDB_fnc_asyncCall;
								};
							};
						};
					};
				};


				if (!isNil "_vehicle" && {!isNull _vehicle}) then {
					private _vehicleCopObjects = attachedObjects _vehicle;
					private _vehicleHasCopObjects = _vehicleCopObjects isNotEqualTo [];

					if (_vehicleHasCopObjects) then {

						private _objects = attachedObjects _vehicle;

						{
							deleteVehicle _x;

						} forEach _objects;
						uisleep 5;
					};

					deleteVehicle _vehicle;
				};
			};
		} forEach vehicles;
	};
};



//Domination Event Cleanups

[_keyHolderNearby] spawn {
	params ["_keyHolderNearby"];
	private _dbInfo = [];
	private _query = "";

	private _domObjects = {
		vehicles select {
			((_x getVariable ["ga_dom_objectCleanTime", -1]) isNotEqualTo -1) && (crew _x isEqualTo []) && (isNull (_x getVariable ["ga_inUse", objNull]))
		};
	};

	while {true} do {
		uiSleep 15;

		waitUntil {uiSleep 15; ((call _domObjects) isNotEqualTo [])};

		{
			private _object = _x;
			private _time = _object getVariable ["ga_dom_objectCleanTime", -1];

			if (_time <= serverTime || isNull _object) then {
				_dbInfo = _object getVariable ["ga_dbInfo", []];

				if (_dbInfo isNotEqualTo []) then {
					_dbInfo params [
						["_uid", "", [""]],
						["_plate", 0, [0]],
						["_isGang", false, [false]]
					];

					if (_dbInfo isNotEqualTo []) then {
						if !([_object] call _keyHolderNearby) then {
							if (_isGang) then {
								_query = format ["UPDATE vehicles SET active='0', persistentServer='0' WHERE gangid='%1' AND plate='%2'", _uid, _plate];
								[_query, 1] call RDB_fnc_asyncCall;
								deleteVehicle _object;
								uiSleep 0.5;
							} else {
								_query = format ["UPDATE vehicles SET active='0', persistentServer='0' WHERE pid='%1' AND plate='%2'", _uid, _plate];
								[_query, 1] call RDB_fnc_asyncCall;
								deleteVehicle _object;
								uiSleep 0.5;
							};
						};
					};
				} else {
					deleteVehicle _object;
					uiSleep 0.5;
				};
			};
		} forEach (call _domObjects);
	};
};