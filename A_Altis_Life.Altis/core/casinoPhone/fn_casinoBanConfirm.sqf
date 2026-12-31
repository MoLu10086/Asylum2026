// File: fn_casinoBanConfirm.sqf
// Description: Casino self-exclusion, run from the phone Settings row. Persists players.casino_banned=1 server side and hides the Casino app at once; the server enforces the ban too, so a tampered client still cannot deal.
// Undo is admin-only: UPDATE players SET casino_banned=0 WHERE playerid=... applies on the player's next connect.
if (player getVariable ["ga_casinoBanned", false]) exitWith {
    ["You are already excluded from the casino.","basic"] spawn life_fnc_handleMessage;
};

private _ok = [
    "<t align='center'>This setting is for those who lack self control. If you click ""Ban me"" you will be permanently blocked from using the casino app. You will need an admin to un-do it.</t>",
    "Casino Ban",
    "Ban me",
    "LET IT RIDE"
] call BIS_fnc_guiMessage;
if (!_ok) exitWith {};

// apply: optimistic client gate (immediate phone hide) + server-side persist & enforcement
player setVariable ["ga_casinoBanned", true];
[["ban", []], "TON_fnc_blackJackPhoneSRV", 2] spawn life_fnc_MP;
["You've excluded yourself from the casino. An admin can lift it.","info"] spawn life_fnc_handleMessage;

// conditions are evaluated only at phone-open (fn_p_openMenu), so re-render the phone now to drop the app.
closeDialog 0;                                            // close the Settings dialog
waitUntil { isNull (findDisplay 2900) };                  // Settings torn down
if (!isNull (findDisplay 90000)) then {                   // phone still open behind Settings? re-render it
    closeDialog 0;
    waitUntil { isNull (findDisplay 90000) && {!dialog} };
    [] call life_fnc_p_openMenu;                          // reopen -> Casino {condition} re-checked -> hidden
};
