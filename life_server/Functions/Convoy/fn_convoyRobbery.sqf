// File: fn_convoyRobbery.sqf
// Author: Solarmender
// Description: Handle convoy robbery on server

params ["_level"];

if !(_level in [0, 1, 2]) exitWith {};

if ([] call life_fnc_activeFederalEvent) exitWith {};

SRV_convoy_status set [0, true];
SRV_convoy_status set [2, _level];
publicVariable "SRV_convoy_status";

"life_convoy_start" setMarkerText "Robbery in Progress";
"life_convoy_start" setMarkerColor "ColorRed";

// Community Event
["activate"] spawn TON_fnc_communityEvent;

private _startTime = serverTime;
private _vehicle = "";
private _text = "";

switch (_level) do {
	case 0: {
		_vehicle = "B_T_Truck_01_ammo_F";
		_text = "low";
	};
	case 1: {
		_vehicle = "B_T_Truck_01_box_F";
		_text = "medium";
	};
	case 2: {
		_vehicle = "O_T_Truck_03_repair_ghex_F";
		_text = "high";
	};
};

private _robbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && _x distance (getMarkerPos "life_convoy_start") <= 200 && side _x isEqualTo civilian};

// Apply charge to robbers
{["theft_cargo", _x] spawn TON_fnc_wantedAdd} forEach _robbers;

// Apply Stats
//["evidencesdone", 1] remoteExec ["life_fnc_statArrUpdate", _robbers];

[format ["A %1 value shipment is being stolen from Altis Shipping.", _text], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
[format ["A %1 value shipment is being stolen from Altis Shipping. You can track the vehicle from your map once it arrives.", _text], "copalert"] remoteExec ["life_fnc_handleMessage", west];

["The cops have been notified. The vehicle will arrive soon. Hold them off.", "basic"] remoteExec ["life_fnc_handleMessage", _robbers];

// Notify Swat
[objNull, 5] spawn TON_fnc_requestSwat;

// Count robbers and cops
private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "life_convoy_start") <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

// Log robbery
format ["-FEDEVENT- -LOGGED(%1)- Convoy Robbery started. Level: %2, Cops: %3, Robbers: %4", ASY_Server, _level, _copPIDs, _robberPIDs] call A3Log;

// Wait for vehicle to arrive
uiSleep (10 * (_level + 1));

// Create the Convoy Transport
private _convoyTransport = createVehicle [_vehicle, [15449.054, 15748.881, 999], [], 7, "CAN_COLLIDE"];
waitUntil {uiSleep 0.1; !isNil "_convoyTransport" && {!isNull _convoyTransport}};

[_convoyTransport] call life_fnc_clearVehicleAmmo;
_convoyTransport setDir 352.761;
_convoyTransport setPos [15449.054, 15748.881, 8];


// Partially damage the vehicle
private _wheelIsDamaged = false;
private _wheels = count (configFile >> "CfgVehicles" >> typeOf _convoyTransport >> "Wheels");
for "_i" from 1 to _wheels do {
	private _chance = random 100;
	if (_chance > 50) then {
  		private _wheelPop = format ["wheel_%1_%2_steering", floor (random [1,2,3]), ceil (random (_wheels / 2))];
		_convoyTransport setHit [_wheelPop, 1];
		_wheelIsDamaged = true;
	};
};

if (_wheelIsDamaged) then {
	["The worker screwed you over, the vehicle looks like it needs some repairs!", "basic"] remoteExec ["life_fnc_handleMessage", _robbers];
};

clearWeaponCargoGlobal _convoyTransport;
clearMagazineCargoGlobal _convoyTransport;
clearBackpackCargoGlobal _convoyTransport;
clearItemCargoGlobal _convoyTransport;
_convoyTransport addItemCargo ["ToolKit", 2];
_convoyTransport enableRopeAttach false;
_convoyTransport addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
_convoyTransport setVariable ["ga_vehOwners", [["000000000", "Altis Shipping"]], true];
_convoyTransport setVariable ["ga_convoyTransport", true, true];
_convoyTransport setVariable ["ga_side", "civ", true];
_convoyTransport setVariable ["ga_canSeize", true, true];

