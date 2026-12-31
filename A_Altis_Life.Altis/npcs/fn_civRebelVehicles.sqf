//------------------------------------------------------------------------------------------------------------------------------
//[this,['reb_v_1'],'REPAIR_VEH_KNEEL'] call NPC_fnc_civRebelVehicles;
//[this,['reb_v_1'],'REPAIR_VEH_KNEEL','ground','<condition>'] call NPC_fnc_civRebelVehicles; // optional condition, re-checked live on every action
params ["_obj_main","_spawns","_stance","_type",["_extraCondition","",[""]]];

if ((_obj_main isKindOf "CAManBase") && (call life_fnc_isDominationActive)) then {
	[_obj_main, "STAND1", "REBVEH"] call NPC_fnc_ambientAnim;
};

private _type = if (call life_fnc_isDominationActive) then {"dom"} else {_type};

// AND the caller's condition into each action, an empty condition means always true
private _fnc_cond = {
	params ["_condition"];

	if (_extraCondition isEqualTo "") exitWith {_condition};
	if (_condition isEqualTo "") exitWith {_extraCondition};

	format ["(%1) && (%2)", _condition, _extraCondition]
};

private _cDomShop = ['playerSide isEqualTo civilian && isNull objectParent player && player inPolygon life_polygonDomination && (SRV_dominationEvent select 5)'] call _fnc_cond;
private _cRebel = ['license_civ_rebel && isNull objectParent player'] call _fnc_cond;
private _cOnFoot = ['isNull objectParent player'] call _fnc_cond;
private _cGangGarage = ['isNull objectParent player && ((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3)'] call _fnc_cond;
private _cStore = ['!life_garage_store && isNull objectParent player'] call _fnc_cond;
private _cRebelDom = ['license_civ_rebel && isNull objectParent player && playerSide isEqualTo civilian'] call _fnc_cond;
private _cOnFootDom = ['isNull objectParent player && playerSide isEqualTo civilian'] call _fnc_cond;
private _cGangGarageDom = ['isNull objectParent player && ((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3) && playerSide isEqualTo civilian'] call _fnc_cond;
private _cStoreDom = ['!life_garage_store && isNull objectParent player && playerSide isEqualTo civilian'] call _fnc_cond;

switch (_type) do {
	case "ground": {
		_obj_main addAction ["Domination special car Shop",life_fnc_vehicleShopMenu,["strifedom_car",civilian,_spawns,"civ","PaUlS TaNk ShOp"],1.5,false,false,"",_cDomShop,5];
		_obj_main addAction ["Rebel Car Shop",life_fnc_vehicleShopMenu,['reb_car',civilian,_spawns,'reb',"Asylum Rebel Vehicles"],1.5,false,false,"",_cRebel,5];
		_obj_main addAction ["Blood Money Car Shop",life_fnc_vehicleShopMenu,['blood_car',civilian,_spawns,'reb',"Asylum Blood Money Vehicles"],1.5,false,false,"",_cRebel,5];
		_obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cOnFoot,5];
		_obj_main addAction ["Gang Garage",{["Car",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cGangGarage, 5];
		_obj_main addAction ["Store vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",_cStore,5];
	};
	case "air": {
		_obj_main addAction ["Rebel Car Shop",life_fnc_vehicleShopMenu,['reb_car',civilian,_spawns,'reb',"Asylum Rebel Vehicles"],1.5,false,false,"",_cRebel,5];
		_obj_main addAction ["Blood Money Car Shop",life_fnc_vehicleShopMenu,['blood_car',civilian,_spawns,'reb',"Asylum Blood Money Vehicles"],1.5,false,false,"",_cRebel,5];
		_obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cOnFoot,5];
		_obj_main addAction ["Helicopter Garage",{["Air",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cOnFoot,5];
		_obj_main addAction ["Gang Ground Garage",{["Car",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cGangGarage, 5];
		_obj_main addAction ["Gang Air Garage",{["Air",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cGangGarage, 5];
		_obj_main addAction ["Store vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",_cStore,5];
	};
	case "dom": {
		_obj_main addAction ["Rebel Vehicle Shop",life_fnc_vehicleShopMenu,['reb_car',civilian,_spawns,'reb',"Asylum Rebel Vehicles"],1.5,false,false,"",_cRebelDom,5];
		_obj_main addAction ["BM Vehicle Shop",life_fnc_vehicleShopMenu,['blood_car',civilian,_spawns,'reb',"Asylum Blood Money Vehicles"],1.5,false,false,"",_cRebelDom,5];
		_obj_main addAction ["Vehicle Ground Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cOnFootDom,5];
		_obj_main addAction ["Air Garage",{["Air",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cOnFootDom,5];
		_obj_main addAction ["Gang Ground Garage",{["Car",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cGangGarageDom, 5];
		_obj_main addAction ["Gang Air Garage",{["Air",_this select 3, true] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",_cGangGarageDom, 5];
		_obj_main addAction ["Store Vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",_cStoreDom,5];
	};
};
