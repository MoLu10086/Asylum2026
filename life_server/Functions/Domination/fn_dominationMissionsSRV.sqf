// File: fn_dominationMissionsSRV.sqf
// Author: Mr. Slick
// Description: Random mission/events spawned during main domination event

params [
	["_eventType", "", [""]],
	["_eventPos", [], [[]]],
	["_dominationLocationID", -1, [-1]],
	"_extra"
];

if !(call life_fnc_isDominationActive) exitWith {};

switch (_eventType) do {

	case ("captureFlag"):{

		private _randomizedFlagArray = domination_flags call BIS_fnc_arrayShuffle;
		private _startFlag = _randomizedFlagArray param [_randomizedFlagArray findIf {!(_x getVariable ["ga_domination_doubleRewards", false]) && !isNull _x}, objNull];
		private _endFlag = _randomizedFlagArray param [_randomizedFlagArray findIf {!(_x getVariable ["ga_domination_doubleRewards", false]) && !isNull _x && _x isNotEqualTo _startFlag}, objNull];
		private _startFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _startFlag, "Capture Point"];
		private _endFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _endFlag, "Capture Point"];
		private _timeToFinish = 1500; // 1500 - 25 minutes

		private _captureFlag = "Flag_US_F" createVehicle [0, 0, 0];
		_captureFlag allowDamage false;
		_captureFlag setVariable ["ga_domination_captureFlag", [true, objNull, _startFlagName, _endFlagName], true]; // Is capture active, owner, start flag name, end flag name
		_captureFlag setPosATL ASLToATL (AGLToASL (_startFlag modelToWorld [0.0161133, -0.745117, -7.9768]));
		_captureFlag setVectorDirAndUp [[-0.052336,0.99863,0],[0,0,1]];

		[_captureFlag, 999999] call TON_fnc_setCleanTime;

		[format ["Capture The Flag has begun! Grab the flag and move from %1 to %2 in under 20 minutes to earn 350 points!", _startFlagName, _endFlagName], "domination"] remoteExec ["life_fnc_handleMessage", -2];

		createMarker ["domination_ctf_marker", getPosATL _captureFlag];
		"domination_ctf_marker" setMarkerColorLocal "colorRed";
		"domination_ctf_marker" setMarkerTypeLocal "mil_dot";
		"domination_ctf_marker" setMarkerText "CTF";

		SRV_dominationCTF = _captureFlag;
		publicVariable "SRV_dominationCTF";

		private _ctfTime = 1200; // 20 minutes active
		private _startTime = serverTime;

		[_captureFlag] spawn {
			params ["_captureFlag"];
			while {!isNull _captureFlag} do {
				"domination_ctf_marker" setMarkerPos (getPos _captureFlag);
				 if !(call life_fnc_isDominationActive) exitWith {};
				uiSleep 7.5;
			};
		};

		waitUntil {uiSleep 5; (_ctfTime < serverTime - _startTime) || !((_captureFlag getVariable ["ga_domination_captureFlag", [false, objNull, "", ""]]) param [0, false])};

		deleteVehicle _captureFlag;

		if !(["domination_ctf_marker"] call life_fnc_isMarkerNull) then {deleteMarker "domination_ctf_marker"};
	};

	case ("juggernautEvent"):{

		private _eventPos = switch (true) do {
			case (SRV_dominationID isEqualTo 1): {selectRandom [[10147,9462.55,0], [11773.8,9105.69,0], [12372.1,7615.26,0], [9564.43,7835.68,0], [10467.1,8066.59,0]]};
			case (SRV_dominationID isEqualTo 2): {selectRandom [[11109.2,12043.7,0], [11052.2,12724.8,0], [11961.4,12661,0], [12243.2,13264.9,0], [11263.6,13821.8,0], [12769.9,13429.3,0]]};
			case (SRV_dominationID isEqualTo 13): {selectRandom [[5843.02,10218.1,0], [5807.51,10537.1,0], [6711.58,10421.8,0], [5921.66,10899.7,0], [7099.16,10938.3,0]]};
			case (SRV_dominationID isEqualTo 16): {selectRandom [[8458.2,8595.34,0], [9359.66,9118.61,0], [8696.52,9672.95,0], [9525.45,10517.4,0], [9945.09,10242.8,0]]};
			case (SRV_dominationID isEqualTo 17): {selectRandom [[7060.7,7864.37,0], [8584.89,7509.82,0], [7354.13,7061.53,0], [9241.03,6560.26,0], [8625.65,5720.73,0]]};
			case (SRV_dominationID isEqualTo 26): {selectRandom [[3505.36,11574.6,0], [5687.19,11534,0], [3787.47,10151.3,0], [5560.78,10087.1,0]]};
			case (SRV_dominationID isEqualTo 27): {selectRandom [[6552.46,8738.05,0], [4467.96,8263.85,0], [4112.31,7424.12,0], [6181.99,6920.29,0], [4245.68,6535,0]]};
			case (SRV_dominationID isEqualTo 28): {selectRandom [[11748.9,7814.35,0], [12499.7,6979.56,0], [12583.7,8333.01,0], [12504.7,9350.56,0], [11971.2,10289.1,0]]};
			case (SRV_dominationID isEqualTo 45): {selectRandom [[3392.22,3260.31,0], [3051.04,3825.46,0], [2975.68,4357.12,0], [3722.93,4166.64,0], [4122.72,3429.86,0]]};
			case (SRV_dominationID isEqualTo 46): {selectRandom [[2380.43,4777.36,0], [2002.82,3569.03,0], [3350.86,2779.84,0], [3415.05,3474.63,0], [3282.89,4127.88,0]]};
			default {[0, 0, 0]};
		};

		private _vehicleContainer = [_eventPos, 180, "B_G_Offroad_01_F", sideEnemy] call BIS_fnc_spawnVehicle;
		_vehicleContainer params ["_vehicle", "_vehicleCrew", "_vehicleGroup"];

		_vehicle allowDamage false;

		private _juggernautMan = selectRandom _vehicleCrew;
		{ deleteVehicle _x } forEach (_vehicleCrew - [_juggernautMan]);
		{ moveOut _x } forEach [_juggernautMan];
		deleteVehicle _vehicle;

		[format ["The Juggernaut has been spotted in the warzone! The first gang to harvest his remains will earn 200 points!"], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

		_juggernautMan allowDamage true;
		_juggernautMan setCaptive false;
		_juggernautMan allowFleeing 0;
		_juggernautMan setAnimSpeedCoef 0.75;
		_juggernautMan setSkill 0.65;
		_juggernautMan setUnitLoadout [["arifle_RPK12_F","","","",["75rnd_762x39_AK12_Mag_F",150],[],""],["launch_MRAWS_green_F","","","",[],[],""],[],["U_B_CBRN_Suit_01_MTP_F",[]],["V_PlateCarrierGL_mtp",[["75rnd_762x39_AK12_Mag_F_Tracer",2,150]]],["B_CombinationUnitRespirator_01_F",[]],"H_HelmetO_ViperSP_ghex_F","",[],["ItemMap","","","ItemCompass","ItemWatch",""]];
		_juggernautMan setVariable ["ga_dominationJug", true, true];
		_juggernautMan addEventHandler ["handleDamage", {_this call life_fnc_handleDamage;}];

		createMarker ["domination_jugMarker", (getPosATL _juggernautMan)];
		"domination_jugMarker" setMarkerColorLocal "colorRed";
		"domination_jugMarker" setMarkerTypeLocal "mil_dot";
		"domination_jugMarker" setMarkerText "Juggernaut";

		private _jugGroup = createGroup sideEnemy;
		[_jugGroup] joinSilent _jugGroup;

		["jugEffects", [_juggernautMan]] remoteExec ["life_fnc_dominationMission", -2];

		[_juggernautMan, _jugGroup] spawn {
			params ["_juggernautMan", "_jugGroup"];
			while {alive _juggernautMan} do {
				"domination_jugMarker" setMarkerPos (getPos _juggernautMan);
				 if !(call life_fnc_isDominationActive) exitWith {_juggernautMan setDamage 1};
				uiSleep 7.5;
			};
			deleteGroup _jugGroup;
		};

		[_juggernautMan] spawn {
			params ["_juggernautMan"];
			waitUntil {uiSleep 5; !alive _juggernautMan};

			private _jugPos = getPosATL _juggernautMan;

			removeAllWeapons _juggernautMan;
			{deleteVehicle _x} forEach nearestObjects [_juggernautMan, ["GroundWeaponHolder"], 5];
			{deleteVehicle _x} forEach nearestObjects [_juggernautMan, ["WeaponHolderSimulated"], 5];

			[format ["The Juggernaut has been terminated!"], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

			waitUntil {uiSleep 5; isNull _juggernautMan};

			deleteMarker "domination_jugMarker";

			private _treasureChest = "VirtualReammoBox_small_F" createVehicle _jugPos;
			clearWeaponCargoGlobal _treasureChest;
			clearMagazineCargoGlobal _treasureChest;
			clearBackpackCargoGlobal _treasureChest;
			clearItemCargoGlobal _treasureChest;

			private _airdropPhysicalLoot = [
				["arifle_Katiba_F","30Rnd_65x39_caseless_green", round random [5, 7, 10]], 17,
				["arifle_ARX_hex_F","30Rnd_65x39_caseless_green", round random [5, 7, 10]], 12,
				["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
				["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
				["srifle_DMR_03_tan_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
				["srifle_DMR_03_woodland_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
				["arifle_SPAR_03_snd_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
				["arifle_AK12_F","30Rnd_762x39_Mag_F", round random [5, 7, 10]], 12,
				["srifle_EBR_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
				["SMG_03C_TR_khaki","50Rnd_570x28_SMG_03", round random [5, 7, 10]], 13,
				["arifle_MXM_F","30Rnd_65x39_caseless_mag", round random [5, 7, 10]], 12
			];

			private _airdropVirtualLoot = [
				["vammo", round random [1, 2, 4]],
				["bloodbag", round random [4, 6, 12]],
				["lockpick", round random [8, 12, 15]],
				["money", round random [2500, 500, 7500]],
				["boltCutter", 3],
				["redgull", round random [4, 6, 8]],
				["adrenalineShot", round random [2, 4, 6]],
				["cocainep", round random [8, 20, 30]],
				["meth", round random [4, 6, 12]],
				["pcp", round random [7, 12, 15]]
			];

			private _physicalLootChosen = [];
			for "_i" from 1 to (floor (random [7, 10, 15])) do {
				private _item = selectRandomWeighted _airdropPhysicalLoot;
				_physicalLootChosen append [[_item select 0, 1]];
				if !(isNil {_item select 1}) then {
					_physicalLootChosen append [[_item select 1, _item select 2]];
					_physicalLootChosen append [["optic_Arco_blk_F", 1]];
				};
			};

			{ _physicalLootChosen pushBack [_x, 1] } forEach ["arifle_RPK12_F", "arifle_RPK12_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F"];
			{ _physicalLootChosen pushBack [_x, 5] } forEach ["optic_Arco_blk_F", "30Rnd_762x39_Mag_F", "20Rnd_762x51_Mag"];

			{
				_treasureChest addItemCargoGlobal _x;
			} forEach _physicalLootChosen;

			private _totalWeight = 0;
			private _itemWeight = 0;
			private _vLoot = [_airdropVirtualLoot, 0];

			if !(_vLoot isEqualTo ([[], 0])) then {
				{
					_x params ["_item", "_amount"];
					_itemWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
					_totalWeight = _totalWeight + (_itemWeight * _amount);
				} forEach (_vLoot select 0);

				if !(_totalWeight isEqualTo (_vLoot select 1)) then {
					_vLoot set [1, _totalWeight];
				};
			};

			_treasureChest setVariable ["ga_vinv", _vLoot, true];
		};

		while {alive _juggernautMan} do {

			_juggernautMan doMove (getPosATL (selectRandom (domination_flags call BIS_fnc_arrayShuffle)));

			uiSleep (random [200, 300, 500]);
		};
	};

	case ("hardpointEvent"):{

		_extra params [
			["_randomCapturePoint", objNull, [objNull]]
		];

		private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _randomCapturePoint, "Capture Point"];
		_randomCapturePoint setVariable ["ga_domination_eventActive", true, true];

		private _flagPos = getPos _randomCapturePoint;
		_flagPos set [1, (_flagPos select 1) + 100];

		createMarker ["domination_hardpointMarker", _flagPos];
		"domination_hardpointMarker" setMarkerColorLocal "colorRed";
		"domination_hardpointMarker" setMarkerTypeLocal "mil_dot";
		"domination_hardpointMarker" setMarkerAlphaLocal 1;
		"domination_hardpointMarker" setMarkerText "Hardpoint";

		createMarker ["domination_hardpoint", getPosATL _randomCapturePoint];
		"domination_hardpoint" setMarkerSizeLocal [100, 100];
		"domination_hardpoint" setMarkerBrushLocal "Border";
		"domination_hardpoint" setMarkerColorLocal "colorRed";
		"domination_hardpoint" setMarkerShape "ELLIPSE";
		"domination_hardpoint" setMarkerAlpha 1;

		// Is hardpoint active, current owning gang id, current owning gang name, current owning gang count in hardpoint
		_randomCapturePoint setVariable ["ga_domination_hardpoint", [true, -1, "Unknown", 0], true];

		["hardpoint", [_randomCapturePoint]] remoteExec ["life_fnc_dominationMission", -2];

		private _startTime = serverTime;
		private _hardPointTime = 600; // 600 - 10 minutes active
		private _gangsData = [];

		while {(_startTime > serverTime - _hardPointTime)} do {

			(_randomCapturePoint getVariable ["ga_domination_hardpoint", [false, -1, "Unknown", 0]]) params [
		        ["_isHardpointActive", false, [false]],
		        ["_currentGangID", -1, [0]],
		        ["_currentGangName", "Unknown", [""]],
		        ["_currentGangCount", 0, [0]]
		    ];

			if (_currentGangID isNotEqualTo -1) then {
				private _markerText = format ["Hardpoint - Controlled by: %1", _currentGangName];
				if ((markerText "domination_hardpointMarker") isNotEqualTo _markerText) then {
					"domination_hardpointMarker" setMarkerText _markerText;
				};

				["addPoints", [_currentGangID, _currentGangName, 5]] spawn TON_fnc_dominationSRV;
			};

			uiSleep 5;
		};

		_randomCapturePoint setVariable ["ga_domination_hardpoint", [false, -1, "Unknown", 0], true];

		[format ["%1 is no longer a hardpoint!", _defaultFlagName], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

		{ deleteMarker _x } forEach ["domination_hardpointMarker", "domination_hardpoint"];
	};

	case ("cheapWeaponsEvent"):{

		SRV_dominationCheapWeapons = true;
		publicVariable "SRV_dominationCheapWeapons";

		["All weapons/loadouts are now 45% off at all rebels for the next 15 minutes!", "domination"] remoteExec ["life_fnc_handleMessage", -2];

		uiSleep 900;

		SRV_dominationCheapWeapons = false;
		publicVariable "SRV_dominationCheapWeapons";

		["Weapons/loadouts have returned to their normal prices!", "domination"] remoteExec ["life_fnc_handleMessage", -2];
	};

	// Players must shoot down a blackhawk in the warzone. Spawns another unarmed ghosthawk and 50 cal offroad at crashsite
	case ("helicopterEvent"):{

		// Create AI ghost hawk
		private _locationData = [
			(life_dominationPoly param [0, []]),
			(getPos (domination_flags param [0, objNull])),
			(getPos (domination_flags param [1, objNull])),
			(getPos (domination_flags param [2, objNull])),
			(getPos (domination_flags param [3, objNull])),
			(life_dominationPoly param [2, []])
		];
		_locationData params ["_startPoint", "_point1", "_point2", "_point3", "_point4", "_endPoint"];
		private _direction = floor (_startPoint getDir _endPoint);

		private _vehicleContainer = [_startPoint, _direction, "B_Heli_Transport_01_F", civilian] call BIS_fnc_spawnVehicle;
		_vehicleContainer params [
			"_vehicle",
			"_vehicleCrew",
			"_vehicleGroup"
		];

		_vehicle disableAI "TARGET";
		_vehicle disableAI "AUTOTARGET";
		_vehicle setCaptive true;
		_vehicleGroup allowFleeing 0;
		_vehicle allowDamage true;

		_vehicle flyInHeight 20;
		private _waypointCenter = _vehicleGroup addWaypoint [_startPoint, -1];
		private _waypointLocation1 = _vehicleGroup addWaypoint [_point1, -1];
		private _waypointLocation2 = _vehicleGroup addWaypoint [_point2, -1];
		private _waypointLocation3 = _vehicleGroup addWaypoint [_point3, -1];
		private _waypointLocation4 = _vehicleGroup addWaypoint [_point4, -1];
		private _waypointEnd = _vehicleGroup addWaypoint [_endPoint, -1];
		{ _x setWaypointType "MOVE"; _x setWaypointBehaviour "CARELESS"; _x setWaypointCombatMode "GREEN"; _x setWaypointSpeed "LIMITED"; } forEach [_waypointCenter, _waypointLocation1, _waypointLocation2, _waypointLocation3, _waypointLocation4, _waypointEnd];

		private _ghosthawkMarker = createMarker ["domination_ghosthawk_marker", getPos _vehicle];
		_ghosthawkMarker setMarkerColorLocal "colorRed";
		_ghosthawkMarker setMarkerTypeLocal "mil_dot";
		_ghosthawkMarker setMarkerText "Ghost Hawk";

		_vehicle setVariable ["ga_canChop", false, true];

		// Keep it moving...
		[_vehicle, _locationData, _vehicleGroup] spawn {
			params ["_vehicle", "_locationData", "_vehicleGroup"];
			_locationData params ["_startPoint", "_point1", "_point2", "_point3", "_point4", "_endPoint"];
			uiSleep 60;
			while {alive _vehicle} do {
				if (speed _vehicle <= 10) then {
					private _waypointCenter = _vehicleGroup addWaypoint [_startPoint, -1];
					private _waypointLocation1 = _vehicleGroup addWaypoint [_point1, -1];
					private _waypointLocation2 = _vehicleGroup addWaypoint [_point2, -1];
					private _waypointLocation3 = _vehicleGroup addWaypoint [_point3, -1];
					private _waypointLocation4 = _vehicleGroup addWaypoint [_point4, -1];
					private _waypointEnd = _vehicleGroup addWaypoint [_endPoint, -1];
					{ _x setWaypointType "MOVE"; _x setWaypointBehaviour "CARELESS"; _x setWaypointCombatMode "GREEN"; _x setWaypointSpeed "LIMITED"; } forEach [_waypointCenter, _waypointLocation1, _waypointLocation2, _waypointLocation3, _waypointLocation4, _waypointEnd];
				};
				uiSleep 60;
			};
		};

		// Automatically delete the chopper after 20 minutes have passed
		[_vehicle] spawn {
			params ["_vehicle"];
			uiSleep 1200;
			deleteVehicle _vehicle;
		};

		[format ["A Ghost Hawk has entered into the warzone carrying rebel supplies. Be aware it will shoot back! but appears to be highly susceptible to damage from its rotors! Shoot it down with some explosives and steal their loot!"], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

		[_vehicle] spawn {
			params ["_vehicle"];
			while {alive _vehicle} do {
				SRV_dominationGhosthawkLocation = getPos _vehicle;
				"domination_ghosthawk_marker" setMarkerPos SRV_dominationGhosthawkLocation;
				 if ((getPosATL _vehicle select 2 < 10) || (_vehicle getHitPointDamage "HitVRotor" > 0.60) || (_vehicle getHitPointDamage "HitHRotor" > 0.60)) then {_vehicle setDamage 1};
				 if !(call life_fnc_isDominationActive) exitWith {deleteVehicle _vehicle;};
				uiSleep 7.5;
			};
		};

		private _startTime = serverTime;

		// Wait until helicopter is destroyed
		waitUntil {uiSleep 5; (!(alive _vehicle) || !(call life_fnc_isDominationActive) || !(_startTime > serverTime - 1200))};

		uiSleep 5;
		deleteVehicle _vehicle;
		{ deleteVehicle _x } forEach _vehicleCrew;

		if !(call life_fnc_isDominationActive) exitWith {};
		if !(_startTime > serverTime - 1200) exitWith {deleteMarker "domination_ghosthawk_marker"; [format ["The ghost hawk was not destroyed in time and escaped!"], "domination"] remoteExec ["life_fnc_handleMessage", civilian];};

		deleteMarker "domination_ghosthawk_marker";
		[format ["The Ghost Hawk has been successfully shot down! An armed scoped 50 cal along with an airdrop have been seen parachuting from its hull!"], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

		// Create physical wreck & marker
		private _heliCrashObj = "Land_Wreck_Heli_Attack_01_F" createVehicle ([SRV_dominationGhosthawkLocation, 1, 250, 3, 0, 20, 0] call BIS_fnc_findSafePos);

		uiSleep 5;

		// Spawn airdrop
		dominationAirDrop = "C_IDAP_CargoNet_01_supplies_F" createVehicle [0, 0, 0];
		clearWeaponCargoGlobal dominationAirDrop;
		clearMagazineCargoGlobal dominationAirDrop;
		clearBackpackCargoGlobal dominationAirDrop;
		clearItemCargoGlobal dominationAirDrop;

		dominationAirDrop setVariable ["ga_dom_helicrash", true, true];
		dominationAirDrop setVariable ["ga_dom_crateOpened", false, true];

		publicVariable "dominationAirDrop";

		// Create the 50 cal offroad & airdrop
		_armedOffroadObj = "I_G_Offroad_01_armed_F" createVehicle [0, 0, 0];
		waitUntil {uiSleep 0.1; !isNil "_armedOffroadObj" && {!isNull _armedOffroadObj}};

		{
			clearWeaponCargoGlobal _x;
			clearMagazineCargoGlobal _x;
			clearBackpackCargoGlobal _x;
			clearItemCargoGlobal _x;

			// [_x] call TON_fnc_igiInit;
			[_x, 900] call TON_fnc_setCleanTime;
			[_x] call life_fnc_clearVehicleAmmo;

			_x setVariable ["ga_vehOwners", [["76561198990000001", "Domination Blackhawk Loot"]], true];
			_x setVariable ["ga_side", "civ", true];
			_x setVariable ["ga_vcap", 2000, true];
			_x setVariable ["ga_vinv", [[], 0], true];
			_x setVariable ["ga_defaultMass", getMass _x, true];
			_x setVariable ["ga_canSeize", false, true];
			_x setVariable ["ga_canChop", false, true];

			_x addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
			_x enableRopeAttach false;
			_x allowDamage false;
			_x setDir 67.806;

			[_x, 2] remoteExec ["life_fnc_colorVehicle", 0];

			{
				 _armedOffroadObj animate [_x, 0];
			} forEach ["hide_shield", "hide_rail", "move_opticview"];
			_x setDamage 0;
		} forEach [_armedOffroadObj];

		// Parachute stuff
		[_armedOffroadObj, _heliCrashObj] spawn{
			params ["_armedOffroadObj", "_heliCrashObj"];

			private _parachute1 = "B_Parachute_02_F" createVehicle [0, 0, 0];
			dominationAirDrop setPos [((getPos _heliCrashObj) select 0) + 25, (getPos _heliCrashObj) select 1, 500];
			_parachute1 setPos (getPos dominationAirDrop);
			_parachute1 attachTo [dominationAirDrop];

			private _parachute2 = "B_Parachute_02_F" createVehicle [0, 0, 0];
			_armedOffroadObj setPos [(getPos _heliCrashObj) select 0, (getPos _heliCrashObj) select 1, 650];
			_parachute2 setPos (getPos _armedOffroadObj);
			_parachute2 attachTo [_armedOffroadObj];

			uiSleep 1.5;
			{ detach _x } forEach [_parachute1, _parachute2];
			dominationAirDrop attachTo [_parachute1, [0, 0, 1]];
			_armedOffroadObj attachTo [_parachute2, [0, 0, 1]];
		};

		private _airdropPhysicalLoot = [
			["arifle_Katiba_F","30Rnd_65x39_caseless_green", round random [5, 7, 10]], 17,
			["arifle_ARX_hex_F","30Rnd_65x39_caseless_green", round random [5, 7, 10]], 12,
			["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["srifle_DMR_03_tan_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["srifle_DMR_03_woodland_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["arifle_SPAR_03_snd_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["arifle_AK12_F","30Rnd_762x39_Mag_F", round random [5, 7, 10]], 12,
			["srifle_EBR_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["SMG_03C_TR_khaki","50Rnd_570x28_SMG_03", round random [5, 7, 10]], 13,
			["arifle_MXM_F","30Rnd_65x39_caseless_mag", round random [5, 7, 10]], 12
		];

		private _airdropVirtualLoot = [
			["vammo", round random [1, 2, 4]],
			["bloodbag", round random [4, 6, 12]],
			["lockpick", round random [8, 12, 15]],
			["money", round random [2500, 500, 7500]],
			["boltCutter", 3],
			["redgull", round random [4, 6, 8]],
			["adrenalineShot", round random [1, 2, 4]],
			["cocainep", round random [8, 12, 15]],
			["meth", round random [2, 3, 5]],
			["pcp", round random [2, 3, 5]]
		];

		private _physicalLootChosen = [];
		for "_i" from 1 to (floor (random [5, 10, 15])) do {
			private _item = selectRandomWeighted _airdropPhysicalLoot;
			_physicalLootChosen append [[_item select 0, 1]];
			if !(isNil {_item select 1}) then {
				_physicalLootChosen append [[_item select 1, _item select 2]];
				_physicalLootChosen append [["optic_Arco_blk_F", 1]];
			};
		};

		// Add some worthy loot
		private _epicLoot = [
			["arifle_RPK12_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F"],
			["arifle_RPK12_arid_F","75rnd_762x39_AK12_Arid_Mag_F","75rnd_762x39_AK12_Arid_Mag_F","75rnd_762x39_AK12_Arid_Mag_F","75rnd_762x39_AK12_Arid_Mag_F"]
		];
		{ _physicalLootChosen pushBack [_x, 1] } forEach (selectRandom _epicLoot);

		// Add mags and scopes
		{ _physicalLootChosen pushBack [_x, 5] } forEach ["optic_Arco_blk_F", "30Rnd_762x39_Mag_F", "20Rnd_762x51_Mag"];

		// Add physical loot to airdrop
		{
			dominationAirDrop addItemCargoGlobal _x;
		} forEach _physicalLootChosen;

		// Add virtual loot to airdrop
		private _totalWeight = 0;
		private _itemWeight = 0;
		private _vLoot = [_airdropVirtualLoot, 0];

		if !(_vLoot isEqualTo ([[], 0])) then {
			{
				_x params ["_item", "_amount"];
				_itemWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
				_totalWeight = _totalWeight + (_itemWeight * _amount);
			} forEach (_vLoot select 0);

			if !(_totalWeight isEqualTo (_vLoot select 1)) then {
				_vLoot set [1, _totalWeight];
			};
		};

		dominationAirDrop setVariable ["ga_vinv", _vLoot, true];

		createMarker ["AirDropdomination1", dominationAirDrop];
		"AirDropdomination1" setMarkerShapeLocal "ICON";
		"AirDropdomination1" setMarkerTypeLocal "respawn_para";
		"AirDropdomination1" setMarkerSizeLocal [0.8, 0.8];
		"AirDropdomination1" setMarkerColorLocal "colorRed";
		"AirDropdomination1" setMarkerText "Domination Airdrop";

		createMarker ["AirDropdomination2", dominationAirDrop];
		"AirDropdomination2" setMarkerShapeLocal "ICON";
		"AirDropdomination2" setMarkerTypeLocal "respawn_para";
		"AirDropdomination2" setMarkerSizeLocal [0.8, 0.8];
		"AirDropdomination2" setMarkerColorLocal "colorRed";
		"AirDropdomination2" setMarkerText "Domination 50 Cal Offroad";

		waitUntil {uiSleep 3; ((getPosATL dominationAirDrop) select 2) < 70};

		// Attach smoke1 and flare1
		private _flare1 = "F_20mm_White" createVehicle [0, 0, 0];
		_flare1 attachTo [dominationAirDrop, [0, 0, 1.5]];
		private _smoke1 = "SmokeShellRed" createVehicle [0, 0, 0];
		_smoke1 attachTo [dominationAirDrop, [0, 0, 1]];

		waitUntil {uiSleep 3; (getPosATL dominationAirDrop select 2 < 15)};

		// Attach smoke2 and flare2
		private _flare2 = "F_20mm_White" createVehicle [0, 0, 0];
		_flare2 attachTo [dominationAirDrop, [0, 0, 1.5]];
		private _smoke2 = "SmokeShellRed" createVehicle [0, 0, 0];
		_smoke2 attachTo [dominationAirDrop, [0, 0, 1]];

		waitUntil {uiSleep 1.5; (getPosATL _armedOffroadObj select 2 < 6)};

		[[0, 1], "The airdrop and 50 cal offroad have both landed!"] remoteExec ["life_fnc_broadcast", civilian];

		uiSleep 3;
		_armedOffroadObj allowDamage true;

		private _cleanPos = getPosATL _armedOffroadObj;
		_cleanPos set [2, 7];
		_armedOffroadObj setPos _cleanPos;

		[_armedOffroadObj] spawn{
			params ["_armedOffroadObj"];
			while {alive dominationAirDrop} do {
				"AirDropdomination1" setMarkerPos (getPos dominationAirDrop);
				"AirDropdomination2" setMarkerPos (getPos _armedOffroadObj);

				if !(call life_fnc_isDominationActive) exitWIth {{deleteVehicle _x} forEach [dominationAirDrop, _armedOffroadObj];};

				// Teleport it back to land
				if (surfaceIsWater (getPos dominationAirDrop)) then {
					private _landArea = [(getPos dominationAirDrop), 1, 1000, 1, 0, 0, 0, [], [[12629, 8033, 5], [12629, 8033, 5]]] call BIS_fnc_findSafePos;
					dominationAirDrop setPos [_landArea select 0, _landArea select 1, 10];
				};
				if (surfaceIsWater (getPos _armedOffroadObj)) then {
					private _landArea = [(getPos _armedOffroadObj), 1, 1000, 1, 0, 0, 0, [], [[12629, 8033, 5], [12629, 8033, 5]]] call BIS_fnc_findSafePos;
					_armedOffroadObj setPos [_landArea select 0, _landArea select 1, 10];
				};
				uiSleep 5;
			};
		};

		uiSleep 10;
		dominationAirDrop setMass 50000;

		// Clean up 20 minutes
		uiSleep 1200;

		{ deleteVehicle _x } forEach [dominationAirDrop];
		{ deleteMarker _x } forEach ["AirDropdomination1", "AirDropdomination2"];
	};

	case ("airdropEvent"):{

		private _eventPos = switch (true) do {
			case (SRV_dominationID isEqualTo 1): {selectRandom [[10302.1,9563.97,0], [11338.7,9701.41,0], [9841.67,8281.31,0], [12723.3,7263.57,0], [10415.6,7109.73,0], [9036.95,7873.03,0]]};
			case (SRV_dominationID isEqualTo 2): {selectRandom [[11199.6,12118,0], [11089.4,12884.2,0], [11409.6,13865.6,0], [12936.7,13377.5,0], [12123.3,12684.8,0], [11682.4,13193.8,0]]};
			case (SRV_dominationID isEqualTo 13): {selectRandom [[5121.52,10296.8,0], [6204.17,10409.1,0], [6393.99,10935.8,0], [7484.49,11168.3,0], [6870.64,10084.5,0], [7084.67,10714.6,0]]};
			case (SRV_dominationID isEqualTo 16): {selectRandom [[10291.5,10686.1,0], [8865.87,10465.9,0], [9534.64,10311.8,0], [8541.11,9755.87,0], [7985.18,8773.36,0], [9047.51,8800.88,0], [8951.18,9596.25,0], [9845.63,9227.46,0]]};
			case (SRV_dominationID isEqualTo 17): {selectRandom [[6611.77,7919.6,0], [7227.15,7016.26,0], [8457.9,6049.8,0], [8572.3,7434.4,0], [9684.71,6751.96,0], [9317.85,7931.44,0], [8730.09,5391.03,0]]};
			case (SRV_dominationID isEqualTo 26): {selectRandom [[3207.03,10295.7,0], [3071.22,11671.3,0], [5222.29,11141.2,0], [4297.9,11123.7,0], [6137.92,9984.65,0], [3855.42,10107.3,0], [5191.62,11106.2,0], [6396.4,11667,0], [6116.02,10733.8,0], [3001.12,11215.7,0]]};
			case (SRV_dominationID isEqualTo 27): {selectRandom [[3265.08,9114.44,0], [4313.74,9208.64,0], [4018.61,8279.28,0], [4150.48,6885.25,0], [6009.19,7054.79,0], [6612.02,8417.43,0], [5475.44,9240.04,0], [5469.16,7864.84,0], [4677.95,8944.9,0]]};
			case (SRV_dominationID isEqualTo 28): {selectRandom [[11970.9,10559.7,0], [12289.5,10178.9,0], [11745.6,7692.08,0], [12577.1,6977.13,0], [12281.8,7913.56,0], [12297.3,8329.32,0], [12075.8,8830.56,0], [12755.8,9149.18,0], [12751.9,7913.56,0], [11578.5,7769.79,0]]};
			case (SRV_dominationID isEqualTo 45): {selectRandom [[3056.22,3674.77,0], [3088.34,3996.04,0], [3051.83,4410.77,0], [3329.3,4444.36,0], [3723.47,3986.54], [3447.59,4139.15,0], [3830.19,3353.49,0], [3473.87,3800.35,0], [3989.37,3102.31,0], [3926.58,3714.19,0]]};
			case (SRV_dominationID isEqualTo 46): {selectRandom [[2003,5199.88,0], [2621.18,4099.73,0], [2369.71,2465.23,0], [3982.28,2513.41,0], [3320.98,2921.86,0], [3405.26,3524.81,0], [3217.24,3949.47,0], [2607.81,4053.2,0], [3904.48,4630.22,0], [3560.86,4626.98,0], [2572.15,4720.99,0]]};
			default {[0, 0, 0]};
		};

		private _airplane = [_eventPos, 300, 39, 100, "FULL", "C_Plane_Civil_01_racing_F", civilian] call TON_fnc_ambientFlyOver;
		[_airplane, 900] call TON_fnc_setCleanTime;
		_airplane allowDammage false;

		waitUntil {uiSleep 1; _airplane getVariable ["ga_atCenter", false] || isNull _airplane};
		if (isNull _airplane) exitWith {
			[[0, 1], "The pilot got lost and is unable to provide the supplies!"] remoteExec ["life_fnc_broadcast", -2];
		};

		// Spawn airdrop
		dominationAirDrop = "C_IDAP_CargoNet_01_supplies_F" createVehicle [0, 0, 0];
		clearWeaponCargoGlobal dominationAirDrop;
		clearMagazineCargoGlobal dominationAirDrop;
		clearBackpackCargoGlobal dominationAirDrop;
		clearItemCargoGlobal dominationAirDrop;

		// Parachute stuff
		[_airplane] spawn{
			params ["_airplane"];

			// Spawn parachute
			private _parachute = "B_Parachute_02_F" createVehicle [0, 0, 0];
			dominationAirDrop setPos [(getPos _airplane) select 0, (getPos _airplane) select 1, 350];
			_parachute setPos (getPos dominationAirDrop);
			_parachute attachTo [dominationAirDrop];

			uiSleep 1.5;
			detach _parachute;
			dominationAirDrop attachTo [_parachute, [0, 0, 1]];
		};

		private _airdropPhysicalLoot = [
			["arifle_Katiba_F","30Rnd_65x39_caseless_green", round random [5, 7, 10]], 17,
			["arifle_ARX_hex_F","30Rnd_65x39_caseless_green", round random [5, 7, 10]], 12,
			["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["srifle_DMR_03_tan_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["srifle_DMR_03_woodland_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["arifle_SPAR_03_snd_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["arifle_AK12_F","30Rnd_762x39_Mag_F", round random [5, 7, 10]], 12,
			["srifle_EBR_F","20Rnd_762x51_Mag", round random [5, 7, 10]], 12,
			["SMG_03C_TR_khaki","50Rnd_570x28_SMG_03", round random [5, 7, 10]], 13,
			["arifle_MXM_F","30Rnd_65x39_caseless_mag", round random [5, 7, 10]], 12
		];

		private _airdropVirtualLoot = [
			["vammo", round random [1, 2, 4]],
			["bloodbag", round random [4, 6, 12]],
			["lockpick", round random [8, 12, 15]],
			["money", round random [2500, 500, 7500]],
			["boltCutter", 3],
			["redgull", round random [4, 6, 8]],
			["adrenalineShot", round random [2, 4, 6]],
			["cocainep", round random [8, 20, 30]],
			["meth", round random [4, 6, 12]],
			["pcp", round random [7, 12, 15]]
		];

		private _physicalLootChosen = [];
		for "_i" from 1 to (floor (random [5, 10, 15])) do {
			private _item = selectRandomWeighted _airdropPhysicalLoot;
			_physicalLootChosen append [[_item select 0, 1]];
			if !(isNil {_item select 1}) then {
				_physicalLootChosen append [[_item select 1, _item select 2]];
				_physicalLootChosen append [["optic_Arco_blk_F", 1]];
			};
		};

		// Add some worthy loot
		private _epicLoot = [
			["arifle_RPK12_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F"],
			["arifle_RPK12_arid_F","75rnd_762x39_AK12_Arid_Mag_F","75rnd_762x39_AK12_Arid_Mag_F","75rnd_762x39_AK12_Arid_Mag_F","75rnd_762x39_AK12_Arid_Mag_F"]
		];
		{ _physicalLootChosen pushBack [_x, 1] } forEach (selectRandom _epicLoot);

		// Add mags and scopes
		{ _physicalLootChosen pushBack [_x, 5] } forEach ["optic_Arco_blk_F", "30Rnd_762x39_Mag_F", "20Rnd_762x51_Mag"];

		// Add physical loot to airdrop
		{
			dominationAirDrop addItemCargoGlobal _x;
		} forEach _physicalLootChosen;

		// Add virtual loot to airdrop
		private _totalWeight = 0;
		private _itemWeight = 0;
		private _vLoot = [_airdropVirtualLoot, 0];

		if !(_vLoot isEqualTo ([[], 0])) then {
			{
				_x params ["_item", "_amount"];
				_itemWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
				_totalWeight = _totalWeight + (_itemWeight * _amount);
			} forEach (_vLoot select 0);

			if !(_totalWeight isEqualTo (_vLoot select 1)) then {
				_vLoot set [1, _totalWeight];
			};
		};

		dominationAirDrop setVariable ["ga_vinv", _vLoot, true];

		_airplane allowDamage true;
		private _aiCrew = crew _airplane;
		{_x setDamage 1;} forEach _aiCrew;
		_airplane setDamage 1;

		[format ["The Drug Cartel's plane has been shredded in %1 sky! It appears an exotic crate escaped from its hull!", ASY_worldName], "domination"] remoteExec ["life_fnc_handleMessage", -2];

		createMarker ["AirDropdomination1", dominationAirDrop];
		"AirDropdomination1" setMarkerShapeLocal "ICON";
		"AirDropdomination1" setMarkerTypeLocal "respawn_para";
		"AirDropdomination1" setMarkerSizeLocal [0.8, 0.8];
		"AirDropdomination1" setMarkerColorLocal "colorRed";
		"AirDropdomination1" setMarkerText "Domination Airdrop";

		waitUntil {uiSleep 3; ((getPosATL dominationAirDrop) select 2) < 70};

		// Attach smoke1 and flare1
		private _flare1 = "F_20mm_White" createVehicle [0, 0, 0];
		_flare1 attachTo [dominationAirDrop, [0, 0, 1.5]];
		private _smoke1 = "SmokeShellRed" createVehicle [0, 0, 0];
		_smoke1 attachTo [dominationAirDrop, [0, 0, 1]];

		waitUntil {uiSleep 3; (getPosATL dominationAirDrop select 2 < 15)};

		// Attach smoke2 and flare2
		private _flare2 = "F_20mm_White" createVehicle [0, 0, 0];
		_flare2 attachTo [dominationAirDrop, [0, 0, 1.5]];
		private _smoke2 = "SmokeShellRed" createVehicle [0, 0, 0];
		_smoke2 attachTo [dominationAirDrop, [0, 0, 1]];

		[format ["The Drug Cartel crate has landed, check your map for its location!"], "domination"] remoteExec ["life_fnc_handleMessage", -2];

		[] spawn{
			while {alive dominationAirDrop} do {
				"AirDropdomination1" setMarkerPos (getPos dominationAirDrop);

			if !(call life_fnc_isDominationActive) exitWIth {deleteVehicle dominationAirDrop;};

				// Teleport it back to land
				if (surfaceIsWater (getPos dominationAirDrop)) then {
					private _landArea = [(getPos dominationAirDrop), 1, 1000, 1, 0, 0, 0, [], [[12629, 8033, 5], [12629, 8033, 5]]] call BIS_fnc_findSafePos;
					dominationAirDrop setPos [_landArea select 0, _landArea select 1, 10];
				};
				uiSleep 5;
			};
		};

		uiSleep 10;
		dominationAirDrop setMass 50000;

		// Clean up 20 minutes
		uiSleep 1200;

		{ deleteVehicle _x } forEach [dominationAirDrop];
		{ deleteMarker _x } forEach ["AirDropdomination1", "AirDropdomination2"];
	};

	// Makes one domination objective an hotspot and extra points to occur
	case ("hotzoneEvent"):{

		_extra params [
			["_randomCapturePoint", objNull, [objNull]]
		];

		// Init
		private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _randomCapturePoint, "Capture Point"];
		_randomCapturePoint setVariable ["ga_domination_eventActive", true, true];

		private _flagPos = getPos _randomCapturePoint;
		_flagPos set [1, (_flagPos select 1) + 150];

		createMarker ["domination_hotzoneMarker", _flagPos];
		"domination_hotzoneMarker" setMarkerColorLocal "colorRed";
		"domination_hotzoneMarker" setMarkerTypeLocal "mil_dot";
		"domination_hotzoneMarker" setMarkerText "Hotzone";

		createMarker ["domination_hotzone", getPos _randomCapturePoint];
		"domination_hotzone" setMarkerSizeLocal [150, 150];
		"domination_hotzone" setMarkerBrushLocal "Border";
		"domination_hotzone" setMarkerColorLocal "colorRed";
		"domination_hotzone" setMarkerShape "ELLIPSE";

		// Doubles capture points & $1500 extra blood money per kill in hotzone
		_randomCapturePoint setVariable ["ga_domination_doubleRewards", true, true];

		[] spawn {
			waitUntil {uiSleep 25; !(call life_fnc_isDominationActive)};
			{ deleteMarker _x } forEach ["domination_hotzoneMarker", "domination_hotzone"];
		};

		// Clean up after 7 minutes
		waitUntil {uiSleep 1; ((_randomCapturePoint getVariable ["ga_domination_ticksLeft", 0]) <= 0)};

		if !(isNull _randomCapturePoint) then {
			_randomCapturePoint setVariable ["ga_domination_doubleRewards", false, true];
			[format ["%1 is no longer a hotzone.", _defaultFlagName], "domination"] remoteExec ["life_fnc_handleMessage", civilian];
		};

		{ deleteMarker _x } forEach ["domination_hotzoneMarker", "domination_hotzone"];
	};

	// Aircraft carrier that spawns armed cesar planes
	case ("aircraftCarrierEvent"):{

		(switch (ASY_worldName) do {
			case ("Zargabad"): {[[2699.21,2802.01,106.185], 181.526]};
			case ("Utes"): {[[2270.16,2549.51,0], 30.3148]};
			case ("Chernarus Autumn"): {[[7426.21,567.406,134.242], 181.526]};
			case ("Sahrani"): {[[7062.8,12922.7,69.4405], 307.191]};
			case ("Malden"): {[[9623.1,9711.5,75.2895], 131.878]};
			case ("Altis"): {[[13645,11023.5,125.485],44.6954]};
			default {[[2814.17,1333.15,4.99986], 149.908]};
		}) params ["_carrierPos", "_carrierDir"];


		// Create aircraft carrier
		private _aircraftCarrier = createVehicle ["Land_Carrier_01_base_F", [0, 0, 0], [], 0, "None"];
		waitUntil {uiSleep 0.1; !isNil "_aircraftCarrier" && {!isNull _aircraftCarrier}};
		_aircraftCarrier setPosWorld _carrierPos;
		_aircraftCarrier setDir _carrierDir;
		[_aircraftCarrier] call BIS_fnc_Carrier01PosUpdate;

		// Create planes
		private _planeObjects = [];
		{
			_x params ["_xObjectStr", "_xRelativePosition", "_xDir", "_xVectorDirAndUp"];

			private _xObject = _xObjectStr createVehicle [0, 0, 0];
			private _position = ASLToATL (AGLToASL (_aircraftCarrier modelToWorld _xRelativePosition));

			_xObject setDir _xDir;
			_xObject setVectorDirAndUp _xVectorDirAndUp;
			_xObject setPosATL _position;
			_xObject allowDamage false;

			_planeObjects pushBack _xObject;

		} forEach [
			["C_Plane_Civil_01_racing_F",[33.3529,125.824,23.5297],574.328,[[-0.563922,-0.825826,-0.0017275],[-0.00105197,-0.00137349,0.999999]]],
			["C_Plane_Civil_01_racing_F",[35.9224,103.373,23.5279],574.901,[[-0.572165,-0.820138,0.000881288],[0.000495664,0.000728763,1]]],
			["C_Plane_Civil_01_racing_F",[-27.1569,-14.835,23.5563],497.639,[[0.673803,-0.738911,-0.000415891],[0.000276121,-0.000311053,1]]],
			["C_Plane_Civil_01_racing_F",[-24.4309,48.4854,23.531],506.135,[[0.557236,-0.830353,-0.00138305],[0.000709794,-0.00118929,0.999999]]],
			["C_Plane_Civil_01_racing_F",[-24.6598,20.4937,23.5307],501.866,[[0.617499,-0.78657,-0.00135466],[0.000776818,-0.00111239,0.999999]]],
			["C_Plane_Civil_01_racing_F",[-26.1487,74.2261,23.5298],503.029,[[0.601403,-0.798944,-0.00163357],[0.000907294,-0.00136169,0.999998]]],
			["C_Plane_Civil_01_racing_F",[-27.2896,135.542,23.5297],500.786,[[0.632211,-0.774795,-0.0017305],[0.00102108,-0.00140032,0.999999]]],
			["C_Plane_Civil_01_racing_F",[-25.4196,158.44,23.5435],504.809,[[0.57631,-0.817229,-0.00168921],[0.000896306,-0.00143492,0.999998]]],
			["C_Plane_Civil_01_racing_F",[38.5532,80.7061,23.5448],574.9,[[-0.572151,-0.820146,-0.00198692],[-0.00155375,-0.00133871,0.999998]]]
		];

		// Init plane stuff
		{
			clearBackpackCargoGlobal _x;

			_x addWeaponTurret ["LMG_RCWS",[-1]];
			_x addMagazineTurret ["500Rnd_65x39_Belt_Tracer_Red_Splash",[-1]];
		 	_x addMagazineTurret ["500Rnd_65x39_Belt_Tracer_Red_Splash",[-1]];
		 	_x addMagazineTurret ["500Rnd_65x39_Belt_Tracer_Red_Splash",[-1]];
		 	_x addMagazineTurret ["500Rnd_65x39_Belt_Tracer_Red_Splash",[-1]];
		 	_x addMagazineTurret ["500Rnd_65x39_Belt_Tracer_Red_Splash",[-1]];

			// [_x] call TON_fnc_igiInit;
			[_x, 2000] call TON_fnc_setCleanTime;

			_x setVariable ["ga_vehOwners", [["76561198990000001", "Domination Armed Plane"]], true];
			_x setVariable ["ga_side", "civ", true];
			_x setVariable ["ga_vcap", 100, true];
			_x setVariable ["ga_vinv", [[], 0], true];
			_x setVariable ["ga_defaultMass", getMass _x, true];
			_x setVariable ["ga_canSeize", false, true];
			_x setVariable ["ga_canChop", false, true];

			for "_i" from 0 to 4 do {
				_x setObjectMaterialGlobal [_i, "images\rvmat\Emerald_pearlecent.rvmat"];
				_x setObjectTextureGlobal [_i, "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"]
			};

			_x addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
			_x enableRopeAttach false;
			_x allowDamage true;
		} forEach _planeObjects;

		// Create markers
		createMarker ["dominationuesAircraftMarker1", getPos _aircraftCarrier];
		"dominationuesAircraftMarker1" setMarkerColorLocal "colorRed";
  	    "dominationuesAircraftMarker1" setMarkerTypeLocal "mil_dot";
  	    "dominationuesAircraftMarker1" setMarkerText "Aircraft Carrier";

		[format ["An Aircraft Carrier has landed on %1! Armed planes have been seen on the flight deck!", ASY_worldName], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

		uiSleep 15;

		{ _x setDamage 0 } forEach _planeObjects;

		// Clean up after 30 minutes
		uiSleep 1800;

		[format ["The Aircraft Carrier has set sail from %1!", ASY_worldName], "domination"] remoteExec ["life_fnc_handleMessage", civilian];
		[_aircraftCarrier] call BIS_fnc_Carrier01EdenDelete;
		{ deleteMarker _x } forEach ["dominationuesAircraftMarker1"];

		private _messageFormat = if !(call life_fnc_isDominationActive) then {"domination has already ended, thus this plane will self destruct in 15 seconds. Parachutes have been added to the planes inventory. JUMP!!"} else {"The aircraft carrier has departed, thus this plane will self destruct in 15 seconds. Parachutes have been added to the planes inventory. JUMP!!"};
		{
			private _planeObj = _x;
			private _crewPlayers = crew _x;

			if (_crewPlayers isNotEqualTo []) then {
				[_messageFormat, "domination"] remoteExec ["life_fnc_handleMessage", _crewPlayers];
				_planeObj addBackpackCargoGlobal ["B_Parachute", 5];
				uiSleep 15;
				_planeObj setDamage 1;
			} else {
				_planeObj setDamage 1;
			};
		} forEach _planeObjects;

		uiSleep 5;
		{ deleteVehicle _x } forEach _planeObjects;
	};

	// Nuclear bunker
	case ("nuclearBunkerEvent"):{

		private _eventPos = switch (ASY_worldName) do {
			case ("Zargabad"): {[3776.98,2912.62,0.00145054]};
			case ("Utes"): {[3967.11,4071.23,0]};
			case ("Chernarus Autumn"): {[9030.09,6015.79,0]};
			case ("Sahrani"): {[7512,8666.11,0]};
			case ("Malden"): {[5541.93,10798.5,0]};
			default {[0, 0, 0]};
		};

		// Specific zones
		private _eventPos = switch (true) do {
			case (SRV_dominationID isEqualTo 1): {[9651.12,8852.44,0]};
			case (SRV_dominationID isEqualTo 2): {[11679.5,11938,0]};
			case (SRV_dominationID isEqualTo 16): {[9262.86,10153.2,0]};
			case (SRV_dominationID isEqualTo 17): {[8523.58,5575.45,0]};
			case (SRV_dominationID isEqualTo 26): {[3303.88,10645.8,0]};
			case (SRV_dominationID isEqualTo 27): {[5179.19,7607.89,0]};
			case (SRV_dominationID isEqualTo 28): {[12658.6,9251.83,0]};
			default {_eventPos};
		};

		private _bunkerFlag = "Flag_US_F" createVehicle [0, 0, 0];
		private _bunkerObjects = [_bunkerFlag];
		_bunkerFlag allowDamage false;
		_bunkerFlag setDir 0;
		_bunkerFlag setPosATL _eventPos;

		{
			_x params ["_xObjectStr", "_xRelativePosition", "_xDir", "_xVectorDirAndUp"];

			private _xObject = _xObjectStr createVehicle [0, 0, 0];
			private _position = ASLToATL (AGLToASL (_bunkerFlag modelToWorld _xRelativePosition));

			_xObject setDir _xDir;
			_xObject setVectorDirAndUp _xVectorDirAndUp;
			_xObject setPosATL _position;
			_xObject allowDamage false;

			_bunkerObjects pushBack _xObject;

			switch (_forEachIndex) do {
				case (0): {_xObject setVariable ["bunkerObjectEnter", true, true]};
				case (1): {_xObject setVariable ["bunkerObjectExit", true, true]};
			};

			if (_xObjectStr isEqualTo "C_IDAP_CargoNet_01_supplies_F") then {
				clearWeaponCargoGlobal _xObject;
				clearMagazineCargoGlobal _xObject;
				clearBackpackCargoGlobal _xObject;
				clearItemCargoGlobal _xObject;
				_xObject enableRopeAttach false;

				private _totalItems = round random [2, 4, 6];
				private _lootSpawned = [];
				private _lootTable = [
					["V_HarnessOGL_brn", nil, nil], 5,
					["HandGrenade", nil, nil], 7,
					["arifle_Katiba_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 14,
					["arifle_ARX_hex_F", "30Rnd_65x39_caseless_green", (round random [5, 7, 10])], 14,
					["LMG_Mk200_F", "200Rnd_65x39_cased_Box", (round random [1, 2, 4])], 8,
					["LMG_03_F", "200Rnd_556x45_Box_F", (round random [1, 2, 4])], 8,
					["launch_RPG7_F", "RPG7_F", (round random [1, 1, 3])], 5,
					["srifle_DMR_03_multicam_F", "20Rnd_762x51_Mag", (round random [5, 7, 10])], 13,
					["arifle_MXM_F", "30Rnd_65x39_caseless_mag", (round random [1, 2, 4])], 13,
					["SMG_03C_TR_khaki", "50Rnd_570x28_SMG_03", (round random [1, 2, 4])], 13
				];

				for "_i" from 1 to _totalItems do {
					private _item = selectRandomWeighted _lootTable;
					_lootSpawned append [[(_item select 0), 1]];
					if (!isNil {_item select 1;}) then {
						_lootSpawned append [[_item select 1, _item select 2]];
					};
					_lootSpawned append [["optic_Arco_blk_F", 1]];
				};

				// Add some worthy loot
				private _epicLoot = [
					["arifle_RPK12_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F", "75rnd_762x39_AK12_Mag_F"],
					["arifle_RPK12_arid_F","75rnd_762x39_AK12_Arid_Mag_F","75rnd_762x39_AK12_Arid_Mag_F","75rnd_762x39_AK12_Arid_Mag_F","75rnd_762x39_AK12_Arid_Mag_F"]
				];
				{ _lootSpawned pushBack [_x, 1] } forEach (selectRandom _epicLoot);

				// Add mags and scopes
				{ _lootSpawned pushBack [_x, 5] } forEach ["optic_Arco_blk_F", "30Rnd_762x39_Mag_F", "20Rnd_762x51_Mag"];

				{
					_xObject addItemCargoGlobal _x;
				} forEach _lootSpawned;

				private _lootTableV = [
					["vammo", round random [1, 2, 4]],
				    ["bloodbag", round random [4, 6, 12]],
				    ["lockpick", round random [8, 12, 15]],
				    ["money", round random [2500, 500, 7500]],
				    ["boltCutter", 3],
				    ["redgull", round random [4, 6, 8]],
				    ["adrenalineShot", round random [1, 2, 4]],
				    ["cocainep", round random [8, 12, 15]],
				    ["meth", round random [2, 3, 5]],
				    ["pcp", round random [2, 3, 5]]
				];

				private _totalWeight = 0;
				private _itemWeight = 0;
				private _vLoot = [_lootTableV, 0];

				if !(_vLoot isEqualTo ([[], 0])) then {
				    {
				        _x params ["_item", "_amount"];
				        _itemWeight = ["getItemWeight", _item] call life_fnc_virtItemCfg;
				        _totalWeight = _totalWeight + (_itemWeight * _amount);
				    } forEach (_vLoot select 0);

				    if !(_totalWeight isEqualTo (_vLoot select 1)) then {
				        _vLoot set [1, _totalWeight];
				    };
				};

				_xObject setVariable ["ga_vehOwners", [["76561198990000001", "Asylum"]], true];
				_xObject setVariable ["ga_vcap", 500, true];
				_xObject setVariable ["ga_vinv", _vLoot, true];
			} else {
				_xObject enableSimulationGlobal false;
			};

			uiSleep 1.5;
		} forEach [
			["Land_Bunker_F",[-3.60156,0.623047,-3.1318],699.726,[[-0.34651,0.938046,0],[0,0,1]]],
			["Land_Bunker_F",[-13.75,27.3262,-3.4788],699.726,[[-0.34651,0.938046,0],[0,0,1]]],
			["C_IDAP_CargoNet_01_supplies_F",[-7.68555,17.7441,-3.9768],641.45,[[-0.980098,0.198513,0],[0,0,1]]],
			["Land_SharpRock_monolith",[-13.291,35.2129,-3.97681],449.638,[[0.99998,0.00631801,0],[0,0,1]]],
			["Land_SharpRock_monolith",[-20.6699,29.1621,14.6561],376.892,[[0.290149,0.955465,-0.0538431],[0.955855,-0.292078,-0.0321323]]],
			["Land_SharpRock_monolith",[-15.5664,11.6738,14.3041],687.293,[[-0.539561,0.840224,-0.0538313],[0.841944,0.538607,-0.0321312]]],
			["Land_SharpRock_monolith",[-20.6211,17.9883,-3.97681],519.606,[[0.348474,-0.937319,0],[0,0,1]]],
			["Land_SharpRock_monolith",[-2.19727,25.5215,-3.97681],716.865,[[-0.0546891,0.998503,0],[0,0,1]]],
			["Land_SharpRock_monolith",[-7.17578,8.81836,-3.97681],428.09,[[0.927771,0.37315,0],[0,0,1]]],
			["Land_SharpRock_monolith",[-6.72656,15.7559,14.656],519.687,[[0.346646,-0.93645,-0.053832],[-0.937926,-0.345346,-0.0321133]]],
			["Land_SharpRock_monolith",[-6.1875,25.709,14.1809],512.523,[[0.460725,-0.885909,-0.0538301],[-0.887535,-0.459619,-0.0321192]]]
		];

		uiSleep 60;
		[format ["It appears a Nuclear Bunker has been found nearby! Its location has been marked on your map. Rumors say it contains epic loot!"], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

		[_bunkerObjects] spawn {
			params ["_bunkerObjects"];
			waitUntil {uiSleep 25; !(call life_fnc_isDominationActive)};
			{ deleteVehicle _x } forEach _bunkerObjects;
			deleteMarker "dominationBunkerMarker1";
		};

		// Create markers
		createMarker ["dominationBunkerMarker1", getPos (_bunkerObjects param [0, objNull])];
		"dominationBunkerMarker1" setMarkerColorLocal "colorRed";
		"dominationBunkerMarker1" setMarkerTypeLocal "mil_dot";
		"dominationBunkerMarker1" setMarkerText "Nuclear Bunker";

		uiSleep 900;

		[format ["Sadly, the Nuclear Bunker was just destroyed by rebel terrorists!"], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

		{ deleteVehicle _x } forEach _bunkerObjects;
		deleteMarker "dominationBunkerMarker1";
	};

	// Defuse the bomb at a capture point for extra points
	case ("defuseBombEvent"):{

		// Init
		_extra params [
			["_randomCapturePoint", objNull, [objNull]]
		];

		private _capturePointPos = [(getPos _randomCapturePoint), 1, 15, 1, 0, 0, 0, [], (getPos _randomCapturePoint)] call BIS_fnc_findSafePos;
		private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _randomCapturePoint, "Capture Point"];
		_randomCapturePoint setVariable ["ga_domination_eventActive", true, true];

		private _flagPos = getPos _randomCapturePoint;
		_flagPos set [1, (_flagPos select 1) + 300];

		// Create bomb objects
		private _bombObjects = [];
		{
			_x params ["_xObjectStr", "_xRelativePosition", "_xDir", "_xVectorDirAndUp"];

			private _xObject = _xObjectStr createVehicle [0, 0, 0];
			private _position = ASLToATL (AGLToASL (_randomCapturePoint modelToWorld _xRelativePosition));

			_xObject setDir _xDir;
			_xObject setVectorDirAndUp _xVectorDirAndUp;
			_xObject setPosATL _position;
			_xObject allowDamage false;
			_xObject enableSimulationGlobal false;

			_bombObjects pushBack _xObject;

		} forEach [
			["Land_Bomb_Trolley_01_F",[-0.80603,-2.69971,-3.9768],646.114,[[-0.960711,0.277549,0],[0,0,1]]],
			["Land_MultiScreenComputer_01_olive_F",[-0.959961,-3.50098,-3.6908],374.237,[[0.245933,0.969287,0],[0,0,1]]],
			["Land_PortableCabinet_01_closed_olive_F",[-0.949951,-3.48877,-3.9768],554.477,[[-0.249991,-0.968248,0],[0,0,1]]]
		];

		private _bombComputer = _bombObjects param [1, objNull];

		createMarker ["dominationBombMarker", _flagPos];
		"dominationBombMarker" setMarkerColorLocal "colorRed";
		"dominationBombMarker" setMarkerTypeLocal "mil_dot";
		"dominationBombMarker" setMarkerText "Defuse Bomb";

		createMarker ["dominationBombMarkerCircle", getPos _randomCapturePoint];
		"dominationBombMarkerCircle" setMarkerShapeLocal "ELLIPSE";
		"dominationBombMarkerCircle" setMarkerSizeLocal [300, 300];
		"dominationBombMarkerCircle" setMarkerTypeLocal "mil_dot";
		"dominationBombMarkerCircle" setMarkerBrushLocal "Border";
		"dominationBombMarkerCircle" setMarkerColor "colorRed";

		private _startTime = serverTime;
		_bombComputer setVariable ["ga_dominationBombDefused", [-1, false, "", objNull], true];

		waitUntil {uiSleep 5; (!(call life_fnc_isDominationActive) || !(_startTime > serverTime - 900))};

		// If not defused in time, kaboom!
		if (!(_startTime > serverTime - 900) && !(_bombComputer getVariable ["ga_dominationBombDefused", [-1, false, "", objNull]] param [1, false])) exitWith {

			[format ["The bomb was not defused in time and will explode in 3 seconds!"], "domination"] remoteExec ["life_fnc_handleMessage", civilian];
			uiSleep 3;

			private _bomb = "Bo_Mk82" createVehicle [0,0,9999];
			private _asy_pos = getPosATL _bombComputer;
			_bomb setPosATL _asy_pos;
			_bomb setVelocity [100, 0, 0];
			private _nearVehicles = nearestObjects [_bomb, ["Car", "Truck", "Air", "Ship"], 10];
			{ _x setDamage 1 } forEach _nearVehicles;

			{ deleteVehicle _x } forEach _bombObjects;
			{ deleteMarker _x } forEach ["dominationBombMarker", "dominationBombMarkerCircle"];
		};

		if !(call life_fnc_isDominationActive) exitWith {
			{ deleteVehicle _x } forEach _bombObjects;
			{ deleteMarker _x } forEach ["dominationBombMarker", "dominationBombMarkerCircle"];
		};

		(_bombComputer getVariable ["ga_dominationBombDefused", [-1, false, "", objNull]]) params ["_gangID", "_isDefused", "_gangName", "_defuserObj"];

		private _defuserObjName = if (isNull _defuserObj) then {_gangName} else {name _defuserObj};

		if ((_gangID isEqualTo -1) || !(_isDefused)) exitWith {};

		[format ["%1 has successfully defused the tactical bomb at %2. %3 will now receive a bonus of 250 points to their score!", _defuserObjName, _defaultFlagName, _gangName], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

		// Add points
		["addPoints", [_gangID, _gangName, 250]] spawn TON_fnc_dominationSRV;

		// Clean up
		{ deleteVehicle _x } forEach _bombObjects;
		{ deleteMarker _x } forEach ["dominationBombMarker", "dominationBombMarkerCircle"];
	};

	// Targets a random player and sets them as a high value target
	case ("highValueTarget"):{

		private _allPlayers = allPlayers call BIS_fnc_arrayShuffle;
		private _allPlayers = _allPlayers call BIS_fnc_arrayShuffle;
		private _playerHVT = _allPlayers param [_allPlayers findIf {(getPos _x inPolygon life_dominationPoly) && (((_x getVariable ["gang_data", [-1]]) param [0, -1]) isNotEqualTo -1) && side _x isEqualTo civilian && !(_x distance (getMarkerPos "respawn_west") < 1000) && !isNull _x}, objNull];
		private _playerHVTname = _playerHVT getVariable ["ga_name", [name _playerHVT] call life_fnc_cleanName];
		private _playerHVTGangID = (_playerHVT getVariable ["gang_data", [-1]] select 0);
		private _playerUID = getPlayerUID _playerHVT;

		private _isHVTkilled = {
			params ["_playerUID"];
			private _xPlayerObj = (allPlayers select {_playerUID isEqualTo (getPlayerUID _x)}) param [0, objNull];
			!(isNull _xPlayerObj) && (_xPlayerObj getVariable ["ga_domination_HVT", [false, false, -1, "", "", objNull]] param [1, false])
		};

		private _isHVT = {
			params ["_playerUID"];
			private _xPlayerObj = (allPlayers select {_playerUID isEqualTo (getPlayerUID _x)}) param [0, objNull];
			!(isNull _xPlayerObj) && (_xPlayerObj getVariable ["ga_domination_HVT", [false, false, -1, "", "", objNull]] param [0, false])
		};

		// If no player has been chosen exit out and try again...
		if (isNull _playerHVT) exitWith {uiSleep 30; ["highValueTarget", _eventPos, _dominationLocationID] spawn TON_fnc_dominationMissionsSRV;};
		if !(["domination_hvt_marker"] call life_fnc_isMarkerNull) then {deleteMarker "domination_hvt_marker"};

		createMarker ["domination_hvt_marker", getPos _playerHVT];
		"domination_hvt_marker" setMarkerShapeLocal "ICON";
		"domination_hvt_marker" setMarkerTypeLocal "o_inf";
		"domination_hvt_marker" setMarkerSizeLocal [1, 1];
		"domination_hvt_marker" setMarkerColorLocal "colorRed";
		"domination_hvt_marker" setMarkerText format ["HVT: %1", _playerHVTname];

		[format ["%1 has been set as a High Value Target by the rebels. All enemy gangs have 10 minutes to put him to rest. If he isn't killed within those 15 minutes, %1's gang will instead receive 30 bonus points!", _playerHVTname], "domination"] remoteExec ["life_fnc_handleMessage", civilian];

		private _startTime = serverTime;
		_playerHVT setVariable ["ga_domination_HVT", [true, false, -1, "", "", objNull], true]; // Is HVT, Is HVT killed, Killer Gang ID, KIller Gang Name, Killer Name, Killer Obj
		["receivedHVT", [_playerHVT]] remoteExec ["life_fnc_dominationMission", _playerHVT];

		// Marker thread
		[_playerUID, _isHVTkilled, _isHVT] spawn {
			params ["_playerUID", "_isHVTkilled", "_isHVT"];
			while {uiSleep 5; !([_playerUID] call _isHVTkilled) && ([_playerUID] call _isHVT) && (call life_fnc_isDominationActive)} do { // While HVT is not killed
				private _xPlayerObj = (allPlayers select {_playerUID isEqualTo (getPlayerUID _x)}) param [0, objNull];
				if !(isNull _xPlayerObj) then {
					"domination_hvt_marker" setMarkerPos (getPos _xPlayerObj);
				};
				uiSleep 15;
			};
		};

		// Mark sure player stays in warzone
		[_playerUID, _isHVTkilled, _isHVT] spawn {
			params ["_playerUID", "_isHVTkilled", "_isHVT"];
			while {uiSleep 15; !([_playerUID] call _isHVTkilled) && ([_playerUID] call _isHVT) && (call life_fnc_isDominationActive)} do { // While player is not killed
				private _xPlayerObj = (allPlayers select {_playerUID isEqualTo (getPlayerUID _x)}) param [0, objNull];

				if (!(getPos _xPlayerObj inPolygon life_dominationPoly) || ((getPosATL _xPlayerObj select 2) >= 35) || (surfaceIsWater getPos _xPlayerObj)) then {
					[format ["As an HVT you must stay within the domination warzone! You have 45 seconds to return and be on the ground. Failing to do so will remove you as an HVT."], "warning"] remoteExec ["life_fnc_handleMessage", _xPlayerObj];
					uiSleep 45;
					if (isNull _xPlayerObj) exitWith {};
					if (!(getPos _xPlayerObj inPolygon life_dominationPoly) || ((getPosATL _xPlayerObj select 2) >= 35) || (surfaceIsWater getPos _xPlayerObj)) then {
						_xPlayerObj setVariable ["ga_domination_HVT", [false, false, -1, "", "", objNull], true];
					};
				};
			};
		};

		waitUntil {uiSleep 5; (!(call life_fnc_isDominationActive) || !(_startTime > serverTime - 600) || ([_playerUID] call _isHVTkilled) && ([_playerUID] call _isHVT))};

		private _playerHVT = (allPlayers select {_playerUID isEqualTo (getPlayerUID _x)}) param [0, objNull];

		if (isNull _playerHVT) exitWith {uiSleep 20; ["highValueTarget", _eventPos, _dominationLocationID] spawn TON_fnc_dominationMissionsSRV;};

		if !([_playerUID] call _isHVT) exitWith {
			[format ["HVT %1 has left the warzone completely. They have now been removed as an HVT, a new one will be selected shortly!", _playerHVTname], "domination"] remoteExec ["life_fnc_handleMessage", -2];
			["highValueTarget", _eventPos, _dominationLocationID] spawn TON_fnc_dominationMissionsSRV;

			if !(isNull _playerHVT) then {
				_playerHVT setVariable ["ga_domination_HVT", [false, false, -1, "", "", objNull], true]; // Is HVT, Is HVT killed, Killer Gang ID, KIller Gang Name, Killer Name, Killer Obj
			};
		};

		// If HVT not killed in time, reward the defending gang
		if !(_startTime > serverTime - 900) exitWith {

			(_playerHVT getVariable ["ga_domination_self_HVTdata", [-1, "", ""]]) params ["_HVTgangID", "_HVTgangName", "_HVTname"];

			["addPoints", [_HVTgangID, _HVTgangName, 30]] spawn TON_fnc_dominationSRV;

			[format ["%1 was not killed in less than 10 minutes. %2 has successfully defended them and earned 30 points!", _HVTname, _HVTgangName], "domination"] remoteExec ["life_fnc_handleMessage", -2];
			deleteMarker "domination_hvt_marker";
		};

      	(_playerHVT getVariable ["ga_domination_HVT", [true, false, -1, "", "", objNull]]) params ["_isHVT", "_isHVTKilled", "_killerGangID", "_killerGangName", "_killerName", "_killerObj"];

		[format ["%1 has been completely newported by %2. %3 will now receive a bonus of 100 points in their total domination points!", _playerHVTname, _killerName, _killerGangName], "domination"] remoteExec ["life_fnc_handleMessage", -2];

		// Add points
		["addPoints", [_killerGangID, _killerGangName, 100]] spawn TON_fnc_dominationSRV;

		// Clean up
		deleteMarker "domination_hvt_marker";

		if !(isNull _playerHVT) then {
			_playerHVT setVariable ["ga_domination_HVT", [false, false, -1, "", "", objNull], true]; // Is HVT, Is HVT killed, Killer Gang ID, KIller Gang Name, Killer Name, Killer Obj
		};
	};
};
