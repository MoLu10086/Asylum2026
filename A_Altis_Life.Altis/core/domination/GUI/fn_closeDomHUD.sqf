// File: fn_closeDomHUD.sqf
// Author: Mr. Slick

{
    removeMissionEventHandler ["Draw3D", _x];
    life_dominationHandlesHUD = +(life_dominationHandlesHUD - [_x]);
} forEach life_dominationHandlesHUD;

life_dominationHandlesHUD = +[];

life_domHudID = -1;

if ((uiNamespace getVariable "RscTitleDisplayEmpty") isNotEqualTo controlNull) then {
    (uiNamespace getVariable ["RscTitleDisplayEmpty", displayNull]) closeDisplay 0;
};
