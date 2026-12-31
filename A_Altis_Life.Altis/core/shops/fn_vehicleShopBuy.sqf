#include "..\..\macro.h"
if (scriptAvailable(3)) exitWith {["Please don't spam vehicle purchases!", "basic"] spawn life_fnc_handleMessage;};
// File: fn_vehicleShopBuy.sqf
// Author: Tonic
// Description: Does something with vehicle purchasing.

//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
//if (ASY_Server isEqualTo 2) exitWith {["This action is currently disabled on Server 2.", "basic"] spawn life_fnc_handleMessage;};
if (life_garageCount isEqualTo -1) exitWith {["Please try this vehicle purchase in a few seconds. Failed to fetch garage count from server.", "basic"] spawn life_fnc_handleMessage;};
if (life_garageCount >= (call life_maxGarageVeh)) exitWith {[format ["You have %1 out of %2 max vehicles allowed in your garage.",life_garageCount,(call life_maxGarageVeh)], "basic"] spawn life_fnc_handleMessage;};
if ((lbCurSel 100102) isEqualTo -1) exitWith {["You did not select a vehicle to purchase!", "basic"] spawn life_fnc_handleMessage;};
if (playerSide isEqualTo civilian && {!license_civ_driver}) exitWith {["You need a driver's license to purchase a vehicle! You can get one at the DMV.", "basic"] spawn life_fnc_handleMessage;};
//if ((lbCurSel 100105) isEqualTo -1) exitWith {["You did not select a vehicle color!", "basic"] spawn life_fnc_handleMessage;};

private _display = findDisplay 100100;
private _classname = lbData [100102, lbCurSel 100102];
private _vehCfgRow = ["getVehicleRowParsed", "", _classname] call life_fnc_vehicleConfig;
private _basePurchasePrice = _vehCfgRow param [7, 1000];
private _skinID = if (lbSize 100105 isEqualTo 0) then {-1} else {lbValue [100105, lbCurSel 100105]};
private _selText = lbText [100105, lbCurSel 100105];
private _purchaseButton = _display displayCtrl 100107;
private _bloodMoneyBuy = life_bloodMoneyShop;

_purchaseButton ctrlEnable false;

life_veh_shop params [
	"_shopVar",
	"_spawnPoints",
	"_shopFlag",
	""
];

private _isSwat = _shopVar isEqualTo "swat_car";
private _isFirefighter = _shopVar isEqualTo "firefighter_car";
private _isSRT = _shopVar isEqualTo "srt_car";
private _isStrifeDomination = _shopVar isEqualTo "strifedom_car";

private _vehCount = call {
	if (_isSwat || _isSRT) exitWith {count (vehicles select {(_x getVariable ["ga_isSwat", false]) || (_x getVariable ["ga_isSRT", false])})};
	if (_isFirefighter) exitWith {count (vehicles select {(_x getVariable ["ga_isFirefighter", false])})};
	if (true) exitWith {0};
};

private _maxVehicles = switch (true) do {
	case ((ASY_Server isEqualTo 2) && (call life_fnc_isDominationActive)): {5};
	case ((_isSwat && SRV_convoy_status select 0)): {100};
	case (SRV_activeSWAT select 0 == 6): {4};
	case (SRV_activeSWAT select 0 == 7): {5};
	case (SRV_activeSWAT select 0 == 8): {6};
	default {3};
};

if (_vehCount >= _maxVehicles && _isSwat) exitWith {closeDialog 0; ["The maximum amount of SWAT vehicles have been pulled.", "basic"] spawn life_fnc_handleMessage;};
if (_vehCount >= _maxVehicles && _isFirefighter) exitWith {closeDialog 0; ["The maximum amount of Firefighting vehicles have been pulled.", "basic"] spawn life_fnc_handleMessage;};
if (_vehCount >= _maxVehicles && _isSRT) exitWith {closeDialog 0; ["The maximum amount of SRT vehicles have been pulled.", "basic"] spawn life_fnc_handleMessage;};

if ((_classname isEqualTo "I_APC_Wheeled_03_cannon_F") && (count (vehicles select {typeOf _x isEqualTo "I_APC_Wheeled_03_cannon_F"}) isNotEqualTo 0)) exitWith {closeDialog 0; ["The maximum amount of Gorgons have been pulled.", "basic"] spawn life_fnc_handleMessage;};

// Disable armed offroads on the domination server
if ((_classname isEqualTo "B_G_Offroad_01_armed_F") && (call life_fnc_isDominationActive)) exitWith {closeDialog 0; ["This vehicle is currently disabled!", "basic"] spawn life_fnc_handleMessage;};
if ((_classname isEqualTo "O_LSV_02_armed_F") && (call life_fnc_isDominationActive)) exitWith {closeDialog 0; ["This vehicle is currently disabled!", "basic"] spawn life_fnc_handleMessage;};

