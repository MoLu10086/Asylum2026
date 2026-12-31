// File: TON_fnc_handleSRT_SRV.sqf
// Author: Fitz
// Description: Handles SRT fortress logic.

params [
  ["_caseType", "", [""]],
  "_srtdata"
];

switch (_caseType) do {

	case ("initSRT"): {
		SRV_SRTActive = [true,[]];
		publicVariable "SRV_SRTActive";

		if (SRV_dominationEvent select 0) then {
			["The APD has activated the elite SRT Unit to participate in domination", "srt"] remoteExec ["life_fnc_handleMessage", allPlayers];
		} else {
			["The APD has activated the elite SRT Unit to launch raids against local cartel leaders! If they are successful that cartel will be unable to be recaptured for 20 minutes. ", "srt"] remoteExec ["life_fnc_handleMessage", allPlayers];
		};
	};

	case ("unInitSRT"): {
		SRV_SRTActive = [false,[]];
		publicVariable "SRV_SRTActive";
		["The APD has de-activated the elite SRT Unit to launch raids against local cartel leaders!", "srt"] remoteExec ["life_fnc_handleMessage", allPlayers];

		{_x setVariable ["ga_srtActive",false,true]} forEach (allPlayers select {_x getVariable ["ga_srtActive",false]});
	};

	case ("addSRT"): {
		_srtData params ["_player"];

		if ([_player, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

		private _members = SRV_SRTActive select 1;
		_members pushBack (getPlayerUID _player);

		private _members = allplayers select {_x getVariable ["ga_SRTActive",false];};

		SRV_SRTActive set [1, _members];
		publicVariable "SRV_SRTActive";

	};


	case ("srtDisable") : {
		_srtData params ["_player"];

		if ([_player, remoteExecutedOwner] call TON_fnc_checkOwner) exitWith {};

		private _members = SRV_SRTActive select 1;
		_members deleteAt (_members findIf {_x isEqualTo (getPlayerUID _player)});;

		SRV_SRTActive set [1, _members];
		publicVariable "SRV_SRTActive";

		_player setVariable ["ga_srtActive", false, true];

		private _members = allplayers select {_x getVariable ["ga_SRTActive",false];};

		SRV_SRTActive set [1, _members];
		publicVariable "SRV_SRTActive";
	};

	case ("uncapSRT"):{
		_srtData params [
			["_flagObj", objNull, [objNull]]
		];
		private _name = switch (_flagObj) do {
			case arms_flag : {"Arms Cartel"};
			case wongs_flag : {"Wongs Cartel"};
			case oil_flag : {"Oil Cartel"};
			case drug_flag : {"Drug Cartel"};
		};

		[format ["The APD has begun capturing the %1.  If the APD's software is still running on the flag in 20 minutes, if they are successful they will seize the profits to the SRT Base.", _name], "srt"] remoteExec ["life_fnc_handleMessage", allplayers];

		private _flagPos = getPos _flagObj;
		_flagPos set [1, (_flagPos select 1) + 300];

		createMarkerlocal ["srt_1_marker", _flagPos];
		"srt_1_marker" setMarkerColorLocal "colorRed";
		"srt_1_marker" setMarkerTypeLocal "mil_dot";
		"srt_1_marker" setMarkerText "SRT Cartel Raid";

		createMarkerlocal ["srt_marker_2", getPos _flagObj];
		"srt_marker_2" setMarkerShapeLocal "ELLIPSE";
		"srt_marker_2" setMarkerSizeLocal [300, 300];
		"srt_marker_2" setMarkerTypeLocal "mil_dot";
		"srt_marker_2" setMarkerBrushLocal "Border";
		"srt_marker_2" setMarkerColor "colorRed";

		private _startTime = serverTime;
		_flagObj setVariable ["ga_SRTCaptured", true, true];
		_flagObj setVariable ["ga_raidOngoing",true, true];

		"srt_1_marker" setMarkerText "SRT Cartel Raid - APD Neutralizing";


		waitUntil {uiSleep 5; (!(_startTime > serverTime - 1200))};

		if (!(_startTime > serverTime - 1200) && !(_flagObj getVariable ["ga_SRTCaptured", false])) exitWith {
			[format ["The APD has failed to neutralize %1, the defending rebel gang has captured the cartel", _name], "domination"] remoteExec ["life_fnc_handleMessage", allPlayers];

		 	private _gangData = _flagObj getVariable ["ga_rebelInfo",[]];
		_flagObj setVariable ["ga_capData", _gangData, true];

			// Consolation prestige for cops even though the raid failed
			{
				[_x, 125, true] remoteExec ["life_fnc_addPrestige", _x];
			} forEach (allPlayers select {side _x isEqualTo west});
		};

		[format ["The APD has successfully neutralized the %1, all proceeds from %1 will be stored in the SRT Base", _name], "srt"] remoteExec ["life_fnc_handleMessage", allPlayers ];

		// Reward online officers with prestige for the successful raid
		{
			[_x, 250, true] remoteExec ["life_fnc_addPrestige", _x];
		} forEach (allPlayers select {side _x isEqualTo west});

		_flagObj setVariable ["ga_srtDisabled", true, true];
		_flagObj setVariable ["ga_raidOngoing",false, true];
		_flagObj setvariable ["ga_SRTCaptured",false, true];

		// Lift the SRT neutralization after 20 minutes so the cartel can be recaptured again
		[_flagObj, _name] spawn {
			params ["_flagObj", "_name"];
			uiSleep 1200;
			if (isNull _flagObj) exitWith {};
			_flagObj setVariable ["ga_srtDisabled", false, true];
			[format ["The SRT neutralization on the %1 has worn off, it can be captured again.", _name], "srt"] remoteExec ["life_fnc_handleMessage", allPlayers];
		};

    	_captureData = _flagObj getVariable ["ga_capData", [0, "Neutral", 0.5]];

		_captureData set [0, 64999];
		_captureData set [1, "Neutralized- APD"];
		_captureData set [2, serverCycleLength];
		_flagObj setVariable ["ga_capData", _captureData, true];
		_flagObj setVariable ["ga_capture_cooldown", 30, true];

		private _zoneName = switch (_flagObj) do {
			case arms_flag : {"Arms Cartel"};
			case wongs_flag : {"Wongs Cartel"};
			case oil_flag : {"Oil Cartel"};
			case drug_flag : {"Drug Cartel"};
		};

		private _cartelMarker = switch (_flagObj) do {
			case arms_flag : {"arms_cartel"};
			case wongs_flag : {"wongs_cartel"};
			case oil_flag : {"oil_cartel"};
			case drug_flag : {"drug_cartel"};
		};

		_cartelMarker setMarkerText format ["%1 - %2", _zoneName, "Neutralized- APD"];
		deleteMarker "srt_1_marker";
		deleteMarker "srt_marker_2";
	};

//Fed mission

// [robbery active, fence active, cops required, event stage (0,1,2,3)]


	case ("enableSecurity"): {
		private _robbers = allPlayers select {alive _x && _x distance (getMarkerPos "srt_zone") <= 200 && side _x isEqualTo civilian};

		SRV_srt_fort = [false, true, 5, 0];
		publicVariable "SRV_srt_fort";
		srt_tower setDamage 0;
		srt_sam setDamage 0;
		"srt_marker_1" setMarkerShapeLocal "ICON";
		"srt_marker_1" setMarkerTypeLocal "Contact_dot1";
		"srt_marker_1" setMarkerSizeLocal [1.3, 1.3];
		"srt_marker_1" setMarkerColorLocal "ColorBlue";
		"srt_marker_1" setMarkerText "Defense Systems [Online]";
		["The defense systems at the SRT Fortress have been enabled", "basic"] remoteExec ["life_fnc_handleMessage", -2];

		// Reward cops
		private _cops = allPlayers select {side _x isEqualTo west && (_x distance (getMarkerPos "Respawn_west") > 800) && ((_x distance getMarkerPos "corrections") < 2000)};
		private _robberCount = count _robbers;
		private _copCount = count _cops;
		private _copPayout = 5000 * _robberCount;

		if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0)) then {
			[2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
			[[0, 1], format ["You received $%1 for stopping the SRT fort breach.", [_copPayout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
		};

		{
			[_x, 150, true] remoteExec ["life_fnc_addPrestige", _x];
		} forEach (allPlayers select {side _x isEqualTo west});

	};

	case ("disableSRTsecurity"): {
		private _robbers = allPlayers select {alive _x && _x distance (getMarkerPos "srt_zone") <= 400 && side _x isEqualTo civilian};

		SRV_srt_fort = [true, true, 5, 1];
		publicVariable "SRV_srt_fort";

		// Send out robbery start
		[[1, format ["Rebels are attacking the SRT forward operating base."]],"life_fnc_broadcast", allPlayers ,false,false] spawn life_fnc_MP;
		["Disabling AA system", "mentalrob_first", {(SRV_srt_fort select 3) isEqualTo 1}] remoteExec ["life_fnc_handleMessage", _robbers];
		["SRT base under-attack", "mentalrob_first", {(SRV_srt_fort select 3) isEqualTo 1}] remoteExec ["life_fnc_handleMessage", west];

		// Apply National robbery charge to civilians
		// MISSING CHARGE
		 {["srt_raid", _x] spawn TON_fnc_wantedAdd} forEach _robbers;

		"srt_marker_1" setMarkerColorLocal "ColorRed";
		"srt_marker_1" setMarkerText "Defense Systems [Under Attack]";

		[objNull, 17] spawn TON_fnc_requestSwat;

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "srt_zone") <= 350 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Loop Security timer
		private _gateOpen = false;
		for "_i" from 0 to 60 step 1 do {
			// 5 minute timer
			uiSleep 5;
			if !((SRV_srt_fort select 3) isEqualTo 1) exitWith {["The APD has re-enabled Security", "basic"] spawn life_fnc_handleMessage;};
			playSound3D [MISSION_ROOT + "sounds\raidSiren.ogg", srt_sam, false, (getPosATL srt_sam ), 5, 1, 500];
			if (_i isEqualTo 60) exitWith {_gateOpen = true};
		};

			//Open Gate
		if (_gateOpen) then {
			SRV_srt_fort = [true, false, 5, 2];
			publicVariable "SRV_srt_fort";
			uiSleep 1;
			srt_gate_2  setVariable ["bis_disabled_Door_1", 1, true];
			srt_gate_2  animate ["door_1_rot", 0];
			uiSleep 1;
			srt_gate_3 setVariable ["bis_disabled_Door_1", 1, true];
			srt_gate_3 animate ["door_1_rot", 0];
			srt_sam setDamage 1;
			[[1, format ["The SRT base security has been disabled"]], "life_fnc_broadcast", allPlayers, false, false] spawn life_fnc_MP;
			"srt_marker_1" setMarkerText "Defense Systems [Compound Breached]";

			private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "srt_marker_1") <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
			private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
			format ["-FEDEVENT- -LOGGED(%1)- SRT compound breached. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

			// Consolation prestige for cops even though the rebels breached this stage
			{
				[_x, 75, true] remoteExec ["life_fnc_addPrestige", _x];
			} forEach (allPlayers select {side _x isEqualTo west});
		};
	};

	case ("breachCompound"): {
		private _robbers = allPlayers select {alive _x && _x distance (getMarkerPos "srt_zone") <= 400 && side _x isEqualTo civilian};

		// Send out robbery start
		[[1, format ["Rebels are attacking the inner compound"]],"life_fnc_broadcast", [civilian,west] ,false,false] spawn life_fnc_MP;
		["Disabling internal security", "mentalrob_first", {(SRV_srt_fort select 3) isEqualTo 2}] remoteExec ["life_fnc_handleMessage", _robbers];
		["Inner base under-attack", "mentalrob_first", {(SRV_srt_fort select 3) isEqualTo 2}] remoteExec ["life_fnc_handleMessage", west];

		"srt_marker_1" setMarkerColorLocal "ColorRed";
		"srt_marker_1" setMarkerText "Defense Systems [Sanctum Under Attack]";

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "srt_zone") <= 350 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Loop Security timer
		private _gateOpen = false;
		for "_i" from 0 to 60 step 1 do {
			// 5 minute timer
			uiSleep .05;
			if !((SRV_srt_fort select 3) isEqualTo 2) exitWith {["The APD has re-enabled Security", "basic"] spawn life_fnc_handleMessage;};
			playSound3D [MISSION_ROOT + "sounds\raidSiren.ogg", srt_middle_laptop , false, (getPosATL srt_middle_laptop ), 5, 1, 500];
			if (_i isEqualTo 60) exitWith {_gateOpen = true};
		};

		//Open Gate
		if (_gateOpen) then {
			srt_gate_2  setVariable ["bis_disabled_Door_1", 0, true];
			srt_gate_2  animate ["door_1_rot", 1];

			SRV_srt_fort = [true, false, 5, 3];
			publicVariable "SRV_srt_fort";

			[[1, format ["The SRT base sanctum has been breached"]],"life_fnc_broadcast",allPlayers,false,false] spawn life_fnc_MP;
			"srt_marker_1" setMarkerText "Defense Systems [Compound Breached]";

			private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "srt_marker_1") <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
			private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
			format ["-FEDEVENT- -LOGGED(%1)- SRT middle breached. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

			// Consolation prestige for cops even though the rebels breached this stage
			{
				[_x, 75, true] remoteExec ["life_fnc_addPrestige", _x];
			} forEach (allPlayers select {side _x isEqualTo west});
		};
	};

	case ("disableRadio"): {

		private _robbers = allPlayers select {alive _x && _x distance (getMarkerPos "srt_zone") <= 400 && side _x isEqualTo civilian};

		// Send out robbery start
		[[1, format ["Rebels are attacking SRT communications"]],"life_fnc_broadcast", [civilian,west] ,false,false] spawn life_fnc_MP;
		["Disabling Radio", "mentalrob_first", {(SRV_srt_fort select 3) isEqualTo 3}] remoteExec ["life_fnc_handleMessage", _robbers];
		["Inner base under-attack", "mentalrob_first", {(SRV_srt_fort select 3) isEqualTo 3}] remoteExec ["life_fnc_handleMessage", west];

		"srt_marker_1" setMarkerColorLocal "ColorRed";
		"srt_marker_1" setMarkerText "Defense Systems [Sanctum Under Attack]";

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "srt_zone") <= 350 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Loop Security timer
		private _gateOpen = false;
		for "_i" from 0 to 60 step 1 do {
			// 5 minute timer
			uiSleep 5;
			if !((SRV_srt_fort select 3) isEqualTo 3) exitWith {["The APD has re-enabled Security", "basic"] spawn life_fnc_handleMessage;};
			playSound3D [MISSION_ROOT + "sounds\raidSiren.ogg", srt_radio_laptop , false, (getPosATL srt_radio_laptop ), 5, 1, 500];
			if (_i isEqualTo 60) exitWith {_gateOpen = true};
		};

		//Open Gate
		if (_gateOpen) then {

			[[1, format ["The rebels have destroyed the SRT Radio tower!"]],"life_fnc_broadcast",allPlayers,false,false] spawn life_fnc_MP;

			srt_tower setDamage .95;
			srt_gate_3 setVariable ["bis_disabled_Door_1", 0, true];
			srt_gate_3 animate ["door_1_rot", 1];

			SRV_srt_fort = [true, false, 5, 4];
			publicVariable "SRV_srt_fort";

			[[1, format ["SRT communications have been severed"]],"life_fnc_broadcast",allPlayers,false,false] spawn life_fnc_MP;
			"srt_marker_1" setMarkerText "Defense Systems [Radio destroyed]";

			private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "srt_marker_1") <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
			private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
			format ["-FEDEVENT- -LOGGED(%1)- SRT Radio breached. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

			// Consolation prestige for cops even though the rebels breached this stage
			{
				[_x, 75, true] remoteExec ["life_fnc_addPrestige", _x];
			} forEach (allPlayers select {side _x isEqualTo west});


			// Spawn getaway vehicle
			private _vehicleClassname = "B_Truck_01_mover_F";
			private _vehicle = createVehicle [_vehicleClassname, [0, 0, 1000], [], 7, "CAN_COLLIDE"];
			waitUntil {uiSleep 0.1; !isNil "_vehicle" && {!isNull _vehicle}};
			_vehicle setDir 312.739;
			_vehicle setPosATL (getPosATL cop_air_hs_6);
			clearWeaponCargoGlobal _vehicle;
			clearMagazineCargoGlobal _vehicle;
			clearBackpackCargoGlobal _vehicle;
			clearItemCargoGlobal _vehicle;
			_vehicle enableRopeAttach false;
			_vehicle addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
			_vehicle setVariable ["ga_vehOwners", [["76561198990000001", "Asylum"]], true];
			_vehicle setVariable ["ga_canChop", false, true];
			_vehicle setVariable ["ga_mods", [1, 3, 2, 7, 0, 0, 0, 0, 0], true];
			_vehicle setVariable ["ga_side", "civ", true];
			_vehicle setVariable ["ga_defaultMass", getMass _vehicle, true];

			private _robbers = (_robbers select {!isNull _x});
			private _robberKeychain = _robbers apply {[getPlayerUID _x, name _x]};
			_vehicle setVariable ["ga_vehOwners", _robberKeychain, true];
			[_vehicle, selectRandom _robbers] remoteExec ["life_fnc_addVehicle2Chain", _robbers];

			_queryBank = format ["SELECT bank FROM gangs WHERE id='%1'", 64999];
			_queryBankResult = [_queryBank, 2] call RDB_fnc_asyncCall;

			_vehicle setVariable ["ga_vinv", [[["bank_money", (_queryBankResult select 0)]], 0], true];

			[format ["UPDATE gangs SET bank='%1' WHERE id='%2'", 0, 64999], 1] call RDB_fnc_asyncCall;
			SRV_srt_bank = 0;
			publicVariable "SRV_srt_bank";

		};
	};

	case ("startConvoy"): {

		SRV_srt_fort = [true, false, 5, 5];
		publicVariable "SRV_srt_fort";


		// Send out robbery start
		[[1, format ["The APD is launching a convoy to secure seized cartel money: The vehicle tracker is marked on your map"]],"life_fnc_broadcast",allPlayers ,false,false] spawn life_fnc_MP;


		// Spawn getaway vehicle
		private _vehicleClassname = "B_Truck_01_mover_F";
		private _vehicle = createVehicle [_vehicleClassname, [0, 0, 1000], [], 7, "CAN_COLLIDE"];
        waitUntil {uiSleep 0.1; !isNil "_vehicle" && {!isNull _vehicle}};
		_vehicle setDir 312.739;
		_vehicle setPosATL (getPosATL cop_air_hs_6);
		clearWeaponCargoGlobal _vehicle;
		clearMagazineCargoGlobal _vehicle;
		clearBackpackCargoGlobal _vehicle;
		clearItemCargoGlobal _vehicle;
		_vehicle enableRopeAttach false;
		_vehicle addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
		_vehicle setVariable ["ga_vehOwners", [["76561198990000001", "Asylum"]], true];
		_vehicle setVariable ["ga_canChop", false, true];
		_vehicle setVariable ["ga_mods", [1, 3, 2, 7, 0, 0, 0, 0, 0], true];
		_vehicle setVariable ["ga_side", "civ", true];
		_vehicle setVariable ["ga_defaultMass", getMass _vehicle, true];
		_vehicle setVariable ["ga_SRTconvoy",true,true];

		//Money stuff
		_queryBank = format ["SELECT bank FROM gangs WHERE id='%1'", 64999];
		_queryBankResult = [_queryBank, 2] call RDB_fnc_asyncCall;

		_vehicle setVariable ["ga_vinv", [[["bank_money", (_queryBankResult select 0)]], 0], true];

		[format ["UPDATE gangs SET bank='%1' WHERE id='%2'", 0, 64999], 1] call RDB_fnc_asyncCall;
		SRV_srt_bank = 0;
		publicVariable "SRV_srt_bank";

		private _position = getPosATL _vehicle;
		private _targetMarker = createMarkerlocal ["srt_convoy", _position];
		_targetMarker setMarkerShapelocal "ICON";
		_targetMarker setMarkerTypelocal "Contact_dot1";
		_targetMarker setMarkerSizelocal [1.1, 1.1];
		_targetMarker setMarkerColorlocal "ColorBlack";
		_targetMarker setMarkerText "APD Cash Shipment";

		private _circleMarker = createMarkerlocal ["srt_name", _position];
		_circleMarker setMarkerShapelocal "ELLIPSE";
		_circleMarker setMarkerTypelocal "hd_objective";
		_circleMarker setMarkerSizelocal [150, 150];
		_circleMarker setMarkerColorlocal "ColorRed";
		_circleMarker setMarkerAlpha 0.8;

		while {(alive _vehicle) && !(isNull _vehicle)} do {
			private _updatedPosition = getPosATL _vehicle;
			_targetMarker setMarkerPos _updatedPosition;
			_circleMarker setMarkerPos _updatedPosition;
			uiSleep 15;
		};

		waitUntil {uiSleep 15; !(alive _vehicle); _vehicle getVariable ["ga_SRTconvoy", false]; (isNull _vehicle);};

		[[1, format ["The APD convoy has completed"]],"life_fnc_broadcast",allPlayers ,false,false] spawn life_fnc_MP;

		deleteMarker "srt_convoy";
		deleteMarker "srt_name";


		SRV_srt_fort = [false, true, 5, 0];
		publicVariable "SRV_srt_fort";


		format ["-FEDEVENT- -LOGGED(%1)- SRT Convoy started  Money = %2", ASY_Server, (_queryBankResult select 0) ] call A3Log;

	};


	case ("deliver"): {

		_srtData params [
			["_vehicle", objNull, [objNull]]
		];

		[[1, format ["The APD has completed the convoy successfully, the money has been split amongst participating officers."]],"life_fnc_broadcast",allPlayers ,false,false] spawn life_fnc_MP;

		private _cops = allPlayers select {alive _x && _x distance (getMarkerPos "police_hq_2") <= 400 && side _x isEqualTo west};
		private _copCount = count _cops;
		private _vinvData = _vehicle getVariable ["ga_vinv", [[], 0]];
		// Extract the inner data array
		private _itemsArray = _vinvData select 0;

		// Find the entry for "bank_money"
		private _bankMoneyEntry = [];
		{
			if ((_x select 0) isEqualTo "bank_money") then {
				_bankMoneyEntry = _x;
			};
		} forEach _itemsArray;

		// Extract the value of "bank_money"
		private _bankMoney = _bankMoneyEntry select 1;

		if (_copCount isNotEqualTo 0) then {
			if (_bankMoney > 0) then {
				[2, (_bankMoney / _copCount) , "apdConvoyCopSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
				[[0, 1], format ["You received $%1 for securing the convoy!.", [(_bankMoney / _copCount)] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
			} else {
				[[0, 1], "Your faction has delivered the convoy truck but it appears it was already empty meaning no money is to be split amongst the officers"] remoteExec ["life_fnc_broadcast", _cops];
			};
		};
		deleteVehicle _vehicle;
	};
};


