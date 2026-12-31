// File: fn_activeFederalEvent.sqf

params [
    ["_exclude", "", [""]]
];

private _federalEvents = [
    ["fed", life_fed_robbed param [0, false]],
    ["bank", life_bank_robbed param [0, false]],
    ["evidence", SRV_evidence_status param [0, false]],
    ["prison", SRV_prisonData param [1, false]],
    ["convoy", SRV_convoy_status param [0, false]],
    ["asylum", SRV_mentalAsylumData param [1, false]],
    ["jewelry", SRV_jewelryEmporiumSRV param [1, false]],
   // ["gasmart", life_mart_robbed param [0, false]],
   // ["oilRig", SRV_rig_systems param [0, false]],
    ["hqLockdown", SRV_lockdown param [0, false]]
];

private _eventsToCheck = (_federalEvents select {(_x select 0) != _exclude}) apply {_x select 1};

true in _eventsToCheck