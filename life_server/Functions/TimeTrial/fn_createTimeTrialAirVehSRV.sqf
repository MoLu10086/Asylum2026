// File: fn_createTimeTrialAirVehSRV.sqf
// Author:
// Description: Creates a server-sided spawn script for aircraft to use during an air time trial

params [
	["_playerObj", objNull, [objNull]],
	["_className","",[""]],
	["_position",[],[[]]],
	["_direction",-1,[0]]
];

if (_className isEqualTo "" || _position isEqualTo [] || _direction isEqualTo -1) exitWith {};

private _aircraft = _className createVehicle _position;
[_aircraft] call life_fnc_clearVehicleAmmo;
_aircraft enableRopeAttach false;
_aircraft enableVehicleCargo false;
_aircraft setVariable ["ga_airTimeTrialVehicle", true, true];
_aircraft setVariable ["ga_vehOwners", [[getPlayerUID _playerObj, "Air Time Trial Vehicle"]], true];
_aircraft setVariable ["ga_canChop", false, true];
_aircraft setVariable ["ga_vcap", 1, true];
_aircraft setVariable ["ga_defaultMass", getMass _aircraft, true];

clearWeaponCargo _aircraft;
clearMagazineCargo _aircraft;

[_aircraft] call TON_fnc_igiInit;

[_aircraft, _playerObj] spawn {
    params ['_aircraft', '_playerObj'];
	waitUntil {uiSleep 2; (isNull _aircraft) || !(_playerObj getVariable["ga_airTimeTrialActive", false])};
	if !(isNull _aircraft) then {
		_aircraft setFuel 0;
		["Your time trials aircraft will self destruct in 20 seconds, if you are still in the aircraft then leaving it is advised", "shortwarning"] remoteExec ["life_fnc_handleMessage", _playerObj];
		uiSleep 10;
		["Your time trials aircraft will self destruct in 10 seconds, if you are still in the aircraft then leaving it is advised!", "shortwarning"] remoteExec ["life_fnc_handleMessage", _playerObj];
		uiSleep 10;
		deleteVehicle _aircraft;
	};
};

for "_i" from 0 to 5 do {
	_aircraft setObjectTextureGlobal [_i,'#(argb,8,8,3)color(0,0,1,1)'];
};
