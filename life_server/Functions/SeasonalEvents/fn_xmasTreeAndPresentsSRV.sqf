// Author: ObiWoki
// File: fn_xmasTreeAndPresents.sqf
// Description: spawns a tree with presents users can interact with to get something in game.

params [
    ["_caseType", "", [""]],
    "_data"
];

switch (_caseType) do {

	case ("fetchPlayerData"): {
        _data params [
            ["_playerUID", "", [""]],
            ["_playerObj", objNull, [objNull]]
        ];

        if ((_playerUID isEqualTo "") || (isNull _playerObj)) exitWith {};

        private _queryResult = [format ["SELECT playerid FROM christmasgift_opened WHERE playerid='%1'", _playerUID], 2, true] call RDB_fnc_asyncCall;
        if (_queryResult isEqualTo []) exitWith {
            [format ["INSERT INTO christmasgift_opened (playerid, lasttime_opened) VALUES('%1', SUBDATE(CURDATE(),1))", _playerUID], 1] call RDB_fnc_asyncCall;
			["life_christmasTreeGiftData", [_playerUID, true, time]] remoteExecCall ["life_fnc_netSetVar", _playerObj];
        };

        ([format ["SELECT DATEDIFF(NOW(), lasttime_opened) FROM christmasgift_opened WHERE playerid='%1'", _playerUID], 2] call RDB_fnc_asyncCall) params [
            ["_daysSinceLastGift", 0]
        ];

        private _needsGift = (_daysSinceLastGift >= 1);

        ["life_christmasTreeGiftData", [_playerUID, _needsGift, time]] remoteExecCall ["life_fnc_netSetVar", _playerObj];
    };

	case ("updatePlayerData"): {
        _data params [
            ["_playerUID", "", [""]],
            ["_playerObj", objNull, [objNull]]
        ];

        if ((_playerUID isEqualTo "") || (isNull _playerObj)) exitWith {};

        private _queryResult = [format ["SELECT playerid FROM christmasgift_opened WHERE playerid='%1'", _playerUID], 2, true] call RDB_fnc_asyncCall;
        if (_queryResult isEqualTo []) exitWith {};

        [format ["UPDATE christmasgift_opened SET lasttime_opened=CURRENT_TIMESTAMP() WHERE playerid='%1'", _playerUID], 1] call RDB_fnc_asyncCall;

        ["life_christmasTreeGiftData", [_playerUID, false, (time + 20)]] remoteExecCall ["life_fnc_netSetVar", _playerObj];
    };


    case ("init"): {

		// Kavala, Athira, Pyrgos, Sofia
		private _christmasTreeLocations = [[3632.71,13124.3,10.2088],[14055.2,18733.1,26.4596],[16762.8,12519.7,13.2502],[25712.6,21394.4,20.8977]]; // ASL


		private _presents = [
			["Land_PaperBox_01_small_closed_brown_F",[0.939453,1.49875,0.00137329],[[0.562513,0.826771,-0.00542177],[-0.00799981,0.0119999,0.999896]],[14056.2,18734.6,3.8147e-005],34.2303,true],
			["Land_PaperBox_01_small_closed_brown_F",[-0.756836,1.61033,-0.014595],[[3.21182e-005,0.999679,-0.0253364],[-0.0053355,0.0253362,0.999665]],[14054.5,18734.7,0.000152588],0.00184083,true],
			["Land_PaperBox_01_small_closed_brown_F",[-1.57715,0.988946,-0.0233383],[[-0.955381,-0.295366,0.00238687],[-0.00533216,0.0253255,0.999665]],[14053.6,18734.1,0.000167847],252.82,true],
			["Land_PaperBox_01_small_closed_brown_F",[1.73828,-0.801182,-0.00885773],[[-0.732144,0.681019,-0.0133534],[0.00532985,0.0253314,0.999665]],[14057,18732.3,0.000160217],312.928,true],
			["Land_PaperBox_01_small_closed_brown_F",[1.71387,0.869499,0.00331879],[[-0.994,0.108987,-0.00926198],[-0.00800203,0.0119922,0.999896]],[14056.9,18734,4.3869e-005],276.257,true],
			["Land_PaperBox_01_small_closed_brown_F",[-0.962891,-1.65932,-0.0167847],[[-0.955381,-0.295367,0.00238518],[-0.00533362,0.0253245,0.999665]],[14054.3,18731.5,0.00019455],252.82,true],
			["Land_PaperBox_01_small_closed_brown_F",[0.147461,-1.92712,-0.0088501],[[1.26323e-005,0.999679,-0.0253351],[0.00533495,0.0253346,0.999665]],[14055.4,18731.2,0.000156403],0.000724012,true],
			["Box_EAF_Uniforms_F",[-1.97949,-0.183629,-0.0275269],[[0.612279,0.790464,-0.0167665],[-0.00532762,0.0253305,0.999665]],[14053.2,18732.9,0.000286102],37.7607,true],
			["Land_PaperBox_01_small_closed_brown_F",[1.22168,-1.61818,-0.0088501],[[1.39029e-005,0.999679,-0.0253346],[0.00533544,0.0253341,0.999665]],[14056.4,18731.5,0.000165939],0.000796833,true],
			["Land_PaperBox_01_small_closed_brown_F",[-1.66504,-1.22144,-0.0242767],[[0.322861,0.946185,-0.0222584],[-0.00533353,0.0253364,0.999665]],[14053.6,18731.9,0.000196457],18.8409,true],
			["Box_EAF_Uniforms_F",[0.239258,2.13199,-0.00305176],[[0.612468,0.790302,-0.017458],[-0.00782847,0.0281477,0.999573]],[14055.5,18735.2,0.000499725],37.7749,true],
			["Box_EAF_Uniforms_F",[2.38379,0.283247,0.00448608],[[-0.305566,-0.952129,0.00897404],[-0.00800947,0.0119947,0.999896]],[14057.6,18733.4,7.62939e-005],197.793,true],
			["Land_PaperBox_01_small_closed_brown_F",[1.54395,2.03596,0.0142822],[[-1.10644e-005,0.999608,-0.0280006],[-0.00799493,0.0279996,0.999576]],[14056.8,18735.2,0.000211716],359.999,true],
			["Land_PaperBox_01_small_closed_brown_F",[-1.84277,-2.19861,-0.0261612],[[3.27034e-005,0.999679,-0.025334],[-0.00533533,0.0253338,0.999665]],[14053.4,18730.9,0.000167847],0.00187437,true],
			["Land_PaperBox_01_small_closed_brown_F",[2.5498,-1.53592,-0.00885773],[[1.32661e-005,0.999679,-0.0253345],[0.00533523,0.0253341,0.999665]],[14057.8,18731.6,0.000165939],0.000760338,true],
			["Land_PaperBox_01_small_closed_brown_F",[1.33105,-2.66376,-0.00884247],[[1.27887e-005,0.999679,-0.0253344],[0.00533511,0.025334,0.999665]],[14056.6,18730.5,0.000156403],0.000732974,true],
			["Land_PaperBox_01_small_closed_brown_F",[2.6709,1.54529,0.0251083],[[3.95661e-005,0.999928,-0.0120002],[-0.00800137,0.0120001,0.999896]],[14057.9,18734.7,4.57764e-005],0.00226713,true]
		];

		{
			private _placePos = _x;

			private _treeBase = createSimpleObject ["a3\structures_f\civ\accessories\treebin_f.p3d", _placePos];
			private _red = "#(rgb,8,8,3)color(0.259,0.004,0.004,1)";
			private _green = "#(rgb,8,8,3)color(0.004,0.259,0.008,1)";

			_placePos set [2,(_placePos select 2) + 8];
			createSimpleObject ["a3\Vegetation_F_Enoch\Tree\t_PiceaAbiesNativitatis_2s.p3d", _placePos];

			for "_i" from 0 to count _presents -1 do {
				if (isNull _treeBase) exitWith {};

				// only spawn these presents in the month of december regardless of the flag being enabled
				(systemTimeUTC) params ["", "_monthIndex", "", "", ""];
				if (_monthIndex != 12) exitWith {};

				private _randomPresent = _presents select _i;
				private _posWorld = _treeBase modelToWorld (_randomPresent select 1); // THIS IS AGL
				private _posATL = _randomPresent select 3;

				private _asy_obj = createVehicle [_randomPresent select 0, (ASLToATL (AGLtoASL _posWorld)), [], 0, "CAN_COLLIDE"];
				_asy_obj enableSimulationGlobal !(_randomPresent select 5);

				// Set direction first then position to maintain correct location
				_asy_obj setVectorDirAndUp [((_randomPresent select 2) select 0), ((_randomPresent select 2) select 1)];
				_asy_obj setObjectTextureGlobal [0, selectRandom [_red, _green]];
				
				clearWeaponCargoGlobal _asy_obj;
				clearMagazineCargoGlobal _asy_obj;
				clearBackpackCargoGlobal _asy_obj;
				clearItemCargoGlobal _asy_obj;

				_asy_obj setVariable ["ga_christmasPresent", true, true];

				// Rotate objects same amount as tree
				_asy_obj setDir (_randomPresent select 4);
				_asy_obj setPosATL [(_posWorld) select 0, (_posWorld) select 1, _posATL select 2];
				_asy_obj allowDamage false;
			};
		} forEach _christmasTreeLocations;

	};
};
