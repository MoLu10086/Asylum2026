// File: fn_createTimeTrialVehSRV.sqf
// Author: ObiWoki
// Creates a simple server sided spawn script for vehicles to use during a time trial
params [
	["_playerObj", objNull, [objNull]],
	["_className","",[""]],
	["_position",[],[[]]],
	["_direction",-1,[0]]
];

if (_className isEqualTo "" || _position isEqualTo [] || _direction isEqualTo -1) exitWith {};

private _vehicle = _className createVehicle _position;
[_vehicle] call life_fnc_clearVehicleAmmo;
_vehicle enableRopeAttach false;
_vehicle enableVehicleCargo false;
_vehicle setVariable ["ga_timeTrialVehicle", true, true];
_vehicle setVariable ["ga_vehOwners", [[getPlayerUID _playerObj, "Time Trial Vehicle"]], true];
_vehicle setVariable ["ga_canChop", false, true];
_vehicle setVariable ["ga_vcap", 1, true];
_vehicle setVariable ["ga_defaultMass", getMass _vehicle, true];

clearWeaponCargo _vehicle;
clearMagazineCargo _vehicle;

[_vehicle] call TON_fnc_igiInit;

[_vehicle, _playerObj] spawn {
    params ['_vehicle', '_playerObj'];
	waitUntil {uiSleep 2; (isNull _vehicle) || !(_playerObj getVariable["ga_timeTrialActive", false])};
	if !(isNull _vehicle) then {
		_vehicle setFuel 0;
		["Your time trials car will self destruct in 20 seconds, if you are still in the vehicle then leaving it is advised", "shortwarning"] remoteExec ["life_fnc_handleMessage", _playerObj];
		uiSleep 10;
		["Your time trials car will self destruct in 10 seconds, if you are still in the vehicle then leaving it is advised!", "shortwarning"] remoteExec ["life_fnc_handleMessage", _playerObj];
		uiSleep 10;
		deleteVehicle _vehicle;
	};
};

if (_className == "C_Hatchback_01_sport_F") then {
	_vehicle setObjectTextureGlobal [0,'images\timetrialHatchback.jpg'];
} else {
	for "_i" from 0 to 5 do {
		_vehicle setObjectTextureGlobal [_i,'#(argb,8,8,3)color(1,0,0,1)'];
	};
};
