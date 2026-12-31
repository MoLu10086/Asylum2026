// File: TON_fnc_copValidationCheck.sqf
// Author: ObiWoki
// Description: Checks that a player is actually a cop on the serverside

while {uiSleep 180; true} do {
    private _copsOnline = allPlayers select {side _x == west && alive _x && (_x distance2d (getMarkerPos "Respawn_west")) > 1000};

    {
        if !(getPlayerUID _x in SRV_copList) then {
            // bye bye
            [_x, [130, _fnc_scriptNameParent]] spawn TON_fnc_wacServer;
        };
    } forEach _copsOnline;
};