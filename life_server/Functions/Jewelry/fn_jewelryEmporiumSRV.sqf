// File: fn_jewelryEmporiumSRV.sqf
// Author: Mr. Slick

params [
  ["_caseType", "", [""]],
  ["_jewelryData", [], [[]]]
];

// Time breached, drill started, loading started, can open safe, hope diamond spawned, vehicle spawned, cops required
// SRV_jewelryEmporiumSRV = [-1800, false, false, false, false, objNull, 4];
// publicVariable "SRV_jewelryEmporiumSRV";
// !(SRV_jewelryEmporiumSRV param [0, false])

/*
life_jewerlyEmporium life_jewerlyEmporium
life_jewerlyContainer
life_jewerlySafe
life_jewelryWall
life_jewerlyGarage
*/

life_jewelryEmporiumPoly = [[20696.3,16676.7,0], [20770.9,16628.7,0], [20720.3,16564,0], [20652.4,16624.2,0]];

private _jewelCases = [
    life_jewerlyCase1,
    life_jewerlyCase2,
    life_jewerlyCase3,
    life_jewerlyCase4,
    life_jewerlyCase5,
    life_jewerlyCase6,
    life_jewerlyCase7,
    life_jewerlyCase8,
    life_jewerlyCase9,
    life_jewerlyCase10
];

private _copCount = call life_fnc_copsOnline;
// switch (true), with the 9 case first, or >= 6 shadows it and 9 never matches
private _jewelsPerCase = switch (true) do {
    case (_copCount >= 9): {4};
    case (_copCount >= 6): {3};
    default {2};
};

private _trophyLocations = switch (_jewelsPerCase) do {
    case (2): {[[[-0.047,0.143,0.078], [[-0.801,0.599,0],[0,0,1]]], [[-0.072,0.735,0.076], [[-0.224,0.975,0],[0,0,1]]]]};
    default {[[[-0.047,0.143,0.078], [[-0.801,0.599,0],[0,0,1]]], [[-0.072,0.735,0.076], [[-0.224,0.975,0],[0,0,1]]], [[0.08,-0.41,0.066], [[-0.801,0.599,0],[0,0,1]]]]};
};

private _diamondSpawned = SRV_jewelryEmporiumSRV param [4, false];
private _drillTime = 300; // 300 - 5 minutes to hold out first drill
private _loadingTime = 900; // 900 - 15 minutes to get all the jewels
private _totalJewelryBags = ((count _jewelCases) * _jewelsPerCase);

private _getActiveRobbers = {
    (allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && (getPos _x inPolygon life_jewelryEmporiumPoly) && side _x isEqualTo civilian})
};

private _noRobbers = {
    ((count (allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && (getPos _x inPolygon life_jewelryEmporiumPoly) && side _x isEqualTo civilian})) isEqualTo 0)
};

private _remainingCases = {
    count (_jewelCases select {!(_x getVariable ["ga_jewelCaseLooted", false])})
};

private _getRobbersObjs = {
    params ["_robberPIDs"];
    private _onlineRobbers = allPlayers select {((getPlayerUID _x) in _robberPIDs) && !(isNull _x)};
    _onlineRobbers
};

private _jewelryPayoutMath = {
    params ["_maxQuantity", "_maxBags", "_bagsGrabbed"];
    round((_maxQuantity / _maxBags) * _bagsGrabbed)
};

