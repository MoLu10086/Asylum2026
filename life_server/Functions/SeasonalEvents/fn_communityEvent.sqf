// Author: WitZ
// File: fn_communityEvent.sqf
// Description: Does community event things

params [
	["_caseType", "", [""]]
];

switch (_caseType) do {
	case ("init"): {
		// IDX 1: Enabled/Disabled
		// IDX 2: Active/Not active
		SRV_communityEvent = [true, false];
		publicVariable "SRV_communityEvent";
	};

	case ("activate"): {
		if (!(SRV_communityEvent select 0) || SRV_communityEvent select 1) exitWith {};

		[1, "Community Event: 50% reduction off APD equipment during the federal event!"] remoteExec ["life_fnc_broadcast", west];

		SRV_communityEvent = [true, true];
		publicVariable "SRV_communityEvent";

		waitUntil {uiSleep 15; !([] call life_fnc_activeFederalEvent)};

		SRV_communityEvent = [true, false];
		publicVariable "SRV_communityEvent";
	};
};