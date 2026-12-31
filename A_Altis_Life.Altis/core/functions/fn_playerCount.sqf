// File: fn_playerCount.sqf
// Author: Tonic
// Description: Retrieves the amount of players on per side specified.

params [
    ["_faction", civilian, [independent]]
];

{side _x == _faction} count playableUnits;
