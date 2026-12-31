//------------------------------------------------------------------------------------------------------------------------------
//[this,'STAND'] call NPC_fnc_copShops;
params ["_obj_main","_stance","_type"];

if ((_obj_main isKindOf "CAManBase") && (call life_fnc_isDominationActive)) then {
	[_obj_main, (selectRandom ["STAND_U1", "STAND_U2", "STAND_U3", "WATCH"]), "SRTWEAP"] call NPC_fnc_ambientAnim;
};

switch (_type) do {
	case "general": {
		_obj_main addAction ["Report for SWAT Duty",{[true] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_SWATrequested && life_isSwat && !life_activeSWAT',5];
		//_obj_main addAction ["Enhanced Response Loadout",{[false] call life_fnc_swatEnroll},nil,2,false,true,"",'playerSide isEqualTo west && SRV_EnhancedResponseRequested && !life_isSwat && !life_activeEnhancedResponse',5];
		_obj_main addAction ["SWAT Armory",life_fnc_weaponShopMenu,"police_weapons",2,false,false,"",'playerSide isEqualTo west && life_activeSWAT',5];
		_obj_main addAction ["<t color='#ADFF2F'>ATM</t>",{[] call life_fnc_atmMenu},nil,2,true,true,"",'isNull objectParent player',5];
		if (call life_fnc_isDominationActive) then {
			_obj_main addAction ["Loadout System",life_fnc_domLoadoutMenu,"cop",1.5,false,false,"",'playerSide isEqualTo west && !life_activeSWAT && !life_activeEnhancedResponse',5];
		} else {
			_obj_main addAction ["Loadout System",life_fnc_loadoutMenu,"cop",1.5,false,false,"",'playerSide isEqualTo west && !life_activeSWAT && !life_activeEnhancedResponse',5];
		};
		_obj_main addAction ["Redeploy Me!",life_fnc_redeployMenu,"",1.5,false,false,"",'playerSide isEqualTo west && (ASY_Server isEqualTo 1)',5];
		_obj_main addAction ["Gear Up!",life_fnc_reGear,"",1.5,false,false,"",'playerSide isEqualTo west && count life_dead_gear > 0 && !life_regeared && !life_activeSWAT && !life_activeEnhancedResponse && !life_eviSpawn && (ASY_Server isEqualTo 1)',5];
		_obj_main addAction ["Police Items Shop",life_fnc_virtualShopMenu,"cop",1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Police Uniform Shop",life_fnc_clothingMenu,"cop",1.5,false,false,"",'playerSide isEqualTo west  && !life_activeSWAT',5];
		_obj_main addAction ["Police Equipment Shop",life_fnc_weaponShopMenu,"police_equipment",1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["Police Weapons Shop",life_fnc_weaponShopMenu,"police_weapons",1.5,false,false,"",'playerSide isEqualTo west && !life_activeSWAT',5];
		_obj_main addAction ["Air Training ($1,500)",life_fnc_buyLicense,"pilot",1.5,false,false,"",'!license_cop_air && playerSide isEqualTo west && (call life_copLevel) > 1',5];
		_obj_main addAction ["EMT Item Shop",life_fnc_virtualShopMenu,"hospital",1.5,false,false,"",'isNull objectParent player && playerSide isEqualTo west',5];
		_obj_main addAction ["Medical Assistance",life_fnc_healHospital,"",1.5,false,false,"",'',5];
		_obj_main addAction ["Refill Magazines",life_fnc_refillAmmo,"",1.5,false,false,"",'playerSide isEqualTo west',5];
		_obj_main addAction ["<t color='#1EC57E'>Redeploy</t>",{[] spawn life_fnc_redeployMenu},nil,2,true,true,"",'isNull objectParent player && (call life_fnc_isDominationActive) && (playerSide isEqualTo west)',5];
	};
	case "diving": {
		_obj_main addAction ["Refill Magazines",life_fnc_refillAmmo,"",1.5,false,false,"",'playerSide isEqualTo west && (call life_copLevel) > 1',5];
	};
	case "copdive": {
		_obj_main addAction ["Diving Shop",life_fnc_clothingMenu,"copdive",1.5,false,false,"",'playerSide isEqualTo west && (call life_copLevel) > 1',5];
	};
};
