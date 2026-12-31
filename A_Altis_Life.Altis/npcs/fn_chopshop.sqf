//[this,'STAND'] call NPC_fnc_chopshop;
params ["_obj_main","_spawns","_stance","_location"];

if (_obj_main isKindOf "CAManBase") then {
    //[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

switch (_location) do {
    case "Kavala": {
        _obj_main addAction ["Chop Shop",life_fnc_chopShopMenu,"chop_shop_1",1.5,false,false,"",'playerside isEqualTo civilian',5];
        _obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player',5];
        _obj_main addAction ["Gang Garage",{["Car",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player && ((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3)', 5];
        _obj_main addAction ["RV Shop",life_fnc_vehicleShopMenu,["civ_special",civilian,_spawns,"civ","Asylum RV"],1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
    };
    case "Athira": {
        _obj_main addAction ["Chop Shop",life_fnc_chopShopMenu,"chop_shop_2",1.5,false,false,"",'playerside isEqualTo civilian',5];
        _obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player',5];
        _obj_main addAction ["Gang Garage",{["Car",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player && ((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3)', 5];
        _obj_main addAction ["RV Shop",life_fnc_vehicleShopMenu,["civ_special",civilian,_spawns,"civ","Asylum RV"],1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
    };
    case "Sofia": {
        _obj_main addAction ["Chop Shop",life_fnc_chopShopMenu,"chop_shop_3",1.5,false,false,"",'playerside isEqualTo civilian',5];
        _obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player',5];
        _obj_main addAction ["Gang Garage",{["Car",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player && ((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3)', 5];
    };
    case "Zaros": {
        _obj_main addAction ["Chop Shop",life_fnc_chopShopMenu,"chop_shop_4",1.5,false,false,"",'playerside isEqualTo civilian',5];
        _obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player',5];
        _obj_main addAction ["Gang Garage",{["Car",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player && ((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3)', 5];
    };
    case "ZarosTurf": {
        _obj_main addAction ["Chop Shop",life_fnc_chopShopMenu,"civ_g_84",1.5,false,false,"",'playerside isEqualTo civilian && {(life_gang_data select 0) isEqualTo (zaros_flag getVariable ["ga_turf_data", []] select 0)}',5];
        _obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player && {(life_gang_data select 0) isEqualTo (zaros_flag getVariable ["ga_turf_data", []] select 0)}',5];
        _obj_main addAction ["Gang Garage",{["Car",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'isNull objectParent player && {((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3)} && {(life_gang_data select 0) isEqualTo (zaros_flag getVariable ["ga_turf_data", []] select 0)}', 5];
    };
};
