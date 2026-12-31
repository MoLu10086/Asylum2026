//[this,'STAND'] call NPC_fnc_armory;
params ["_obj_main","_spawns","_stance"];

if (_obj_main isKindOf "CAManBase") then {
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

_obj_main addAction ["<t color='#ADFF2F'>ATM</t>",{[] call life_fnc_atmMenu},nil,2,true,true,"",'isNull objectParent player',5];
_obj_main addAction ["<t color='#FFFF2F'>Gang Account</t>",{[] call life_fnc_gangAtmMenu},nil,1,true,true,"",'(count life_gang_data > 0)',5];
_obj_main addAction ["Refill Magazines",life_fnc_refillAmmo,"",1.5,false,false,"",'playerSide isEqualTo west',5];
_obj_main addAction ["Gear Up!",life_fnc_reGear,"",1.5,false,false,"",'playerSide isEqualTo west && count life_dead_gear > 0 && !life_regeared && !life_activeSWAT && !life_activeEnhancedResponse && !life_eviSpawn',5];
_obj_main addAction ["Police Uniform Shop",life_fnc_clothingMenu,"cop",1.5,false,false,"",'playerSide isEqualTo west',5];
_obj_main addAction ["Police Weapons Shop",life_fnc_weaponShopMenu,"police_weapons",1.5,false,false,"",'playerSide isEqualTo west',5];
_obj_main addAction ["Police Equipment Shop",life_fnc_weaponShopMenu,"police_equipment",1.5,false,false,"",'playerSide isEqualTo west',5];
//_obj_main addAction ["Police Items Shop",life_fnc_virtualShopMenu,"cop",1.5,false,false,"",'playerSide isEqualTo west',5];
_obj_main addAction ["EMT Item Shop",life_fnc_virtualShopMenu,"hospital",1.5,false,false,"",'',5];
_obj_main addAction ["Car Shop",life_fnc_vehicleShopMenu,["cop_car",west,_spawns,"cop","Asylum Car"],1.5,false,false,"",'playerSide isEqualTo west',5];
_obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west',5];
_obj_main addAction ["Store vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",'!life_garage_store && isNull objectParent player && playerSide isEqualTo west',5];
