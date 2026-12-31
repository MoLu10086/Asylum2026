
params [
	["_robber",objNull,[objNull]],
	["_unit",objNull,[objNull]]
];


// [robbery in progress, last robbed time, amount cops needed]
life_mart_robbed = [false, -1800, 3];
publicVariable "life_mart_robbed";

// Lockup mart door in kavala
life_mart_building_2 setVariable ["bis_disabled_Door_3", 1, true];
life_mart_building_2 animate ["door_3_rot", 0];


/*
//lockup mart door in Pyrgos
life_mart_building_1 setVariable ["bis_disabled_Door_3", 1, true];
life_mart_building_1 animate ["door_3_rot", 0];
*/

