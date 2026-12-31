// File: fn_vehicleShopMenu.sqf
// Description: Opens and initializes the vehicle showroom.
// Author: Jesse "tkcjesse"

//["cop_car",west,_spawns,"cop","Asylum Car"]
(_this select 3) params [
	["_shop", "", [""]],
	["_sideCheck", sideUnknown, [civilian]],
	["_spawnPoints", "", ["", [], objNull]],
	["_shopFlag", "",[""]],
	["_shopTitle", "",[""]],
	["_disableBuy", false,[true]]
];

if (dialog || _shop isEqualTo "" || _sideCheck isEqualTo sideUnknown || player getVariable ["ga_restrained", false] || player getVariable ["ga_surrendered", false]) exitWith {};
if !(_sideCheck isEqualTo playerSide) exitWith {["This shop is not allowed for your faction!", "basic"] spawn life_fnc_handleMessage;};

private _shop = if ((call life_fnc_isDominationActive) && (playerSide isEqualTo west)) then {"srt_car"} else {_shop};

disableSerialization;

if (_shop isEqualTo "blood_car") then {
	life_bloodMoneyShop = true;
};

["ASY_vehicleShop"] call life_fnc_createDialog;

if !(_shop in ["swat_car", "firefighter_car", "srt_car", "strifedom_car"]) then {
	life_garageCount = -1;
	[[getPlayerUID player, playerSide, player], "TON_fnc_garageCount", 2] spawn life_fnc_MP;
} else {
	life_garageCount = 0;
};

life_veh_shop = [_shop, _spawnPoints, _shopFlag, _disableBuy];

if (life_bloodMoneyShop) then {
	ctrlSetText [100101, _shopTitle + (format [" - %1 BM", life_bloodMoney])];
} else {
	ctrlSetText [100101, _shopTitle];
};

if (_disableBuy) then {
	ctrlEnable [100107, false];
};

private _vehicleList = ["shopVehicles",_shop] call life_fnc_vehicleConfig;
private _diagControl = ((findDisplay 100100) displayCtrl 100102);
private _diagVehInfo = ((findDisplay 100100) displayCtrl 100104);

private _index = -1;
private _index = _vehicleList findIf {(_x select 0) isEqualTo "I_Plane_Fighter_04_F"};
// if ((_index isNotEqualTo -1) && !(374 in life_completedSeasonalQuests)) then {_vehicleList deleteAt _index};

// if (_shop in ["cop_ship","cop_air"]) then {
// 	private _index = _vehicleList findIf {(_x select 0) isEqualTo "O_SDV_01_F"};
// 	if ((_index isNotEqualTo -1) && (playerSide isEqualTo west) && !(663 in life_completedLifetimeQuests)) then {_vehicleList deleteAt _index};
// 	private _index = _vehicleList findIf {(_x select 0) isEqualTo "C_Scooter_Transport_01_F"};
// 	if ((_index isNotEqualTo -1) && (playerSide isEqualTo west) && !(663 in life_completedLifetimeQuests)) then {_vehicleList deleteAt _index};
// 	private _index = _vehicleList findIf {(_x select 0) isEqualTo "O_Heli_Transport_04_bench_F"};
// 	if ((_index isNotEqualTo -1) && (playerSide isEqualTo west) && !(664 in life_completedLifetimeQuests)) then {_vehicleList deleteAt _index};
// };


if (_shop isEqualTo "srt_car") then {
	private _index = _vehicleList findIf {(_x select 0) isEqualTo "B_G_Offroad_01_armed_F"};
	if ((_index isNotEqualTo -1) && (playerSide isEqualTo west) && ((A_stats_dominationStatsSRT param [0, 0]) < 1000)) then {_vehicleList deleteAt _index};
	private _index = _vehicleList findIf {(_x select 0) isEqualTo "O_MRAP_02_F"};
	if ((_index isNotEqualTo -1) && (playerSide isEqualTo west) && ((A_stats_dominationStatsSRT param [0, 0]) < 100)) then {_vehicleList deleteAt _index};
};

lbClear _diagControl;
_diagVehInfo ctrlSetStructuredText parseText "<t size='0.40'>&#160;</t><br/><t align='center'>Select a vehicle to purchase</t>";

private ["_className","_vehInfo"];
{
	_className = _x select 0;
	_vehInfo = [_className] call life_fnc_fetchVehInfo;
	if ((_x select 1) isEqualTo "") then {
		_diagControl lbAdd (_vehInfo select 3);
	} else {
		_diagControl lbAdd (_x select 1);
	};
	_diagControl lbSetPicture [(lbSize _diagControl)-1,(_vehInfo select 2)];
	_diagControl lbSetData [(lbSize _diagControl)-1,_className];
	_diagControl lbSetValue [(lbSize _diagControl)-1, _forEachIndex];
} forEach _vehicleList;

waitUntil {isNull (findDisplay 100100)};
if (life_bloodMoneyShop) then {life_bloodMoneyShop = false;};
