// File: fn_repairBuildingSRV.sqf
// Author: Mr. Slick

params [
	["_playerObj", objNull, [objNull]],
	["_oldBuilding", objNull, [objNull]],
	["_ruins", objNull, [objNull]],
	["_isHomeOwner", true, [true]]
];

if (isNull _playerObj || isNull _oldBuilding || isNull _ruins) exitWith {};

if ([_playerObj, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _houseTerrainObject = (nearestTerrainObjects [(getPosATL _oldBuilding), ["House"], 4, true, true]) param [0, objNull];
private _oldHouseObject = [getPosATL _oldBuilding] call life_fnc_getHouseAtPosition;
private _houseID = _oldBuilding getVariable ["ga_houseid", -1];
private _houseType = typeOf _oldBuilding;

private _newHouse = createVehicle [_houseType, [random 999, random 999, 999], [], 0, "CAN_COLLIDE"];
waitUntil {!isNil "_newHouse" && {!isNull _newHouse}};

(_oldBuilding getVariable ["ga_house_info", []]) params ["_xDirAndUp", "_xPos", "_xDir"];

_newHouse setVectorDirAndUp _xDirAndUp;
_newHouse setDir _xDir;
_newHouse setPosATL _xPos;

// If new variables are added to a house, ADD THEM HERE!
private _houseVars = ["ga_houseaged", "ga_houseid", "ga_homeowner", "ga_house_info", "ga_houseleadcontainer", "ga_locked", "ga_phys_cap", "ga_greenhouse", "ga_vcap", "ga_housebarrel", "ga_house_keys", "ga_house_gang", "ga_house_price", "ga_house_tax"];
private _housePublicVars = ["ga_houseid", "ga_homeowner", "ga_houseleadcontainer", "ga_locked", "ga_phys_cap", "ga_greenhouse", "ga_vcap", "ga_housebarrel", "ga_house_keys", "ga_house_gang", "ga_house_price", "ga_house_tax"];

{
	private _varString = _x;
	private _varData = _oldBuilding getVariable _varString;
	if !(isNil "_varData") then {
		_newHouse setVariable [_varString, _varData, (_varString in _housePublicVars)];
	};
} forEach _houseVars;

[_newHouse, _houseID] spawn TON_fnc_initHouseInventory;

deleteVehicle _ruins;

if !(isNull _oldHouseObject) then {
	[_oldHouseObject] spawn {
		params ["_oldHouseObject"];
		uiSleep 5;
		deleteVehicle _oldHouseObject;
	};
};

if (_isHomeOwner) then {
	["houseRepaired", [_newHouse, _oldBuilding]] remoteExec ["life_fnc_civRepairBuilding", _playerObj];
} else {
	private _playerArray = allPlayers;
	private _gangHouseOwner = (_playerArray param [_playerArray findIf {getPlayerUID _x isEqualTo (_building getVariable ["ga_homeOwner", ""])}, objNull]);

    if (isNull _gangHouseOwner) exitWith {};

    ["houseRepaired", [_newHouse, _oldBuilding]] remoteExec ["life_fnc_civRepairBuilding", _gangHouseOwner];
};

if !((_newHouse getVariable ["ga_house_gang", -1]) isEqualTo -1) then {
	private _gangID = _newHouse getVariable ["ga_house_gang", -1];
	private _onlineMembers = [_gangID] call life_fnc_getOnlineMembers;
	["gangHouseRepaired", [_newHouse, _oldBuilding]] remoteExec ["life_fnc_civRepairBuilding", _onlineMembers];
};

for "_i" from 1 to (getNumber(configFile >> "CfgVehicles" >> _houseType >> "numberOfDoors")) do {
	if ((_newHouse getVariable [format ["bis_disabled_Door_%1", _i], 0]) isEqualTo 0) then {
		if (typeOf _newHouse in ["Land_i_Shop_01_V1_F", "Land_i_Shop_01_V2_F", "Land_i_Shop_01_V3_F"]) then {
			if (_i != 1 && _i != 3) then {
				_newHouse setVariable [format["bis_disabled_Door_%1",_i],1,true];
			};
		} else {
			_newHouse setVariable [format["bis_disabled_Door_%1",_i],1,true];
		};
	};
};