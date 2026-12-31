// File: fn_checkSender.sqf
// Author: WitZ
// Description: Check sender.
// Usage: if ([] call life_fnc_checkSender) exitWith {};

//if (remoteExecutedOwner != 2) exitWith {
if (!isRemoteExecuted) exitWith {
    [player, [80, _fnc_scriptNameParent, isRemoteExecuted, remoteExecutedOwner]] remoteExec ["TON_fnc_wacClient", 2];
    true;
};

false;