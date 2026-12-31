// Author: Tonic
// Description: Adds purchased house to DB

params [
	["_playerObj",objNull,[objNull]],
	["_playerUID","",[""]],
	["_bldgObj",objNull,[objNull]]
];

if (isNull _playerObj || isNull _bldgObj) exitWith {};
if ([_playerObj, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if !(_playerUID isEqualTo (getPlayerUID _playerObj)) exitWith {}; // spoof check

private _bldgPos = getPosATL _bldgObj;
private _buyPrice = ["getBuyPrice", typeOf _bldgObj] call life_fnc_houseConfig;
private _houseIsOwned = !(isNil {_bldgObj getVariable "ga_houseID"});

//random uiSleep times to prevent players from buying same house if they click buy at same time
uiSleep round(random(4));
uiSleep round(random(4));
uiSleep round(random(4));

private _query = format ["SELECT id FROM %1 WHERE pos='%2' AND owned='1'", SRV_houseTable, _bldgPos];
private _queryResult = [_query, 2] call RDB_fnc_asyncCall;

if (remoteExecutedOwner isEqualTo 0) exitWith {};
if (_houseIsOwned || !(_queryResult isEqualTo [])) exitWith {
	[[3,_bldgObj,_playerUID],"life_fnc_handleHouse",remoteExecutedOwner,false] spawn life_fnc_MP;
	[["life_action_in_use",false],"life_fnc_netSetVar",remoteExecutedOwner,false] spawn life_fnc_MP;
	[["life_houseTxn",false],"life_fnc_netSetVar",remoteExecutedOwner,false] spawn life_fnc_MP;
};

private _classname = (typeOf _bldgObj);
private _virtCap = if (_classname in ["Land_i_Garage_V1_F", "Land_i_Garage_V2_F", "Land_i_Garage_V1_dam_F", "Land_i_Garage_V2_dam_F"]) then {50} else {100};
private _physCap = if (_classname in ["Land_i_Garage_V1_F", "Land_i_Garage_V2_F", "Land_i_Garage_V1_dam_F", "Land_i_Garage_V2_dam_F"]) then {50} else {100};

_query = format ["INSERT INTO %1 (pid, classname, pos, virt_inv, phys_inv, virt_cap, phys_cap, taxLastPayed) VALUES('%2', '%3', '%4', '""[[],0]""', '""[[],0]""', '%5', '%6', CURRENT_TIMESTAMP())", SRV_houseTable, _playerUID, _classname, _bldgPos, _virtCap, _physCap];
[_query, 1] call RDB_fnc_asyncCall;

uiSleep 4;

private _oldHouseOwner = _bldgObj getVariable ["ga_homeOwner", ""];
private _oldHousePrice = _bldgObj getVariable ["ga_house_price", -1];
private _extraLog = if ((isNil {_bldgObj getVariable "ga_houseID"}) && !(_oldHouseOwner isEqualTo "")) then {
	format [", Already Owned by %1, Set Price: $%2", _oldHouseOwner, [_oldHousePrice] call life_fnc_numberText]
} else {""};

_query = format ["SELECT id FROM %1 WHERE pos='%2' AND pid='%3' AND owned='1'", SRV_houseTable, _bldgPos, _playerUID];
_queryResult = [_query, 2] call RDB_fnc_asyncCall;

_bldgObj setVariable ["ga_houseID", _queryResult select 0, true];
_bldgObj setVariable ["ga_house_keys", [], true];
_bldgObj setVariable ["ga_keycap", 0, true];
_bldgObj setVariable ["ga_vcap", _virtCap, true];
_bldgObj setVariable ["ga_phys_cap", _physCap, true];
_bldgObj setVariable ["ga_house_tax", [false, false, 0, 0], true];

private _houseMapData = [[vectorDir _bldgObj, vectorUp _bldgObj], getPosATL _bldgObj, getDir _bldgObj];
_bldgObj setVariable ["ga_house_info", _houseMapData];

for "_i" from 1 to (getNumber(configFile >> "CfgVehicles" >> (typeOf _bldgObj) >> "numberOfDoors")) do {
	if ((_bldgObj getVariable [format["bis_disabled_Door_%1",_i],0]) isEqualTo 0) then {
		if (typeOf _bldgObj in ["Land_i_Shop_01_V1_F", "Land_i_Shop_01_V2_F", "Land_i_Shop_01_V3_F"]) then {
			if (_i != 1 && _i != 3) then {
				_bldgObj setVariable [format["bis_disabled_Door_%1",_i],1,true];
			};
		} else {
			_bldgObj setVariable [format["bis_disabled_Door_%1",_i],1,true];
		};
	};
};

if (remoteExecutedOwner isEqualTo 0) exitWith {};
[[1,_bldgObj,_playerUID],"life_fnc_handleHouse",remoteExecutedOwner,false] spawn life_fnc_MP;

format ["-HOUSEBUY- %1 (%2) bought house %6(%3) for $%4, POS: %5%7", (name _playerObj), (getPlayerUID _playerObj), (_queryResult select 0), [_buyPrice] call life_fnc_numberText, _bldgPos, _classname, _extraLog] call TON_fnc_diagLog;