private _spawnPoint = "";
if (_spawnPoints isEqualType []) then {
	// Filter spawnpoints to correct type
	if !(call life_fnc_isDominationActive) then {
		// Ground
		if (_classname isKindOf "Car") then {
			private _containsBig = count (_spawnPoints select { _x find "_big" != -1 }) > 0;
			if (_containsBig && (_classname isKindOf "Truck_F" || _classname isKindOf "Tank_F" || _classname isKindOf "I_APC_Wheeled_03_cannon_F")) then {
				_spawnPoints = _spawnPoints select {"_big" in (str _x)}


			};
			_spawnPoints = _spawnPoints select {"_g_" in (str _x)}
		};
		//SRT Garage
		if ((_classname in ["Car","Truck"]) && player distance (getMarkerPos "srt_marker") <=500) then {_spawnPoint = _spawnPoints select {"_air_" in (str _x)}};
		// Air
		if (_classname isKindOf "Air") then {_spawnPoints = _spawnPoints select {"_air_" in (str _x)}};
		// Water
		if (_classname isKindOf "Ship") then {_spawnPoints = _spawnPoints select {"_sea_" in (str _x)}};
	};

	if ((_spawnPoints param [0, objNull]) isEqualType objNull) then { // For aircraft carrier
		if !(surfaceIsWater position player) then {
        	_spawnPoint = _spawnPoints param [_spawnPoints findIf {nearestObjects [getPosATL _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getPosATL _x, ["Air"], 14] isEqualTo [] && (player distance2D (getPosATL _x) <= 100)}, ""];
		} else {
	    	_spawnPoint = _spawnPoints param [_spawnPoints findIf {nearestObjects [getPosASL _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getPosASL _x, ["Air"], 14] isEqualTo [] && (player distance2D (getPosASL _x) <= 100)}, ""];
		};
	} else {
		if ((_spawnPoints select 0) isEqualTo "med_air_hs_1") then {
			_spawnPoint = _spawnPoints param [_spawnPoints findIf {nearestObjects [[3731.741,12976.321,20], ["Car", "Air"], 9] isEqualTo [] && (player distance2D [3731.741,12976.321,20] <= 100)}, ""];
		} else {
			_spawnPoint = _spawnPoints param [_spawnPoints findIf {nearestObjects [getMarkerPos _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getMarkerPos _x, ["Air"], 14] isEqualTo []}, ""];
		};
	}
} else {
	if (_spawnPoints isEqualType "") then {
		if (nearestObjects [getMarkerPos _spawnPoints, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getMarkerPos _spawnPoints, ["Air"], 14] isEqualTo []) then {_spawnPoint = _spawnPoints};
	} else {
		if (nearestObjects [getPosATL _spawnPoints, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getPosATL _spawnPoints, ["Air"], 14] isEqualTo []) then {_spawnPoint = _spawnPoints};
	};
};

if (_spawnPoint isEqualTo "") exitWith {["There is a vehicle currently blocking the spawn point(s).", "basic"] spawn life_fnc_handleMessage;};
private _success = false;

([_basePurchasePrice, _shopVar] call life_fnc_getVehicleBuyPrice) params [
	["_price", 0, [0]],
	["_tax", 0, [0]]
];

