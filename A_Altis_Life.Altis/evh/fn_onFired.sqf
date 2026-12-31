// File: fn_onFired.sqf
// Author: Tonic
// Description: Handles various different ammo types being fired.

params [
	["_unit", objNull, [objNull]],
	"_weapon",
	"_muzzle",
	"_mode",
	["_ammo", "", [""]],
	"_magazine",
	["_projectile", objNull, [objNull]],
	"_vehicle"
];

if (life_isHealing) then {
	life_isHealing = false;
};

if ((side _unit isEqualTo independent) && !("Chem" in _ammo || "Smoke" in _ammo) && ((call life_adminLevel) <= 1)) then {deleteVehicle _projectile;};

// Restrained people don't get to shoot
if ((_unit getVariable ["ga_restrained", false]) || (_unit getVariable ["ga_civRestrained", false]) || (_unit getVariable ["ga_downed", false]) || life_passiveModeJIP) then {
	deleteVehicle _projectile;
};

// Halloween Event
if ((_unit inArea "graveyardshift1") && ((SRV_adminEvent select 2) isEqualTo 4)) then {
	deleteVehicle _projectile;
	[true] spawn life_fnc_holsterWeapon;
	50 cutText ["The 2020 Asylum Halloween event has strict security stopping you from doing that!", "PLAIN", 1];
};

// Gang Fort Safezones
if (!isNil "SRV_tempGangRebel" && {_unit inArea "gangf_rebel_c_0" || _unit inArea "gangf_rebel_c_1"}) exitWith {
	50 cutText ["You cannot shoot in this Rebel Outpost!", "PLAIN", 1];
	deleteVehicle _projectile;
};

// Domination Event - rebel safezones
if ((call life_fnc_isDominationActive) && ([_unit] call life_fnc_inDomSafezone)) then {
	deleteVehicle _projectile;
	50 cutText ["Domination has strict security within the safezone rebel, don't shoot!", "PLAIN DOWN", 1];
};

// Domination Event - armed planes
if (_weapon isEqualTo "LMG_RCWS" && !(getPos _unit inPolygon life_dominationPoly)) then {
	deleteVehicle _projectile;
	50 cutText ["This armed plane can only be shot inside the warzone!", "PLAIN DOWN", 1];
};

// Domination Event - nuketown
if ((call life_fnc_isDominationActive) && (player distance2D (getMarkerPos "nuketown") <= 100) && !(getPlayerUID player in SRV_dominationGulagPlayers)) then {
	deleteVehicle _projectile;
	[true] spawn life_fnc_holsterWeapon;
	50 cutText ["Only Gulag participants can shoot!", "PLAIN", 1];
};

// Domination ended
if ((ASY_Server isEqualTo 2) && (SRV_dominationData isEqualTo [])) exitWith {
	deleteVehicle _projectile;
};

if ((primaryWeapon player != "arifle_sdar_F") && {((player modelToWorld (player selectionPosition "leftuplegroll")) select 2) < -0.35}) exitWith {
	deleteVehicle _projectile;
};

if (_vehicle isEqualTo "I_Plane_Fighter_04_F") exitWith {
	deleteVehicle _projectile;
};

if (_vehicle isEqualTo "I_APC_Wheeled_03_cannon_F" && !(getPos _unit inPolygon life_polygonDomination)) exitWith {
	deleteVehicle _projectile;
};

if  (_unit distance2D (getMarkerPos "courtroom") < 150) exitWith {
	deleteVehicle _projectile;
	50 cutText ["The Court room has strict security, stopping you from doing that!", "PLAIN", 1];
};

