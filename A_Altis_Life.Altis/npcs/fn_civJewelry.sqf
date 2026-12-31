//[this,['civ_air_3'],'STAND','heli'] call NPC_fnc_civVehicles;
params ["_obj_main", "_spawns", "_stance", "_type"];

if (_obj_main isKindOf "CAManBase") then {
		// [_obj_main,_stance] call BIS_fnc_ambientAnim;
};

_obj_main addAction ["African Warlord",life_fnc_virtualShopMenu,"africanwarlord",1.5,false,false,"",'playerSide isEqualTo civilian',5];