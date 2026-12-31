// File: fn_dominationGearCheck.sqf
// Author: Mr. Slick

[
	{

        private _isCop = playerSide isEqualTo west;
        private _isCiv = playerSide isEqualTo civilian;
		[uniform player, vest player, backpack player, goggles player, headgear player, primaryWeapon player] params ["_uniform", "_vest", "_backpack", "_goggles", "_headGear", "_primaryWeapon"];

		private _dropVest = switch (true) do {
			case ((["U_O_V_Soldier_Viper"] findIf {_x in _uniform} isNotEqualTo -1) && (["DeckCrew", "PlateCarrier", "CarrierRigKBT", "V_TacVest"] findIf {_x in _vest} isNotEqualTo -1)): {true};
			case ((["U_O_Pilot", "U_O_Combat", "U_O_R_Gorka"] findIf {_x in _uniform} isNotEqualTo -1) && (["DeckCrew", "PlateCarrier", "CarrierRigKBT"] findIf {_x in _vest} isNotEqualTo -1)): {true};
			default {false};
		};

		if ((_dropVest) && (life_clothing_store isEqualTo "")) then {
			_vestItems = vestItems player;
			removeVest player;
			_gwh = createVehicle ["GroundWeaponHolder", getPosATL player, [], 0, "CAN_COLLIDE"];
			_gwh addItemCargoGlobal [_vest, 1];
			{
				(((everyContainer _gwh) select 0) select 1) addItemCargoGlobal [_x, 1];
			} forEach _vestItems;
			[format ["You cannot wear %1 with %2 at the same time!", getText (configFile >> "CfgWeapons" >> _uniform >> "displayName"), getText (configFile >> "CfgWeapons" >> _vest >> "displayName")], "shortwarning"] spawn life_fnc_handleMessage;
			_vest = "";
		};

        // Check if cops can hold that weapon
        if (_isCop) then {

            A_stats_dominationStatsSRT params [
            	["_srtKills", 0, [0]],
            	["_srtDeaths", 0, [0]],
            	["_srtUnCaps", 0, [0]]
            ];

			private _dropWeapon = switch (true) do {
				case ((_srtKills < 16) && (["arifle_SPAR_01_blk_F"] findIf {_x in _primaryWeapon} isNotEqualTo -1)): {true};
				case ((_srtKills < 25) && (["arifle_MX"] findIf {_x in _primaryWeapon} isNotEqualTo -1)): {true};
				case ((_srtKills < 35) && (["arifle_MXM"] findIf {_x in _primaryWeapon} isNotEqualTo -1)): {true};
				case ((_srtKills < 50) && (["arifle_ARX_blk_F"] findIf {_x in _primaryWeapon} isNotEqualTo -1)): {true};
				case ((_srtKills < 75) && (["srifle_DMR_06"] findIf {_x in _primaryWeapon} isNotEqualTo -1)): {true};
				case ((_srtKills < 100) && (["srifle_EBR_F"] findIf {_x in _primaryWeapon} isNotEqualTo -1)): {true};
				case ((_srtKills < 200) && (["srifle_DMR_03_F"] findIf {_x in _primaryWeapon} isNotEqualTo -1)): {true};
				case ((_srtKills < 500) && (["arifle_MX_SW"] findIf {_x in _primaryWeapon} isNotEqualTo -1)): {true};
				default {false};
			};

			if (_dropWeapon) then {
				_weaponItems = primaryWeaponItems player;
				player removeWeapon _primaryWeapon;
				_gwh = createVehicle ["GroundWeaponHolder", getPosATL player, [], 0, "CAN_COLLIDE"];
				_gwh addItemCargoGlobal [_primaryWeapon, 1];
				if (_weaponItems isNotEqualTo []) then {
					{
						(((everyContainer _gwh) select 0) select 1) addItemCargoGlobal [_x, 1];
					} forEach _weaponItems;
				};
				[format ["You have not earned the %1 yet!", getText (configFile >> "CfgWeapons" >> _primaryWeapon >> "displayName")], "shortwarning"] spawn life_fnc_handleMessage;
				_primaryWeapon = "";
			};
        };

	},
	[],
	15
] call life_fnc_addPerFrameHandler;