private _convoyEscort = objNull;

if (_level isEqualTo 2) then {
	// Create the Convoy Escort
	_convoyEscort = createVehicle ["O_T_LSV_02_armed_black_F", [15454.249, 15759.339, 999], [], 0, "CAN_COLLIDE"];
	waitUntil {uiSleep 0.1; !isNil "_convoyEscort" && {!isNull _convoyEscort}};

	[_convoyEscort] call life_fnc_clearVehicleAmmo;
	_convoyEscort setDir 263.951;
	_convoyEscort setPos [15454.249, 15759.339, 8];

	clearWeaponCargoGlobal _convoyEscort;
	clearMagazineCargoGlobal _convoyEscort;
	clearBackpackCargoGlobal _convoyEscort;
	clearItemCargoGlobal _convoyEscort;
	_convoyEscort enableRopeAttach false;
	_convoyEscort addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
	_convoyEscort setVariable ["ga_vehOwners", [["000000000", "Altis Shipping"]], true];
	_convoyEscort setVariable ["ga_side", "civ", true];
	_convoyEscort setVariable ["ga_canSeize", true, true];
};

// Checks to make sure transport stays inside bounds
if !(isNull _convoyTransport) then {
	[_convoyTransport, _robberPIDs] spawn {
		params ["_vehicle","_robberPIDs"];

		private _spawnTime = serverTime;

		while {(SRV_convoy_status select 0) && (alive _vehicle)} do {
			uiSleep 5;

			if (isNull _vehicle) exitWith {};

			// Transport is heading way too far west
			if (((getPos _vehicle select 0) < 14000) || (((getPos _vehicle select 0) < 18000) && ((getPos _vehicle select 1) > 19000))) then {

				[[0,1], "You are heading in the wrong direction. Turn back in 30 seconds or this vehicle will self destruct."] remoteExec ["life_fnc_broadcast", crew _vehicle];

				uiSleep 30;
				if (isNull _vehicle) exitWith {};

				if (((getPos _vehicle select 0) < 14000) || (((getPos _vehicle select 0) < 18000) && ((getPos _vehicle select 1) > 19000))) then {
					_vehicle setDamage 1;
				};
			};

			if ((_vehicle distance2d (getMarkerPos "chop_shop_area")) < 300 && (_spawnTime < serverTime - 300)) then {
				[[0,1], "The shipping vehicle has not left the chop shop. Move it outside the zone in 20 seconds or this vehicle will self destruct."] remoteExec ["life_fnc_broadcast", allPlayers select {((getPlayerUID _x) in _robberPIDs)}];
				uiSleep 20;
				if (_vehicle distance2d (getMarkerPos "chop_shop_area") < 300) then {
					_vehicle setDamage 1;
				};
			};

			if ((surfaceIsWater position _vehicle) && ((getPosASL _vehicle select 2) <= 0)) then {

				[[0,1], "Get the vehicle out of the water or the cargo will explode. You have 30 seconds."] remoteExec ["life_fnc_broadcast", crew _vehicle];

				uiSleep 30;
				if (isNull _vehicle) exitWith {};

				if ((surfaceIsWater position _vehicle) && ((getPosASL _vehicle select 2) <= 0)) then {
					_vehicle setDamage 1;
				};
			};
		};
	};
};

// Notify they of how much time they have
["The shipment has arrived. You have 30 minutes to deliver the stolen cargo.", "basic"] remoteExec ["life_fnc_handleMessage", _robbers];

// Start tracking for cops and civilians
[_convoyTransport, _level] spawn {
	private _vehicle = _this select 0;
	private _level = _this select 1;

	if !(_level in [0, 1, 2]) exitWith {};
	if (isNull _vehicle) exitWith {};

	private _delay = 0;

	private _vehicleMarker = createMarkerLocal ["life_convoy_tracker", getPos _vehicle];
	_vehicleMarker setMarkerColorLocal "ColorRed";
	_vehicleMarker setMarkerTypeLocal "mil_dot";
	_vehicleMarker setMarkerText "Stolen Transport Vehicle";

	private _delay = switch (_level) do {
		case 0: {60};
		case 1: {30};
		case 2: {10};
	};

	while { (alive _vehicle) && (SRV_convoy_status select 0) } do {
		"life_convoy_tracker" setMarkerPos (getPos _vehicle);
		uiSleep _delay;
	};

	deleteMarker "life_convoy_tracker";
};

