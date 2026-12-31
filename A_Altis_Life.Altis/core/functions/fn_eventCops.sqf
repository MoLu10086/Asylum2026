// File: fn_eventCops.sqf
// Description: Police who count toward crime gates and event scaling, and who share event payouts. Sheriffs do neither.

/*
    ga_isSheriff, not ga_copRole: fn_initCop picks the role from a switch whose "all" case (LT+ or
    admin) sits above the sheriff case, so a senior cop in a sheriff slot never carries the sheriff
    role. The flag is set from the slot name alone.

    This is the payout and counting list ONLY. Sheriffs are still police everywhere else: they get
    the alerts, they appear in the event logs, and routine cop income such as vehicle seizures is
    untouched. See life_fnc_policeRequired, which applies the same exclusion and additionally
    weights cadets at 0.5 and drops SRT.
*/

allPlayers select {(side _x isEqualTo west) && !(_x getVariable ["ga_isSheriff", false])}
