// File: fn_updateProperty.sqf

params [
	["_property", objNull, [objNull]],
	["_player", objNull, [objNull]],
	["_mode", "", [""]],
	["_value", -1, [0]],
	["_propertyID", -1, [0]],
	["_toAdd", false, [false]]
];

if (isNull _player) exitWith {};
if ([_player, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

private _maxHouseKeys = 10;
private _failed = false;
private _pid = getPlayerUID _player;

if (isNull _property || _mode isEqualTo "" || _pid isEqualTo "") exitWith {
	if (remoteExecutedOwner isNotEqualTo 0) then {
		["Your property upgrades did not complete! Please try again...", "warning"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
		["life_houseTxn", false] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
		["life_action_in_use", false] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
	};
};

if (_propertyID isEqualTo -1) then {
	_propertyID = _property getVariable ["ga_houseID", -1];
};

private ["_query", "_queryResult"];

if (_propertyID isEqualTo -1) then {
	private _propertyPos = getPosATL _property;

	_query = format ["SELECT id FROM %3 WHERE pos='%1' AND owned='1' AND pid='%2'", _propertyPos, _pid, SRV_houseTable];
	_queryResult = [_query, 2] call RDB_fnc_asyncCall;

	if !(_queryResult isEqualTo []) then {
		_propertyID = _queryResult select 0;
	} else {
		_failed = true;
	};
};

private _currentPhys = (_property getVariable ["ga_phys_cap",0]);
private _currentVirt = (_property getVariable ["ga_vcap",0]);
if (_currentPhys isEqualTo 0 || _currentVirt isEqualTo 0) then {_failed = true;};

if (_failed) exitWith {
	if (remoteExecutedOwner isNotEqualTo 0) then {
		["Your property upgrades did not complete! The server could not find your property...", "warning"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
		["life_houseTxn", false] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
		["life_action_in_use", false] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
	};
};

switch (_mode) do {
	case "vstorage": {
		//upgrades storage by 500
		_query = format ["UPDATE %4 SET virt_cap='%1' WHERE id='%2' AND pid='%3'", _value, _propertyID, _pid, SRV_houseTable];
		_property setVariable ["ga_vcap", _value, true];
	};
	case "pstorage": {
		//upgrades storage by 150
		_query = format ["UPDATE %4 SET phys_cap='%1' WHERE id='%2' AND pid='%3'", _value, _propertyID, _pid, SRV_houseTable];
		_property setVariable ["ga_phys_cap", _value, true];
	};
	case "aging": {
		_query = format ["UPDATE %1 SET scotch='1' WHERE id='%2' AND pid='%3'", SRV_houseTable, _propertyID, _pid];
		_property setVariable ["ga_housebarrel", true, true];
	};
	case "greenhouse": {
		_query = format ["UPDATE %1 SET greenhouse='1' WHERE id='%2' AND pid='%3'", SRV_houseTable, _propertyID, _pid];
		_property setVariable ["ga_greenhouse", true, true];
	};
	case "leadcontainer": {
		_query = format ["UPDATE %1 SET leadcontainer='1' WHERE id='%2' AND pid='%3'", SRV_houseTable, _propertyID, _pid];
		_property setVariable ["ga_houseleadcontainer", true, true];
	};
	case "spareKey": {
		private _newValue = _value + 1;
		_value = _newValue;
		if (_newValue > _maxHouseKeys) exitWith {};
		_query = format ["UPDATE %1 SET key_cap='%4' WHERE id='%2' AND pid='%3'", SRV_houseTable, _propertyID, _pid, _newValue];
		_property setVariable ["ga_keycap", _newValue, true];
	};
	default {""};
};

if (_query isEqualTo "") exitWith {
	if (remoteExecutedOwner isNotEqualTo 0) then {
		["Your property upgrades did not complete! There was an issue serverside - report this to a developer.", "warning"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
		["life_houseTxn", false] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
		["life_action_in_use", false] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
	};
};

[_query, 1] call RDB_fnc_asyncCall;

if (remoteExecutedOwner isNotEqualTo 0) then {
	["Your property upgrades are complete!", "basic"] remoteExec ["life_fnc_handleMessage", remoteExecutedOwner];
	["life_houseTxn", false] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
	["life_action_in_use", false] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
};

if (_mode isNotEqualTo "") then {
	private _upgradeAmount = if (_value isEqualTo -1) then {1} else {_value};
	format ["-HOUSEUPGRADE- %1 (%2) bought property upgrade (%3) by %4, POS: %5, House ID: %6", (name _player), (getPlayerUID _player), _mode, _upgradeAmount, getPos _property, _propertyID] call TON_fnc_diagLog;
};
