// File: fn_adrenalineShot.sqf
// Author: Revir & Pizza Man
// Description: The effect of being injected with an adrenaline shot

// Parameters
params [["_unit", objNull, [objNull]]];

// Revive player from downed state
if (player getVariable ["ga_downed", false]) then {player setVariable ["ga_adrenaline", true, true]};

// Update hud
[] call life_fnc_hudUpdate;

// Inform player
if (!isNull _unit) then {titleText [format ["%1 has injected you with an Adrenaline Shot", [name _unit] call life_fnc_cleanName], "PLAIN DOWN"]};
