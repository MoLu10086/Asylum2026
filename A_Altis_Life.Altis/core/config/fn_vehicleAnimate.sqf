// File: fn_vehicleAnimate.sqf
// Author: Tonic
// Description: Pass what you want to be animated.

// animationNames is a broken command use this to see whats possible -Patato
//_findAnimationSources =
//{    _targetType = typeOf cursorTarget;
//   _cfg = configfile >> "cfgvehicles" >> _targetType >> "animationSources";
//   _animations = [];
//    {    _displayName = getText (_x >> "displayName");
//        if !(_displayName isEqualTo "") then
//        {    _animation = configname _x;
//            _animations pushback [_animation,_displayName];
//        };
//    } foreach (configproperties [_cfg,"isclass _x",true]);
//    _animations
//};
//hint str ([] call _findAnimationSources);


params [
	["_className", "", [""]],
	["_vehicle", objNull, [objNull]],
	["_preset", false, [false]],
	["_skinID", -1, [0]],
	["_mods", [0, 0, 0, 0, 0, 0, 0, 0, 0], [[]]]
];

private _animate = switch (playerSide) do {
	case west: {
		switch (true) do {
			case ((_className find "Quadbike") > -1): {"cop_quad"};
			case ((_className find "SUV_01") > -1): {"cop_suv"};
			case ((_className find "MRAP_01") > -1): {"cop_hunter"};
			case ((_className find "MRAP_03") > -1): {"cop_strider"};
			case ((_className find "Hatchback") > -1): {"cop_sport"};
			case ((_className find "LSV_01") > -1): {"cop_prowler"};
			case ((_className find "Van_02_transport") > -1): {"cop_dlcVan"};
			case (_className isEqualTo "B_G_Offroad_01_armed_F"): {"civ_offroadarmed"}; // same as civ
			case ((_className find "Offroad_01") > -1): {if (_skinID isEqualTo 7) then {"cop_offroad"} else {"civ_offroad"}};
			case ((_className find "Offroad_02") > -1): {"cop_jeep"};
			case ((_className find "Heli_Light_01") > -1): {"cop_littlebird"};
			case ((_className find "Heli_Light_02") > -1): {"cop_orca"};
			case ((_className find "Heli_Light_03") > -1): {"cop_hellcat"};
			case ((_className find "Heli_Transport_01") > -1): {"cop_ghosthawk"};
			case (_className isEqualTo "O_T_LSV_02_unarmed_F"): {"cop_qilin"};
			case (_className isEqualTo "I_APC_Wheeled_03_cannon_F"): {"cop_apc"};
			case ((_className find "I_Heli_light_03_F") > -1): {"cop_benchhellcat"};

		}
	};

	case civilian: {
		switch (true) do {
			case (_className isEqualTo "I_Heli_light_03_F"): {"civ_benchhellcat"};
			case (_className isEqualTo "C_Offroad_01_F"): {"civ_offroad"};
			case (_className isEqualTo "C_Offroad_02_unarmed_F"): {"civ_jeep"};
			case (_className isEqualTo "O_T_LSV_02_unarmed_F"): {"civ_qilin"};
			case (_className isEqualTo "B_T_LSV_01_unarmed_F"): {"civ_prowler"};
			case (_className isEqualTo "C_Van_02_transport_F"): {"civ_dlcVan"};
			case (_className isEqualTo "I_G_Offroad_01_repair_F"): {"civ_offroadService"};
			case (_className isEqualTo "B_G_Offroad_01_armed_F"): {"civ_offroadarmed"};
			case (_className isEqualTo "O_Truck_03_ammo_F"): {"civ_harvester"};

		};
	};

	case independent: {
		switch (true) do {
			case (_className isEqualTo "C_Offroad_01_F"): {"med_offroad"};
			case (_className isEqualTo "C_SUV_01_F"): {"med_suv"};
		};
	};
};

if (isNull _vehicle) exitwith {};

