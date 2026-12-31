// File: fn_handleVehicleDamage.sqf
// Author: Paratus edited by Infamous
// Description: Handles special damage events, edited by infamous to include hitpoint protection

params ["_unit", "_selection", "_damage", "_source", "_projectile", "_hitIndex", "_instigator", "_hitPoint", "_directHit", "_context"];

private _heavyVehicles = [
	"O_Heli_Light_02_unarmed_F",
	"O_Heli_Transport_04_F",
	"O_Heli_Transport_04_bench_F",
	"B_MRAP_01_F",
	"I_MRAP_03_F",
	"O_MRAP_02_F",
	"B_Truck_01_box_F",
	"B_Truck_01_transport_F",
	"B_Truck_01_fuel_F",
	"B_T_Truck_01_covered_F",
	"I_Heli_Transport_02_F",
	"B_Heli_Transport_01_F",
	"B_Heli_Transport_01_camo_F"
];

// vehicle hitpoint damage protection
private _protectedVehicles = ["lsv"]; // lsv = qilin

{
	// get the model info
    private _info = getModelInfo _unit;

	// check if the model name matches
    if (_x in (_info select 0)) then {

		// set damage first time
		{
			if ("fuel" in _x || "hull" in _x || "body" in _x) then {
				_unit setHitIndex [_forEachIndex, 0];
			};
		} forEach (getAllHitPointsDamage _unit select 0);

		// secondary check because sometimes eventhandlers dont handle events properly (script fail)
		if (((_unit getHitIndex 4) > 0) || ((_unit getHitIndex 5) > 0)) then {
			_unit setHitIndex [4, 0];
			_unit setHitIndex [5, 0];
		};
    };
} forEach _protectedVehicles;


if (_unit isEqualTo "I_APC_Wheeled_03_cannon_F" && {_projectile in ["R_PG7_F", "ammo_Penetrator_PG7"]}) then { _damage = 5000 };

if (_projectile isNotEqualTo "") then {
	if (!(isNull _unit) && !(call life_fnc_isDominationActive)) then {
		if (local _unit) then {[_source] spawn life_fnc_setAggressive} else {[[_source],"life_fnc_setAggressive",_unit,false,false] spawn life_fnc_MP;};
	};
};

if (_hitBox isNotEqualTo "?") then {
	private _oldDamage = if (_hitBox isEqualTo "") then { damage _unit } else { _unit getHit _hitBox };
	if !(isNil "_oldDamage") then {
		if (isNull _source && _projectile isEqualTo "") exitWith {
			private _scale = if (_hitBox select [0,5] == "wheel") then {0.15} else {0.35};
			_damage = ((_damage - _oldDamage) * _scale) + _oldDamage;
		};
	};
};

if (_projectile isEqualTo "mini_Grenade") then { _damage = 0; };

if (_hitBox isEqualTo "palivo") then { _damage = _damage / 3 };

// Stats and quest
if ((_projectile in ["R_PG7_F"]) && !(_unit getVariable ["ga_vehRpged", false]) && (alive _unit)) then {
    _unit setVariable ["ga_vehRpged", true, true];
    [_unit] spawn{
        params ["_unit"];
        uiSleep 3;
        _unit setVariable ["ga_vehRpged", false, true];
    };
    [["rpg_vehhits", 1], "life_fnc_statArrUpdate", _source] spawn life_fnc_MP;
};

// Domination check
private _damage = if ([_unit] call life_fnc_inDomSafezone) then {0} else {_damage};

_damage;