private _cleanUpJewelry = {
    params [
        ["_objectsArray", [], [[]]], // Objects
        ["_copsStopped", false, [false]],
        ["_robbersWon", false, [false]],
        ["_vehicleDestroyed", false, [false]]
    ];

    private _robbers = allPlayers select {alive _x && (getPos _x inPolygon life_jewelryEmporiumPoly) && side _x isEqualTo civilian && !(_x getVariable ["ga_restrained", false]) && !(_x getVariable ["ga_arrested", false])};
    private _cops = (call life_fnc_eventCops) select {(_x distance (getMarkerPos "Respawn_west") > 800) && ((_x distance getMarkerPos "life_jewerlyEmporium") < 800)};

    // Reward cops
    if (_copsStopped && !_robbersWon) then {
        private _robberCount = count _robbers;
        private _copCount = count _cops;
        private _copPayout = 5000 * _robberCount;

        if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0)) then {
            [2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
            [[0, 1], format ["You received $%1 for stopping the Jewelry Emporium robbery.", [_copPayout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
        };

        {
            [_x, 200, true] remoteExec ["life_fnc_addPrestige", _x];
        } forEach (call life_fnc_eventCops);
    };

    private _waitTime = if (_robbersWon) then {1800} else {0};
    private _cleanUpTime = serverTime;

    "life_jewelryEmporiumMarker" setMarkerText "Jewelry Emporium [Alarm Elevated]";
    "life_jewelryEmporiumMarker" setMarkerColor "ColorWEST";
    "life_jewelryEmporiumMarker" setMarkerAlpha 1;

    if (_copsStopped || _vehicleDestroyed) then {
        life_jewelryWall hideObjectGlobal false;
    } else {
        [] spawn {
            // 5 minutes, matching what the completion message tells the robbers
            uiSleep 300;
            life_jewelryWall hideObjectGlobal false;
        };
    };

    SRV_jewelryEmporiumSRV set [0, serverTime];
    SRV_jewelryEmporiumSRV set [1, false];
    SRV_jewelryEmporiumSRV set [2, false];
    SRV_jewelryEmporiumSRV set [3, false];
    SRV_jewelryEmporiumSRV set [4, false];
    SRV_jewelryEmporiumSRV set [5, objNull];
    publicVariable "SRV_jewelryEmporiumSRV";

    SRV_lastRobbery = serverTime;
    publicVariable "SRV_lastRobbery";

    // Cops stopped
    if (_copsStopped && !_robbersWon) exitWith {
        [format ["The cops have stopped the robbery at the Jewelry Emporium!"], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
        ["initJewelryEmporium", [false, false]] spawn TON_fnc_jewelryEmporiumSRV;

        if (_objectsArray isNotEqualTo []) then {
            {
                if (!(isNil "_x") && !(isNull _x)) then {
                    deleteVehicle _x;
                };
            } forEach _objectsArray;
        };

        SRV_jewelryEmporiumSRV set [5, objNull];
        publicVariable "SRV_jewelryEmporiumSRV";

        [] spawn {
            uiSleep 1800;
            "life_jewelryEmporiumMarker" setMarkerText "Jewelry Emporium";
            "life_jewelryEmporiumMarker" setMarkerColor "ColorWEST";
            "life_jewelryEmporiumMarker" setMarkerAlpha 1;
        };
    };

    if (_vehicleDestroyed) then {
        // Was re-spawning itself here with _vehicleDestroyed still true, re-entering this branch forever
        [format ["The Jewelry Emporium escape vehicle has been destroyed along with the valuables! The event cannot be completed."], "basic"] remoteExec ["life_fnc_handleMessage", [civilian, west]];
    } else {
        [format ["The rebels have escaped with the valuables at the Jewelry Emporium!"], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
    };

    // SRV_jewelryEmporiumSRV set [5, objNull];
    // publicVariable "SRV_jewelryEmporiumSRV";

    // Reset now, not behind the hold below -- SRV_lastRobbery reopens the event after 15 minutes.
    ["initJewelryEmporium", [false, true]] spawn TON_fnc_jewelryEmporiumSRV;

    // Only the elevated-alarm marker waits, the way the cops-stopped branch above does it.
    [_cleanUpTime, _waitTime] spawn {
        params ["_cleanUpTime", "_waitTime"];
        waitUntil {uiSleep 5; (_cleanUpTime < serverTime - _waitTime)};

        "life_jewelryEmporiumMarker" setMarkerText "Jewelry Emporium";
        "life_jewelryEmporiumMarker" setMarkerColor "ColorWEST";
        "life_jewelryEmporiumMarker" setMarkerAlpha 1;
    };
};

switch (_caseType) do {

    case ("initJewelryEmporium"): {
        _jewelryData params [
            ["_missionStart", false, [false]],
            ["_robbersWon", false, [false]]
        ];

        {
            _x setVariable ["ga_jewelCaseLooted", false, true];
            _x hideObjectGlobal false;
            _x lockInventory true;
        } forEach _jewelCases;

        // Reset so the "last case is a guaranteed Hope Diamond" rule can fire on every robbery, not just the first since restart
        life_jewelryBrokenCases = 0;

        if (_missionStart) then {
            "life_jewelryEmporiumMarker" setMarkerText "Jewelry Emporium";
            "life_jewelryEmporiumMarker" setMarkerColor "ColorWEST";
            "life_jewelryEmporiumMarker" setMarkerAlpha 1;

            // Lockup emporium
            {
                private _door = _x;
                { _door animate [_x, 0]; } forEach (animationNames _door);

                _door animate ["door_1_rot", 0];
                _door setVariable ["bis_disabled_Door_1", 1, true];
            } forEach [life_jewerlyEmporium, life_jewerlyEmporiumDoor1];
        } else {
            if !(_robbersWon) then {
                [format ["The Jewelry Emporium is no longer tracking unauthorized breachers within the compound!"], "copalert"] remoteExec ["life_fnc_handleMessage", west];
            };

            // Delete spawned objects
            private _toDeleteObjects = (nearestObjects [(getPosATL life_jewerlyEmporium), ["Coffin_02_BasePlate_US_F", "Land_Trophy_01_gold_F"], 35]);
            { deleteVehicle _x; } forEach _toDeleteObjects;

            [] spawn {
                uiSleep 15;
                ["All doors will close and lock at the Jewelry Emporium in 3 minutes!"] remoteExec ["life_fnc_handleMessage", (allPlayers select {getPos _x in life_jewelryEmporiumPoly})];
                uiSleep 180;

                // Lockup emporium
                {
                    private _door = _x;
                    { _door animate [_x, 0]; } forEach (animationNames _door);

                    _door animate ["door_1_rot", 0];
                    _door setVariable ["bis_disabled_Door_1", 1, true];
                } forEach [life_jewerlyEmporium, life_jewerlyEmporiumDoor1];
            };
        };
    };

    case ("robberyStarted"): {
        _jewelryData params [
            ["_playerObj", objNull, [objNull]]
        ];

        if ([] call life_fnc_activeFederalEvent) exitWith {};
        if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {};
        // Re-validated here too -- the cop requirement was previously only checked client side
        if !([SRV_jewelryEmporiumSRV select 6, false, false] call life_fnc_policeRequired) exitWith {};

        private _robbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && (getPos _x inPolygon life_jewelryEmporiumPoly) && side _x isEqualTo civilian};
        private _robberPIDs = (allPlayers select {alive _x && (getPos _x inPolygon life_jewelryEmporiumPoly) && side _x isEqualTo civilian}) apply {getPlayerUID _x};
        private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
        // private _drillAlarm = createSoundSource ["Sound_Alarm", getPosATL life_jewerlyEmporium, [], 0];
        private _initalDrillStarted = serverTime;

        // MISSING CHARGE
        // {[76, _x] spawn TON_fnc_wantedAdd} forEach _robbers;
        [objNull, 7] spawn TON_fnc_requestSwat;

        format ["-FEDEVENT- -LOGGED(%1)- Jewelry Emporium Drill Started. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

        // Breach has started
        SRV_jewelryEmporiumSRV set [0, serverTime]; // Time breached
        SRV_jewelryEmporiumSRV set [1, true];       // drill started
        publicVariable "SRV_jewelryEmporiumSRV";

        // Community Event
        ["activate"] spawn TON_fnc_communityEvent;

        // Setting marker
        "life_jewelryEmporiumMarker" setMarkerText "Jewelry Emporium [Alarm Active]";
        "life_jewelryEmporiumMarker" setMarkerColor "ColorRed";
        "life_jewelryEmporiumMarker" setMarkerAlpha 1;

        // Spawning drill object
        private _drillObj = "Land_DrillAku_F" createVehicle [0, 0, 0];
        _drillObj enableSimulationGlobal false;
        _drillObj setDir 171.526;
        _drillObj setPosATL [20686.52,16631.55,1.95];
        _drillObj setVariable ["ga_owner", _robbers param [0, objNull], true];
        _drillObj setVariable ["emporiumDrill", true, true];

        // Messages to players
        [format ["The Jewelry Emporium alarms have been set off!"], "copalert"] remoteExec ["life_fnc_handleMessage", west];
        ["Your team has started drilling the Jewelry Emporium door! Be careful of using the garage, once the door is opened your escape vehicle will be available in the garage.", "jewelrob_first"] remoteExec ["life_fnc_handleMessage", _robbers];

        // Wait 5 minutes for the drill to finish
        waitUntil {uiSleep 10; (_initalDrillStarted < serverTime - _drillTime) || (call _noRobbers)};
        if (call _noRobbers) exitWith {
            [[_drillObj], true] spawn _cleanUpJewelry;
        };
        deleteVehicle _drillObj;

        // Open the emporium doors
        life_jewerlyEmporium setVariable ["bis_disabled_Door_1", 0, true];
        life_jewerlyEmporium animate ["door_1_rot", 1];
        life_jewerlyEmporiumDoor1 setVariable ["bis_disabled_Door_1", 0, true];
        life_jewerlyEmporiumDoor1 animate ["door_1_rot", 1];

        // Messages to players
        [format ["The Jewelry Emporium alarms have been activated!"], "copalert"] remoteExec ["life_fnc_handleMessage", west];
        ["Break and empty the Jewelry Cases on the counters! Take the trophies to collect the loot (scroll wheel). There is an Armed Qilin in the garage for you to use for your escape, load the goods in to the Qilin.", "jewelrob_second"] remoteExec ["life_fnc_handleMessage", _robbers];

        // Loading has started
        SRV_jewelryEmporiumSRV set [2, true];       // Loading started
        publicVariable "SRV_jewelryEmporiumSRV";

        private _doorOpenedTime = serverTime;
        uiSleep 5;

        ["The Qilin (Minigun) will be appearing in the garage now!", "warning"] remoteExec ["life_fnc_handleMessage", _robbers];

        //Update Robbers & Set Variables again if new folks joined.
        _robberPIDs = ((allPlayers select {alive _x && (getPos _x inPolygon life_jewelryEmporiumPoly) && side _x isEqualTo civilian}) apply {getPlayerUID _x});
        _robbers = [_robberPIDs] call _getRobbersObjs;
        _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
        private _vehicleSpawned = serverTime;

        // Spawn getaway vehicle
        private _vehicle = createVehicle ["O_T_LSV_02_armed_F", [random(300), random(300), 1000], [], 7, "CAN_COLLIDE"];
        waitUntil {uiSleep 0.1; !isNil "_vehicle" && {!isNull _vehicle}};

        life_jewerlyContainer = _vehicle;

        // Spawn it level and shielded while it settles
        _vehicle allowDamage false;
        _vehicle setVectorDirAndUp [[sin 37.6724, cos 37.6724, 0], [0, 0, 1]];
        _vehicle setPosATL [20707.3, 16614.9, 2.2];

        clearWeaponCargoGlobal _vehicle;
        clearMagazineCargoGlobal _vehicle;
        clearBackpackCargoGlobal _vehicle;
        clearItemCargoGlobal _vehicle;

        _vehicle enableRopeAttach false;
        _vehicle addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
        _vehicle setVariable ["ga_vehOwners", [["76561198990000001", "Asylum Jewelry"]], true];
        _vehicle setVariable ["ga_canChop", false, true];
        _vehicle setVariable ["ga_mods", [1, 3, 2, 7, 0, 0, 0, 0, 0], true];
        _vehicle setVariable ["ga_side", "civ", true];
        _vehicle setVariable ["ga_vcap", 400, true];
        _vehicle setVariable ["ga_defaultMass", getMass _vehicle, true];
        _vehicle setVariable ["ga_jewelryCar", true, true];
        _vehicle setVariable ["ga_invDisable", true, true];
        _vehicle setVariable ["ga_nitro", 5, true];

        // Let it come to rest on the floor before damage is live again
        [_vehicle] spawn {
            params ["_vehicle"];
            uiSleep 3;
            if !(isNull _vehicle) then {_vehicle allowDamage true;};
        };

        _robbers = (_robbers select {!isNull _x});
        private _robberKeychain = _robbers apply {[getPlayerUID _x, name _x]};
        _vehicle setVariable ["ga_vehOwners", _robberKeychain, true];
        [_vehicle, selectRandom _robbers] remoteExec ["life_fnc_addVehicle2Chain", _robbers];

        for "_i" from 0 to 4 do {
            _vehicle setObjectMaterialGlobal [_i, "images\rvmat\Cyan_Pearlecent.rvmat"];
            _vehicle setObjectTextureGlobal [_i, "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"]
        };

        SRV_jewelryEmporiumSRV set [0, serverTime];     // Time breached
        SRV_jewelryEmporiumSRV set [5, _vehicle];       // vehicle object
        // Climbs by 1 per breach, capped at 8.
        private _newCopsRequiredNumber = SRV_jewelryEmporiumSRV select 6;
        if ((SRV_jewelryEmporiumSRV select 6) < 8) then {
            _newCopsRequiredNumber = _newCopsRequiredNumber + 1;
        };
        SRV_jewelryEmporiumSRV set [6, _newCopsRequiredNumber];
        publicVariable "SRV_jewelryEmporiumSRV";

        // Wait conditions
        // Wait 15 minutes, or until every bag is loaded, or the robbers are gone, or the vehicle is destroyed
        waitUntil {uiSleep 10; ((_doorOpenedTime < serverTime - _loadingTime) || (call _noRobbers)|| ((life_jewerlyContainer getVariable ["ga_jewelContainerItems", 0]) >= _totalJewelryBags) || !(alive life_jewerlyContainer))};
        if (isNull life_jewerlyContainer || !(alive life_jewerlyContainer)) exitWith {
            [[], false, false, true] spawn _cleanUpJewelry;
        };

        if (call _noRobbers) exitWith {
            [[], true] spawn _cleanUpJewelry;
        };

        ["robberyCompleted", [_robberPIDs]] spawn TON_fnc_jewelryEmporiumSRV;
    };

    case ("robberyCompleted"): {
        _jewelryData params [
            ["_robberPIDs", [], [[]]]
        ];

        // Resolved up front -- the null-vehicle branch below used to reference _robbers before it was assigned
        private _robbers = [_robberPIDs] call _getRobbersObjs;

        if (isNull life_jewerlyContainer) exitWith {
            life_jewerlyContainer = objNull;
            SRV_jewelryEmporiumSRV set [5, objNull]; // vehicle object
            publicVariable "SRV_jewelryEmporiumSRV";
            [[], false, false, true] spawn _cleanUpJewelry;
            ["The escape vehicle was destroyed and the event cannot be finished. If you found the Hope Diamond, you are able to keep that and sell as you please.", "warning"] remoteExec ["life_fnc_handleMessage", _robbers];
            [150, true] remoteExec ["life_fnc_addInfamy", _robbers];

            // Consolation prestige for cops even though the robbers got some infamy out of it
            {
                [_x, 100, true] remoteExec ["life_fnc_addPrestige", _x];
            } forEach (call life_fnc_eventCops);
        };

        // Could use third payout option IE. Load all trophys but fail to load safe in time.
        private _virtualInventory = [[], 0];
        private _virtualWeight = 0;

        // Payout logic
    	private _maxBags = _totalJewelryBags;
        private _storedBagsGrabbedAmount = life_jewerlyContainer getVariable ["ga_jewelContainerItems", 0];
        private _bagsGrabbed = if (_storedBagsGrabbedAmount >= _maxBags) then {_maxBags} else {_storedBagsGrabbedAmount};

        private _calculatedEarnedQuantityForEight = [8, _maxBags, _bagsGrabbed] call _jewelryPayoutMath;
        private _calculatedEarnedQuantityForTen = [10, _maxBags, _bagsGrabbed] call _jewelryPayoutMath;
        private _calculatedEarnedQuantityForSix = [6, _maxBags, _bagsGrabbed] call _jewelryPayoutMath;
        private _calculatedEarnedQuantityForThree = [3, _maxBags, _bagsGrabbed] call _jewelryPayoutMath;

        private _virtualLoot = [
            ["jewelRolex", _calculatedEarnedQuantityForEight],
            ["jewelAP", _calculatedEarnedQuantityForEight],
            ["jewelDiamonds", _calculatedEarnedQuantityForEight],
            ["jewelGoldBag", _calculatedEarnedQuantityForTen],
            ["jewelExoJewels", _calculatedEarnedQuantityForTen],
            ["jewelRing", _calculatedEarnedQuantityForSix],
            ["jewelBling", _calculatedEarnedQuantityForSix]
        ];

        {
            _x params ["_xItem", "_xCount"];
            (_virtualInventory param [0, []]) pushBack [_xItem, _xCount];
            _itemWeight = ["getItemWeight", _xItem] call life_fnc_virtItemCfg;
            _virtualWeight = _virtualWeight + (_itemWeight * _xCount);
        } forEach _virtualLoot;

        _virtualInventory set [1, _virtualWeight];
        life_jewerlyContainer setVariable ["ga_vinv", _virtualInventory, true];
        life_jewerlyContainer setVariable ["ga_invDisable", false, true];

        life_jewelryWall hideObjectGlobal true;

        private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
        ["The Qilin (Minigun) is loaded with the goods and you're set to escape! Take the valuables to the African Warlord along the coastline to sell your stolen goods to. Do it quickly though, the vehicle will self-destruct in 15 minutes. You have 5 minutes to get the Qilin out of the garage before the wall is rebuilt.", "warning"] remoteExec ["life_fnc_handleMessage", _robbers];
        format ["-FEDEVENT- -LOGGED(%1)- Jewelry Emporium Complete. Cops: %2, Robbers: %3. Container Amount: %4", ASY_Server, _copPIDs, _robberPIDs, (life_jewerlyContainer getVariable ["ga_jewelContainerItems", 0])] call A3Log;

	    [life_jewerlyContainer] spawn {
		    private _vehicle = _this select 0;

		    // 840 + 50 + 10 = 900, matching the "15 minutes" the message tells players
		    uiSleep 840;

		    // 1 minute notification
		    if (isNull _vehicle) exitWith {};
		    [[0,1], "This escape vehicle will self destruct in 1 minute."] remoteExec ["life_fnc_broadcast", crew _vehicle];

		    uiSleep 50;

		    // 10 second notification
		    if (isNull _vehicle) exitWith {};
		    [[0,1], "This escape vehicle will self destruct in 10 seconds."] remoteExec ["life_fnc_broadcast", crew _vehicle];

		    uiSleep 10;

		    if !(isNull _vehicle) then {deleteVehicle _vehicle;};
            life_jewerlyContainer = objNull;
            SRV_jewelryEmporiumSRV set [5, objNull]; // vehicle object
            publicVariable "SRV_jewelryEmporiumSRV";
	    };

        ["jewelryscompleted", 1] remoteExec ["life_fnc_statArrUpdate", _robbers];
        [400, true] remoteExec ["life_fnc_addInfamy", _robbers];

        // Consolation prestige for cops even though the robbery was completed
        {
            [_x, 100, true] remoteExec ["life_fnc_addPrestige", _x];
        } forEach (call life_fnc_eventCops);
        // _robbersWon so the elevated-alarm marker holds for 30 minutes -- was omitted before, flagging a win as "not won"
        [[], false, true] spawn _cleanUpJewelry;
    };

    // Counted server side, not client side -- life_jewerlyContainer is objNull on clients, so the old count never left the machine
    case ("loadContainer"): {
        _jewelryData params [
            ["_vehicle", objNull, [objNull]],
            ["_amount", 0, [0]],
            ["_playerObj", objNull, [objNull]]
        ];

        // The sender is whoever remoteExec'd this, not whoever the payload names.
        if (!isRemoteExecuted || {isNull _playerObj} || {(owner _playerObj) isNotEqualTo remoteExecutedOwner}) exitWith {};

        // Only the live escape vehicle, and only while the loading phase is open.
        if !(SRV_jewelryEmporiumSRV param [2, false]) exitWith {};
        if (isNull _vehicle || {!(_vehicle isEqualTo life_jewerlyContainer)}) exitWith {};
        if !(_vehicle getVariable ["ga_jewelryCar", false]) exitWith {};

        // At the vehicle, not merely in the compound -- a scroll action reaches about 5m.
        if !(alive _playerObj && {side _playerObj isEqualTo civilian} && {(_playerObj distance _vehicle) < 15}) exitWith {};

        // A client can only ever be adding bags it just took out of its own inventory.
        if (_amount < 1 || {_amount > _totalJewelryBags}) exitWith {};

        private _storedCount = _vehicle getVariable ["ga_jewelContainerItems", 0];
        _vehicle setVariable ["ga_jewelContainerItems", ((_storedCount + _amount) min _totalJewelryBags), true];
    };

    case ("createCase"): {
        _jewelryData params [
            ["_caseObject", objNull, [objNull]]
        ];

        private _robbers = allPlayers select {alive _x && (getPos _x inPolygon life_jewelryEmporiumPoly) && side _x isEqualTo civilian && !(_x getVariable ["ga_restrained", false]) && !(_x getVariable ["ga_arrested", false])};
        private _remainingCases = { count (_jewelCases select {!(_x getVariable ["ga_jewelCaseLooted", false])}) };
        private _hopeDiamondLocation = [[-0.105,-0.842,0.075], [[-0.978,0.207,0],[0,0,1]]];
        private _spawnDiamond = false;
        if (ceil(random 100) < 8 && !_diamondSpawned) then { _spawnDiamond = true; SRV_jewelryEmporiumSRV set [4, true]; };
        if (life_jewelryBrokenCases isEqualTo 9 && !_diamondSpawned) then { _spawnDiamond = true; SRV_jewelryEmporiumSRV set [4, true]; };
        if (_spawnDiamond) then { _trophyLocations pushBack _hopeDiamondLocation; publicVariable "SRV_jewelryEmporiumSRV"; };

        _caseObject setVariable ["ga_jewelCaseLooted", true, true];

        private _caseData = [[vectorDir _caseObject, vectorUp _caseObject], getPosATL _caseObject, getDir _caseObject];

        _caseObject hideObjectGlobal true;

        private _newCase = "Coffin_02_BasePlate_US_F" createVehicle [random(300), random(300), random(300)];
        _newCase enableSimulationGlobal false;
        _newCase allowDamage false;

        _caseData params ["_DirAndUp", "_Pos", "_Dir"];
        _newCase setVectorDirAndUp _DirAndUp;
        _newCase setDir _Dir;
        _newCase setPosATL _Pos;

        {
            _x params ["_xAttach", "_xDirAndUp"];
            _xObject = "Land_Trophy_01_gold_F" createVehicle [random(300), random(300), random(300)];
            _xObject enableSimulationGlobal false;
            _xObject allowDamage false;
            _xObject setVectorDirAndUp _xDirAndUp;
            _xObject setPosATL (ASLToATL (AGLToASL (_newCase modelToWorld _xAttach)));
            _xObject setDir ((getDir _newCase) - 93);
            if (_hopeDiamondLocation isEqualTo _x) then {
                _xObject setVariable ["ga_jewelHopeDiamond", true, true];
            };

            private _xPos = getPosATL _xObject;
            _xPos set [2, ((_xPos param [2, 0]) - 0.075)];
            _xObject setPosATL _xPos;
        } forEach _trophyLocations;

        [_newCase, "jewelryGlass"] remoteExec ["life_fnc_playSound", (allPlayers - [allDeadMen]) select {(_x distance _newCase) <= 10}];
        life_jewelryBrokenCases = life_jewelryBrokenCases + 1;
    };
};