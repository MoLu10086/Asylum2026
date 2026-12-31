// File: fn_hudSetup.sqf
// Author: Tonic
// Description: Setups the hud for the player?

disableSerialization;

2 cutRsc ["ga_playerHUD", "PLAIN"];
[] call life_fnc_hudUpdate;

[] spawn{
	for "_i" from 0 to 1 step 0 do {
		[] call life_fnc_hudUpdate;
		uiSleep 1;
	};
};
