// File: fn_gangGarageAddSRV.sqf
// Author: Mr. Slick
// Description: Move players stored vehicle to gang garage

params [
	["_gangID", 0, [0]],
	["_playerObj", objNull, [objNull]],
	["_playerUID", "", [""]],
	["_plate", 0, [0]],
	["_vehicleDisplayName", "", [""]],
	["_myGangName", "", [""]]
];

private _maxGarage = 45;

if (_playerUID isEqualTo "" || _gangID isEqualTo 0 || isNull _playerObj || _plate isEqualTo 0) exitWith {};

// Make sure our player is in said gang
private _playerInGang = (_playerObj in ([_gangID] call life_fnc_getOnlineMembers));
if !(_playerInGang) exitWith {};

uiSleep (random 3);
uiSleep (random 2);
uiSleep (random 3);

// Check our garage count before adding another vehicle
if (([format ["SELECT COUNT(id) FROM vehicles WHERE gangid='%1' AND alive='1'", _gangID], 2, false] call RDB_fnc_asyncCall) param [0, 0] >= _maxGarage) exitWith {
	if !(isNull _playerObj) then {
		[format ["Your %1 has failed to move into %2's gang garage! Your gang garage already holds over %3 vehicles!", _vehicleDisplayName, _myGangName, _maxGarage], "basic"] remoteExec ["life_fnc_handleMessage", _playerObj];
	};
};

private _updateQuery = format ["UPDATE vehicles SET gangID=%1, pid=%1, active=0, alive=1 WHERE plate='%2' AND pid='%3'", _gangID, _plate, _playerUID];
[_updateQuery, 1] call RDB_fnc_asyncCall;

if !(isNull _playerObj) then {
	[format ["Your %1 has been moved into %2's gang garage!", _vehicleDisplayName, _myGangName], "basic"] remoteExec ["life_fnc_handleMessage", _playerObj];
};

format ["-GANGVEHICLEADD- %1 (%2) moved their %3 (Plate: %4) to their gang %5 (ID: %6) from their personal garage, POS: %7", (_playerObj getVariable ["ga_name", name _playerObj]), _playerUID, _vehicleDisplayName,_plate, _myGangName, _gangID, (getPosATL _playerObj)] call TON_fnc_diagLog;
