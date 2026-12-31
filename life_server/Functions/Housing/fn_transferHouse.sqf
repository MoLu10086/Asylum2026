// File: fn_transferHouse
// Author: Jesse "tkcjesse"

params [
	["_playerObj", objNull, [objNull]],
	["_playerUID", "", [""]],
	["_building", objNull, [objNull]],
	["_price", -1, [0]]
];

if (isNull _playerObj || _playerUID isEqualTo "" || isNull _building || _price isEqualTo -1) exitWith {};

if ([_playerObj, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

uiSleep random(10);
uiSleep random(10);

private _oldOwner = _building getVariable ["ga_homeOwner", ""];
private _buildingID = _building getVariable ["ga_houseID", -1];
if (_oldOwner isEqualTo "") exitWith {};
if (_building getVariable ["ga_house_price",-1] isEqualTo -1) exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		[["life_houseTxn",false],"life_fnc_netSetVar",remoteExecutedOwner,false] spawn life_fnc_MP;
	};
};

[format ["UPDATE %1 SET pid='%3', player_keys='[]', sellprice='-1', gangid='-1', taxLastPayed=CURRENT_TIMESTAMP(), taxPlaytime='0', key_cap='0' WHERE id='%2'", SRV_houseTable, _buildingID, _playerUID], 1] call RDB_fnc_asyncCall;
["-HOUSETRANSFER-", _playerObj, name _playerObj, format ["purchased the house at POS: %1 from %2 for $%3", getPos _building, _oldOwner, [_price] call life_fnc_numberText]] call TON_fnc_logIt;

_building setVariable ["ga_house_keys", [], true];
_building setVariable ["ga_keycap", 0, true];
_building setVariable ["ga_locked", true, true];
private _buildingGang = _building getVariable ["ga_house_gang", -1];
_building setVariable ["ga_house_gang", -1, true];
_building setVariable ["ga_house_price", -1, true];
_building setVariable ["ga_homeOwner", _playerUID, true];
_building setVariable ["ga_house_tax", [false, false, 0, 0], true];


private _oldOwnerObj = [_oldOwner, false] call TON_fnc_getPlayer;

if (isNull _oldOwnerObj) then {
	//Player is not on this server...
	private _insertQuery = format ["INSERT INTO mailbox (pid,classname,value,type,qty,active,fromName,fromPid) VALUES('%1','%2','%3','1','1','1','%5','%4')", _oldOwner, (typeOf _building), _price, _playerUID, name _playerObj];
	[_insertQuery, 1] call RDB_fnc_asyncCall;
	format["-HOUSEMARKET- OFFLINE - Player %1(%2) purchased the building: %7 - %3 (%4) from pid %5 for %6", name _playerObj, getPlayerUID _playerObj, (typeOf _building), (getPosATL _building), _oldOwner, _price, _building getVariable ["ga_houseID","NO HOUSEID FOUND"]] call TON_fnc_diagLog;
} else {
	//Player is on this server currently...
	if !(_buildingGang isEqualTo -1) then {
		private _onlineMembers = [_buildingGang] call life_fnc_getOnlineMembers;
		if !(count _onlineMembers isEqualTo 0) then {[[_building,_buildingGang,_playerUID],"life_fnc_removeGangHouse",_onlineMembers] call life_fnc_MP;};
	};
	[4,_building,(getPlayerUID _oldOwnerObj),_price,_buildingGang] remoteExec ["life_fnc_handleHouse",_oldOwnerObj];
	format["-HOUSEMARKET- ONLINE - Player %1(%2) purchased the building: %7 - %3 (%4) from %5(%8) for %6", name _playerObj, getPlayerUID _playerObj, (typeOf _building), (getPosATL _building), name _oldOwnerObj, [_price] call life_fnc_numberText, _building getVariable ["ga_houseID","NO HOUSEID FOUND"], _oldOwner] call TON_fnc_diagLog;
};

if !(remoteExecutedOwner isEqualTo 0) then {
	[5,_building,(getPlayerUID _playerObj),_price] remoteExec ["life_fnc_handleHouse",remoteExecutedOwner];
	["moneyspenthouses", _price] remoteExec ["life_fnc_statArrUpdate", remoteExecutedOwner];
};
