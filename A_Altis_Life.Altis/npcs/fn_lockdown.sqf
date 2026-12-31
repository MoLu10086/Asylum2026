// File: fn_lockdown.sqf
// Author: Fitz
params ["_obj_main", "_stance", "_hqID"];

_obj_main addAction ["<t color='#FF0000'>Lockdown HQ</t>", {[(_this select 3), 3, (_this select 0)] spawn life_fnc_lockdownClient;}, _hqID, 3, false, false, "", '(call life_copLevel >= 4) && playerSide isEqualTo west', 5];