if (getPos _unit inPolygon life_polygonDomination) then {
	private _type = typeOf _projectile;
	if (!(isNull _vehicle)  && _vehicle != objNull) then {
		private _vehicleStrifedom = (["getVehicleRowParsed", "", typeOf _vehicle] call life_fnc_vehicleConfig) select 3;
		if ("strifedom_car" in _vehicleStrifedom) then {
			[_projectile] spawn {
				private _proj = _this select 0;

				// Continuously track the projectile's position
				while {alive _proj} do {
					// Check if it enters the safe zone
					if (_proj inArea "gangf_rebel_c_0" || _proj inArea "gangf_rebel_c_1" || !(getPos _proj inPolygon life_polygonDomination)) then {
						deleteVehicle _proj; // Remove the projectile
					};
					sleep 0.05; // Check every 50ms
				};
			};
		};
	};

	private _domWeapons = ["launch_O_Vorona_brown_F", "launch_O_Vorona_green_F", "launch_MRAWS_green_F", "launch_MRAWS_olive_F", "launch_MRAWS_sand_F", "launch_NLAW_F", "launch_Titan_short_F", "launch_O_Titan_short_ghex_F", "launch_I_Titan_short_F", "launch_B_Titan_short_F", "launch_B_Titan_short_tna_F", "srifle_DMR_04_F", "srifle_DMR_04_Tan_F", "srifle_DMR_02_F", "srifle_DMR_02_camo_F", "srifle_DMR_02_sniper_F", "srifle_DMR_05_blk_F", "srifle_DMR_05_hex_F", "srifle_GM6_F", "srifle_GM6_camo_F", "srifle_GM6_ghex_F", "srifle_LRR_F", "srifle_LRR_camo_F", "srifle_LRR_tna_F"];  // scared these might cause clientside lag -> "MMG_01_hex_F", "MMG_01_tan_F", "MMG_02_black_F", "MMG_02_camo_F", "MMG_02_sand_F"];
	if (_weapon in _domWeapons) then {
		[_projectile] spawn {
			private _proj = _this select 0;

			// Continuously track the projectile's position
			while {alive _proj} do {
				// Check if it enters the safe zone
				if (_proj inArea "gangf_rebel_c_0" || _proj inArea "gangf_rebel_c_1" || !(getPos _proj inPolygon life_polygonDomination)) then {
					deleteVehicle _proj; // Remove the projectile
				};
				sleep 0.05; // Check every 50ms
			};
		};
	};
};

//Admin Event Spawn
if ((life_adminCircle select 0) && (life_adminCircle select 1) && (_unit distance2D (getMarkerPos "event_marker1") < 150)) exitWith {
	deleteVehicle _projectile;
	50 cutText ["You can't shoot in the event safe-zone", "PLAIN", 1];
};

if (((position _unit inPolygon life_athiraCasino) || (position _projectile inPolygon life_athiraCasino)) && {playerSide != west}) exitWith {
	deleteVehicle _projectile;

	[] spawn {
		private _asy_player = player;
		if (currentWeapon player != "") then {
			_asy_player setAmmo [currentWeapon player, 0];
		};

		50 cutText ["The Casino has strict security, stopping you from doing that!", "PLAIN", 1];
	};
};

if ((_unit distance2D (getMarkerPos "casino_marker") < 350) && {playerSide != west}) exitWith {
	deleteVehicle _projectile;

	[] spawn {
		private _asy_player = player;
		if (currentWeapon player != "") then {
			_asy_player setAmmo [currentWeapon player, 0];
		};
		50 cutText ["Guns are not allowed on the Casino property!", "PLAIN", 1];
	};
};

if ((SRV_dominationEvent select 0) && {_unit inPolygon life_polygonDomination}) then {
	if (typeOf (vehicle _unit) in ["O_LSV_02_armed_F", "I_C_Offroad_02_LMG_F", "B_G_Offroad_01_armed_F", "O_T_LSV_02_armed_black_F"]) then {
		deleteVehicle _projectile;
		50 cutText ["Armed vehicles are not allowed in the Domination zone!", "PLAIN", 1];
	};

	if (currentWeapon player isEqualTo "launch_RPG7_F") then {
		deleteVehicle _projectile;
		50 cutText ["RPGs are not allowed in the Domination zone!", "PLAIN", 1];
	};
};

// delete anything "fired" when player is in prison; prevent grenades from being thrown in case one is still somehow picked up
if ((life_is_arrested select 0) isEqualTo 1) then {
	deleteVehicle _projectile;
};
//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
//if (ASY_Server isEqualTo 2) then {deleteVehicle _projectile;};
