// File: fn_eventSmirnoffJump.sqf
// Author: ObiWoki
// Description: Setup smirnoffs jumping event serversided.

// Init
params [
	["_mode", 0, [0]],
	["_winner", objNull, [objNull]],
	["_locationID", -1, [0]]
];

// Error check
if !(_mode in [1, 2]) exitWith {};


// Switch mode
switch (_mode) do {

	// Admin start case
	case 1: {

		// Error checks
		if (serverTime >= ((serverStartTime + serverCycleLength) - 1200)) exitWith {
			[[0, 1], "It is too close to restart to do this event type."] remoteExec ["life_fnc_broadcast", (allPlayers select {(getPlayerUID _x) in SRV_adminList})];
		};

		if (_locationID isEqualTo -1) exitWith {};
		private _location = (["getLocationByID", _locationID] call life_fnc_eventCfg) select 2;

		if (({_x distance _location < 300} count allPlayers) > 0) exitWith {[[0, 1], "There are players in range of this admin event, the start will be aborted."] remoteExec ["life_fnc_broadcast", (allPlayers select {(getPlayerUID _x) in SRV_adminList})];};

		// Init
		// [inProgress, started, eventID, locationID]
		SRV_adminEvent = [true, false, 7, _locationID, 0];
		publicVariable "SRV_adminEvent";

		["important_alert", ["1499966014027464863", "Admin Event Alert", format ["An admin has started the Smirnoff Jumping Event on Server %1!", ASY_Server], "FF9900"]] call DiscordEmbedBuilder_fnc_buildCfg; // Discord role: Server Event

		// Ask players to join
		["<t size='1.5' align='center' shadow='1' color=""#FF0000"">" +
			"ADMIN PARKOUR EVENT" + "</t>" + "<t size='1.2' color=""#ffff00"">" +
			"<br />PRESS 9 KEY TO JOIN EVENT!<br /> YOU HAVE 30 SECONDS TO JOIN! YOU WILL KEEP YOUR GEAR AND ITEMS! SPACE TO JUMP and 7 KEY to LOAD CHECKPOINT! SPACE TO JUMP and 7 KEY to LOAD CHECKPOINT! </t>" +
			"<t size='1.5' color=""#66CC33"">" +
			"<br />by Mr Smirnoff</t>", "event"] remoteExec ["life_fnc_handleMessage", civilian];

		private _cleanup = [];

		private _objects = [
			[[5486.97, 14987.9, 5.1], "Land_VR_Block_05_F", -1],
			[[5502.42, 15000.1, 13], "Land_VR_Block_02_F", -1],
			[[5523.03, 15006.3, 21], "Land_VR_Block_05_F", -1],
			[[5521.51, 15020.3, 30], "Land_VR_Block_05_F", -1],
			[[5477.33, 15029.1, 36.5], "Land_VR_Block_05_F", -1],
			[[5468.88, 15024.6, 37.5], "Land_spp_Panel_F", -1],
			[[5501.8, 15030.1, 30], "Land_FuelStation_Shed_F", -1],
			[[5449.15, 15016.3, 43], "Land_VR_Block_02_F", -1],
			[[5478.91, 15004.1, 48.5], "Land_VR_Block_02_F", -1],
			[[5499.13, 15010, 53], "Land_spp_Panel_F", -1],
			[[5504.67, 15058.2, 74], "Land_FuelStation_Shed_F", -1],
			[[5504.97, 15047, 74], "Land_VR_Slope_01_F", -1],
			[[5473.94, 15055.1, 78], "Land_Shed_Big_F", -1],
			[[5474.02, 15047.3, 85], "Land_spp_Panel_F", -1],
			[[5439.82, 15003, 84], "Land_fs_roof_F", -1],
			[[5449.82, 15003, 79], "Land_VR_Block_05_F", -1],
			[[5473.6, 15018.5, 77], "Land_VR_Block_05_F", -1],
			[[5505.72, 15031.4, 61], "Land_spp_Panel_F", -1],
			[[5476.73, 14957.2, 111], "Land_fs_roof_F", 178],
			[[5472.67, 14909.3, 112], "Land_Shed_Big_F", 90],
			[[5439.42, 14981, 90], "Land_VR_Block_05_F", 180],
			[[5438.78, 14962.6, 99], "Land_VR_Slope_01_F", 180],
			[[5474.72, 14988.9, 111], "Land_spp_Mirror_F", 180],
			[[5517.81, 15000.1, 110], "Land_VR_Slope_01_F", 120],
			[[5438.22, 14923.7, 106], "Land_VR_Block_05_F", 178],
			[[5513.35, 15031.5, 113], "Land_VR_Block_05_F", 180],
			[[5494.65, 15034, 80], "Land_VR_Block_05_F", 180],
			[[5468.14, 15022.2, 116], "Land_Castle_01_tower_F", 180]
		];

		{
			private _worldPos = _x select 0;
			private _className = _x select 1;
			private _dir = _x select 2;

			private _vehicle = _className createVehicle [0,0,0];
			_vehicle setPos _worldPos;


			if (_dir != -1) then {
				_vehicle setDir _dir;
			};
			_cleanup pushBack _vehicle;
		} forEach _objects;


		// Call the function for each checkpoint
		// [[5502.61, 15035.4, 37], 2500, "SAVE CHECKPOINT 1", 1, false, 40, "Land_Grave_obelisk_F"] spawn _createCheckpoint;
		// [[5482.16, 14999.8, 53], 5000, "SAVE CHECKPOINT 2", 2, false, 40, "Land_Grave_obelisk_F"] spawn _createCheckpoint;
		// [[5476.36, 15058.2, 85], 5000, "SAVE CHECKPOINT 3", 3, false, 40, "Land_Grave_obelisk_F"] spawn _createCheckpoint;
		// [[5465.29, 14912.9, 118], 7500, "SAVE CHECKPOINT 4", 4, false, 40, "Land_Grave_obelisk_F"] spawn _createCheckpoint;
		// [[5468.09, 15023.3, 134], 30000, "FINAL CHECKPOINT", 5, true, 0, "Land_Maroula_F"] spawn _createCheckpoint;


		private _obelisk1 = createVehicle ["Land_Grave_obelisk_F", [0,0,0], [], 0, "NONE"];
		_obelisk1 setDir 40;
		_obelisk1 setPos [5502.61, 15035.4, 37];
		private _obelisk1lgt1 = "VR_3DSelector_01_default_F" createVehicle [0,0,0]; _obelisk1lgt1 attachTo [_obelisk1, [0, 0,6.7] ]; _obelisk1lgt1 setDir 90;
		private _obelisk1lgt2 = "Sign_Circle_F" createVehicle [0,0,0]; _obelisk1lgt2 attachTo [_obelisk1, [0, 0,0.1] ]; _obelisk1lgt2 setDir 90;
		private _obelisk1lgt3 = "Sign_Sphere100cm_F" createVehicle [0,0,0]; _obelisk1lgt3 attachTo [_obelisk1, [0, 0, 3.7] ]; _obelisk1lgt3 setDir 90;
		[
			[
				_obelisk1,
				[
					"<t size='1.9' color='#FF1123'>SAVE CHECKPOINT 1</t>",
					{
						if (!life_inEvent) exitWith {};
						_reward = 2500;
						(_this select 0) removeAction (_this select 2);
						playSound "bombarm";
						hint parseText format["<t size='1.5' align='center' shadow='1' color=""#FF0000"">" + "*PARKOUR*" + "</t>" + "<t size='1.2' color=""#ffff00"">" + "<t size='1.2' color=""#FF9933"">" + "<br />CHECKPOINT SAVED!<br /> IF YOU FALL DOWN YOU CAN TELEPORT HERE BY PRESSING 7 KEY</t>" + "<t size='1.4' color=""#66CC33"">" + "<br /> by Mr Smirnoff</t>"];
						life_atmcash = life_atmcash + _reward;
						life_uatmcashCacheC = ((life_atmcash / 2) + 8);
						[1] call life_fnc_ClupdatePartial;
						[["-EVENTMONEY-", player, profileName, format ["Received money from the server for completing a part of an event amount: %1 uid: %2, POS: %3", _reward, getPlayerUID player, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
						titleText [format ["You have reached a checkpoint and received $%1 for achieving this checkpoint.", [_reward] call life_fnc_numberText], "PLAIN DOWN"];
						park_game = 1;
					},
					nil,
					6,
					true,
					true,
					"",
					"_this distance _target < 8.9"
				]
			],
			"addAction",
			true,
			false
		] call life_fnc_MP;

		sleep 2;

		private _obelisk2 = createVehicle ["Land_Grave_obelisk_F", [0,0,0], [], 0, "NONE"];
		_obelisk2 setDir 40;
		_obelisk2 setPos [5482.16,14999.8,53];
		private _obelisk2lgt1 = "Sign_Sphere100cm_F" createVehicle [0,0,0]; _obelisk2lgt1 attachTo [_obelisk2, [0, 0, 3.7] ]; _obelisk2lgt1 setDir 90;
		private _obelisk2lgt2 = "VR_3DSelector_01_default_F" createVehicle [0,0,0]; _obelisk2lgt2 attachTo [_obelisk2, [0, 0,6.7] ]; _obelisk2lgt2 setDir 90;
		[
			[
				_obelisk2,
				[
					"<t size='1.9' color='#FF1123'>SAVE CHECKPOINT 2</t>",
					{
						if (!life_inEvent) exitWith {};
						_reward = 5000;
						(_this select 0) removeAction (_this select 2);
						playSound "bombarm";
						hint parseText format["<t size='1.5' align='center' shadow='1' color=""#FF0000"">" + "*PARKOUR*" + "</t>" + "<t size='1.2' color=""#ffff00"">" + "<t size='1.2' color=""#FF9933"">" + "<br />CHECKPOINT SAVED!<br /> IF YOU FALL DOWN YOU CAN TELEPORT HERE BY PRESSING 7 KEY</t>" + "<t size='1.4' color=""#66CC33"">" + "<br /> by Mr Smirnoff</t>"];
						life_atmcash = life_atmcash + _reward;
						life_uatmcashCacheC = ((life_atmcash / 2) + 8);
						[1] call life_fnc_ClupdatePartial;
						[["-EVENTMONEY-", player, profileName, format ["Received money from the server for completing a part of an event amount: %1 uid: %2, POS: %3", _reward, getPlayerUID player, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
						titleText [format ["You have reached a checkpoint and received $%1 for achieving this checkpoint.", [_reward] call life_fnc_numberText], "PLAIN DOWN"];
						park_game = 2;
					},
					nil,
					6,
					true,
					true,
					"",
					"_this distance _target < 8.9"
				]
			],
			"addAction",
			true,
			false
		] call life_fnc_MP;

		sleep 2;

		private _obelisk3 = createVehicle ["Land_Grave_obelisk_F", [0,0,0], [], 0, "NONE"];
		_obelisk3 setDir 40;
		_obelisk3 setPos [5476.36, 15058.2, 85];
		private _obelisk3lgt1 = "Sign_Sphere100cm_F" createVehicle [0,0,0]; _obelisk3lgt1 attachTo [_obelisk3, [0, 0, 3.7] ]; _obelisk3lgt1 setDir 90;
		private _obelisk3lgt2 = "VR_3DSelector_01_default_F" createVehicle [0,0,0]; _obelisk3lgt2 attachTo [_obelisk3, [0, 0,6.7] ]; _obelisk3lgt2 setDir 90;
		[
			[
				_obelisk3,
				[
					"<t size='1.9' color='#FF1123'>SAVE CHECKPOINT 3</t>",
					{
						if (!life_inEvent) exitWith {};
						_reward = 5000;
						(_this select 0) removeAction (_this select 2);
						playSound "bombarm";
						hint parseText format["<t size='1.5' align='center' shadow='1' color=""#FF0000"">" + "*PARKOUR*" + "</t>" + "<t size='1.2' color=""#ffff00"">" + "<t size='1.2' color=""#FF9933"">" + "<br />CHECKPOINT SAVED!<br /> IF YOU FALL DOWN YOU CAN TELEPORT HERE BY PRESSING 7 KEY</t>" + "<t size='1.4' color=""#66CC33"">" + "<br /> by Mr Smirnoff</t>"];
						life_atmcash = life_atmcash + _reward;
						life_uatmcashCacheC = ((life_atmcash / 2) + 8);
						[1] call life_fnc_ClupdatePartial;
						[["-EVENTMONEY-", player, profileName, format ["Received money from the server for completing a part of an event amount: %1 uid: %2, POS: %3", _reward, getPlayerUID player, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
						titleText [format ["You have reached a checkpoint and received $%1 for achieving this checkpoint.", [_reward] call life_fnc_numberText], "PLAIN DOWN"];
						park_game = 3;
					},
					nil,
					6,
					true,
					true,
					"",
					"_this distance _target < 8.9"
				]
			],
			"addAction",
			true,
			false
		] call life_fnc_MP;

		sleep 2;

		private _obelisk4 = createVehicle ["Land_Grave_obelisk_F", [0,0,0], [], 0, "NONE"];
		_obelisk4 setDir 40;
		_obelisk4 setPos [5465.29, 14912.9, 118];
		private _obelisk4lgt1 = "Sign_Sphere100cm_F" createVehicle [0,0,0]; _obelisk4lgt1 attachTo [_obelisk4, [0, 0, 3.7] ]; _obelisk4lgt1 setDir 90;
		private _obelisk4lgt2 = "Sign_Arrow_Large_green_F" createVehicle [0,0,0]; _obelisk4lgt2 attachTo [_obelisk4, [0, 0,6.7] ]; _obelisk4lgt2 setDir 90;
		private _obelisk4lgt3 = "VR_3DSelector_01_default_F" createVehicle [0,0,0]; _obelisk4lgt3 attachTo [_obelisk4, [0, 0,6.7] ]; _obelisk4lgt3 setDir 90;
		[
			[
				_obelisk4,
				[
					"<t size='1.9' color='#FF1123'>SAVE CHECKPOINT 4</t>",
					{
						if (!life_inEvent) exitWith {};
						_reward = 7500;
						(_this select 0) removeAction (_this select 2);
						playSound "bombarm";
						hint parseText format["<t size='1.5' align='center' shadow='1' color=""#FF0000"">" + "*PARKOUR*" + "</t>" + "<t size='1.2' color=""#ffff00"">" + "<t size='1.2' color=""#FF9933"">" + "<br />CHECKPOINT SAVED!<br /> IF YOU FALL DOWN YOU CAN TELEPORT HERE BY PRESSING 7 KEY</t>" + "<t size='1.4' color=""#66CC33"">" + "<br /> by Mr Smirnoff</t>"];
						life_atmcash = life_atmcash + _reward;
						life_uatmcashCacheC = ((life_atmcash / 2) + 8);
						[1] call life_fnc_ClupdatePartial;
						[["-EVENTMONEY-", player, profileName, format ["Received money from the server for completing a part of an event amount: %1 uid: %2, POS: %3", _reward, getPlayerUID player, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
						titleText [format ["You have reached a checkpoint and received $%1 for achieving this checkpoint.", [_reward] call life_fnc_numberText], "PLAIN DOWN"];
						park_game = 4;
					},
					nil,
					6,
					true,
					true,
					"",
					"_this distance _target < 8.9"
				]
			],
			"addAction",
			true,
			false
		] call life_fnc_MP;

		sleep 2;

		private _obelisk5 = createVehicle ["Land_Maroula_F", [0,0,0], [], 0, "NONE"];
		_obelisk5 setPos [5468.09, 15023.3, 134];
		private _obelisk5lgt1 = "Sign_Arrow_Large_green_F" createVehicle [0,0,0]; _obelisk5lgt1 attachTo [_obelisk5,  [0, 0,6.7] ]; _obelisk5lgt1 setDir 90;
		private _obelisk5lgt2 = "VR_3DSelector_01_default_F" createVehicle [0,0,0]; _obelisk5lgt2 attachTo [_obelisk5,  [0, 0,6.7] ]; _obelisk5lgt2 setDir 90;
		private _obelisk5lgt3 = "Sign_Circle_F" createVehicle [0,0,0]; _obelisk5lgt3 attachTo [_obelisk5,  [0, 0,0.1] ]; _obelisk5lgt3 setDir 90;
		[
			[
				_obelisk5,
				[
					"<t size='1.9' color='#FF1123'>FINAL CHECKPOINT</t>",
					{
						if (!life_inEvent) exitWith {};
						_reward = 30000;
						life_atmcash = life_atmcash + _reward;
						life_uatmcashCacheC = ((life_atmcash / 2) + 8);
						[1] call life_fnc_ClupdatePartial;
						[["-EVENTMONEY-", player, profileName, format ["Received money from the server for completing a part of an event amount: %1 uid: %2, POS: %3", _reward, getPlayerUID player, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
						titleText [format ["You have reached the last checkpoint and received the remaining $%1 for achieving this checkpoint.", [_reward] call life_fnc_numberText], "PLAIN DOWN"];
						sleep 1;
						(_this select 0) removeAction (_this select 2);
						hint parseText format["<t size='1.5' align='center' shadow='1' color=""#FF0000"">" + "*PARKOUR*" + "</t>" + "<t size='1.2' color=""#ffff00"">" + "<t size='1.2' color=""#FF9933"">" + "<br />CHECKPOINT SAVED!<br /> IF YOU FALL DOWN YOU CAN TELEPORT HERE BY PRESSING 7 KEY</t>" + "<t size='1.4' color=""#66CC33"">" + "<br /> by Mr Smirnoff</t>"];
						park_game = 5;
						sleep 1;
						playSound "bombarm";
						hint "CONGRATULATIONS YOU COMPLETED THE SMIRNOFF PARKOUR EVENT!";
						_spawnradius = 10;
						_spwnposNew = [([3742.99, 13003.4, 0]),random _spawnradius, random 360] call BIS_fnc_relPos;
						player setpos _spwnposNew;
						[[2, player], "TON_fnc_eventSmirnoffJumpSRV", 2] spawn life_fnc_MP;
					},nil,6,true,true,"","_this distance _target < 7.8"]
			],"addAction",true,false
		] call life_fnc_MP;

		_cleanup pushBack _obelisk1;
		_cleanup pushBack _obelisk2;
		_cleanup pushBack _obelisk3;
		_cleanup pushBack _obelisk4;
		_cleanup pushBack _obelisk5;
		_cleanup pushback _obelisk1lgt1;
		_cleanup pushback _obelisk1lgt2;
		_cleanup pushback _obelisk1lgt3;
		_cleanup pushback _obelisk2lgt1;
		_cleanup pushback _obelisk2lgt2;
		_cleanup pushback _obelisk3lgt1;
		_cleanup pushback _obelisk3lgt2;
		_cleanup pushback _obelisk4lgt1;
		_cleanup pushback _obelisk4lgt2;
		_cleanup pushback _obelisk4lgt3;
		_cleanup pushback _obelisk5lgt1;
		_cleanup pushback _obelisk5lgt2;
		_cleanup pushback _obelisk5lgt3;
		// Temporary 300m redzone
		createMarkerLocal ["smirnoffJump1", _location];
		"smirnoffJump1" setMarkerShapeLocal "ELLIPSE";
		"smirnoffJump1" setMarkerSizeLocal [300, 300];
		"smirnoffJump1" setMarkerTypeLocal "mil_dot";
		"smirnoffJump1" setMarkerBrushLocal "SolidBorder";
		"smirnoffJump1" setMarkerColorLocal "ColorOPFOR";
		"smirnoffJump1" setMarkerText "Admin Event";

		createMarkerLocal ["smirnoffJump2", _location];
		"smirnoffJump2" setMarkerShapeLocal "ICON";
		"smirnoffJump2" setMarkerTypeLocal "mil_dot";
		"smirnoffJump2" setMarkerColorLocal "ColorBlack";
		"smirnoffJump2" setMarkerText "Admin Event";

		uiSleep 30;
		// [inProgress, started, eventID, locationID]
		SRV_adminEvent = [true, true, 7, _locationID, 0];
		publicVariable "SRV_adminEvent";


		[_cleanup] spawn {
			params ["_objectsArray"];
			waitUntil {sleep 5; (SRV_adminEvent select 2) != 7;};
			{
				if (!(isNil "_x") && !(isNull _x)) then {
					deleteVehicle _x;
				};
			} forEach _objectsArray;
		};
	};

	// Winner case
	case 2: {

		if !(SRV_adminEvent select 0) exitWith {};

		// Broadcast winners name
		[[0, 1], format ["%1 has won the parkour Event! Thank you for participating! (The event zone will now be decomissioned please hold on to your flightsuit!)", name _winner]] remoteExec ["life_fnc_broadcast", civilian];

		// Reset zone to despawn objects (drop players from objects)
		SRV_adminEvent = [true, false, -1, nil, serverTime];
		publicVariable "SRV_adminEvent";

		uiSleep 30;

		// Delete redzone
		deleteMarker "smirnoffJump1";
		deleteMarker "smirnoffJump2";

		// Cleanup

		// Reset variables
		SRV_adminEvent = [false, false, -1, nil, serverTime];
		publicVariable "SRV_adminEvent";


		SRV_eventParticipants = [];
	};

	default {};
};
format ["-ADMINEVENT- -LOGGED(%1)- Smirnoffs jumping Event Completed", ASY_Server] call A3Log;




// Something something undefined variable in expression _reward


// private _createCheckpoint = {
//     params ["_pos", "_reward", "_text", "_parkGame", "_final", "_crateDir", "_crateType"];

//     // Create purgecrate and lights
//     private _purgecrate = createVehicle [_crateType, [0,0,0], [], 0, "NONE"];
//     _purgecrate setDir _crateDir;
//     _purgecrate setPos _pos;

//     private _lights = [
//         ["Sign_Sphere100cm_F", [0, 0, 3.7], 90],
//         ["VR_3DSelector_01_default_F", [0, 0, 6.7], 90]
//     ];

//     {
//         private _light = (_x select 0) createVehicle [0,0,0];
//         _light attachTo [_purgecrate, _x select 1];
//         _light setDir (_x select 2);
//     } forEach _lights;

//     // AddAction logic
//     [
//         [
//             _purgecrate,
//             [
//                 format ["<t size='1.9' color='#FF1123'>%1</t>", _text],
//                 {
//                     (_this select 0) removeAction (_this select 2);
//                     playSound "bombarm";
//                     hint parseText format ["<t size='1.5' align='center' shadow='1' color='#FF0000'>*PARKOUR*</t><br/><t size='1.2' color='#ffff00'>CHECKPOINT SAVED!<br/>Press 7 to teleport here if you fall!</t><br/><t size='1.4' color='#66CC33'>by Mr Smirnoff</t>"];
//                     life_atmcash = life_atmcash + _reward;
//                     life_uatmcashCacheC = ((life_atmcash / 2) + 8);
//                     titleText [format ["You have reached a checkpoint and received $%1.", [_reward] call life_fnc_numberText], "PLAIN DOWN"];
//                     park_game = _parkGame;

//                     if (_final) then {
//                         hint "CONGRATULATIONS YOU COMPLETED THE SMIRNOFF PARKOUR EVENT!";
//                         _spawnradius = 10;
//                         _spwnposNew = [([3742.99, 13003.4, 0]), random _spawnradius, random 360] call BIS_fnc_relPos;
//                         player setpos _spwnposNew;
//                         [[2, player], "TON_fnc_eventSmirnoffJumpSRV", 2] spawn life_fnc_MP;
//                     };
//                 },
//                 nil,
//                 6,
//                 true,
//                 true,
//                 "",
//                 "_this distance _target < 8.9"
//             ]
//         ],
//         "addAction",
//         true,
//         false
//     ] call life_fnc_MP;
// };
