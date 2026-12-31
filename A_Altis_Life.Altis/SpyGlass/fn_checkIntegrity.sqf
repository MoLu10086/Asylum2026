// File: fn_checkIntegrity.sqf
// Author: WitZ
// Description: One file for some money checks
// Usage: if ([] call life_fnc_checkIntegrity) exitWith {};

if ((life_ucashCacheC != ((life_cash / 2) + 5)) || (life_uatmcashCacheC != ((life_atmcash / 2) + 8))) exitWith {
    //[["-HACKEDMONEY-", player, profileName, format ["File: %1 - money tampering attempted! Cash: %2 - Expected cash: %3 | Bank: %4 - Expected bank: %5.", _fnc_scriptNameParent, [life_cash] call life_fnc_numberText, [((life_ucashCacheC - 9) * 4)] call life_fnc_numberText, [life_atmCash] call life_fnc_numberText, [((life_uatmcashCacheC - 11) * 4)] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
    [player, [72, _fnc_scriptNameParent, [life_cash] call life_fnc_numberText, [((life_ucashCacheC - 5) * 2)] call life_fnc_numberText, [life_atmCash] call life_fnc_numberText, [((life_uatmcashCacheC - 8) * 2)] call life_fnc_numberText]] remoteExec ["TON_fnc_wacClient", 2];

    [] spawn {uiSleep 1; ["MemHackCash",false,false] call compile PreProcessFileLineNumbers "\a3\functions_f\Misc\fn_endMission.sqf";};

    true;
};

if (life_umoneyprestigeCacheC != ((life_moneyprestige / 4) + 12)) exitWith {
    //[["-HACKEDMONEY-", player, profileName, format ["File: %1 - money tampering attempted! Cash: %2 - Expected cash: %3 | Bank: %4 - Expected bank: %5.", _fnc_scriptNameParent, [life_cash] call life_fnc_numberText, [((life_ucashCacheC - 9) * 4)] call life_fnc_numberText, [life_atmCash] call life_fnc_numberText, [((life_uatmcashCacheC - 11) * 4)] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
    [player, [73, _fnc_scriptNameParent, [life_umoneyprestigeCacheC] call life_fnc_numberText, [((life_moneyprestige + 12) * 4)] call life_fnc_numberText]] remoteExec ["TON_fnc_wacClient", 2];

    [] spawn {uiSleep 1; ["MemHackCash",false,false] call compile PreProcessFileLineNumbers "\a3\functions_f\Misc\fn_endMission.sqf";};

    true;
};

if (life_bloodMoneyCacheC != ((life_bloodMoney / 2) + 7)) exitWith {
    //[["-HACKEDMONEY-", player, profileName, format ["File: %1 - bloodmoney tampering attempted! Bloodmoney: %2 - Expected Bloodmoney: %3.", _fnc_scriptNameParent, [life_bloodMoney] call life_fnc_numberText, [((life_bloodMoneyCacheC - 5) * 4)] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
    [player, [73, _fnc_scriptNameParent, [life_bloodMoney] call life_fnc_numberText, [((life_bloodMoneyCacheC - 7) * 2)] call life_fnc_numberText]] remoteExec ["TON_fnc_wacClient", 2];

    [] spawn {uiSleep 1; ["MemHackCash",false,false] call compile PreProcessFileLineNumbers "\a3\functions_f\Misc\fn_endMission.sqf";};

    true;
};

if (life_cashCache != 0 || life_atmcashCache != 0 || life_ucashCacheB != 0 || life_uatmcashCacheB != 0 || life_umoneyprestigeCacheB != 0 || life_bloodMoneyCacheB != 0) exitWith {
    //[["-HACKEDMONEY-", player, profileName, format ["File: %1 - cache money tampering attempted, should be 0: Cash Cache: %2 - Bank Cache: %3.", _fnc_scriptNameParent, [life_cashCache] call life_fnc_numberText, [life_atmcashCache] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
    [player, [74, _fnc_scriptNameParent, [life_cashCache] call life_fnc_numberText, [life_atmcashCache] call life_fnc_numberText]] remoteExec ["TON_fnc_wacClient", 2];

    [] spawn {uiSleep 1; ["MemHackCash",false,false] call compile PreProcessFileLineNumbers "\a3\functions_f\Misc\fn_endMission.sqf";};

    true;
};

false;