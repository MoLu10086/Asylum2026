// File: fn_initCasino.sqf
// Author: WitZ
// Description: Casino init

life_casino_closed = false;
publicVariable "life_casino_closed";

life_casino_session_winnings = createHashMap;

uiSleep 1;

["init"] spawn TON_fnc_blackJackSRV;
["init"] spawn TON_fnc_rouletteSRV;