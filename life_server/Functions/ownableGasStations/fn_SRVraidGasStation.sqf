// File: fn_SRVraidGasStation.sqf
// Author: ObiWoki
// Description: raid gas station srv

params [
	["_playerObject", objNull, [objNull]],
	["_gasStationLocation", "", [""]]
];

private _retrieve_pointer = {
	params [["_ownGasLocation", "", [""]]];

	private _serverGasStationData = switch (_ownGasLocation) do {
		case "owngas_athira": {SRV_ownableGasStation_athira};
		case "owngas_pyrgos": {SRV_ownableGasStation_pyrgos};
		case "owngas_kavala": {SRV_ownableGasStation_kavala};
		default {[]};
	};

	_serverGasStationData
};

if ([_playerObject, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if (_playerObject == objNull) exitWith {};
if (_gasStationLocation == "") exitWith {};

private _serverGasStationData = [_gasStationLocation] call _retrieve_pointer;

private _serverGasStationVarName = switch (_gasStationLocation) do {
	case "owngas_athira": {"SRV_ownableGasStation_athira"};
	case "owngas_pyrgos": {"SRV_ownableGasStation_pyrgos"};
	case "owngas_kavala": {"SRV_ownableGasStation_kavala"};
	default {[]};
};

if (count _serverGasStationData == 0) exitWith {};
if ((_serverGasStationData select 7) > (serverTime - (60 * 7.5))) exitWith {};
// Same 5 min grace as the client check, keep both the same
if ((_serverGasStationData select 0) > (serverTime - (60 * 5))) exitWith {};

_serverGasStationData set [5, true];
_serverGasStationData set [6, false];
_serverGasStationData set [8, getPlayerUID _playerObject];
publicVariable _serverGasStationVarName;

private _raidMarkerLocal = createMarker [format["%1_raid", (_serverGasStationData select 11)], getPos (_serverGasStationData select 9)];
_raidMarkerLocal setMarkerType "mil_dot";
_raidMarkerLocal setMarkerColor "ColorRed";
_raidMarkerLocal setMarkerText "Raid in progress";

[_gasStationLocation] spawn {
	params["_gasStationLocation"];
	for "_i" from 0 to 90 step 1 do {
		private _serverGasStationData = switch (_gasStationLocation) do {
			case "owngas_athira": {SRV_ownableGasStation_athira};
			case "owngas_pyrgos": {SRV_ownableGasStation_pyrgos};
			case "owngas_kavala": {SRV_ownableGasStation_kavala};
			default {[]};
		};
		// 7.5 minute timer
		uiSleep 5;
		if !(_serverGasStationData select 5) exitWith {};
		playSound3D [MISSION_ROOT + "sounds\bankalarm.ogg", (_serverGasStationData select 10), false, (getPosATL (_serverGasStationData select 10)), 5, 1, 100];
	};
};


// buyTimeStamp, ownerTimeOut, ownerUID, moneyInSafe, moneyEarnedTotal, beingRaided, raidSucces, lastRaid, raider, door, vault, marker
private _raidStartTime = serverTime;
private _succes = true;
private _raider = _serverGasStationData select 8;
private _owner = _serverGasStationData select 2;
private _stage = 0;
// What the raider and owner get told if the raid fails
private _failMessage = "Your efforts were good but the owner either lost ownership or managed to defuse the bomb fast enough so your raid failed";
private _ownerMessage = "";
while {_raidStartTime > (serverTime - (60 * 7.5))} do {
	// Re-fetched every iteration -- the pointer doesn't survive across a while loop in SQF
	private _serverGasStationData = [_gasStationLocation] call _retrieve_pointer;

	if ((owner _playerObject) isEqualTo 2) exitWith {_succes = false}; // Client disconnected, stop the raid
	if !(_serverGasStationData select 5) exitWith {_succes = false};
	if ((_serverGasStationData select 2) == "") exitWith {_succes = false};

	// Raid dies if the cops cuff or kill the raider
	if (_playerObject getVariable ["ga_restrained", false]) exitWith {
		_succes = false;
		_failMessage = "The police got the cuffs on you before the charge went off, your raid failed";
		_ownerMessage = "The police arrested the raider before the charge went off, your gas station is safe";
	};
	if !(alive _playerObject) exitWith {
		_succes = false;
		_failMessage = "You died before the charge went off, your raid failed";
		_ownerMessage = "The raider was killed before the charge went off, your gas station is safe";
	};

	private _previousStage = _stage;
	private _messageExtra = "";
	switch (true) do {
		case (_raidStartTime < (serverTime - (60 * 6.5)) && _stage == 5): {_stage = 6; _messageExtra = "1";};
		case (_raidStartTime < (serverTime - (60 * 5.5)) && _stage == 4): {_stage = 5; _messageExtra = "2";};
		case (_raidStartTime < (serverTime - (60 * 4.5)) && _stage == 3): {_stage = 4; _messageExtra = "3";};
		case (_raidStartTime < (serverTime - (60 * 3.5)) && _stage == 2): {_stage = 3; _messageExtra = "4";};
		case (_raidStartTime < (serverTime - (60 * 2.5)) && _stage == 1): {_stage = 2; _messageExtra = "5";};
		case (_raidStartTime < (serverTime - (60 * 1.5)) && _stage == 0): {_stage = 1; _messageExtra = "6";};
	};

	if (_stage != _previousStage) then {
		[format["Your gas station is being raided, quickly rush towards it and defuse the bomb, you have %1 remaining",_messageExtra], "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {(getPlayerUID _x == _owner)}];
		[format["Your raid on the gas station is still in progress, keep defending it for %1 more minutes", _messageExtra], "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {(getPlayerUID _x == _raider)}];
	};
	uiSleep 2;
};

// Re-fetched here too -- the pointer doesn't survive entering/leaving a while loop in SQF
private _serverGasStationData = [_gasStationLocation] call _retrieve_pointer;

_serverGasStationData set [7, serverTime];
publicVariable _serverGasStationVarName;

if (_succes) then {
	_serverGasStationData set [6, true];
	publicVariable _serverGasStationVarName;
	["Your efforts were good but you still failed to defend your gas station from being raided", "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {(getPlayerUID _x == _owner)}];
	["You have successfully raided the gas station, quickly enter to retrieve your reward from the stash the gate will close in 60 seconds", "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {(getPlayerUID _x == _raider)}];
	private _door = _serverGasStationData select 9;
	{_door animate [_x, 1] } forEach (animationNames _door);
	private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
	for "_i" from 1 to _numberOfDoors do {
		_door setVariable [format ["bis_disabled_Door_%1", _i], 0, true];
	};
	uiSleep 60;
} else {
	[_failMessage, "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {(getPlayerUID _x == _raider)}];
	if (_ownerMessage isNotEqualTo "") then {
		[_ownerMessage, "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {(getPlayerUID _x == _owner)}];
	};
};

["Your stashes vault has been closed again", "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {(getPlayerUID _x == _owner)}];
["The vault you raided is closed now", "basic"] remoteExec ["life_fnc_handleMessage", allPlayers select {(getPlayerUID _x == _raider)}];

// Re-fetched again -- the pointer doesn't survive on the server side either
private _serverGasStationData = [_gasStationLocation] call _retrieve_pointer;

_serverGasStationData set [5, false];
_serverGasStationData set [6, false];
_serverGasStationData set [7, serverTime];
_serverGasStationData set [8, ""];
publicVariable _serverGasStationVarName;

private _door = _serverGasStationData select 9;
{_door animate [_x, 0] } forEach (animationNames _door);
private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _door) >> "numberOfDoors");
for "_i" from 1 to _numberOfDoors do {
	_door animate [format ["door_%1_rot", _i], 0];
	_door setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
};

deleteMarker _raidMarkerLocal;