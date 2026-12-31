// File: fn_dominationGulagSRV.sqf
// Author: Mr. Slick

params [
	["_caseType", "", [""]],
	["_gulagData", [], [[]]]
];

(switch (ASY_worldName) do {
	case ("Zargabad"): {[[4953.35,2042.65,0.00141907], 30.8465]};
	case ("Utes"): {[[2582.2,4527.88,0.00130451], 24.5861]};
	case ("Chernarus Autumn"): {[[13063.5,14013.1,0.00149775], 30.1484]};
	case ("Sahrani"): {[[11149.8,16944.5,0.00129318], 97.4193]};
	case ("Malden"): {[[3041.63,5885.28,0.0014801], 251.573]};
	case ("Altis"): {[[23851.7,18667.6,0.00143886],208.507]};
}) params ["_player1Pos", "_player1Dir"];

(switch (ASY_worldName) do {
	case ("Zargabad"): {[[4990.43,2069.75,0.00146866], 208.172]};
	case ("Utes"): {[[2619.74,4552.69,0.00140834], 210.265]};
	case ("Chernarus Autumn"): {[[13101,14038.2,0.00141764], 212.068]};
	case ("Sahrani"): {[[11187.7,16921.2,0.00149965], 270.356]};
	case ("Malden"): {[[2997.69,5890.89,0.00131226], 73.9962]};
	case ("Altis"): {[[23814.6,18642.9,0.00143886],31.4371]};
}) params ["_player2Pos", "_player2Dir"];

private _loadouts = [
	[["arifle_RPK12_F","","","",["75rnd_762x39_AK12_Mag_F",150],[],""],[],[],["U_B_survival_uniform",[]],["V_TacVest_oli",[]],["B_AssaultPack_khk",[["150Rnd_762x54_Box",2,150]]],"H_HelmetB_light","",[],["ItemMap","","","ItemCompass","ItemWatch","Integrated_NVG_F"]],
	[["srifle_EBR_F","","","optic_Arco",["20Rnd_762x51_Mag",0],[],""],[],[],["U_B_survival_uniform",[]],["V_TacVest_oli",[]],["B_AssaultPack_khk",[["20Rnd_762x51_Mag",9,20]]],"H_HelmetB_light","",[],["ItemMap","","","ItemCompass","ItemWatch","Integrated_NVG_F"]],
	[["arifle_MXC_Black_F","","","optic_Arco",["30Rnd_65x39_caseless_mag",30],[],""],[],[],["U_B_survival_uniform",[]],["V_TacVest_oli",[]],["B_AssaultPack_khk",[["30Rnd_65x39_caseless_mag",10,30]]],"H_HelmetB_light","",[],["ItemMap","","","ItemCompass","ItemWatch","Integrated_NVG_F"]],
	[["SMG_03C_TR_khaki","","","",["50Rnd_570x28_SMG_03",50],[],""],[],[],["U_B_survival_uniform",[]],["V_TacVest_oli",[]],["B_AssaultPack_khk",[["50Rnd_570x28_SMG_03",10,50]]],"H_HelmetB_light","",[],["ItemMap","","","ItemCompass","ItemWatch","Integrated_NVG_F"]],
	[["srifle_DMR_01_F","","","optic_Arco",["10Rnd_762x54_Mag",10],[],""],[],[],["U_B_survival_uniform",[]],["V_TacVest_oli",[]],["B_AssaultPack_khk",[["10Rnd_762x54_Mag",10,10]]],"H_HelmetB_light","",[],["ItemMap","","","ItemCompass","ItemWatch","Integrated_NVG_F"]],
	[[],[],["hgun_Rook40_F","","","",["30Rnd_9x21_Mag",20],[],""],["U_B_survival_uniform",[]],["V_TacVest_oli",[]],["B_AssaultPack_khk",[["30Rnd_9x21_Mag",10,30]]],"H_HelmetB_light","",[],["ItemMap","","","ItemCompass","ItemWatch","Integrated_NVG_F"]],
	[[],[],["hgun_Pistol_heavy_02_F","","","",["6Rnd_45ACP_Cylinder",6],[],""],["U_B_survival_uniform",[]],["V_TacVest_oli",[]],["B_AssaultPack_khk",[["6Rnd_45ACP_Cylinder",10,6]]],"H_HelmetB_light","",[],["ItemMap","","","ItemCompass","ItemWatch","Integrated_NVG_F"]]
];

