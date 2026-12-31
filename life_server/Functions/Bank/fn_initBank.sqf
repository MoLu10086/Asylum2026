// File: fn_initBank.sqf
// Author: Henry
// Description: Initialize bank objects

// [robbery in progress, last robbed time, amount cops needed]
life_bank_robbed = [false, -1800, 4];
publicVariable "life_bank_robbed";

// Lockup bank door pyrgos
life_bank_building setVariable ["bis_disabled_Door_4", 1, true];
life_bank_building animate ["door_4_rot", 0];
life_bank_building setVariable ["bis_disabled_Door_3", 1, true];
life_bank_building animate ["door_3_rot", 0];

life_bank_lighthouse = [14617,10669,0] nearestObject "Land_LightHouse_F";
publicVariable "life_bank_lighthouse";