// File: fn_changeServCycle.sqf

params [
	["_type", -1, [0]],
	["_minutes", -1, [0]],
	["_player", objNull, [objNull]],
	["_pid", "", [""]]
];
if (_type isEqualTo -1 || _minutes isEqualTo -1 || isNull _player || _pid isEqualTo "") exitWith {};
if (remoteExecutedOwner isEqualTo 0) exitWith {};

if ([_player, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};
if ([_player] call TON_fnc_isAdmin) exitWith {};

if !(_type in [0, 1, 2]) exitWith {};
if !(_minutes in [5, 15, 30, 60, 90]) exitWith {};

private _typeName = switch (_type) do {
	// Soft restart - no update
	case 0: {serverUpdate = false; serverHardReboot = false; "Soft"};
	// Hard restart - no update
	case 1: {serverUpdate = false; serverHardReboot = true; "Hard"};
	// Hard restart - update
	case 2: {serverUpdate = true; serverHardReboot = true; "Update"};
};

serverCycleLength = ((_minutes * 60) + 15) + (serverTime - serverStartTime);

private _rebootInfo = if (serverHardReboot) then {
	"THIS WILL BE A HARD RESTART, so you will need to join the server again from the server selection screen."
} else {
	"THIS WILL BE A SOFT RESTART, so you will automatically be returned to the lobby."
};

[1, format ["<t align='center'><t align='center' size='1.2' color='#ff0000'>Server Restart</t><br />The server restart time has been adjusted by an Admin and will reboot for maintenance in <t color='#ff0000'>%1 minutes</t>! We recommend that you press Y and click ""SYNC DATA"". %2 You are on Asylum Redux.", _minutes, _rebootInfo]] remoteExecCall ["life_fnc_broadcast", -2];
format ["-ADMINACTION- %1 (%2) adjusted the server restart, Mode: %3 %4 minute(s).", (name _player), getPlayerUID _player, _typeName, _minutes] call TON_fnc_diagLog;

uiSleep 10;
publicVariable "serverCycleLength";
