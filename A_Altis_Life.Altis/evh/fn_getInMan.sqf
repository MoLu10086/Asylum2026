// File: fn_getInMan.sqf

params ["_unit", "_role", "_vehicle", "_turret"];

if ((_role isEqualTo "driver") && !(call life_fnc_isDominationActive)) then {
	[_vehicle, 900] call life_fnc_setVehicleIdle;
};

[] call life_fnc_updateViewDistance;

if (life_vehicleChatSwitch) then {
	if (isNil "life_previousChatChannel") then {
		life_previousChatChannel = currentChannel;
	};
	setCurrentChannel 4;
};

if !(isNull life_holding_barrel) then {[] call life_fnc_dropOil};
if ((life_is_arrested select 0) isEqualTo 1) exitWith {moveOut player;};
if (player getVariable ["ga_surrendered", false]) exitWith {moveOut player;};
if (playerSide isEqualTo civilian && {_vehicle getVariable ["ga_side",""] == "med"}) exitWith {
	if (_vehicle isKindOf "Air") then {_vehicle enableCopilot false;};
	if (driver _vehicle isEqualTo player || ([player] call life_fnc_isUnitCopilot)) then {
		moveOut player;
		["Only trained Medical and Fire personnel are able to operate this vehicle!","basic"] spawn life_fnc_handleMessage;
	};
};

if ((playerSide isEqualTo independent) && ((_vehicle getVariable ["ga_side", ""] == "civ"))) exitWith {
	if (_vehicle isKindOf "Air") then {_vehicle enableCopilot false;};
	if (driver _vehicle isEqualTo player || ([player] call life_fnc_isUnitCopilot)) then {
		moveOut player;
		["You are not allowed to drive Civilian vehicles!","basic"] spawn life_fnc_handleMessage;
	};
};

private _holdingFlag = (life_dominatonCTF param [0, false]);
private _ctfFlag = (life_dominatonCTF param [1, objNull]);
private _isFrit = typeOf _vehicle isEqualTo "O_MRAP_02_F";
if (_holdingFlag && !isNull _ctfFlag && (call life_fnc_isDominationActive)) then {
	if !(_isFrit) then {
		moveOut player;
		["You must be in an ifrit to hold a flag!", "basic"] spawn life_fnc_handleMessage;
	} else {
		SRV_dominationCTF attachTo [_vehicle, [0, -4.6, -2.5]];
	};
};

if ((_vehicle getVariable ["ga_mentalTruck", false]) && (_vehicle getVariable ["ga_mentalCarLocked", true])) exitWith {
	moveOut player;
	["The Mental Asylum Truck can't be driven whilst the tomb is locked, slacker!", "basic"] spawn life_fnc_handleMessage;
};

if ((_vehicle getVariable ["ga_mobileHeadQuartersTruckLocked", false])) exitWith {
	moveOut player;
	["The mobile headquarters can not be moved whilst it is deployed", "basic"] spawn life_fnc_handleMessage;
};

if ((_vehicle getVariable ["ga_timeTrialVehicle", false]) && (_vehicle getVariable ["ga_vehOwners", []]) isNotEqualTo []) then {
	if (((_vehicle getVariable ["ga_vehOwners", []] param [0]) param [0]) != getPlayerUID player) exitWith {
		moveOut player;
		["This is not your time trial vehicle! Get your own!", "basic"] spawn life_fnc_handleMessage;
	};
	if (((_vehicle getVariable ["ga_vehOwners", []] param [0]) param [0]) == getPlayerUID player && !(player getVariable ["ga_timeTrialActive", false])) exitWith {
		moveOut player;
		["You have already finished or failed your time trial, this vehicle is in a 'destructive' state", "basic"] spawn life_fnc_handleMessage;
	};
};

if ((_vehicle getVariable ["ga_airTimeTrialVehicle", false]) && (_vehicle getVariable ["ga_vehOwners", []]) isNotEqualTo []) then {
	if (((_vehicle getVariable ["ga_vehOwners", []] param [0]) param [0]) != getPlayerUID player) exitWith {
		moveOut player;
		["This is not your air time trial aircraft! Get your own!", "basic"] spawn life_fnc_handleMessage;
	};
	if (((_vehicle getVariable ["ga_vehOwners", []] param [0]) param [0]) == getPlayerUID player && !(player getVariable ["ga_airTimeTrialActive", false])) exitWith {
		moveOut player;
		["You have already finished or failed your air time trial, this aircraft is in a 'destructive' state", "basic"] spawn life_fnc_handleMessage;
	};
};

if (life_inEvent && !((typeOf _vehicle) isEqualTo "Steerable_Parachute_F")) exitWith {
	moveOut player;
	["You cannot enter vehicles during an admin event.", "basic"] spawn life_fnc_handleMessage;
};

// Kick out player doing actions
if (life_action_in_use) exitWith {
	moveOut player;
	["You can't get in while doing something else!", "basic"] spawn life_fnc_handleMessage;
};

// Tractor farming
if (typeOf _vehicle isEqualTo "C_Tractor_01_F") then {[_vehicle] spawn life_fnc_tractorMine;};

// Heli + gold bars
if (_vehicle isKindOf "Air" && life_inv_goldbar > 0 && !((player getVariable ["ga_restrained", false]) && !(player getVariable ["ga_civRestrained", false]))) then {
	moveOut player;
	["You may not enter an air vehicle while carrying gold bars. They're too heavy!", "basic"] spawn life_fnc_handleMessage;
};

// Heli pilot helmet check
if (headgear player == "H_PilotHelmetHeli_O" && !(_vehicle isKindOf "Air")) exitWith {
	removeHeadgear player;
};

if (_vehicle getVariable ["ga_EngineDisabled",false]) then {
_vehicle setHit [getText (configfile >> "CfgVehicles" >> typeOf _vehicle >> "HitPoints" >> "HitEngine" >> "name"), 1];
};

// For ejecting players on vehicle death
_vehicle addEventHandler ["Killed", {
  params ["_vehicle"];
  [_vehicle] spawn{
  	params ["_vehicle"];
  	waitUntil {uiSleep 1; (speed _vehicle isEqualTo 0) && !(alive _vehicle)};

	uiSleep 5;

  	if (life_corpse in (crew _vehicle)) then {
  	  life_corpse moveOut _vehicle;
  	};
  };
}];


// Distance drove stat
[_vehicle] spawn{
	params ["_vehicle"];
	private _metersDrove = 0;

	while {!(isNull _vehicle) && (alive _vehicle) && (player in (crew _vehicle)) && !(life_isDead)} do {
		private _startPos = (getPosATL _vehicle);

		uiSleep 1;
		if ((isNull _vehicle) || !(alive _vehicle) || !(player in (crew _vehicle)) || (life_isDead)) exitWith {};

		private _endPos = (getPosATL _vehicle);
		_metersDrove = _metersDrove + (_startPos distance2D _endPos);
	};

	// On exit
	if (_metersDrove isNotEqualTo 0) then {
		["distancedrove", _metersDrove] call life_fnc_statArrUpdate;
	};
};

life_dynamicMap_lastVehicle = _vehicle;
[_vehicle] spawn life_fnc_dynamicMapVehicleFix;
