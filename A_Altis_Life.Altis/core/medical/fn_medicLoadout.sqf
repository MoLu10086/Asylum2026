// File: fn_medicLoadout.sqf
// Author: Tonic
// Description: Loads the medic out with the default gear.

private _handle = [] spawn life_fnc_stripDownPlayer;
waitUntil {scriptDone _handle};

//{missionNamespace setVariable [_x, 0]} forEach ([1] call life_fnc_virtItemCfg);
//life_invMonitor = (life_invRVar);

//life_gear = [[[],[],[],["U_Marshal",[["FirstAidKit",3]]],[],["",[["FirstAidKit",2]]],"","",[],["ItemMap","ItemGPS","","","",""]],[[],0],[-1,-1]];
//[] call life_fnc_loadGear;

player forceAddUniform "U_Marshal";
[] call life_fnc_giveMedkits;
player linkItem "ItemMap";
player linkItem "ItemWatch";
player linkItem "ItemCompass";
player linkItem "ItemGPS";

if (life_inv_debitcard isEqualTo 0) then { [true,"debitcard",1] call life_fnc_handleInv; };
player addWeapon "Integrated_NVG_F"; player linkItem "ItemGPS";

[false] call life_fnc_saveGear;