// Create dropoff points
for "_i" from 0 to ((count life_convoy_markers) - 1) do {
	private _marker = createMarker [format ["life_convoy_%1", _i], (life_convoy_markers select _i) select 1];
	_marker setMarkerColorLocal "ColorOrange";
	_marker setMarkerTypeLocal "hd_end";
	_marker setMarkerText ((life_convoy_markers select _i) select 0);
};

waitUntil {uiSleep 3; (!(alive _convoyTransport) || !(SRV_convoy_status select 0) || !(_startTime > serverTime - 2700));};

if !(_startTime > serverTime - 1800) then {
	// Notify that they ran out of time
	["The stolen shipment was not delivered in time.", "basic"] remoteExec ["life_fnc_handleMessage", [civilian, west]];

		// Reward cops
		private _cops = (call life_fnc_eventCops) select {(_x distance (getMarkerPos "Respawn_west") > 800) && ((_x distance getPos _convoyTransport) < 2000)};
		private _robbers = allPlayers select {alive _x && (_x distance getPos _convoyTransport) <= 200 && side _x isEqualTo civilian && !(_x getVariable ["ga_restrained", false])};
		private _robberCount = count _robbers;
		private _copCount = count _cops;
		private _copPayout = 5000; // * _robberCount * _copCount;

		if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0)) then {
			[2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
			[[0, 1], format ["You received $%1 for stopping the Altis Shipping Convoy.", [_copPayout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
		};

		{
			[_x, 75, true] remoteExec ["life_fnc_addPrestige", _x];
		} forEach (call life_fnc_eventCops);
} else {
	if (alive _convoyTransport) then {
		["The shipment stolen from Altis Shipping was delivered.", "basic"] remoteExec ["life_fnc_handleMessage", [civilian, west]];

		[150, true] remoteExec ["life_fnc_addInfamy", _robbers];

		// Consolation prestige for cops even though the shipment was delivered
		{
			[_x, 40, true] remoteExec ["life_fnc_addPrestige", _x];
		} forEach (call life_fnc_eventCops);
	} else {
		["The rebels failed to deliver the stolen shipment.", "basic"] remoteExec ["life_fnc_handleMessage", [civilian, west]];
	}
};

SRV_convoy_status set [0, false];
SRV_convoy_status set [1, serverTime];
SRV_convoy_status set [2, -1];
publicVariable "SRV_convoy_status";

SRV_lastRobbery = serverTime;
publicVariable "SRV_lastRobbery";

"life_convoy_start" setMarkerText "Altis Shipping (Elevated Security)";
"life_convoy_start" setMarkerColor "ColorOrange";

// Delete dropoff points
for "_i" from 0 to ((count life_convoy_markers) - 1) do {
	deleteMarker (format ["life_convoy_%1", _i]);
};

// Delete Transport
if (!(isNull _convoyTransport) && (alive _convoyTransport)) then {
	deleteVehicle _convoyTransport;
};

// Delete Escort. Will stay for 3  minutes 10 seconds after event ends.
if !(isNull _convoyEscort) then {
	[_convoyEscort] spawn {

		private _vehicle = _this select 0;

		uiSleep 120;

		// 1 minute notification
		if (isNull _vehicle) exitWith {};
		[[0,1], "This escort vehicle will self destruct in 1 minute"] remoteExec ["life_fnc_broadcast", crew _vehicle];

		uiSleep 60;

		// 10 second notification
		if (isNull _vehicle) exitWith {};
		[[0,1], "This escort vehicle will self destruct in 10 seconds"] remoteExec ["life_fnc_broadcast", crew _vehicle];

		uiSleep 10;

		if !(isNull _vehicle) then {deleteVehicle _vehicle;};
	};
};

uiSleep (30 * 60);

"life_convoy_start" setMarkerText "Altis Shipping";
"life_convoy_start" setMarkerColor "ColorWEST";
