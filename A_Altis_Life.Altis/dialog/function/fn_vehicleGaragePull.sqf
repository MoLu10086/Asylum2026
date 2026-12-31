#include "..\..\macro.h"
if (scriptAvailable(5)) exitWith {["Wait a few seconds before pulling another vehicle.","basic"] spawn life_fnc_handleMessage;};
// File: fn_vehicleGaragePull.sqf
// Description: Pulls a vehicle out of the player's garage onto a free spawn point.
// Author: Jesse "tkcjesse"

disableSerialization;

if ((lbCurSel 100151) isEqualTo -1) exitWith {["You did not select a vehicle to retrieve from your garage!", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};

private _vehicle = parseSimpleArray (lbData [100151, lbCurSel 100151]);
if (isNil "_vehicle") exitWith {["There was an error selecting your vehicle from the garage. Please try again.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};

// _temp variable info: car type, plate, color, insured, mods array, vehwear array, custom plate
_vehicle params ["_classname", "_plate", "_color", "", "_mods", "_vehWear", "_customPlate", "_alive"];

// Insurance is the answer to a wreck and has to be bought before the loss, so say that rather than sending them to Repair, which has always refused destroyed vehicles.
if (_alive == 0) exitWith {["This vehicle is destroyed and cannot be recovered. Insuring a vehicle in your garage brings it back repaired if it is destroyed.","basic"] spawn life_fnc_handleMessage;};

if !(life_vehicles findIf {(_x getVariable ["ga_dbInfo", []] param [1, -1]) isEqualTo _plate} isEqualTo -1) exitWith {["This vehicle is already in use.", "basic"] spawn life_fnc_handleMessage};
if ((_classname isEqualTo "I_APC_Wheeled_03_cannon_F") && (count (vehicles select {typeOf _x isEqualTo "I_APC_Wheeled_03_cannon_F"}) isNotEqualTo 0)) exitWith {closeDialog 0; ["The maximum amount of Gorgons have been pulled.", "basic"] spawn life_fnc_handleMessage;};
if ((_classname isEqualTo "I_APC_Wheeled_03_cannon_F") && playerSide isEqualTo civilian && !(SRV_dominationEvent select 0) && !(SRV_dominationEvent select 5)) exitWith {closeDialog 0; ["Bro are you really trying to pull that out, what do you think the cops will think of that?! that's for domination man.", "basic"] spawn life_fnc_handleMessage;};

// Disable armed offroads on the domination server
if ((_classname isEqualTo "B_G_Offroad_01_armed_F") && (call life_fnc_isDominationActive)) exitWith {closeDialog 0; ["This vehicle is currently disabled!", "basic"] spawn life_fnc_handleMessage;};
if ((_classname isEqualTo "O_LSV_02_armed_F") && (call life_fnc_isDominationActive)) exitWith {closeDialog 0; ["This vehicle is currently disabled!", "basic"] spawn life_fnc_handleMessage;};

//disable emr pulling vehicles above rank
if ((_classname isNOTEqualTo "C_Quadbike_01_black_F") && (_classname isNOTEqualTo "C_Offroad_01_F") && (playerSide isEqualTo independent) && (call life_medicLevel <=1)) exitWith {closeDialog 0; ["You are not high enough rank to use this vehicle!", "basic"] spawn life_fnc_handleMessage;};

private _talentRequired = ["talentCheck", "", _classname] call life_fnc_vehicleConfig;
if (_talentRequired != "") exitWith {[format ["You require the %1 talent before being able to pull this vehicle from your garage.", _talentRequired], "basic"] spawn life_fnc_handleMessage;};

private _vehCfgRow = ["getVehicleRowParsed", "", _classname] call life_fnc_vehicleConfig;
if (_vehCfgRow isEqualTo []) exitWith {};
private _isStrifeDomination = if ("strifedom_car" in (_vehCfgRow select 3)) then {true} else {false};

if (_isStrifeDomination && (SRV_dominationEvent select 0) && !(SRV_dominationEvent select 5)) exitWith {["Bro are you really trying to pull that out, what do you think the cops will think of that?! that's for domination man.", "basic"] spawn life_fnc_handleMessage;};

private _textureShopFlags = (["specific", _classname, _color] call life_fnc_vehicleTextures) param [2, [""]];
if (playerSide isEqualTo west && !(call life_fnc_isDominationActive) && {!life_isDetective && (!("cop" in _textureShopFlags) && !("fed" in _textureShopFlags))}) exitWith {["This vehicle can only be used when you are in the undercover role.", "basic"] spawn life_fnc_handleMessage};

private _spawnPoint = "";

if (life_garage_sp isEqualType []) then {
	if !(call life_fnc_isDominationActive) then {
		// Ground
		if ((_classname isKindOf "Car") && !(player distance (getMarkerPos "srt_marker_1") <=500)) then {
			private _containsBig = count (life_garage_sp select { _x find "_big" != -1 }) > 0;
			if (_containsBig && (_classname isKindOf "Truck_F" || _classname isKindOf "Tank_F" || _classname isKindOf "I_APC_Wheeled_03_cannon_F")) then {
				life_garage_sp = life_garage_sp select {"_big" in (str _x)}
			};
			life_garage_sp = life_garage_sp select {"_g_" in (str _x)}
		};


		if (player distance (getMarkerPos "srt_marker_1") <=500) then {life_garage_sp = life_garage_sp select {"_air_" in (str _x)}};
		// Water

		// Air
		if (_classname isKindOf "Air") then {life_garage_sp = life_garage_sp select {"_air_" in (str _x)};};
		// Water
		if (_classname isKindOf "Ship") then {life_garage_sp = life_garage_sp select {"_sea_" in (str _x)}};
	};

    if ((life_garage_sp param [0, objNull]) isEqualType objNull) then {
        if !(surfaceIsWater position player) then {
            _spawnPoint = life_garage_sp param [life_garage_sp findIf {nearestObjects [getPosATL _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getPosATL _x, ["Air"], 14] isEqualTo [] && (player distance2D (getPosATL _x) <= 100)}, ""];
        } else {
			_spawnPoint = life_garage_sp param [life_garage_sp findIf {nearestObjects [getPosASL _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getPosASL _x, ["Air"], 14] isEqualTo [] && (player distance2D (getPosASL _x) <= 100)}, ""];
        };
    } else {
		if ((life_garage_sp select 0) isEqualTo "civ_air_hs_1") then {
			_spawnPoint = life_garage_sp param [life_garage_sp findIf {nearestObjects [[18232.6,18674.1,34.4348], ["Car", "Air"], 9] isEqualTo [] && (player distance2D [18232.6,18674.1,34.4348] <= 100)}, ""];
		} else {
			if ((life_garage_sp select 0) isEqualTo "med_air_hs_1") then {
				_spawnPoint = life_garage_sp param [life_garage_sp findIf {nearestObjects [[3731.741,12976.321,20], ["Car", "Air"], 9] isEqualTo [] && (player distance2D [3731.741,12976.321,20] <= 100)}, ""];
			} else {
	        	_spawnPoint = life_garage_sp param [life_garage_sp findIf {nearestObjects [getMarkerPos _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getMarkerPos _x, ["Air"], 14] isEqualTo [] && (player distance2D (getMarkerPos _x) <= 100)}, ""];
			};
		};
    };
} else {
	if (life_garage_sp isKindOf "House_F") then {
		if (nearestObjects [getPosATL life_garage_sp, ["Car", "Air"], 9] isEqualTo []) then {_spawnPoint = life_garage_sp};
	} else {
		if (nearestObjects [getPosATL life_garage_sp, ["Car", "Ship"], 5] isEqualTo [] &&
			nearestObjects [getPosATL life_garage_sp, ["Air"], 14] isEqualTo [] &&
			(player distance2D (getPosATL life_garage_sp) <= 100)
		) then {
			_spawnPoint = life_garage_sp
		};
	};
};

//SRT Garage

if (_spawnPoint isEqualTo "") exitWith {["There is a vehicle currently blocking the spawn point(s).","basic"] spawn life_fnc_handleMessage; closeDialog 0;};

// Money Sink tier 2 waived this fee. Zeroed here rather than at the charge so everything downstream that reads _pullFee agrees you paid nothing. PARKED - see fn_moneySinkCfg.
private _pullFee = _vehCfgRow select 9;
// private _pullFee = if (["hasTier", 2] call life_fnc_moneySinkCfg) then {0} else {_vehCfgRow select 9};
private _exit = false;

private _isProperty = _spawnPoint isKindOf "House_F";
if (!_isProperty && !(_pullFee isEqualTo 0)) then {
	if !([_pullFee] call life_fnc_debitCard) exitWith {_exit = true;};
};

if (_exit) exitWith {closeDialog 0;};
private _exit = false;

if (_spawnPoint isKindOf "House_F") then {
	if (typeOf _spawnPoint isEqualTo "Land_i_Shed_Ind_F" && _classname isEqualTo "B_Truck_01_box_F") exitWith {_exit = true};
	if (_classname in ["C_Van_01_box_F","C_Van_01_fuel_F","C_Van_01_transport_F","B_Truck_01_box_F","B_Truck_01_transport_F","B_Truck_01_fuel_F","I_Truck_02_covered_F","I_Truck_02_transport_F","O_Truck_03_device_F"] && !(typeOf _spawnPoint isEqualTo "Land_i_Shed_Ind_F")) exitWith {_exit = true};
};

// Garage flick check
private _flickExit = false;
if (_spawnPoint isEqualType objNull && {playerSide isEqualTo civilian && !("VR_" in typeOf _spawnPoint)}) then {
	if (!(_spawnPoint in life_vehicles) && !(_spawnPoint in life_gangBuilding)) then {
		if !([cursorObject, getPlayerUID player, "accessLock"] call life_fnc_keyHolderStatus) then {_flickExit = true};
	};
};
if (_flickExit) exitWith {closeDialog 0; ["You must be looking at your building to pull out a vehicle!", "basic"] spawn life_fnc_handleMessage;};

private _vehName = ([_classname] call life_fnc_fetchCfgDetails) select 1;
if (_exit) exitWith {[format ["%1 is too large for this garage.", _vehName], "basic"] spawn life_fnc_handleMessage;};

closeDialog 0;

private _markerPos = if (_spawnPoint isEqualType objNull) then {getPosATL _spawnPoint} else {getMarkerPos _spawnPoint};

if (_spawnPoint isKindOf "House_F") then {
	if (typeOf _spawnPoint == "Land_i_Shed_Ind_F") then {
		_markerPos = _spawnPoint modelToWorld [4,4,-0.5];
	} else {
		_markerPos set [2, (getPosATL _spawnPoint select 2) + 0.155541];
	};
} else {
	_markerPos set [2, (_markerPos select 2) + 1.5];
};

private _vehicle = createVehicle [_classname, [random 999, random 999, 999], [], 0, "CAN_COLLIDE"];
waitUntil {!isNil "_vehicle" && {!isNull _vehicle}};

[[player, _plate, _vehicle], "TON_fnc_vehicleSetActive", 2] call life_fnc_MP;

_vehicle lock true;
_vehicle allowDamage false;

if (call life_fnc_isDominationActive) then {
	_vehicle setVehiclePosition [_markerPos, [] , 7, "NONE"];
} else {
	private _boatSpawns = ["civ_air_hs_1", "med_air_hs_1", civ_air_carrier_1, civ_air_carrier_2, civ_air_carrier_3, civ_air_carrier_4, civ_air_carrier_5, civ_air_carrier_6, "gangboatrebel_air_1", "gangboatrebel_car_1"];

	if (_spawnPoint in _boatSpawns) then {
		if (_spawnPoint in ["gangboatrebel_air_1", "gangboatrebel_car_1"]) then {
			private _boatSpawnPos = getMarkerPos [_spawnPoint, true];
			_boatSpawnPos set [2, (_boatSpawnPos select 2) + 0.2];
			_vehicle setPosATL _boatSpawnPos;
		} else {
			if (_spawnPoint isEqualTo "civ_air_hs_1") then{
				_vehicle setPosATL [18232.9,18673.7,35];
			} else {
				if (_spawnPoint isEqualTo "med_air_hs_1") then {
					_vehicle setPosATL [3731.741,12976.321,20];
				} else {
					if (_spawnPoint in [civ_air_carrier_1, civ_air_carrier_2, civ_air_carrier_3, civ_air_carrier_4, civ_air_carrier_5, civ_air_carrier_6]) then {
						private _carrierPos = getPosASL _spawnPoint;
						_carrierPos set [2, 24];
						_vehicle setPosASL _carrierPos;
						_vehicle setVectorUp [0,0,1];
					} else {
						_vehicle setPosATL _markerPos;
					};
				};
			};
		};
	} else {
		_vehicle setPos _markerPos;
	};
};

if (_spawnPoint isEqualType objNull) then {_vehicle setDir ([((direction _spawnPoint) - 90), direction _spawnPoint] select ("VR" in typeOf _spawnPoint))} else {_vehicle setDir (markerDir _spawnPoint)};

// Add money to pot while in domination rebel
if ((SRV_dominationEvent select 0) &&  ({player distance getMarkerPos format ["gangf_rebel_c_%1", _x] < 170} count [0,1] > 0)  && ((call life_adminLevel) <= 2)) then {
	["payGovernor", [_pullFee]] spawn life_fnc_govSystem;
	[format ["The garage fee for your %1 has contributed $%2 to the domination event prize pool!", getText (configFile >> "CfgVehicles" >> _classname >> "displayName"), [_pullFee * 0.85] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
	titletext ["Your vehicle is on a 1 minute despawn timer while inside the safezone, so get inside quickly!","PLAIN DOWN"];
};

private _rebelOutposts = ["Rebelop_1", "Rebelop_2", "Rebelop_3", "Rebelop_8", "Rebelop_5", "Rebelop_6", "Rebelop_12", "Rebelop_7"];
if !(({player distance (getMarkerPos _x) <= 200} count _rebelOutposts) isEqualTo 0) then {["moneyspentrebel", _pullFee] call life_fnc_statArrUpdate;};

[format ["Your %1 is ready on the spawn point!", getText (configFile >> "CfgVehicles" >> _classname >> "displayName")],"basic"] spawn life_fnc_handleMessage;
[["-VEHICLEPULL-", player, (profileName), format ["pulled a %1 (%2), POS: %3 | Mods: %4", getText (configFile >> "CfgVehicles" >> _classname >> "displayName"), _plate, getPosATL player, _mods]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

// HandleQuestActions (Search me to find all handlers)
if (_classname isKindOf "Air") then { ["action", "garagepullaircraft", 1] call life_fnc_handleQuest; };

[_vehicle] call life_fnc_clearVehicleAmmo;
clearItemCargoGlobal _vehicle;
clearBackpackCargoGlobal _vehicle;

uiSleep 1;

[_vehicle, _mods, _color, _customPlate, _vehWear, false, false, false, false, false, _isStrifeDomination] spawn life_fnc_prepareVehicle;

_vehicle setVariable ["ga_dbInfo", [getPlayerUID player, _plate], true];
