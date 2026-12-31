// File: fn_ambientAnim.sqf
// Author: Warka & Mr. Slick
// Description: Modified version of BIS_fnc_ambientAnim

params [
	["_unit", objNull, [objNull]],
	["_animset", "STAND", [""]],
	["_gear", "RANDOM", [""]],
	["_forcedSnapPoint", objNull, [objNull]],
	["_interpolate", false, [true]],
	["_attach", true, [true]]
];

private ["_unit", "_animset", "_gear", "_anims", "_anim", "_linked", "_xSet", "_azimutFix", "_interpolate", "_canInterpolate", "_attach"];
private ["_attachOffset", "_attachObj", "_attachSpecsAuto", "_attachSpecs", "_attachSnap", "_noBackpack", "_noWeapon", "_randomGear", "_weapon", "_forcedSnapPoint", "_params"];

if (isNull _unit) exitWith {};
if (isNil "_forcedSnapPoint") then {
	_forcedSnapPoint = objNull;
};
if ((_unit getVariable ["ASY_fnc_ambientAnim__animset",""]) != "") exitWith {};

// { _unit disableAI _x } forEach ["ANIM", "AUTOTARGET", "FSM", "MOVE", "TARGET"];

private _weapon = primaryWeapon _unit;
if (_weapon isNotEqualTo "") then {
	_unit setVariable ["ASY_fnc_ambientAnim__weapon", _weapon];
};

(_animset call BIS_fnc_ambientAnimGetParams) params ["_anims", "_azimutFix", "_attachSnap", "_attachOffset", "_noBackpack", "_noWeapon", "_randomGear", "_canInterpolate"];

if (count _anims == 0) exitWith {};
if (_gear == "RANDOM") then {
	_gear = _randomGear call BIS_fnc_selectRandom;
};

