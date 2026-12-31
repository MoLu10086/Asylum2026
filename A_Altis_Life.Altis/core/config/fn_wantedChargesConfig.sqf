// File: fn_wantedChargesConfig.sqf
// Description: Every wanted charge - id, name, value, jail time, whether it stacks and whether cops may add it.

params [
   ["_mode", "", [""]],
   "_toFind"
];

if (_mode isEqualTo "") exitWith {};

private _list = [
    // Charge ID (db column), charge name, charge value, jailtime in seconds, stackable, allow cops to add charge
    ["suicide_bomber", "Suicide Bomber", 40000, 300, false, false],
    ["explosive_terrorism", "Explosive Terrorism", 40000, 300, false, false],
    ["poss_explosives", "Possession of Explosives", 5000, 60, false, true],
    ["bank_robbery", "Bank Robbery", 10000, 240, false, true],
    ["fed_reserve_robbery", "Federal Reserve Robbery", 10000, 240, false, false],
    ["unauthorized_parking", "Unauthorized Parking", 300, 30, false, true],
    ["attempted_bank_rob", "Attempted Bank Robbery", 7500, 120, false, true],
    ["bounty_hunter_exec", "Bounty Hunter Execution", 7500, 240, false, false],
    ["execution", "Execution", 7500, 240, false, false],
    ["hit_and_run", "Hit and Run", 1000, 30, false, true],
    ["gang_homicide", "Gang Homicide", 2500, 60, false, false],
    ["manslaughter", "Manslaughter", 5000, 180, false, false],
    ["escaping_jail", "Escaping Jail", 10000, 300, false, false],
    ["prison_break", "Prison Break", 10000, 2400, false, true],
    ["prison_conspire", "Prison Conspiring", 10000, 240, false, false],
    ["attempted_auto_theft", "Attempted Auto Theft", 500, 20, false, true],
    ["attempted_manslaughter", "Attempted Manslaughter", 2500, 120, false, true],
    ["robbery", "Robbery", 5000, 120, false, false],
    ["kidnapping", "Kidnapping", 12500, 180, true, true],
    ["unlawful_detain", "Unlawful Detainment", 1500, 30, false, false],
    ["grand_theft", "Grand Theft", 1500, 45, false, true],
    ["landing_city_limits", "Landing Within City Limits", 2000, 30, false, true],
    ["insurance_fraud", "Insurance Fraud", 500, 30, false, true],
    ["aiding_escape", "Aiding escape from custody", 500, 30, false, false],
    ["identity_fraud", "Identity Fraud", 5, 3, false, true],
    ["harassment", "Harassment", 50, 300, false, true],
    ["disobeying_officer", "Disobeying an order from an officer", 1000, 60, false, true],
    ["poss_police_eqp", "Possession of Police Equipment", 2500, 60, false, true],
    ["public_intox", "Public Intoxication", 100, 30, false, true],
    ["manipulate_police_gate", "Manipulation of Police Gates", 1000, 60, false, true],
    ["evading_arrest", "Evading Arrest", 2500, 60, false, true],
    ["poss_cannabis", "Possession of Cannabis/Marijuana", 2500, 60, false, true],
    ["poss_heroin", "Possession of Heroin", 5000, 60, false, true],
    ["poss_cocaine", "Possession of Cocaine", 7500, 60, false, true],
    ["poss_meth", "Possession of Meth", 10000, 60, false, true],
    ["poss_reserve_gold", "Possession of Reserve Gold", 15000, 60, false, true],
    ["poss_turtle_meat", "Possession of Turtle Meat", 12500, 60, false, true],
    ["terrorism", "Terrorism", 15000, 240, false, true],
    ["threaten_officer", "Threatening an Officer", 2500, 60, false, true],
    ["speeding", "Speeding", 100, 30, false, true],
    ["no_license", "Driving Without A License", 50, 30, false, true],
    ["reckless_drive", "Reckless Driving", 50, 30, false, true],
    ["unreg_vehicle", "Driving Unregistered Vehicle", 250, 30, false, true],
    ["failure_stop", "Failure to Stop", 250, 30, false, true],
    ["failure_headlight", "Failure to Headlight", 100, 30, false, true],
    ["illegal_vehicle", "Driving an Illegal Vehicle", 2500, 60, false, true],
    ["poss_illegal_firearm", "Possession of Illegal Firearm", 2500, 60, false, true],
    ["poss_illegal_liquor", "Possession of Illegal Liquor", 2000, 60, false, true],
    ["poss_cigars", "Possession of Cigrs", 5000, 60, false, true],
    ["money_laundering", "Money Laundering", 10000, 120, false, true],
    ["discharge_city", "Discharge Within City", 2000, 30, false, true],
    ["traffic_weapons", "Trafficking Weapons (3+)", 5000, 60, false, true],
    ["second_degree_murder", "Second-degree Murder", 3000, 60, false, false],
    ["organ_theft", "Organ Theft", 4000, 180, false, false],
    ["cannibalism", "Cannibalism", 4000, 180, false, true],
    ["raiding_evidence_lockup", "Raiding the Evidence Lockup", 15000, 240, false, true],
    ["admin_jailed", "Admin Jailed", 999999, 1800, false, false],
    ["destroy_property", "Destruction of Property", 12500, 90, false, true],
    ["drug_traffic", "Drug Trafficking", 10000, 120, false, true],
    ["poss_uranium", "Possession of Uranium", 8500, 60, false, true],
    ["poss_barley", "Possession of Barley", 2000, 60, false, true],
    // ["poss_heisenberg_meth", "Possession of Heisenberg Meth", 15000, 60, false, true],
    // ["poss_cocaine_bricks", "Possession of Cocaine Bricks", 10500, 60, false, true],
    ["theft_cargo", "Theft of Cargo", 15000, 240, false, true],
    ["poss_oysters", "Possession of Oysters", 5000, 60, false, false],
    ["poss_fried_oysters", "Possession of Fried Oysters", 9000, 60, false, false],
    // ["poss_high_potency_cannabis", "Possession of High Potency Cannabis", 7000, 60, false, true],
    ["poss_element_115", "Possession of Element 115", 20000, 60, false, true],
    ["poss_drug_para", "Possession of Drug Paraphernalia", 420, 35, false, true],
    ["excessive_speed", "Excessive Speeding", 500, 60, false, true],
    ["intent_arson", "Intent to commit Arson", 10000, 90, false, true],
    ["arson", "Arson", 12500, 240, false, false],
    ["abuse_bounty_weapon", "Abuse of Bounty Hunter Weapon", 7500, 60, false, true],
    ["poss_pixie_dust", "Possession of Pixie Dust", 12000, 240, false, true],
    ["illegal_vehicle_disasm", "Illegal Vehicle Dissasembly", 5000, 60, false, true],
    ["Warehouse_Robbery", "Robbing a union warehouse", 10000, 60, false, true],
    ["poss_illegal_mod", "Possession of an Illegal Modification", 17500, 60, false, true],
    ["indian_casino_robbery", "Indian Casino Robbery", 10000, 60, false, false],
    ["srt_raid", "Attack on SRT Base", 10000, 60, false, false],
    ["parole_violation", "Parole Violation", 25000, 240, false, false]

];

private _return = nil;

switch (_mode) do {
    case "getRow": {
        _return = _list param [_list findIf {_toFind isEqualTo (_x select 0)}, []];
    };
    case "getChargeName": {
        _return = (_list param [_list findIf {_toFind isEqualTo (_x select 0)}, []]) param [1, "Error"];
    };
    case "getChargeValue": {
        _return = (_list param [_list findIf {_toFind isEqualTo (_x select 0)}, []]) param [2, 0];
    };
    case "getChargeTime": {
        _return = (_list param [_list findIF {_toFind isEqualTo (_x select 0)}, []]) param [3, 0];
    };
    case "getManualCharges": {
        _return = _list select {(_x select 5)};
    };
    case "getAmountOfCharges": {
        _return = count _list;
    };
    case "getChargeTimes": {
        _return = (_list select {(_x select 3) > 0}) apply {_x select 3};
    };
    case "getChargeIdentifiers": {
        _return = _list apply {_x select 0};
    };
};

_return;