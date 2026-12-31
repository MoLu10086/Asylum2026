// File: fn_addExperience.sqf
// Author: Paratus
// Description: Adds experience, of course. Please either get Asylum permission to use this or create this system yourself.

params [
  ["_exp" ,0, [0]]
];

life_side_exp = life_side_exp + floor (_exp);
