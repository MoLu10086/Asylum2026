// File: fn_medicFireClient.sqf
// Author: Mr. Slick & ObiWoki
// Description: Handles client side fire stuff

params [
    ["_caseType", "", [""]],
    "_fireData"
];

switch (_caseType) do {

    // RE'd from server when a house is set on fire
    case ("clientFireEffects"): {
        _fireData params [
            ["_houseOnFireObj", objNull, [objNull]],
            ["_houseType", "", [""]]
        ];

        // if (playerSide isEqualTo independent) then {
        //     if !(life_isActiveFirefighter) then {
        //         ["<t align='center' size='1.5' color='#ff1717'>AFD Dispatch</t><br/><br/>A building has caught fire and needs firefighters! Quickly go to the firestation to gear up!"] spawn life_fnc_handleMessage;
        //     }
        // };

        private _blowPressure = 0.5;
        private _houseOnFireObj = _houseOnFireObj;
        private _fireFlow = (getPosATL _houseOnFireObj vectorFromTo (_houseOnFireObj getRelPos [10,0])) vectorMultiply _blowPressure;
        private _fireFlowVectorSpeed = 0.5;
        private _fireDiameter = 15;
        private _flameSize = 6;
        private _fireParticles = [];

        // Custom trigger at fire position
        private _fireTrigger = createTrigger ["EmptyDetector", getPosATL _houseOnFireObj, false];
        _fireTrigger setTriggerArea [13, 13, 0, false];
        _fireTrigger setTriggerActivation ["ANYPLAYER", "PRESENT", true];
        _fireTrigger setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "['fireTrigger', [thisList, thisTrigger]] spawn life_fnc_medicFireClient", ""];
        _fireTrigger setTriggerInterval 5;

        [_houseOnFireObj] spawn{
            params ["_houseOnFireObj"];
            while {(_houseOnFireObj getVariable ["ga_houseOnFire", false])} do {
                _houseOnFireObj say3D ["medicFireFlames1", 100];
                uiSleep 12;
            };
        };

        [_houseOnFireObj] spawn{
            params ["_houseOnFireObj"];
            while {(_houseOnFireObj getVariable ["ga_houseOnFire", false])} do {
                _houseOnFireObj say3D ["medicFireFlames2", 100];
                uiSleep 5;
            };
        };

        // Credit to ALIAS
        private _houseType = typeOf _houseOnFireObj;
        private _largeHouseFires = ["getLargeFirePositions", typeOf _houseOnFireObj] call life_fnc_houseConfig;
        private _smallHouseFires = ["getSmallFirePositions", typeOf _houseOnFireObj] call life_fnc_houseConfig;
        private _totalLargeHouseFires = count _largeHouseFires;
        private _totalSmallHouseFires = count _smallHouseFires;
        private _fireParticles = [];
        private _spawnedObjects = [];

        {
            _x params ["_relativePosition", "_dir"];

            private _position = ASLToATL (AGLToASL (_houseOnFireObj modelToWorld _relativePosition));
            private _houseDir = getDir _houseOnFireObj;

        	private _xSpawnedObject = "Land_Volleyball_01_F" createVehicleLocal [0, 0, 0];
        	_xSpawnedObject enableSimulation false;
        	_xSpawnedObject allowDamage false;
            _xSpawnedObject setDir (_houseDir + _dir);
            _xSpawnedObject setPosATL _position;
            _xSpawnedObject hideObject true;
            _spawnedObjects pushBack _xSpawnedObject;

            private _fireDiameter = 3;
            private _flameSize = 5;
            private _fireIndex = _forEachIndex;

            {
                _x params ["_particleCircle", "_particleRandom", "_particleParams", "_dropInterval"];
                _xFireParticle = "#particlesource" createVehicleLocal (getPosATL _xSpawnedObject);
                _xFireParticle setParticleCircle _particleCircle;
                _xFireParticle setParticleRandom _particleRandom;
                _xFireParticle setParticleParams _particleParams;
                _xFireParticle setDropInterval _dropInterval;
                _fireParticles pushBack _xFireParticle;
            } forEach [
                [[0,[0,0,0]], [1,[_fireDiameter/2,_fireDiameter/2,0],[0,0,0],0.1,0.1,[0,0,0,0.1],1,0], [["\A3\data_f\ParticleEffects\Universal\Universal",16,10,32,1],"","Billboard",1,30,[0,0,0],[0,0,0],0,10.07,7.9,0,[_flameSize,_flameSize,_flameSize],[[1,1,1,0],[1,1,1,1],[1,1,1,0]],[0.8],0, 0, "", "", _xSpawnedObject,0,true], 0.5],
                [[0,[0,0,0]], [0,[_fireDiameter/3,_fireDiameter/3,0],[0.175,0.175,0],0,0.25,[0,0,0,0.1],0,0], [["\A3\data_f\ParticleEffects\Universal\Refract.p3d", 1, 0, 1],"","Billboard",1,10,[0,0,0],[0,0,0.75],30,10.2,7.9,0.1,[_flameSize*2,_flameSize*2,_flameSize*2],[[1,1,1,0],[1,1,1,0.5],[1,1,1,0]],[0.08],1,0,"","",_xSpawnedObject], 0.5]
            ];
        } forEach _largeHouseFires;

        {
            _x params ["_relativePosition", "_dir"];

            private _position = ASLToATL (AGLToASL (_houseOnFireObj modelToWorld _relativePosition));
            private _houseDir = getDir _houseOnFireObj;

        	private _xSpawnedObject = "Land_Volleyball_01_F" createVehicleLocal [0, 0, 0];
        	_xSpawnedObject enableSimulation false;
        	_xSpawnedObject allowDamage false;
            _xSpawnedObject setDir (_houseDir + _dir);
            _xSpawnedObject setPosATL _position;
            _xSpawnedObject hideObject true;
            _spawnedObjects pushBack _xSpawnedObject;

            private _fireDirection = getDir _xSpawnedObject;
        	private _fireBlowSpeed = 1.5;
        	private _fireZSpeed = 1.5;
        	private _fireFlowVector = (getPosATL _xSpawnedObject vectorFromTo (_xSpawnedObject getRelPos [10,0])) vectorMultiply _fireBlowSpeed;

            {
                _x params ["_particleCircle", "_particleRandom", "_particleParams", "_dropInterval"];
                _xFireParticle = "#particlesource" createVehicleLocal (getPosATL _xSpawnedObject);
                _xFireParticle setParticleCircle _particleCircle;
                _xFireParticle setParticleRandom _particleRandom;
                _xFireParticle setParticleParams _particleParams;
                _xFireParticle setDropInterval _dropInterval;
                _fireParticles pushBack _xFireParticle;
            } forEach [
                [[0,[0,0,0]], [0.1,[0,0,0],[0,0,0],8,0.1,[0,0,0,0.1],1,0], [["\A3\data_f\ParticleEffects\Universal\Refract.p3d", 1, 0, 1], "", "Billboard", 1,1,[0,0,0],[0,0,0.5],15,10.05,7.9,0.1,[1,1,1],[[1,1,1,0],[1,1,1,1],[1,1,1,0]],[0.08],1,0,"","",_xSpawnedObject], 0.1],
                [[0,[0,0,0]], [0.5,[0.3,0.3,0],[0,0,0],2,0.5,[0,0,0,0.1],0,0], [["\A3\data_f\ParticleEffects\Universal\Universal.p3d",16,1,16,0],"","Billboard",1,2,[0,0,0],[_fireBlowSpeed*(_fireFlowVector select 0),_fireBlowSpeed*(_fireFlowVector select 1),_fireZSpeed],15,7.5,7.9,0.5,[1,1,1],[[1,1,1,1],[1,1,1,1],[1,1,1,1]],[2],0,0,"","",_xSpawnedObject], 0.05],
                [[0,[0,0,0]], [0.5,[0.5,0.5,0.5],[0,0,0],10,0.1,[0,0,0,0.1],1,0.5], [["\A3\data_f\ParticleEffects\Universal\Universal_02.p3d",16,15,16,1],"","Billboard",1,1.5,[0,0,0],[_fireBlowSpeed*(_fireFlowVector select 0),_fireBlowSpeed*(_fireFlowVector select 1),_fireZSpeed],15,9,8,0.1,[0.1,0.1,0.05],[[1,1,1,1],[1,1,1,1],[1,1,1,1]],[1],1,0.5,"","",_xSpawnedObject], 0.1],
                [[0,[0,0,0]], [1,[0.5,0.5,0.5],[0,0,0],10,0.5,[0,0,0,0.1],1,0], [["\A3\data_f\ParticleEffects\Universal\Universal_02.p3d",8,0,40,1],"","Billboard",1,5,[0,0,0],[_fireBlowSpeed*(_fireFlowVector select 0),_fireBlowSpeed*(_fireFlowVector select 1),_fireZSpeed],15,9.5,7.9,0.1,[1.5,3,5],[[0.5,0.2,0.2,0.5],[0,0,0,0.5],[1,1,1,0]],[0.5],1,0,"","",_xSpawnedObject], 0.1]
            ];
        } forEach _smallHouseFires;

        private _smokeFireObj = "Land_Volleyball_01_F" createVehicleLocal [0, 0, 0];
        private _smokeFirePos = getPosATL _houseOnFireObj;
        _smokeFirePos set [2, 10];

        _smokeFireObj enableSimulation false;
        _smokeFireObj allowDamage false;
        _smokeFireObj setPosATL _smokeFirePos;
        _smokeFireObj hideObject true;

        private _smokeFire = "#particlesource" createVehicleLocal _smokeFirePos;
        _smokeFire setParticleCircle [0,[0,0,0]];
        _smokeFire setParticleRandom [7,[12/4,12/4,0],[-2,-2,0],5,0.5,[0,0,0,0.1],1,0];
        _smokeFire setParticleParams [["\A3\data_f\ParticleEffects\Universal\Universal_02.p3d",8,0,40,1],"","Billboard",1,30,[0,0,-5],[1,1,4],13,10,7.9,0.1,[10,15,30,40,60],[[0,0,0,0.1],[0,0,0,0.5],[0.2,0.2,0.2,0.2],[0.5,0.5,0.5,0.1],[0.5,0.5,0.5,0]],[0.5],1, 0, "", "", _smokeFireObj];
        _smokeFire setDropInterval 0.1;

        _spawnedObjects pushBack _smokeFireObj;
        _fireParticles pushBack _smokeFire;

        // Wait until fire stops
        waitUntil {uiSleep 1; !(_houseOnFireObj getVariable ["ga_houseOnFire", false])};

        // Delete particles
        { deleteVehicle _x } forEach _fireParticles;
        { deleteVehicle _x } forEach _spawnedObjects;
        deleteVehicle _fireTrigger;
    };

    case ("fireTrigger"): {

        _fireData params [
            "_thisList",
            "_thisTrigger"
        ];

        if (!canSuspend) exitWith {_this spawn life_fnc_medicFireClient;};

        if !(player in _thisList || (vehicle player) in _thisList) exitWith {};

        private _asy_obj = player;
        private _zoneRadius = (triggerArea _thisTrigger) select 0;
        private _isProtected = (((uniform player) isEqualTo "U_C_ConstructionCoverall_Red_F") && ((goggles player) isEqualTo "G_RegulatorMask_F") && life_isActiveFirefighter);

        if !(_isProtected) then {

            titleText ["<img size='1' image='icons\warningico.paa' /><t color='#ff0000' size='2'>CAUTION!</t><img size='1' image='icons\warningico.paa' /><br/> <t size='1'>You have entered a fire zone!<br/> You will get severe burning on your skin from not wearing protective gear!</t>", "PLAIN DOWN", -1, true, true];
        	uiSleep 3;

        	[999999] call BIS_fnc_bloodEffect;

            // Start effects
            player setVariable ["ga_isOnFire", true, true];
            [["playerCaughtOnFireEffects", [player]], "life_fnc_medicFireClient", ((allPlayers - [allDeadMen]) select {(_x distance player) <= 100})] spawn life_fnc_MP;

        	while {((player distance _thisTrigger) < _zoneRadius)} do {
        		private _centerDistance = player distance _thisTrigger;
        		uiSleep 0.5;

        		// Damage player faster closer to center
        		if (_centerDistance < _zoneRadius) then {
        			_asy_obj setDamage ((damage _asy_obj) + 0.04) ;
        		};
        	};
        } else {
        	titleText ["<img size='1' image='icons\warningico.paa' /><t color='#ff0000' size='2'>CAUTION!</t><img size='1' image='icons\warningico.paa' /><br/> <t size='1'>You have entered a fire zone!</t>", "PLAIN DOWN", -1, true, true];
        };

        waitUntil {uiSleep 1; ((player distance2D _thisTrigger) > _zoneRadius)};

        if (player getVariable ["ga_isOnFire", false]) then {
            player setVariable ["ga_isOnFire", false, true];
        };
    };

    case ("playerCaughtOnFireEffects"): {

        _fireData params [
            ["_playerObj", objNull, [objNull]]
        ];

        private _fireParticle1 = "#particlesource" createVehicleLocal (getPosATL _playerObj);
        _fireParticle1 setParticleCircle [0,[0,0,0]];
        _fireParticle1 setParticleRandom [0.1,[0,0,0],[0,0,0],7,0.1,[0,0,0,0.1],1,0];
        _fireParticle1 setParticleParams [["\A3\data_f\ParticleEffects\Universal\Universal_02.p3d",16,15,16,1],"","Billboard",1,0.5,[0,0,0],[0,0,0],15,7,7.9,1,[0.5,0.5,0.1],[[1,1,1,1],[1,1,1,1],[1,1,1,0]],[1],1,0,"","",_playerObj];
        _fireParticle1 setDropInterval 0.1;

        _fireParticle2 = "#particlesource" createVehicleLocal (getPosATL _playerObj);
    	_fireParticle2 setParticleRandom [1,[0.2,0.2,0],[0,0,0],10,0.5,[0,0,0,0.1],1,0];
    	_fireParticle2 setParticleParams [["\A3\data_f\ParticleEffects\Universal\Universal_02.p3d",8,0,40,1],"","Billboard",1,3,[0,0,0],[0,0,0],15,8,7.9,0.1,[1,3,5],[[0.5,0.2,0.2,0],[0,0,0,0.5],[1,1,1,0]],[1],1,0,"","",_playerObj];
    	_fireParticle2 setDropInterval 0.1;

        waitUntil {!(alive _playerObj) || !(_playerObj getVariable ["ga_isOnFire", false])};

        { deleteVehicle _x } forEach [_fireParticle1, _fireParticle2];
    };

    case ("toggleFirehose"): {

        _fireData params [
            ["_hoseStatus", false, [false]],
            ["_cursorObject", objNull, [objNull]]
        ];

        // If hose is off and we want to turn it on
        if !(_hoseStatus) then {

            if (life_firehoseGallons isEqualTo 0) exitWith {["You have no water in your hose, refill at your nearest AFD tempest fuel!"] spawn life_fnc_handleMessage;};
            if (life_firehoseProgress >= 100) exitWith {["You have already completed your duty in putting out the flames. Wait for other personnel to finish their jobs!"] spawn life_fnc_handleMessage; player setVariable ["ga_hoseComplete", true, 2];};

            if (player getVariable ["ga_hoseOn", false]) exitWith {["Your hose is already on!"] spawn life_fnc_handleMessage;};
            player setVariable ["ga_hoseOn", true, true];

            ["You have turned on your fire hose!"] spawn life_fnc_handleMessage;

            [["hoseEffects", [player]], "life_fnc_medicFireClient", ((allPlayers - [allDeadMen]) select {(_x distance player) <= 200})] spawn life_fnc_MP;

            // Create the progress bar
            disableSerialization;
            private _control_group = [] call life_fnc_createProgressBar;
            private _progress = _control_group controlsGroupCtrl 100;
            private _pgText = _control_group controlsGroupCtrl 200;

            // ..
            private _text = "Putting Out Fire...";
            _pgText ctrlSetText format ["%2(%1)...","%", _text];
            _progress progressSetPosition 0.01;
            _success = false;

            private _startPos = getPos player;

            for "_i" from 0 to 1 step 0 do {
                if !(_cursorObject getVariable ["ga_firePriority", true]) exitWith {["Even though this building is on fire, your chief has forced you to turn off your hose because this is not the building you are supposed to be extinguishing"] spawn life_fnc_handleMessage;};
                if ((getPosATL player) distance2D _startPos >= 25) exitWith {["Your hose has automatically shut off, because you were moving!"] spawn life_fnc_handleMessage;};
                if !(alive player) exitWith {["Your hose has automatically shut off, because you died!"] spawn life_fnc_handleMessage;};
                if (life_firehoseProgress >= 100) exitWith {_success = true; life_firehoseProgress = 100; player setVariable ["ga_hoseComplete", true, 2];};
                if !(player getVariable ["ga_hoseOn", false]) exitWith {["Your hose has been stopped!"] spawn life_fnc_handleMessage;};
                if !([getPosATL player, getDir player, 65, getPosATL _cursorObject] call BIS_fnc_inAngleSector) exitWith {["You must aim at the burning building!"] spawn life_fnc_handleMessage;};
                if (life_firehoseGallons <= 0) exitWith {["You have no water left in your hose, refill at your nearest AFD tempest fuel!"] spawn life_fnc_handleMessage; life_firehoseGallons = 0;};

                _progress progressSetPosition (life_firehoseProgress / 100);
                _pgText ctrlSetText format ["%3 (%1%2) Gallons: %4", round life_firehoseProgress, "%", _text, life_firehoseGallons];

                life_firehoseProgress = life_firehoseProgress + 1;
                life_firehoseGallons = life_firehoseGallons - 2;

                uiSleep 2;
            };

            // Close progress bar
            [_control_group] call life_fnc_deleteProgressBar;

            if !(_success) exitWith {player setVariable ["ga_hoseOn", false, true]};

            player setVariable ["ga_hoseOn", false, true];

            if (life_firehoseProgress >= 100) then {
                player setVariable ["ga_hoseComplete", true, 2];
            };

            ["You have finished contributing to taking out the fire. Wait for other medical personnel to finish!"] spawn life_fnc_handleMessage;

            life_firehoseProgress = 100;
        } else {

            ["You have turned off your fire hose!"] spawn life_fnc_handleMessage;

            player setVariable ["ga_hoseOn", false, true];
        };
    };

    // RE'd for everyone near (just water shooting out of a medics water hose)
    case ("hoseEffects"): {

        _fireData params [
            ["_fireFighter", objNull, [objNull]]
        ];

        private _waterPressure = 5;
        private _initalWaterSize = 0.25;
        private _finalWaterSize = 5;

        private _localHoseExit = "Item_Butane_canister" createVehicleLocal [0, 0, 0];
        _localHoseExit hideObject true;
        _localHoseExit attachTo [_fireFighter,[-0.178,0.275,0.941]];
        _localHoseExit setVectorDirAndUp [[0,1,0],[0,0,1]];

        waitUntil {uiSleep 0.1; (_fireFighter getVariable ["ga_hoseOn", false])};

        [_fireFighter, _localHoseExit] spawn{
            params ["_fireFighter", "_localHoseExit"];
            while {(_fireFighter getVariable ["ga_hoseOn", false])} do {
                _localHoseExit say3D ["medicFireHose", 25];
                uiSleep 3.9;
            };
        };

        while {uiSleep 0.0375; alive _fireFighter && !isNull _fireFighter && (_fireFighter getVariable ["ga_hoseOn", false])} do {

            drop [
                ["\A3\data_f\cl_water", 1, 0, 1], // String or Array - If string then the name of the particleShape. And following default values are used:
                "", // Animation name
                "Billboard", // Particle type
                0, // Time period
                3, // Lifetime
                [0, 0, 0], // 3D Array of numbers as relative position to particleSource
                [5, 10, 7], // 3D Array of numbers.
                0, // Rotation velocity
                1050, // Weight
                15, // Volume
                0, // Rubbing
                [_initalWaterSize, _finalWaterSize], // Size - start and end
                [[0.80, 0.90, 1, 0.5], [0.80, 0.90, 1, 0.5]],
                [999],
                0,
                0,
                "",
                "",
                _localHoseExit, // Object attached to
                -80 // Angle
            ];
        };

        deleteVehicle _localHoseExit;
    };

    // Scroll wheeled from an AFD tempest fuel
    case ("fillHose"): {

        if (life_firehoseGallons >= 100) exitWith {["You already have 100 gallons in your hose!"] spawn life_fnc_handleMessage;};
        if (life_action_in_use) exitWith {};

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progress = _control_group controlsGroupCtrl 100;
        private _pgText = _control_group controlsGroupCtrl 200;

        // ..
        private _text = "Refilling Fire Hose...";
        _pgText ctrlSetText format ["%2(%1)...","%", _text];
        _progress progressSetPosition 0.01;
        _success = false;
        private _startPos = getPos player;

        life_action_in_use = true;

        ["Acts_carFixingWheel", 30] spawn life_fnc_handleAnim;

        private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 20};
        [[life_axeObject, "medicFireHoseFill"], "life_fnc_playSound", _toSend] spawn life_fnc_MP;

        [] spawn{
            uiSleep 3;
            while {life_action_in_use} do {
                life_axeObject say3D ["medicFireHoseFill", 15];
                uiSleep 3;
            };
        };

        for "_i" from 0 to 1 step 0 do {

            if (life_firehoseGallons >= 100) exitWith {["Your hose is full with over 100 gallons of water!"] spawn life_fnc_handleMessage;};
            if ((getPosATL player) distance2D _startPos >= 5) exitWith {["Your re-filling has abruptly stopped, because you were moving!"] spawn life_fnc_handleMessage;};
            if !(alive player) exitWith {};
            if (life_firehoseGallons >= 100) exitWith {_success = true;};
            if !(life_action_in_use) exitWith {};

            _progress progressSetPosition (life_firehoseGallons / 100);
            _pgText ctrlSetText format ["%3 (%1 Gallons)", round life_firehoseGallons, "%", _text];

            life_firehoseGallons = life_firehoseGallons + 1;

            uiSleep 0.5;
        };

        player switchMove "";

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        [] spawn life_fnc_handleAnim;
        life_action_in_use = false;
        if !(_success) exitWith {[format ["Re-filling failed, you only have %1 gallons out of max 100 gallons", life_firehoseGallons]] spawn life_fnc_handleMessage};

        ["You now have 100 gallons of water ready for firefighting usage!"] spawn life_fnc_handleMessage;

        life_firehoseGallons = 100;
    };

    // Add action for all AFD medics, enables firefighter
    case ("toggleFirefighter"): {

        _fireData params [
            ["_houseOnFireObjArray", [], []]
        ];
        private _houseOnFireObj = _houseOnFireObjArray select 0;
        _houseOnFireObj setVariable ["ga_firePriority", true, true];
        player setVariable ["ga_hoseComplete", false, 2];


        if ((call life_medicLevel) < 2) exitWith {};

        private _action = ["Do you understand the AFD guidebook rules of being a firefighter and wish to continue?", "AFD Firefighter Division", "Yes", "No"] call BIS_fnc_GUIMessage;
        if !(_action) exitWith {};

        ["medicFireRequest", [_houseOnFireObj, typeOf _houseOnFireObj]] spawn life_fnc_medicFireClient;

        private _nearestSpawnPoint = [
            ["med_spawn_1", "Kavala"],
            ["med_spawn_2", "Pyrgos"],
            ["med_spawn_3", "Athira"],
            ["med_spawn_4", "Sofia Highway Station"],
            ["med_spawn_5", "Air"],
            ["med_spawn_6", "Dump"]
        ];

        private _nearestHQ = [(_nearestSpawnPoint apply {_x select 0}), _houseOnFireObj] call BIS_fnc_nearestPosition;
        private _locationName = (_nearestSpawnPoint param [(_nearestSpawnPoint findIf {_x param [0, ""] isEqualTo _nearestHQ}), []]) param [1, ""];
        private _asy_pos = getMarkerPos _nearestHQ;
        private _preLoadout = getUnitLoadout player;
        private _preSkins = life_uniformBackpack_skins;

        for "_i" from 1 to 5 step 1 do {
            titleText [format ["Redeploying to %1 in %2 seconds...", _locationName, 6 - _i], "PLAIN DOWN"];
            uiSleep 1;
            titleText ["", "PLAIN DOWN"];
        };

        // HandleQuestActions (Search me to find all handlers)
        ["action", "reportfirefighter", 1] spawn life_fnc_handleQuest;


        player setPos _asy_pos;

        private _houseNearestLocation = text (nearestLocations [_houseOnFireObj, ["NameCityCapital", "NameCity", "NameVillage"], 5000] select 0);

        private _loadout = [[],[],[],["U_C_ConstructionCoverall_Red_F",[["ItemMap",1],["SmokeShellRed",2,1],["Chemlight_red",2,1],["Chemlight_yellow",2,1],["SmokeShellYellow",2,1],["SmokeShellGreen",2,1]]],["V_PlateCarrierGL_blk",[]],["B_SCBA_01_F",[]],"H_PilotHelmetHeli_B","G_RegulatorMask_F",["Binocular","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]];
        player setUnitLoadout _loadout;

        [] spawn{
            uiSleep 0.5;
            [uniform player, "setIdx", 48] call life_fnc_clothingTextures;
            [] call life_fnc_giveMedkits;
        };

        private _hoseObject = "Land_RefuelingHose_01_F" createVehicle [0, 0, 0];
        _hoseObject attachTo [player, [-0.143,-0.125,1.139]];
        _hoseObject setVectorDirAndUp [[-0.475,-0.028,-0.879], [0.862,-0.214,-0.459]];

        private _axeObject = "Land_Axe_fire_F" createVehicle [0, 0, 0];
        _axeObject attachTo [player, [0.053,-0.209,1.203]];
        _axeObject setVectorDirAndUp [[-0.953,-0.283,0.108], [-0.285,0.959,-0.002]];

        [[_hoseObject, 1200], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;
        [[_axeObject, 1200], "TON_fnc_setCleanTime", 2] spawn life_fnc_MP;

        if !(isNull life_hoseObject) then {deleteVehicle life_hoseObject};
        if !(isNull life_axeObject) then {deleteVehicle life_axeObject};

        life_axeObject = objNull;
        life_hoseObject = objNull;

        life_isActiveFirefighter = true;

        life_firehoseGallons = 0;
        life_firehoseProgress = 0;
        life_hoseObject = _hoseObject;
        life_axeObject = _axeObject;

        [format ["<t align='center' size='1.5' color='#ff1717'>AFD Dispatch</t><br/><br/>You have been given your gear and have been redeployed. You are tasked to take out the fire near %1. Use your fire hose and the AFD tempest fuel to combat the flames!", _houseNearestLocation], "event"] spawn life_fnc_handleMessage;

        waitUntil {uiSleep 10; !(_houseOnFireObj getVariable ["ga_houseOnFire", false])};

        player setUnitLoadout _preLoadout;
        life_uniformBackpack_skins = _preSkins;
        titleText ["You have been given back your previous loadout", "PLAIN DOWN"];
        [] call life_fnc_hudUpdate;

        life_isActiveFirefighter = false;

        [] spawn{
            uiSleep 0.5;
            [uniform player, "setUniform", ""] call life_fnc_clothingTextures;
            [backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
            [] call life_fnc_hudUpdate;
        };

        { if !(isNull _x) then {deleteVehicle _x}; } forEach [_hoseObject, _axeObject];

        uiSleep 15;
        // if (count SRV_houseOnFire != 0) then {
        //     private _houseNearestLocation = text (nearestLocations [SRV_houseOnFire select 0, ["NameCityCapital", "NameCity", "NameVillage"], 5000] select 0);
        //     [format ["<t align='center' size='1.5' color='#ff1717'>AFD Dispatch</t><br/><br/>Another building near %1 has caught fire and needs firefighters! Sign up as a firefighter at your nearest AFD HQ. The building has been marked on your map.", _houseNearestLocation], "event"] remoteExec ["life_fnc_handleMessage", independent];
        // };
    };


    case ("medicFireRequest"): {
        _fireData params [
            ["_houseOnFireObj", objNull, [objNull]],
            ["_houseType", "", [""]]
        ];

        if (isNull _houseOnFireObj) exitWith {};

        playSound "air_raid";

        private _nearestLocation = text (nearestLocations [_houseOnFireObj, ["NameCityCapital", "NameCity", "NameVillage"], 5000] select 0);

        private _marker = createMarkerLocal [format ["building_fire%1", random 9999], (getPos _houseOnFireObj)];
        _marker setMarkerShapeLocal "ICON";
        _marker setMarkerTypeLocal "mil_pickup";
        _marker setMarkerTextLocal format ["%1 - On Fire", getText (configFile >> "CfgVehicles" >> _houseType >> "displayName")];
        _marker setMarkerColorLocal "ColorOrange";

        [_marker, _houseOnFireObj] spawn{
            params ["_marker", "_houseOnFireObj"];
            waitUntil {uiSleep 10; !(_houseOnFireObj getVariable ["ga_houseOnFire", false])};
            deleteMarker _marker;
        };

        [format ["<t align='center' size='1.5' color='#ff1717'>AFD Dispatch</t><br/><br/>You hear the firestation sirens ringing, whilst gearing up you hear a building near %1 has caught fire! The building has been marked on your map. Quickly rush there to put out the fire!", _nearestLocation]] spawn life_fnc_handleMessage;
    };

    // RE'd from server, pays every fire fighter that put out the flames
    case ("fireFighterPayment"): {

        if ((remoteExecutedOwner isEqualTo clientOwner) && !(isServer)) exitWith {};

        _fireData params [
            ["_paymentFee", -1, [0]],
            ["_homeOwnerUID", "", [""]],
            ["_houseType", "", [""]],
            ["_houseOnFireObj", objNull, [objNull]]
        ];

        if (_paymentFee isEqualTo -1) exitWith {};

        if !(isNull life_hoseObject) then {deleteVehicle life_hoseObject};
        if !(isNull life_axeObject) then {deleteVehicle life_axeObject};

        life_isActiveFirefighter = false;
        life_axeObject = objNull;
        life_hoseObject = objNull;
        life_firehoseGallons = 0;
        life_firehoseProgress = 0;

        life_atmCash = life_atmcash + _paymentFee;
        life_uatmcashCacheC = ((life_atmcash / 2) + 8);

        life_side_exp = life_side_exp + 150;

        private _homeOwner = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _homeOwnerUID}, objNull];
        private _houseName = getText (configFile >> "CfgVehicles" >> _houseType >> "displayName");

        [["-HOUSEFIRE-", player, (profileName), format ["A %1 had its fire extinguished, House Owner UID: %2, House ID: %3, House Pos: %4, Amount Paid to Medic: $%5,", _houseType, _homeOwnerUID, _houseOnFireObj getVariable ["ga_houseID", -1], getPosATL _houseOnFireObj, [_paymentFee] call life_fnc_numberText]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

        if (isNull _homeOwner) then {
            [format ["You were paid $%1 for your courageous firefighting work to this %2", [_paymentFee] call life_fnc_numberText, _houseName], "basic"] spawn life_fnc_handleMessage;
        } else {
            [format ["You were paid $%1 for your courageous firefighting work to %2's %3", [_paymentFee] call life_fnc_numberText, name _homeOwner, _houseName], "basic"] spawn life_fnc_handleMessage;
        };

        ["housefirecompleted", 1] call life_fnc_statArrUpdate;
    };
};
