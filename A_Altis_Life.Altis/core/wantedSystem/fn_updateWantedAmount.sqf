// Description: Update necessary sources with your wanted amount

// Calculate your current wanted amount based on your charges
private _wantedAmount = [A_stats_crimes] call life_fnc_getWantedAmount;

// Set variables
life_wantedAmount = _wantedAmount;
player setVariable ["ga_wantedAmt", _wantedAmount, true];

// Update HUD
[] call life_fnc_hudUpdate;

// Sync to database
[8] call life_fnc_ClupdatePartial;