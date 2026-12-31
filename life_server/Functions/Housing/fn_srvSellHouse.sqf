// Author: Tonic
// Description: Used in selling the house, sets the owned to 0 and will cleanup with a stored procedure on restart.
params [
	["_house",objNull,[objNull]],
	["_player",objNull,[objNull]]
];

if (isNull _player) exitWith {};

if ([_player, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
	
if (isNull _house) exitWith {
	systemChat ":SERVER:sellHouse: House is null";
	if !(remoteExecutedOwner isEqualTo 0) then {
		[["The server could not process your request properly, try again later. (error occurred)","basic"],"life_fnc_handleMessage",remoteExecutedOwner] spawn life_fnc_MP;
		[["life_houseTxn",false],"life_fnc_netSetVar",remoteExecutedOwner] spawn life_fnc_MP;
		[["life_action_in_use",false],"life_fnc_netSetVar",remoteExecutedOwner] spawn life_fnc_MP;
	};
};

private _uid = getPlayerUID _player;
private _houseID = _house getVariable ["ga_houseID", -1];
private _ownerID = _house getVariable ["ga_homeOwner", ""];

if !(_ownerID isEqualTo _uid) exitWith {
	if !(remoteExecutedOwner isEqualTo 0) then {
		[["The server could not process your request properly, try again later. (error occurred)","basic"],"life_fnc_handleMessage",remoteExecutedOwner] spawn life_fnc_MP;
		[["life_houseTxn",false],"life_fnc_netSetVar",remoteExecutedOwner] spawn life_fnc_MP;
		[["life_action_in_use",false],"life_fnc_netSetVar",remoteExecutedOwner] spawn life_fnc_MP;
	};
	format ["-EXPLOIT- %1 (%2) attemped to sell a property owned by %3 (ID:%4). Could be false positive?", (name _player), (getPlayerUID _player), _ownerID, _houseID] call TON_fnc_diagLog;
};

//random uiSleep times to prevent exploits
uiSleep round(random(5));
uiSleep round(random(5));

private _query = "";
private _housePos = getPosATL _house;

if (_houseID isEqualTo -1) then {
	_query = format ["SELECT id FROM %3 WHERE pos='%1' AND owned='1' AND pid='%2'",_housePos,_uid,SRV_houseTable];
	private _queryResult = [_query,2] call RDB_fnc_asyncCall;

	_houseID = (_queryResult select 0);
};

_query = format ["UPDATE %3 SET owned='0', pos='[]', gangid='-1' WHERE id='%1' AND pid='%2'",_houseID,_uid,SRV_houseTable];
[_query,1] call RDB_fnc_asyncCall;

_house setVariable ["ga_house_sold", nil, true];
_house setVariable ["ga_house_keys", nil, true];
_house setVariable ["ga_vcap", nil, true];
_house setVariable ["ga_phys_cap", nil, true];
_house setVariable ["ga_vinv", nil, true];
_house setVariable ["ga_pinv", nil, true];
_house setVariable ["ga_locked", nil, true];
_house setVariable ["ga_housebarrel", nil, true];
_house setVariable ["ga_greenhouse", nil, true];
_house setVariable ["ga_houseleadcontainer", nil, true];
_house setVariable ["ga_house_price", nil, true];
_house setVariable ["ga_house_tax", nil, true];

for "_i" from 1 to (getNumber (configFile >> "CfgVehicles" >> typeOf _house >> "numberOfDoors")) do {
	if ((_house getVariable [format ["bis_disabled_Door_%1", _i], 0]) isEqualTo 1) then {
		_house setVariable [format ["bis_disabled_Door_%1", _i], 0, true];
	};
};

format ["-HOUSESELL- %1 (%2) sold houseid %3 (%4), POS: %5.", (name _player), (getPlayerUID _player), _houseID, (typeOf _house), _housePos] call TON_fnc_diagLog;
if (isNull _player || (remoteExecutedOwner isEqualTo 0)) exitWith {};
[[2, _house, _uid], "life_fnc_handleHouse", remoteExecutedOwner] spawn life_fnc_MP;
