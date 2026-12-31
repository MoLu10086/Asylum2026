// File: fn_paroleClient.sqf
// Description: Applies a parole state change pushed down by TON_fnc_paroleSRV. The server owns the timer, this mirrors it for the HUD and writes back restored charges.

params [
	["_mode", "", [""]],
	["_data", 0, [0, createHashMap]]
];

if (isDedicated) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner isEqualTo 2)}) exitWith {};
if (_mode isEqualTo "") exitWith {};

switch (_mode) do {
	// Parole accepted, _data is the serverTime it runs out at
	case "start": {
		life_parole_end = _data;
		["Your bounty has been cleared and you are now on parole. Keep your bounty low.", "basic"] spawn life_fnc_handleMessage;
	};

	// Ran the full hour without violating
	case "expired": {
		life_parole_end = -1;
		["Your parole has ended. You are a free citizen.", "basic"] spawn life_fnc_handleMessage;
	};

	// Violated, _data is the full charge set the server restored
	case "violated": {
		life_parole_end = -1;

		if (_data isEqualType createHashMap) then {
			A_stats_crimes = _data;
			[] call life_fnc_updateWantedAmount;
		};

		["You have violated your parole. Your original bounty is back, you have been charged for the violation and your tracking bracelet is live.", "warning"] spawn life_fnc_handleMessage;
	};

	// Jailed on active parole, _data is the charge set with held charges put back so the sentence covers everything owed
	case "restore": {
		if (_data isEqualType createHashMap) then {
			A_stats_crimes = _data;
			[] call life_fnc_updateWantedAmount;
		};

		["Your parole ends here. The charges it was holding are back on your record.", "basic"] spawn life_fnc_handleMessage;
	};

	// Parole cancelled without penalty (pardoned, server cycle)
	case "cancel": {
		life_parole_end = -1;
	};
};
