// File: handleServCycle.sqf

private _cycleLength = (5 * 60) * 60; // Length of time in seconds the servers up before it restarts
private _startTime = serverTime; // Current serverTime, since serverTime is not reset after reloading missions
private _notificationTimes = [3600, 1800, 600, 300, 120, 60]; // Time in seconds before restart a notification is shown.

serverHardReboot = true;
serverUpdate = false;
serverStartTime = _startTime;
serverCycleLength = _cycleLength;

publicVariable "serverStartTime"; // Broadcast servers start time for Y-menu time till restart calculation
publicVariable "serverCycleLength"; // Broadcast length of time till next restart

if (serverTime > (serverCycleLength * 2)) then {
	serverHardReboot = true;
} else {
	// Switch to false to re-enable soft restarts
	serverHardReboot = false;
};

[] spawn{
	// Wait till 240 seconds before restart
	waitUntil {uiSleep 3; serverTime >= ((serverStartTime + serverCycleLength) - 240)};
	[] remoteExec ["life_fnc_notifyServerRestart", -2];

	// Wait till 60 seconds before restart
	waitUntil {uiSleep 3; serverTime >= ((serverStartTime + serverCycleLength) - 60)};

	["storeTaxedMoney"] spawn TON_fnc_govSystemSRV;
	[2] spawn TON_fnc_cartelSRV;

	serverRestartLock = true;
	publicVariable "serverRestartLock";
};

[] spawn{
	waitUntil {uiSleep 3; serverTime >= (serverStartTime + serverCycleLength)};// Wait for server time to meet the cycleLength requirement
	waitUntil {uiSleep 3; SRV_VehiclesSaved};

	if (serverHardReboot) then {
	"JtzgjcqeFqQEckWJxfCB" serverCommand "#lock";

	{
    _steamID = (getUserInfo _x) select 2;
    "JtzgjcqeFqQEckWJxfCB" serverCommand ("#kick " + (_steamID));
	} forEach allUsers;
	uiSleep 10;

		"JtzgjcqeFqQEckWJxfCB" serverCommand "#shutdown";
	} else {
		"JtzgjcqeFqQEckWJxfCB" serverCommand "#restart";
	};
};

[] spawn{
	waitUntil{uiSleep 5; ((serverStartTime + serverCycleLength) - servertime) < -120};// Fail safe incase server dont restart for some reason, if time is negative 2 minutes restart
	waitUntil{uiSleep 3; SRV_VehiclesSaved};

	if (serverHardReboot) then {
	"JtzgjcqeFqQEckWJxfCB" serverCommand "#lock";

	{
	_steamID = (getUserInfo _x) select 2;
	"JtzgjcqeFqQEckWJxfCB" serverCommand ("#kick " + (_steamID));
	} forEach allUsers;
	uiSleep 10;

		"JtzgjcqeFqQEckWJxfCB" serverCommand "#shutdown";
	} else {
		"JtzgjcqeFqQEckWJxfCB" serverCommand "#restart";
	};
};



while {true} do {
	{
		private _notificationServerTime = (serverStartTime + serverCycleLength) - _x;

		if (serverTime < _notificationServerTime) then {
			waitUntil {uiSleep 3; serverTime > _notificationServerTime || serverCycleLength != _cycleLength};
			if (serverCycleLength != _cycleLength) exitWith {};

			if (serverHardReboot) then {
				if (serverUpdate) then {
					//[1, format ["<t color='#ff0000'><t size='1.2'><t align='center'>Server Update<br/><t align='center'><t size='0.9'>A HARD server restart will occur in %1 minutes. <br /><t color='#bbbbff'><t size='0.8'>We recommend that you press Y and click ""SYNC DATA"" now. The server will only be down for a short duration. You can find patch notes on the forums at www.gaming-asylum.com. %2", (_x / 60),_switchText]] remoteExecCall ["life_fnc_broadcast", -2];
					[1, format ["<t color='#ff0000'><t size='1.2'><t align='center'>Server Update<br/><t align='center'><t size='0.9'>A HARD server restart will occur in %1 minutes. <br /><t color='#bbbbff'><t size='0.8'>We recommend that you press Y and click ""SYNC DATA"" now. The server will only be down for a short duration. You can find patch notes on the forums at www.gaming-asylum.com. You are on Asylum Server #%2.", (_x / 60),ASY_Server]] remoteExecCall ["life_fnc_broadcast", -2];
				} else {
					//[1, format ["<t color='#ff0000'><t size='1.2'><t align='center'>Server Restart<br/><t align='center'><t size='0.9'>A HARD server restart will occur in %1 minutes. <br /><t color='#bbbbff'><t size='0.8'>We recommend that you press Y and click ""SYNC DATA"". THIS WILL BE A HARD RESTART, so you will need to join the server again from the server selection screen. %2", (_x / 60),_switchText]] remoteExecCall ["life_fnc_broadcast", -2];
					[1, format ["<t color='#ff0000'><t size='1.2'><t align='center'>Server Restart<br/><t align='center'><t size='0.9'>A HARD server restart will occur in %1 minutes. <br /><t color='#bbbbff'><t size='0.8'>We recommend that you press Y and click ""SYNC DATA"". THIS WILL BE A HARD RESTART, so you will need to join the server again from the server selection screen. You are on Asylum Server #%2.", (_x / 60),ASY_Server]] remoteExecCall ["life_fnc_broadcast", -2];
				};
			} else {
				//[1, format ["<t color='#ff0000'><t size='1.2'><t align='center'>Server Restart<br/><t align='center'><t size='0.9'>A SOFT server restart will occur in %1 minutes. <br /><t color='#bbbbff'><t size='0.8'>We recommend that you press Y and click ""SYNC DATA"". THIS WILL BE A SOFT RESTART, so you will automatically be returned to the lobby. %2", (_x / 60),_switchText]] remoteExecCall ["life_fnc_broadcast", -2];
				[1, format ["<t color='#ff0000'><t size='1.2'><t align='center'>Server Restart<br/><t align='center'><t size='0.9'>A SOFT server restart will occur in %1 minutes. <br /><t color='#bbbbff'><t size='0.8'>We recommend that you press Y and click ""SYNC DATA"". THIS WILL BE A SOFT RESTART, so you will automatically be returned to the lobby. You are on Asylum Server #%2.", (_x / 60),ASY_Server]] remoteExecCall ["life_fnc_broadcast", -2];
			};
		};

		if (serverCycleLength != _cycleLength) exitWith {};
	} forEach _notificationTimes;

	if (serverCycleLength isEqualTo _cycleLength) exitWith {}; //Server cycle has not been modified since the last time it was set, server restart is ready to happen
	if !(serverCycleLength isEqualTo _cycleLength) then {_cycleLength = serverCycleLength;}; //Server cycle was modified, the notification loop was exitied, start it over again.
};