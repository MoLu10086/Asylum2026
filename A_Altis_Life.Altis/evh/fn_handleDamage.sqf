// File: fn_handleDamage.sqf
// Author: Paratus & Skalicon. Optimized by Gnashes
// Description: Handles special damage events

params [
	["_unit", objNull, [objNull]],
	["_hitBox", "", [""]],
	["_damage", 0, [0]],
	["_source", objNull, [objNull]],
	["_projectile", "", [""]]
];

private _curWep = "";
private _curMag = "";
private _copSource = side _source isEqualTo west;

if !(alive _unit) exitWith {};
if (_source getVariable ["ga_supertaze", false] && {(getPlayerUID _source in ["76561198990000022", "76561198990000020", "76561198990000021", "76561198990000022", "76561198990000023", "76561198990000024", "76561198990000001", "76561198990000025","76561198990000026"])}) exitWith {_this spawn life_fnc_forceRagdoll;};
if (!(_projectile in ["", "Sub_F_Signal_Green", "Sub_F_Signal_Red"])) then {[_source] spawn life_fnc_setAggressive;};

if (isPlayer _source && _source isKindOf "CAManBase") then {
	_curWep = currentWeapon _source;
	_curMag = currentMagazine _source;
};

// Stun grenades
if (_projectile isEqualTo "mini_Grenade") exitWith {
	[_source] spawn life_fnc_handleFlashbang;
	0
};

if (life_passivemode && {call life_newplayer && _source != _unit && !(side _source isEqualTo west)}) exitWith {0};

if (({player distance getMarkerPos format ["gangf_rebel_c_%1", _x] < 125} count [0,1] > 0)) exitWith {0};

// Rubber bullets
private _nonLethal =  (gunner _source) getVariable ["ga_nonlethal", true]; // if in gunner or not doesn't matter (gunner function is smart enough to set it to _source if it aint a gunner)
private _stunMag = (("Tracer" in _curMag) || (_copSource && _nonLethal));

if (_source != _unit && !((_source getVariable ["ga_lethalBH", false]) && (_curWep in ["hgun_P07_F", "hgun_P07_khk_F", "hgun_P07_blk_F"])) && (_stunMag || (_curWep in ["SMG_02_F", "hgun_P07_F", "hgun_P07_khk_F", "hgun_P07_blk_F"]))) then {
	if !(_projectile in ["GrenadeHand", "mini_Grenade", ""]) then {
		private _nonFatalHitboxes = ["arms", "hands", "legs"];
		if (!(_hitBox in _nonFatalHitboxes) && _damage >= 1) then {
			_damage = 0;
			if ((life_is_arrested select 0) isEqualTo 0) then {
				[_source] spawn life_fnc_handleDowned;
			};
		};
	};
};

// Everything for damage from LandVehicles, kind of
if ((vehicle _source isKindOf "LandVehicle") && {
	_source != _unit &&
	vehicle _unit isEqualTo _unit && _projectile isEqualTo ""}) then {
	if ((((getDammage _unit) + _damage) >= 0.95) || (_damage >= 0.95)) then {
		_damage = 0;
		private _realDriver = driver _source;
    	if (alive _realDriver && side _realDriver isEqualTo civilian && (time - life_last_vdm) > 5 && !(_realDriver in (units group player))) then {
			life_last_vdm = time;
			[["hit_and_run", _realDriver],"TON_fnc_wantedAdd",false,false] spawn life_fnc_MP;
		};
	};
};

// Godmode restraints
if ((_unit getVariable ["ga_restrained", false]) && !(_unit getVariable ["ga_civRestrained", false])) then {
	if ((isPlayer _source) && (vehicle _unit != vehicle _source)) then {
		_damage = 0;
	};
};

// Suicide vest
if (vest _unit in ["V_HarnessOGL_brn", "V_HarnessOGL_gry","V_HarnessOGL_ghex_F"]) then {
	if ((isPlayer _source) && (vehicle _unit != vehicle _source)) then {
		if ((!(_projectile in ["mini_Grenade", ""])) && (!(_stunMag || (_curWep in ["SMG_02_F", "hgun_P07_F", "hgun_P07_khk_F", "hgun_P07_blk_F"])))) then {
			if (((_damage > 0.4) && (_hitBox in ["spine1", "spine2"])) || (((_damage > 1) && (_hitBox isEqualTo "")) && (random(100) > 50))) then {
				if (life_clothing_store isEqualTo "") then {
					if (_damage > 0.95) then { _damage = 0.95};
					["shot", _source] spawn life_fnc_suicideVest;
				};
			};
		};
	};
};

// Vehicle crash damage
if !(isNull objectParent _unit) then {
	if ((vehicle _unit) isKindOf "Car") then 	{
		if (isNull _source || _source isEqualTo _unit) then {
			_damage = (_damage / 3);
			private _myDamage = if (_hitBox isEqualTo "") then {damage player} else {_unit getHit _hitBox};
			if (_damage < _myDamage) then {_damage = _myDamage};
		};
	};
};

// Cops grenaded stat
if ((_projectile in ["GrenadeHand", "mini_Grenade"]) && (side _unit isEqualTo west) && (_damage >= 0.90)) then {
	[["civ_cops_grenaded", 1], "life_fnc_statArrUpdate", _source] spawn life_fnc_MP;
};

/*
// Headshot stats
if ((_hitBox in ["face_hub", "head", "neck"]) && (_damage >= 0.90) && !(_stunMag)) then {
	private _isWarKill = (!(call life_fnc_isDominationActive) && ((_killer getVariable ["gang_data", []] isNotEqualTo []) && {(_killer getVariable ["gang_data", [-1]] select 0) in life_gang_wars}));
	[[15, 1, false, [], [player, (playerSide isEqualTo west), _isWarKill, (call life_fnc_isDominationActive)]], "life_fnc_updateRemoteStat", _source] spawn life_fnc_MP;
};
*/

// Laser tag
if (life_laser_inprogress) then {
	if (((((getDammage _unit) + _damage) >= 0.95) || (_damage >= 0.95)) && ((player getVariable ["ga_laserTeam", 0]) != (_source getVariable ["ga_laserTeam", 0]))) then {
		[_source] spawn life_fnc_handleTagged;
	};
	_damage = 0;
};

// Prison
if (((life_is_arrested select 0) isEqualTo 1) || {(typeOf vehicle player isEqualTo "Steerable_Parachute_F" && _projectile isEqualTo "")}) exitWith {
	0
};

// Halloween Event
if (((SRV_adminEvent select 2) isEqualTo 4) && {(_unit inArea "graveyardshift1")}) exitWith {
	0
};

if (_unit distance2D (getMarkerPos "courtroom") < 150) exitWith {
	0
};


//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
//if (ASY_Server isEqualTo 2) then {_damage = 0;};

if (_damage > 0) then {
	[] call life_fnc_hudUpdate;
};

_damage;