if (_bloodMoneyBuy) then {
	if (life_bloodMoney < _price) exitWith {
		[format ["You cannot afford this item. You need %1 BM", [_price] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
	};

	life_bloodMoney = life_bloodMoney - _price;
	life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);
	_success = true;
} else {
	if (_isSwat || _isFirefighter) then {
		_price = 0;
		_tax = 0;
	};

	if !([_price] call life_fnc_debitCard) exitWith {};
	_success = true;

	// HandleQuestActions (Search me to find all handlers)
	if (_classname isKindOf "Land") then { ["buy", "invehiclevalue", _price] call life_fnc_handleQuest; };
	if (_classname isKindOf "Air") then { ["buy", "inaircraftvalue", _price] call life_fnc_handleQuest; };
	if (_classname isEqualTo "C_Hatchback_01_sport_F") then {
		["buy", "inhatchbackvalue", _price] call life_fnc_handleQuest;
	};
	if (_classname in ["B_MRAP_01_F", "I_MRAP_03_F", "O_MRAP_02_F", "I_APC_Wheeled_03_cannon_F"]) then {
		["buy", "inarmorvalue", _price] call life_fnc_handleQuest;
	};

};

if !(_success) exitWith {};

if (playerSide isEqualTo independent) then {
	["buy", "vehicle", 1] spawn life_fnc_handleQuest;
};

// Sync money and cash
if (_bloodMoneyBuy) then {
	[18] call life_fnc_ClupdatePartial;
} else {
	[6] call life_fnc_ClupdatePartial;
};

private _markerPos = if (_spawnPoint isEqualType objNull) then {getPosATL _spawnPoint} else {getMarkerPos _spawnPoint};
_markerPos set [2, (_markerPos select 2) + 1.5];

private _vehicle = createVehicle [_classname, [random 999, random 999, 999], [], 0, "CAN_COLLIDE"];
waitUntil {!isNil "_vehicle" && {!isNull _vehicle}};

_vehicle lock true;
_vehicle allowDamage false;
if (_spawnPoint isEqualType objNull) then {_vehicle setDir ([((direction _spawnPoint) - 90), direction _spawnPoint] select ("VR" in typeOf _spawnPoint))} else {_vehicle setDir (markerDir _spawnPoint)};
if (_spawnPoint in [civ_air_carrier_1, civ_air_carrier_2, civ_air_carrier_3, civ_air_carrier_4, civ_air_carrier_5, civ_air_carrier_6, "med_air_hs_1", "gangboatrebel_air_1", "gangboatrebel_car_1"]) then {
	if (_spawnPoint in ["gangboatrebel_air_1", "gangboatrebel_car_1"]) then {
		private _boatSpawnPos = getMarkerPos [_spawnPoint, true];
		_boatSpawnPos set [2, (_boatSpawnPos select 2) + 0.2];
		_vehicle setPosATL _boatSpawnPos;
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
				_vehicle setVectorUp (surfaceNormal _markerPos);
			};
		};
	};
} else {
	_vehicle setPos _markerPos;
	_vehicle setVectorUp (surfaceNormal _markerPos);
};

private _extra = "";

if ((call life_adminLevel) <= 2) then {
	// Add money to pot while in domination rebel
	if ((SRV_dominationEvent select 0) &&  ({player distance getMarkerPos format ["gangf_rebel_c_%1", _x] < 170} count [0,1] > 0)) then {
		([] call life_fnc_getDominationTaxRate) params ["_govRate", "_lottoRate", "_potRate"];
		_extra = format [", contributing $%1 to the Domination event prize pool, $%2 to the governor and $%3 to the lottery!", [_price * _potRate] call life_fnc_numberText, [_price * _govRate] call life_fnc_numberText, [_price * _lottoRate] call life_fnc_numberText];
		["payDominationPot", [_price]] spawn life_fnc_govSystem;
	} else {
		if (!_bloodMoneyBuy) then {
			_extra = if (_tax > 0) then {format [", including a tax of $%1", [_tax] call life_fnc_numberText]} else {""};
			["payGovernorTax", [_tax]] spawn life_fnc_govSystem;
		};
	};
};

if (_bloodMoneyBuy) then {
	[format ["You bought a %1 for %2 BM. Press U while looking at the vehicle to unlock it or relock it.", getText (configFile >> "CfgVehicles" >> _className >> "displayName"), [_price] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
} else {
	[format ["You bought a %1 for $%2%3. Press U while looking at the vehicle to unlock it or relock it.", getText (configFile >> "CfgVehicles" >> _className >> "displayName"), [_price] call life_fnc_numberText, _extra], "basic"] spawn life_fnc_handleMessage;
};
playSound "purchase";

closeDialog 0;

private _rebelOutposts = ["Rebelop_1", "Rebelop_2", "Rebelop_3", "Rebelop_8", "Rebelop_5", "Rebelop_6", "Rebelop_12", "Rebelop_7"];
if !(({player distance (getMarkerPos _x) <= 200} count _rebelOutposts) isEqualTo 0) then {["moneyspentrebel", _price] call life_fnc_statArrUpdate;};

["vehiclesbought", 1] call life_fnc_statArrUpdate;

[_vehicle] call life_fnc_clearVehicleAmmo;
clearItemCargoGlobal _vehicle;
clearBackpackCargoGlobal _vehicle;

uiSleep 1;

private _mods = if (playerSide isEqualTo west && {24 in life_cop_talents}) then {[1,0,0,0,0,0,0,0,0]} else {[0,0,0,0,0,0,0,0,0]};
private _side = [] call life_fnc_sideString;

[_vehicle, _mods, _skinID, "", [0, 0.5], _isSwat, false, _isFirefighter, _isSRT, false, _isStrifeDomination] spawn life_fnc_prepareVehicle;

[[player, _vehicle, getPlayerUID player, _side, _skinID, _mods, _isSwat, _isFirefighter, _isSRT], "TON_fnc_vehicleCreate", 2] spawn life_fnc_MP;