private _canStartGulag = {
	(count SRV_dominationGulagPlayers isEqualTo 2)
};

switch (_caseType) do {
	case ("domInit"): {

		while {(call life_fnc_isDominationActive)} do {

			private _gulagOften = 420; // Every 7 minutes
			private _gulagWait = 120; // Wait 2 minutes after we asked
			private _gulagTime = 120; // 2 Minutes to kill each other
			private _startTime = serverTime;
			private _gulagActive = false;
			private _gulagStartTime = -2200;

			private _possibleParticipants = allDeadMen select {_x distance2D (getMarkerPos "respawn_west") >= 1000 && side _x isEqualTo civilian};
			private _possibleParticipants = _possibleParticipants call BIS_fnc_arrayShuffle;
			private _possibleParticipants = _possibleParticipants call BIS_fnc_arrayShuffle;
			private _possibleParticipants = _possibleParticipants call BIS_fnc_arrayShuffle;

			SRV_dominationGulagPlayers = [];
			publicVariable "SRV_dominationGulagPlayers";

			private _participantArray = [];

			{
				private _xCorpse = _x;
				private _xUID = _xCorpse getVariable ["ga_steamid", ""];
				private _xCaller = allPlayers param [allPlayers findIf {(getPlayerUID _x) isEqualTo _xUID}, objNull];
				["askToJoin", [_xCaller, _xCorpse]] remoteExec ["life_fnc_dominationGulag", _xCaller];
				_participantArray pushBack [_xUID, _xCaller, _xCorpse];
			} forEach _possibleParticipants;

			waitUntil {uiSleep 2; (_gulagWait < serverTime - _startTime) || !(call life_fnc_isDominationActive) || (call _canStartGulag)};

			if (call _canStartGulag) then {

				(_participantArray param [_participantArray findIf {_x param [0, 0] isEqualTo (SRV_dominationGulagPlayers param [0, ""])}, []]) params [
					["_player1UID", "", [""]],
					["_player1Caller", objNull, [objNull]],
					["_player1Corpse", objNull, [objNull]]
				];

				(_participantArray param [_participantArray findIf {_x param [0, 0] isEqualTo (SRV_dominationGulagPlayers param [1, ""])}, []]) params [
					["_player2UID", "", [""]],
					["_player2Caller", objNull, [objNull]],
					["_player2Corpse", objNull, [objNull]]
				];

				private _loadout = (selectRandom _loadouts);

				["startGulag", [_gulagTime, _loadout, _player1Caller, _player1Corpse, [_player1Pos, _player1Dir]]] remoteExec ["life_fnc_dominationGulag", _player1Caller];
				["startGulag", [_gulagTime, _loadout, _player2Caller, _player2Corpse, [_player2Pos, _player2Dir]]] remoteExec ["life_fnc_dominationGulag", _player2Caller];

				_gulagActive = true;
				_gulagStartTime = serverTime;

				SRV_dominationGulagPlayers resize 2;
				publicVariable "SRV_dominationGulagPlayers";
			};

			private _waitTime = if (_gulagActive) then {_gulagTime} else {0};

			waitUntil {uiSleep 3; (_waitTime < serverTime - _gulagStartTime) || !(call life_fnc_isDominationActive)};

			uiSleep _gulagOften;
		};
	};

	case ("addPlayer"): {

		_gulagData params [
			["_playerUID", "", [""]]
		];

		if (_playerUID isEqualTo "") exitWith {};
		if (count SRV_dominationGulagPlayers > 2) exitWith {};

		uiSleep (random 2);
		uiSleep (random 1);

		if (count SRV_dominationGulagPlayers > 2) exitWith {};

		SRV_dominationGulagPlayers pushBackUnique _playerUID;
		publicVariable "SRV_dominationGulagPlayers";

		[format ["You have been kidnapped by Soviets for the Gulag of %1. You will wake up soon...", ASY_worldName]] remoteExec ["life_fnc_handleMessage", clientOwner];
	};
};
