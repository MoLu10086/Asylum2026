// File: fn_createVehicleLocal
// Author: Poseidon
params [
	["_className","",[""]],
	["_position",[],[[]]],
	["_direction",0,[0,[]]],
	["_code","",[""]]
];

if (_className isEqualTo "" || _position isEqualTo []) exitWith {};

private _vehicle = if (isServer && isDedicated) then {
	_className createVehicle [random 100, random 100, random 100];
} else {
	if (_code isEqualTo "") then {
		createSimpleObject [_className, [random 100, random 100, random 100], true];
	} else {
		_className createVehicleLocal [random 100, random 100, random 100];
	};
};

waitUntil {!isNull _vehicle};

clearBackpackCargo _vehicle;
clearWeaponCargo _vehicle;
clearMagazineCargo _vehicle;
clearItemCargo _vehicle;

if (isServer && isDedicated) then {
	_vehicle enableSimulation true;
} else {
	_vehicle enableSimulation false;
};

if (_vehicle isKindOf "CAManBase") then {
	removeAllWeapons _vehicle;
	_vehicle switchMove "AmovPercMstpSnonWnonDnon";
};

_vehicle allowDamage false;

if (_direction isEqualType []) then {
	_vehicle setVectorDirAndUp _direction;
} else {
	_vehicle setDir _direction;
};

_vehicle setPosATL _position;

if !(_code isEqualTo "") then {
	private _asy_code = _code;
	_vehicle spawn (compile _asy_code);
};

_vehicle;
