// File: fn_persistentVehiclesInit.sqf

[] spawn TON_fnc_persistentVehiclesLoad;
[] spawn{
	waitUntil{!isNil "serverStartTime" && !isNil "serverCycleLength"};
	waitUntil{serverTime >= ((serverStartTime + serverCycleLength) - 20)};//Wait till 15 seconds before restart
	[] call TON_fnc_persistentVehiclesSave;
};