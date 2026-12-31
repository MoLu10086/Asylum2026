//	File: fn_handleSwat
//	Author: Jesse "tkcjesse"

params [
	["_event", -1, [0]],
	["_realSWAT", true, [true]]
];
if (_event isEqualTo -1) exitWith {};

switch (_realSWAT) do {
	case true: {
		life_activeSWAT = true;

		life_swatLoadout = getUnitLoadout player;
		if !(_event isEqualTo 16) then {
		player setUnitLoadout [["srifle_DMR_03_F","","acc_pointer_IR","optic_Arco_blk_F",["20Rnd_762x51_Mag",20],[],""],[],[],["U_B_CombatUniform_mcam_worn",[["FirstAidKit",2],["SmokeShellBlue",2,1],["SmokeShell",2,1],["SmokeShellGreen",2,1]]],["V_PlateCarrier1_blk",[["20Rnd_762x51_Mag",10,20]]],["B_AssaultPack_blk",[["20Rnd_762x51_Mag",10,20]]],"H_CrewHelmetHeli_B","G_Balaclava_blk",["Rangefinder","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","","Integrated_NVG_F"]];
		} else {
		player setUnitLoadout [["SMG_01_F","","acc_pointer_IR","optic_Arco_blk_F",["30Rnd_45ACP_Mag_SMG_01",30],[],""],[],[],["U_B_CombatUniform_mcam_worn",[["FirstAidKit",2],["SmokeShellBlue",2,1],["SmokeShell",2,1],["SmokeShellGreen",2,1]]],["V_PlateCarrier1_blk",[["30Rnd_45ACP_Mag_SMG_01",10,30]]],["B_AssaultPack_blk",[["30Rnd_45ACP_Mag_SMG_01",10,30]]],"H_CrewHelmetHeli_B","G_Balaclava_blk",["Rangefinder","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","","Integrated_NVG_F"]];
		};

		// Give SGT+ UAV if Talent
		// if (76 in life_cop_talents && (call life_copLevel) >= 4) then {
		// 	player addWeapon "B_UAVTerminal";
		// };

		[] spawn{
			uiSleep 0.5;
			[uniform player, "setIdx", 10] call life_fnc_clothingTextures;
			[] call life_fnc_giveMedkits;
			if (random 100 < 25) then {
				player addMagazines ["MiniGrenade", 1];
			}
		};
	};
	case false: {
		life_activeEnhancedResponse = true;
		life_enhancedResponseLoadout = getUnitLoadout player;

		private _uniformIdx = 0;

		switch (call life_copLevel) do {
			case 1: {
				player setUnitLoadout [["arifle_MXC_Black_F","","acc_pointer_IR","optic_Arco_blk_F",["30Rnd_65x39_caseless_black_mag",30],[],""],[],[],["U_BG_Guerrilla_6_1",[]],["V_TacVest_blk_POLICE",[["30Rnd_65x39_caseless_black_mag",10,30]]],["B_AssaultPack_blk",[["FirstAidKit",4],["30Rnd_65x39_caseless_black_mag",9,30],["SmokeShell",1,1]]],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch",""]];
				_uniformIdx = 1;
			};
			case 2: {
				player setUnitLoadout [["arifle_ARX_blk_F","","acc_pointer_IR","optic_Arco_blk_F",["30Rnd_65x39_caseless_green",30],[],""],[],[],["U_BG_Guerrilla_6_1",[]],["V_TacVest_blk_POLICE",[["30Rnd_65x39_caseless_green",10,30]]],["B_AssaultPack_blk",[["FirstAidKit",4],["SmokeShell",1,1],["30Rnd_65x39_caseless_green",9,30]]],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch",""]];
				_uniformIdx = 64;
			};
			case 3: {
				if (SRV_EnhancedResponseSettings select 1) then {
					player setUnitLoadout [["arifle_SPAR_03_blk_F","","acc_pointer_IR","optic_Arco_blk_F",["20Rnd_762x51_Mag",20],[],""],[],[],["U_O_PilotCoveralls",[["20Rnd_762x51_Mag",1,20]]],["V_TacVest_blk_POLICE",[["20Rnd_762x51_Mag",8,20]]],["B_AssaultPack_blk",[["FirstAidKit",4],["SmokeShell",1,1],["20Rnd_762x51_Mag",10,20]]],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch",""]];
				} else {
					player setUnitLoadout [["arifle_ARX_blk_F","","acc_pointer_IR","optic_Arco_blk_F",["30Rnd_65x39_caseless_green",30],[],""],[],[],["U_O_PilotCoveralls",[]],["V_TacVest_blk_POLICE",[["30Rnd_65x39_caseless_green",10,30]]],["B_AssaultPack_blk",[["FirstAidKit",4],["SmokeShell",1,1],["30Rnd_65x39_caseless_green",9,30]]],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch",""]];
				};
				_uniformIdx = 11;
			};
			case 4;
			case 5;
			case 6;
			case 7: {
				player setUnitLoadout [["srifle_DMR_03_F","","acc_pointer_IR","optic_Arco_blk_F",["20Rnd_762x51_Mag",20],[],""],[],[],["U_O_PilotCoveralls",[["20Rnd_762x51_Mag",1,20]]],["V_TacVest_blk_POLICE",[["20Rnd_762x51_Mag",8,20]]],["B_AssaultPack_blk",[["FirstAidKit",4],["SmokeShell",1,1],["20Rnd_762x51_Mag",10,20]]],"H_Cap_police","",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch",""]];
				_uniformIdx = 11;
			};
		};



		[_uniformIdx] spawn
		{
			params ["_uniformIdx"];

			uiSleep 0.5;
			[uniform player, "setIdx", _uniformIdx] call life_fnc_clothingTextures;
			[] call life_fnc_giveMedkits;
		};
	};
};

// private _pyrgosHQ = [17500.6,13130.5,0];
// private _airHQ = [15163.7,17322.7,0];
// private _highwayHQ = [23281.3,19741.6,0];
// private _dumpHQ = [5767.4,20081.3,0];

// private _spawnZone = switch (_event) do {
// 	case 0: {_pyrgosHQ};	// Prison Break
// 	case 1: {_airHQ}; 		// Federal Reserve Robbery
// 	case 2: {_pyrgosHQ}; 	// Altis Bank Robbery (Pyrgos)
// 	case 3: {_highwayHQ}; 	// APD Evidence Lockup Robbery
// 	case 5: {_airHQ}; 		// Altis Shipping
// 	case 6: {_highwayHQ};  	// Mental Asylum
// 	case 7: {_highwayHQ}; 	// Jewelry Emporium
// };

//private _obj_main = player;
//_obj_main setPos ([_spawnZone, 10, 18, 2, 0] call BIS_fnc_findSafePos);

life_redeploySWAT = true;
[] spawn life_fnc_redeployMenu;

waitUntil {uiSleep 1; !([] call life_fnc_activeFederalEvent)};

life_redeploySWAT = false;

switch (_realSWAT) do {
	case true: {
		["The SWAT event has ended. You will be returned to your regular patrol gear in 10 minutes. You can switch back to your patrol gear at any time by using the scroll wheel option.", "basic"] spawn life_fnc_handleMessage;
		private _endTime = time + (5 * 60);
		life_SWATActionAvail = true;

		waitUntil {uiSleep 1; !(life_activeSWAT) || time > _endTime};
		if !(life_activeSWAT) exitWith {};

		_endTime = time + (4 * 60);
		["You will be returned to your regular patrol gear in 5 minutes. You can switch back to your patrol gear at any time by using the scroll wheel option.", "basic"] spawn life_fnc_handleMessage;
		waitUntil {uiSleep 1; !(life_activeSWAT) || time > _endTime};
		if !(life_activeSWAT) exitWith {};

		_endTime = time + 60;
		["You will be returned to your regular patrol gear in 1 minute. You can switch back to your patrol gear at any time by using the scroll wheel option.", "basic"] spawn life_fnc_handleMessage;
		waitUntil {uiSleep 1; !(life_activeSWAT) || time > _endTime};
		if !(life_activeSWAT) exitWith {};

		// Force return to patrol gear
		life_SWATActionAvail = false;
		player setUnitLoadout life_swatLoadout;
		life_swatLoadout = nil;
		life_activeSWAT = false;
	};
	case false: {
		["The federal event has ended. Please return to your regular patrol gear. You can switch back by using the scroll wheel option.", "basic"] spawn life_fnc_handleMessage;
		private _endTime = time + (5 * 60);
		life_EnhancedResponseActionAvail = true;

		waitUntil {uiSleep 1; !(life_activeEnhancedResponse) || time > _endTime};
		if !(life_activeEnhancedResponse) exitWith {};

		_endTime = time + (4 * 60);
		["You will be returned to your regular patrol gear in 5 minutes. You can switch back to your patrol gear now by using the scroll wheel option.", "basic"] spawn life_fnc_handleMessage;
		waitUntil {uiSleep 1; !(life_activeEnhancedResponse) || time > _endTime};
		if !(life_activeEnhancedResponse) exitWith {};

		_endTime = time + 60;
		["You will be returned to your regular patrol gear in 5 minutes. You can switch back to your patrol gear now by using the scroll wheel option.", "basic"] spawn life_fnc_handleMessage;
		waitUntil {uiSleep 1; !(life_activeEnhancedResponse) || time > _endTime};
		if !(life_activeEnhancedResponse) exitWith {};

		// Force return to patrol gear
		life_EnhancedResponseActionAvail = false;
		player setUnitLoadout life_enhancedResponseLoadout;
		life_enhancedResponseLoadout = nil;
		life_activeEnhancedResponse = false;
	};
};