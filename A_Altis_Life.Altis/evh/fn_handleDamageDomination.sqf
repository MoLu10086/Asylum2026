// File: fn_handleDamageDomination.sqf

params [
	["_unit", objNull, [objNull]],
	["_hitBox", "", [""]],
	["_damage", 0, [0]],
	["_source", objNull, [objNull]],
	["_projectile", "", [""]]
];

if !(alive _unit) exitWith {};
if (SRV_dominationData isEqualTo []) exitWith {0};

private _dominationActive = call life_fnc_isDominationActive;

if (_dominationActive && (player distance2D (getMarkerPos "nuketown") <= 100) && !((getPlayerUID player) in SRV_dominationGulagPlayers)) then {
	deleteVehicle _projectile;
	[true] spawn life_fnc_holsterWeapon;
	50 cutText ["Only Gulag participants can shoot!", "PLAIN", 1];
};

if (_unit getVariable ["ga_dominationJug", false]) exitWith {
	if (rating _source isNotEqualTo -10000) then {
		_source addRating -10000;
	};

	if ((animationState _unit) isNotEqualTo "unconscious") then {
		_oldDamage = damage _unit;
		(_oldDamage + ((_damage - _oldDamage) / 120))
	} else {
		damage _unit
	};
};

private _sourceVehicle = vehicle _source;
private _unitVehicle = vehicle _unit;

// Everything for damage from LandVehicles, kind of
if ((_sourceVehicle isKindOf "LandVehicle") && {(_source != _unit) && ((driver _sourceVehicle) isEqualTo _source) && (_unitVehicle isEqualTo _unit)}) then {
	if ((((damage _unit) + _damage) >= 0.95) || (_damage >= 0.95)) then {
		_damage = 0;
	};
};

// Vehicle crash damage
if !(isNull objectParent _unit) then {
	if (_unitVehicle isKindOf "Car") then 	{
		if (isNull _source || _source isEqualTo _unit) then {
			_damage = (_damage / 2.4);
			private _myDamage = if (_hitBox isEqualTo "") then {damage player} else {_unit getHit _hitBox};
			if (_damage < _myDamage) then {_damage = _myDamage};
		};
	};
};

private _sourceWeapon = "";

if ((isPlayer _source) && (_source isKindOf "CAManBase")) then {
	_sourceWeapon = currentWeapon _source;
};

if (([_unit] call life_fnc_inDomSafezone) || (_sourceWeapon isEqualTo "LMG_RCWS" && !(getPos _unit inPolygon life_dominationPoly))) exitWith {
	0
};

if (_damage > 0) then {
	[] call life_fnc_hudUpdate;
};

_damage;