if !(_preset) then {
	if (count _animate > 1) then {
		{
			_vehicle animate [_x select 0,_x select 1];
		} forEach _animate;
	} else {
		_vehicle animate [_animate select 0,_animate select 1];
	};
} else {
	switch (_animate) do {


		case "civ_benchhellcat": {
			_vehicle animate ["hideweapons", 1];
			_vehicle animate ["rocketpods", 1];
		};

		case "civ_qilin": {
			if !(call life_fnc_isDominationActive) then {
				if ((_mods select 8) isEqualTo 1) exitWith {};
				_vehicle animate ["unarmed_doors_hide", 1];
			};
		};

		case "civ_prowler": {
			if !(call life_fnc_isDominationActive) then {
				if ((_mods select 8) isEqualTo 1) exitWith {};
				_vehicle animate ["hidedoor1", 1];
				_vehicle animate ["hidedoor2", 1];
				_vehicle animate ["hidedoor3", 1];
				_vehicle animate ["hidedoor4", 1];
			};
		};


		case "civ_littlebird": {
			_vehicle animate ["addDoors",1];
			_vehicle animate ["addBenches",0];
			_vehicle animate ["addTread",0];
			_vehicle animate ["AddCivilian_hide",1];
			_vehicle lockCargo [2,true];
			_vehicle lockCargo [3,true];
			_vehicle lockCargo [4,true];
			_vehicle lockCargo [5,true];
		};

		case "civ_offroad": {
			_vehicle animate ["HidePolice", 1];
			_vehicle animate ["HideBumper1", selectRandom[0,1]];
			_vehicle animate ["HideConstruction", 1];
			_vehicle animate ["HideServices", 1];
			_vehicle setVariable ["ga_lights",false,true];
			_vehicle animate ["hidebackpacks", selectRandom[0,1]];
		};

		case "civ_offroadService": {
			_vehicle setRepairCargo 0;
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "civ_offroadarmed": {
			_vehicle setVariable ["ga_lights",false,true];

			if ((_mods select 8) in [1,2]) then {
				_vehicle animate ["hide_shield", 0];
			};

			if ((_mods select 8) isEqualTo 2) then {
				_vehicle animate ["hide_rail", 0];
				_vehicle animate ["move_opticview", 0];
			};

			_vehicle animate ["HideBumper1", 1];
			_vehicle animate ["HideBumper2", 0];
		};

		case "civ_harvester": {
			_vehicle animate ["hideCrates", 0];
		};

		case "civ_jeep": {
			_vehicle animate ["hideLeftDoor", selectRandom[0,1]];
			_vehicle animate ["hideRightDoor", selectRandom[0,1]];
			_vehicle animate ["hideRearDoor", selectRandom[0,1]];
			_vehicle animate ["hideBullbar", selectRandom[0,1]];
			_vehicle animate ["hideFenders", selectRandom[0,1]];
			_vehicle animate ["hideHeadSupportFront", selectRandom[0,1]];
			_vehicle animate ["hideHeadSupportRear", selectRandom[0,1]];
			_vehicle animate ["hideRollcage", selectRandom[0,1]];
			_vehicle animate ["hideSeatsRear", selectRandom[0,1]];
			_vehicle animate ["hideSpareWheel", selectRandom[0,1]];
		};

		case "reb_littlebird": {
			_vehicle animate ["addDoors",0];
			_vehicle animate ["addBenches",1];
			_vehicle animate ["addTread",1];
			_vehicle animate ["AddCivilian_hide",0];
		};

		case "cop_prowler": {
			if ((_mods select 8) isEqualTo 1) exitWith {};
			_vehicle animate ["hidedoor1", 1];
			_vehicle animate ["hidedoor2", 1];
			_vehicle animate ["hidedoor3", 1];
			_vehicle animate ["hidedoor4", 1];
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_dlcVan": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_jeep": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_littlebird": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_orca": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_hellcat": {
			_vehicle setVariable ["ga_lights",false,true];
		};


		case "cop_benchhellcat": {
			_vehicle animate ["hideweapons", 1];
			_vehicle animate ["rocketpods", 1];
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_ghosthawk": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_littlebird": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_offroad": {
			_vehicle animate ["HidePolice", 0];
			_vehicle animate ["HideBumper1", 0];
			_vehicle animate ["HideConstruction", 0];
			_vehicle animate ["HideServices", 1];
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_suv": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_sport": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_quad": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_hunter": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_strider": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "cop_qilin": {
			_vehicle setVariable ["ga_lights",false,true];
			if ((_mods select 8) isEqualTo 1) exitWith {};
			_vehicle animate ["unarmed_doors_hide", 1];
		};

		case "cop_apc": {
			_vehicle animate ["HideTurret", 1];
			_vehicle animate ["showslathull", 0];
			_vehicle setVariable ["ga_lights", false, true];
		};

		case "med_littlebird": {
			_vehicle animate ["addDoors",1];
			_vehicle animate ["addBenches",0];
			_vehicle animate ["addTread",1];
			_vehicle animate ["AddBackseats", 0];
			_vehicle animate ["AddCivilian_hide",1];
			_vehicle lockCargo [0,true];
			_vehicle lockCargo [1,true];
			_vehicle lockCargo [2,true];
			_vehicle lockCargo [3,true];
			_vehicle lockCargo [4,true];
			_vehicle lockCargo [5,true];
		};

		case "med_offroad": {
			_vehicle animate ["HideServices", 0];
			_vehicle animate ["HideBumper1", 0];
			_vehicle animate ["HideBumper2", 0];
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "med_suv": {
			_vehicle setVariable ["ga_lights",false,true];
		};

		case "service_truck": {
			_vehicle animate ["HideServices", 0];
			_vehicle animate ["HideDoor3", 1];
		};
	};
};
