//------------------------------------------------------------------------------------------------------------------------------
//[this,'STAND', 'ground'] call NPC_fnc_copVehicles;
params ["_obj_main","_spawns","_stance",["_type","",[""]]];

if ((_obj_main isKindOf "CAManBase") && (call life_fnc_isDominationActive)) then {
	[_obj_main, (selectRandom ["STAND_U1", "STAND_U2", "STAND_U3", "WATCH"]), "SRTVEH"] call NPC_fnc_ambientAnim;
};

private _type = if (call life_fnc_isDominationActive) then {"srt"} else {_type};

switch (_type) do {
	case "ground": {
		_obj_main addAction ["Report for SWAT Duty",{[true] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_SWATrequested && life_isSwat && !life_activeSWAT',5];
		_obj_main addAction ["Enhanced Response Loadout",{[false] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_EnhancedResponseRequested && !life_isSwat && !life_activeEnhancedResponse',5];
		_obj_main addAction ["SWAT Garage",life_fnc_vehicleShopMenu,["swat_car",west,_spawns,"cop","SWAT Garage"],1.5,false,false,"",'playerSide isEqualTo west && life_activeSWAT',5];
		_obj_main addAction ["Car Shop",life_fnc_vehicleShopMenu,["cop_car",west,_spawns,"cop","Asylum Car"],1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Store vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",'!life_garage_store && playerSide isEqualTo west',5];
		//Kavala HQ
		if (_obj_main distance (markerPos "police_hq_1") <= 150) then {
			_obj_main addAction ["Get Evidence Pickup Job",life_fnc_evidenceMissions,1,1.5,false,false,"",'life_evidence_stage isEqualTo 0',5];
			_obj_main addAction ["Deliver to HQ",{life_evidence_stage = 3},"",1.5,false,false,"",'(life_evidence_stage isEqualTo 2) && (life_evidence_deliver isEqualTo _target)',5];
			_obj_main addAction ["Abandon Job!",life_fnc_evidenceMissions,0,1.5,false,false,"",'(life_evidence_stage >= 1)',5];
		};
		//Pyrgos HQ
		if (_obj_main distance (markerPos "police_hq_4") <= 150) then {
			_obj_main addAction ["Get Evidence Pickup Job",life_fnc_evidenceMissions,4,1.5,false,false,"",'life_evidence_stage isEqualTo 0',5];
			_obj_main addAction ["Deliver to HQ",{life_evidence_stage = 3},"",1.5,false,false,"",'(life_evidence_stage isEqualTo 2) && (life_evidence_deliver isEqualTo _target)',5];
			_obj_main addAction ["Abandon Job!",life_fnc_evidenceMissions,0,1.5,false,false,"",'(life_evidence_stage >= 1)',5];
		};
		//Athira HQ
		if (_obj_main distance (markerPos "police_hq_2") <= 150) then {
			_obj_main addAction ["Get Evidence Pickup Job",life_fnc_evidenceMissions,8,1.5,false,false,"",'life_evidence_stage isEqualTo 0',5];
			_obj_main addAction ["Deliver to HQ",{life_evidence_stage = 3},"",1.5,false,false,"",'(life_evidence_stage isEqualTo 2) && (life_evidence_deliver isEqualTo _target)',5];
			_obj_main addAction ["Abandon Job!",life_fnc_evidenceMissions,0,1.5,false,false,"",'(life_evidence_stage >= 1)',5];
		};
		//Sofia HQ
		if (_obj_main distance (markerPos "police_hq_7") <= 150) then {
			_obj_main addAction ["Get Evidence Pickup Job",life_fnc_evidenceMissions,26,1.5,false,false,"",'life_evidence_stage isEqualTo 0',5];
			_obj_main addAction ["Deliver to HQ",{life_evidence_stage = 3},"",1.5,false,false,"",'(life_evidence_stage isEqualTo 2) && (life_evidence_deliver isEqualTo _target)',5];
			_obj_main addAction ["Abandon Job!",life_fnc_evidenceMissions,0,1.5,false,false,"",'(life_evidence_stage >= 1)',5];
		};
		//Air HQ
		if (_obj_main distance (markerPos "police_hq_3") <= 150) then {
			_obj_main addAction ["Get Evidence Pickup Job",life_fnc_evidenceMissions,11,1.5,false,false,"",'life_evidence_stage isEqualTo 0',5];
			_obj_main addAction ["Deliver to HQ",{life_evidence_stage = 3},"",1.5,false,false,"",'(life_evidence_stage isEqualTo 2) && (life_evidence_deliver isEqualTo _target)',5];
			_obj_main addAction ["Abandon Job!",life_fnc_evidenceMissions,0,1.5,false,false,"",'(life_evidence_stage >= 1)',5];
		};
		//HW HQ
		if (_obj_main distance (markerPos "police_hq_5") <= 150) then {
			_obj_main addAction ["Get Evidence Pickup Job",life_fnc_evidenceMissions,13,1.5,false,false,"",'life_evidence_stage isEqualTo 0',5];
			_obj_main addAction ["Deliver to HQ",{life_evidence_stage = 3},"",1.5,false,false,"",'(life_evidence_stage isEqualTo 2) && (life_evidence_deliver isEqualTo _target)',5];
			_obj_main addAction ["Abandon Job!",life_fnc_evidenceMissions,0,1.5,false,false,"",'(life_evidence_stage >= 1)',5];
		};
		//Dump HQ
		if (_obj_main distance (markerPos "police_hq_6") <= 150) then {
			_obj_main addAction ["Get Evidence Pickup Job",life_fnc_evidenceMissions,23,1.5,false,false,"",'life_evidence_stage isEqualTo 0',5];
			_obj_main addAction ["Deliver to HQ",{life_evidence_stage = 3},"",1.5,false,false,"",'(life_evidence_stage isEqualTo 2) && (life_evidence_deliver isEqualTo _target)',5];
			_obj_main addAction ["Abandon Job!",life_fnc_evidenceMissions,0,1.5,false,false,"",'(life_evidence_stage >= 1)',5];
		};

		if !("cop_g_mobile" in _spawns) then {
			_obj_main addAction ["Buy mobile HQ",{["buyMobileHQ", _this select 3] spawn life_fnc_clientMobileHQ;},_spawns,1.5,false,false,"",'playerSide isEqualTo west && (call life_copLevel >= 4)',5];
			_obj_main addAction ["Buy Stomper Drone",{["buyDrone2", _this select 3] spawn life_fnc_clientMobileHQ;},_spawns,1.5,false,false,"",'playerSide isEqualTo west && (call life_copLevel >= 5)',5];

		};
	};
	case "srt": {
		_obj_main addAction ["SRT Vehicle Shop",life_fnc_vehicleShopMenu,["srt_car",west,_spawns,"cop","SRT Garage"],1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["SRT Ground Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["SRT Air Garage",{["Air",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Store vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",'!life_garage_store && playerSide isEqualTo west',5];
	};
	// This will probably not be used anymore due to new implemented HQ's
	case "airground": {
		_obj_main addAction ["Report for SWAT Duty",{[true] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_SWATrequested && life_isSwat && !life_activeSWAT',5];
		_obj_main addAction ["Enhanced Response Loadout",{[false] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_EnhancedResponseRequested && !life_isSwat && !life_activeEnhancedResponse',5];
		_obj_main addAction ["SWAT Garage",life_fnc_vehicleShopMenu,["swat_car",west,_spawns,"cop","SWAT Garage"],1.5,false,false,"",'playerSide isEqualTo west && life_activeSWAT',5];
		_obj_main addAction ["Car Shop",life_fnc_vehicleShopMenu,["cop_car",west,_spawns,"cop","Asylum Car"],1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Helicopter Shop",life_fnc_vehicleShopMenu,["cop_air",west,_spawns,"cop","Asylum Helicopter"],1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Helicopter Garage",{["Air",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Store vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",'!life_garage_store && playerSide isEqualTo west',5];
	};
	case "boatGround": {
		_obj_main addAction ["Report for SWAT Duty",{[true] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_SWATrequested && life_isSwat && !life_activeSWAT',5];
		_obj_main addAction ["Enhanced Response Loadout",{[false] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_EnhancedResponseRequested && !life_isSwat && !life_activeEnhancedResponse',5];
		_obj_main addAction ["Boat Shop",life_fnc_vehicleShopMenu,["cop_ship",west,_spawns,"cop","Cop Boat Shop"],1.5,false,false,"",'playerSide isEqualTo west && license_cop_cg',5];
		_obj_main addAction ["Boat Garage",{["Ship",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west && license_cop_cg',5];
		_obj_main addAction ["Vehicle Garage",{["Car",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Cop Boat License ($800)",life_fnc_buyLicense,"cg",1.5,false,false,"",'!license_cop_cg && playerSide isEqualTo west',5];
		_obj_main addAction ["Store vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",'!life_garage_store && playerSide isEqualTo west',5];
	};
	case "air": {
		_obj_main addAction ["Report for SWAT Duty",{[true] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_SWATrequested && life_isSwat && !life_activeSWAT',5];
		_obj_main addAction ["Enhanced Response Loadout",{[false] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_EnhancedResponseRequested && !life_isSwat && !life_activeEnhancedResponse',5];
		_obj_main addAction ["Helicopter Shop",life_fnc_vehicleShopMenu,["cop_air",west,_spawns,"cop","Asylum Helicopter"],1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Helicopter Garage",{["Air",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Store vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",'!life_garage_store && playerSide isEqualTo west',5];
		// _obj_main addAction ["Buy Copter Drone",{["buyDrone1", _this select 3] spawn life_fnc_clientMobileHQ;},_spawns,1.5,false,false,"",'playerSide isEqualTo west && (call life_copLevel >= 5)',5];
	};
	case "sea": {
		_obj_main addAction ["Report for SWAT Duty",{[true] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_SWATrequested && life_isSwat && !life_activeSWAT',5];
		_obj_main addAction ["Enhanced Response Loadout",{[false] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_EnhancedResponseRequested && !life_isSwat && !life_activeEnhancedResponse',5];
		_obj_main addAction ["Boat Shop",life_fnc_vehicleShopMenu,["cop_ship",west,_spawns,"cop","Cop Boat Shop"],1.5,false,false,"",'playerSide isEqualTo west && license_cop_cg',5];
		_obj_main addAction ["Boat Garage",{["Ship",_this select 3] call life_fnc_handleVehicles;},_spawns,1.5,false,false,"",'playerSide isEqualTo west && license_cop_cg',5];
		_obj_main addAction ["Cop Boat License ($800)",life_fnc_buyLicense,"cg",1.5,false,false,"",'!license_cop_cg && playerSide isEqualTo west',5];
		_obj_main addAction ["Store vehicle in Garage",life_fnc_storeVehicle,"",1.5,false,false,"",'!life_garage_store && playerSide isEqualTo west',5];
	};
};
