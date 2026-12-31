//	File: fn_swatEnroll
//	Author: Jesse "tkcjesse"

params [
	["_realSWAT", true, [true]]
];

switch (_realSWAT) do
{
	case true: {
		if !(life_isSwat) exitWith {};
		if !(SRV_SWATrequested) exitWith {["Sorry, SWAT officers are not needed at this time.", "basic"] spawn life_fnc_handleMessage;};
		if ((SRV_activeSWAT select 1) >= (SRV_activeSWAT select 0)) exitWith {["Sorry, all the slots available for the SWAT deployment have been filled.", "basic"] spawn life_fnc_handleMessage;};
		["action", "reportswat", 1] spawn life_fnc_handleQuest;

		// Report for SWAT
		[[player, true], "TON_fnc_registerSwat", 2] call life_fnc_MP;

	};
	case false: {
		if (life_isSwat) exitWith {["Sorry, SWAT officers should make use of their SWAT loadouts.", "basic"] spawn life_fnc_handleMessage;};
		if !(SRV_EnhancedResponseRequested) exitWith {["Sorry, there is no need for Enhanced Response at the moment.", "basic"] spawn life_fnc_handleMessage;};
		if ((SRV_activeEnhancedResponse select 1) >= (SRV_activeEnhancedResponse select 0)) exitWith {["Sorry, all the Enhanced Response gear has already been handed out.", "basic"] spawn life_fnc_handleMessage;};

		// Report for Enhanced Response loadout
		[[player, false], "TON_fnc_registerSwat", 2] call life_fnc_MP;
	};
};