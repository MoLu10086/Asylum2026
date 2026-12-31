// File: fn_copsOnline.sqf
// Description: On-duty police headcount for crime gates and event scaling. Sheriffs never count.

// Counted off life_fnc_eventCops so the sheriff rule is written in exactly one place.
count (call life_fnc_eventCops)