[_unit, _gear, _noWeapon, _noBackpack, _weapon] spawn{
    params ["_unit", "_gear", "_noWeapon", "_noBackpack", "_weapon"];

	uiSleep 1;

	switch (_gear) do {
        case "REBWEAP": {
            _unit setUnitLoadout [["srifle_DMR_04_F","","","optic_Arco_blk_F",["10Rnd_127x54_Mag",10],[],""],[],[],["U_O_R_Gorka_01_F",[["10Rnd_127x54_Mag",3,10]]],["V_PlateCarrier1_blk",[]],["B_AssaultPack_blk",[]],"H_Tank_black_F","",[],["ItemMap","","","ItemCompass","ItemWatch",""]];
        };
        case "REBVEH": {
            _unit setUnitLoadout [["LMG_Zafir_F","","","optic_Arco_blk_F",["150Rnd_762x54_Box",143],[],""],[],[],["U_O_PilotCoveralls",[]],["V_PlateCarrierSpec_blk",[["150Rnd_762x54_Box",2,150]]],["B_AssaultPack_blk",[["150Rnd_762x54_Box",1,150]]],"H_Cap_Black_IDAP_F","G_Balaclava_TI_G_blk_F",[],["ItemMap","","","ItemCompass","ItemWatch",""]];
        };
        case "SRTVEH": {
            _unit setUnitLoadout [["srifle_DMR_03_F","","","optic_Arco_blk_F",["20Rnd_762x51_Mag",7],[],""],[],[],["U_B_CombatUniform_mcam_worn",[["20Rnd_762x51_Mag",2,20],["SmokeShellBlue",1,1]]],["V_PlateCarrier1_blk",[["20Rnd_762x51_Mag",11,20],["SmokeShellBlue",2,1]]],["B_AssaultPack_blk",[["ToolKit",1],["20Rnd_762x51_Mag",1,20]]],"H_CrewHelmetHeli_B","G_Balaclava_blk",["Rangefinder","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]];
			_unit setObjectTexture [0, "images\domination\dom_srt_combatu.jpg"];
			(unitBackpack _unit) setObjectTexture [0, "images\domination\dom_srt_assaultpack.jpg"];
        };
        case "SRTWEAP": {
            _unit setUnitLoadout [["srifle_DMR_03_F","","","optic_Arco_blk_F",["20Rnd_762x51_Mag",7],[],""],[],[],["U_B_CombatUniform_mcam_worn",[["20Rnd_762x51_Mag",2,20],["SmokeShellBlue",1,1]]],["V_PlateCarrier1_blk",[["20Rnd_762x51_Mag",11,20],["SmokeShellBlue",2,1]]],["B_AssaultPack_blk",[["ToolKit",1],["20Rnd_762x51_Mag",1,20]]],"H_CrewHelmetHeli_B","G_Balaclava_blk",["Rangefinder","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]];
			_unit setObjectTexture [0, "images\domination\dom_srt_combatu.jpg"];
			(unitBackpack _unit) setObjectTexture [0, "images\domination\dom_srt_assaultpack.jpg"];
        };
	};

	if (_gear != "ASIS") then {
		{
            _unit unassignItem _x
        } forEach [
			"NVGogglesB_grn_F",
			"NVGoggles_tna_F",
			"NVGogglesB_gry_F",
			"NVGoggles_ghex_F",
			"NVGoggles_hex_F",
			"NVGoggles_urb_F",
			"nvgoggles",
			"nvgoggles_opfor",
			"nvgoggles_indep"
		];
	};

	//remove backpack for some anim sets
	if (_noBackpack) then {
		removeBackpack _unit;
	};

	if (_noWeapon) then {
		_unit removeWeapon _weapon;
	} else {
		private _storedWeapon = _unit getVariable ["ASY_fnc_ambientAnim__weapon", ""];

		if (primaryWeapon _unit == "" && _storedWeapon != "") then {
			_unit addWeapon _storedWeapon;
			_unit selectWeapon _storedWeapon;
		};
	};
};

if (true) exitWith {};

private _linked = _unit nearObjects ["MAN", 5];
private _linked = _linked - [_unit];

{
	_xSet = _x getVariable ["ASY_fnc_ambientAnim__animset",""];


	if (_xSet != _animset || _xSet == "") then {
		_linked set [_forEachIndex,objNull];

	} else {
	    _xLinked = _x getVariable ["ASY_fnc_ambientAnim__linked",[]];

		if !(_unit in _xLinked) then {
			_xLinked = _xLinked + [_unit];
			_x setVariable ["ASY_fnc_ambientAnim__linked",_xLinked];
		};
	};
} forEach _linked;

private _linked = _linked - [objNull];

private _attachSpecsAuto = switch (_animset) do {
	case "SIT_AT_TABLE": {
		[
			["Land_CampingChair_V2_F",[0,0.08,-0.02],-180],
			["Land_ChairPlastic_F",[0,0.08,-0.02],90],
			["Land_ChairWood_F",[0,0.02,-0.02],-180]
		];
	};
	case "SIT";
	case "SIT1";
	case "SIT2";
	case "SIT3";
	case "SIT_U1";
	case "SIT_U2";
	case "SIT_U3": {
		[
			["Land_CampingChair_V2_F",[0,0.08,0.05],-180],
			["Land_ChairPlastic_F",[0,0.08,0.05],90],
			["Land_ChairWood_F",[0,0.02,0.05],-180]
		];
	};

	case "SIT_SAD1": {
		[
			["Box_NATO_Wps_F",[0,-0.27,0.03],0]
		];
	};

	case "SIT_SAD2": {
		[
			["Box_NATO_Wps_F",[0,-0.3,0.05],0]
		];
	};

	case "SIT_HIGH1": {
		[
			["Box_NATO_Wps_F",[0,-0.23,0.03],0]
		];
	};

	case "SIT_HIGH";

	case "SIT_HIGH2": {
		[
			["Box_NATO_Wps_F",[0,-0.12,-0.20],0]
		];
	};
    default { []; };
};

//adjust the auto attach data according to the soldiers gear
if ((count _attachSpecsAuto > 0) && !(_gear in ["NONE", "LIGHT"])) then {
	private _attachGearFix = 0.06;
	private _vest = toLower (vest _unit);

	if (_vest in ["v_platecarrier1_rgr"]) theN {
		_attachGearFix = _attachGearFix + 0.08;
	};

	{
		_attachPoint = _x select 1;
		_attachPoint set [1, (_attachPoint select 1) + _attachGearFix];
		_x set [1, _attachPoint];
	} forEach _attachSpecsAuto;
};

_attachSpecsAuto = _attachSpecsAuto + [["Sign_Pointer_Cyan_F",[0,0,_attachOffset],0]];

if !(isNull _forcedSnapPoint) then {
	_attachObj = _forcedSnapPoint;
	_attachSpecs = [typeOf _forcedSnapPoint,[0,0,_attachOffset],0];

	{
		if ((_x select 0) == typeOf _forcedSnapPoint) exitWith
		{
			_attachSpecs = _x;
		};
	} forEach _attachSpecsAuto;
} else {
	_attachSpecs = [typeOf _unit,[0,0,_attachOffset],0];
	_attachObj = _unit;

	{
		private _obj = nearestObject [_unit, _x select 0];

		if (([_obj,_unit] call BIS_fnc_distance2D) < _attachSnap) exitWith
		{
			_attachSpecs = _x;
			_attachObj = _obj;
		};
	} forEach _attachSpecsAuto;
};

_unit setVariable ["ASY_fnc_ambientAnim__linked", _linked];
_unit setVariable ["ASY_fnc_ambientAnim__anims", _anims];
_unit setVariable ["ASY_fnc_ambientAnim__animset", _animset];
_unit setVariable ["ASY_fnc_ambientAnim__interpolate", _interpolate && _canInterpolate];
_unit setVariable ["ASY_fnc_ambientAnim__time", 0];

_attachObj disableCollisionWith _unit;
_unit disableCollisionWith _attachObj;

[_unit, _attachObj, _attachSpecs, _azimutFix, _attach] spawn{
    _unit		= _this select 0;
	_attachObj	= _this select 1;
	_attachSpecs	= _this select 2;
	_azimutFix	= (_this select 3) + (_attachSpecs select 2);
	_attach		= _this select 4;

	waitUntil {time > 0};

	if (isNil "_unit") exitWith {};
	if (isNull _unit) exitWith {};
	if !(alive _unit && canMove _unit) exitWith {};

	_attachPos = getPosASL _attachObj;
    _logic = "Logic" createVehicleLocal [_attachPos select 0, _attachPos select 1, _attachPos select 2];
    waitUntil { !isNull _logic };
    _logic enableSimulation true;
    _logic allowDamage false;
    _logic setPosASL _attachPos;
    _logic setDir ((getDir _attachObj) + _azimutFix);
    _unit setVariable ["ASY_fnc_ambientAnim__logic", _logic];

	_unit setVariable ["ASY_fnc_ambientAnim__logic", _logic];
	_unit setVariable ["ASY_fnc_ambientAnim__helper", _attachObj];

	if (_attach) then {
		_unit attachTo [_logic, _attachSpecs select 1];
		_unit setVariable ["ASY_fnc_ambientAnim__attached", true];
	};

	_unit call NPC_fnc_ambientAnimPlay;

	_ehAnimDone = _unit addEventHandler [ "AnimDone", {
        params ["_unit", "_anim"];
		private _pool = _unit getVariable ["ASY_fnc_ambientAnim__anims",[]];


		if (alive _unit) then {
			_unit call NPC_fnc_ambientAnimPlay;
        };
	}];
	_unit setVariable ["BIS_EhAnimDone", _ehAnimDone];
};
