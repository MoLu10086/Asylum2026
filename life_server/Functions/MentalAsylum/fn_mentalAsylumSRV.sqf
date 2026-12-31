// File: fn_mentalAsylumSRV.sqf
// Author: Mr. Slick
// Description: Mental Asylum Federal Event Serverside

params [
    ["_caseType", "", [""]],
    "_mentalData"
];

// Started server time, entrance breached, all laptops hacked, generated keycode string, is remains locked, patient remains object
// SRV_mentalAsylumData = [-2200, false, false, "", true, objNull];


private _thermitePlantTime = 300; // 300 - 5 minutes to plant the thermite
private _thermiteCutTime = 300; // 300 - 5 minutes of waiting for thermite to boom
private _virusHackTime = 600; // 600 - 10 minutes to hack the laptops
private _robbers = allPlayers select {alive _x && (_x distance getMarkerPos "life_mentalHospital") <= 500 && side _x isEqualTo civilian && !(_x getVariable ["ga_restrained", false]) && !(_x getVariable ["ga_arrested", false])};

private _areAllLaptopsHacked = {
    private _return = ((life_mentalLaptop1 getVariable ["ga_mentalLaptopHacked", false]) && (life_mentalLaptop2 getVariable ["ga_mentalLaptopHacked", false]) && (life_mentalLaptop3 getVariable ["ga_mentalLaptopHacked", false]) && (life_mentalLaptop4 getVariable ["ga_mentalLaptopHacked", false]) && (life_mentalLaptop5 getVariable ["ga_mentalLaptopHacked", false]));
    _return
};

private _cleanUpAsylum = {
    params [
        ["_markersArray", [], [[]]], // Strings of markers
        ["_objectsArray", [], [[]]], // Objects
        ["_copsStopped", false, [false]],
        ["_robbersWon", false, [false]],
       // ["_mentalTabletObj", objNull, [objNull]],
        ["_tempestDevice", objNull, [objNull]],
        ["_robberPIDs", [], [[]]]
    ];

    // Reward cops for their job stopping the thermite / hacking of laptops
    if (_copsStopped && !_robbersWon) then {
        // Reward cops
        private _cops = (call life_fnc_eventCops) select {(_x distance (getMarkerPos "Respawn_west") > 800) && ((_x distance getMarkerPos "life_mentalHospital") < 2000)};
        private _robberCount = count _robbers;
        private _copCount = count _cops;
        private _copPayout = 10000 * _robberCount; // * _robberCount * _copCount;

        if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0)) then {
          [2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
          [[0, 1], format ["You received $%1 for stopping the Mental Asylum breach.", [_copPayout / _copCount] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
        };

        {
            [_x, 150, true] remoteExec ["life_fnc_addPrestige", _x];
        } forEach (call life_fnc_eventCops);
    };

    // Objects that should be hidden
    private _toHideObjects = [
        life_mentalTrolleyFront,
        life_mentalTrolleyBack,
        life_mentalGate1, // Back wall
        life_mentalGate2, // Hotel front door bomb
        life_mentalGate3 // Front gate
    ];

    "life_mentalHospital" setMarkerTextLocal "Mental Asylum - Elevated Security";
    "life_mentalHospital" setMarkerColorLocal "ColorWEST";
    "life_mentalHospital" setMarkerAlpha 1;

    "life_mentalHospitalDefense" setMarkerTextLocal "Main Frame [Elevated Security]";
    "life_mentalHospitalDefense" setMarkerColorLocal "ColorWEST";
    "life_mentalHospitalDefense" setMarkerAlpha 1;

    // Cops stopped
    if !(_robbersWon) exitWith {
        // locking doors n stuff
        ["initMentalAsylum", [false, false]] spawn TON_fnc_mentalAsylumSRV;

        // Resetting all mentaldata variables
        SRV_mentalAsylumData set [0, serverTime]; // Breached server time
        SRV_mentalAsylumData set [1, false]; // entrance breached
        SRV_mentalAsylumData set [2, false]; // Laptops hacked
        SRV_mentalAsylumData set [3, ""]; // keycode string
        SRV_mentalAsylumData set [4, true]; // is remains locked
        SRV_mentalAsylumData set [5, objNull]; // reamins obj
        publicVariable "SRV_mentalAsylumData";

        // Setting last robbery data
        SRV_lastRobbery = serverTime;
        publicVariable "SRV_lastRobbery";

        // unhide gates
        { _x hideObjectGlobal false } forEach _toHideObjects;

        // Additional objects to hide, passed along the function
        if (_objectsArray isNotEqualTo []) then {
        {
          if (!(isNil "_x") && !(isNull _x)) then {
              deleteVehicle _x;
          };
        } forEach _objectsArray;
        };

        // Something with markers?
        if (_markersArray isNotEqualTo []) then {
        {  deleteMarker _x } forEach _markersArray;
        };

        // Set the mental online after 45 minutes
        uiSleep 2700;

        "life_mentalHospital" setMarkerTextLocal "Mental Asylum";
        "life_mentalHospital" setMarkerColorLocal "ColorWEST";
        "life_mentalHospital" setMarkerAlpha 1;

        "life_mentalHospitalDefense" setMarkerTextLocal "Main Frame [Online]";
        "life_mentalHospitalDefense" setMarkerColorLocal "ColorWEST";
        "life_mentalHospitalDefense" setMarkerAlpha 1;
    };

    // notification for bury by cops
    // [_mentalTabletObj, _robberPIDs] spawn {
    //   params ['_mentalTabletObj', '_robberPIDs'];
    //   private _onlineRobbers = allPlayers select {((getPlayerUID _x) in _robberPIDs) && !(isNull _x)};
    //   while {!(isNull _mentalTabletObj)} do {
    //       if (_mentalTabletObj getVariable ["ga_buryInProgress", -1] != -1) then {
    //         ["The tomb of the patient remains is currently being burried! Rush there before its too late!", "shortwarning"] remoteExec ["life_fnc_handleMessage", _onlineRobbers];
    //         ["Your faction is currently digging a hole for the patient remains", "shortwarning"] remoteExec ["life_fnc_handleMessage", west];
    //         uiSleep 80;
    //       };
    //       uiSleep 10;
    //   };
    // };

    // patient remains logic
    // private _buryTime =  300;
    private _waitTime = if (_robbersWon) then {600} else {0};
    private _cleanUpTime = serverTime;

    // old bury code
    // waitUntil {uiSleep 5; ((_mentalTabletObj getVariable ["ga_mentalUnlockedTomb", false]) && (_cleanUpTime < serverTime - _waitTime)) || (_cleanUpTime < serverTime - _waitTime) ||  ((_mentalTabletObj getVariable ["ga_buryInProgress", -1] < serverTime - _buryTime) && (_mentalTabletObj getVariable ["ga_buryInProgress", -1] != -1))};

    // Wait until remains have been unlocked and 10 minutes has passed, or 10 minutes has passed
    waitUntil {uiSleep 5; ((life_mentalTabletObj getVariable ["ga_mentalUnlockedTomb", false]) && (_cleanUpTime < serverTime - _waitTime)) || (_cleanUpTime < serverTime - _waitTime)};

    deleteMarker "life_mentalHospitalPatient";

    // locking doors n stuff
    ["initMentalAsylum", [false, true]] spawn TON_fnc_mentalAsylumSRV;

    SRV_mentalAsylumData set [0, serverTime]; // Breached server time
    SRV_mentalAsylumData set [1, false]; // entrance breached
    SRV_mentalAsylumData set [2, false]; // Laptops hacked
    SRV_mentalAsylumData set [3, ""]; // keycode string
    SRV_mentalAsylumData set [4, true]; // is remains locked
    SRV_mentalAsylumData set [5, objNull]; // reamins obj
    private _newCopsRequiredNumber = SRV_mentalAsylumData select 6;
    if ((SRV_mentalAsylumData select 6) < 8) then {
    _newCopsRequiredNumber = _newCopsRequiredNumber + 1;
    };
    SRV_mentalAsylumData set [6, _newCopsRequiredNumber]; // cops required
    publicVariable "SRV_mentalAsylumData";

    SRV_lastRobbery = serverTime;
    publicVariable "SRV_lastRobbery";

    // unhiding stuff
    { _x hideObjectGlobal false } forEach _toHideObjects;

    // delete tempest if remains still locked
    if !(life_mentalTabletObj getVariable ["ga_mentalUnlockedTomb", false]) then {
        if !(isNull _tempestDevice) then {
            deleteVehicle _tempestDevice;
        };
    };

    // delete stuff that passed to this function
    if (_objectsArray isNotEqualTo []) then {
        {
            if (!(isNil "_x") && !(isNull _x)) then {
                deleteVehicle _x;
            };
        } forEach _objectsArray;
    };

    // removing markers
    if (_markersArray isNotEqualTo []) then {
        {  deleteMarker _x } forEach _markersArray;
    };
};

private _spawnGoldbar = {
    private _barsSpawned = profileNameSpace getVariable ["serv_hospital_bars", 1];
    private _maxGoldBars = 15;

    if (_barsSpawned < 8) then {
        profileNameSpace setVariable ["serv_hospital_bars", 8];
    };

    for "_i" from 0 to 1 step 0 do {
        private _totalGoldCount = profileNameSpace getVariable ["serv_hospital_bars", 1];
        if (_totalGoldCount < _maxGoldBars) then {
            uiSleep ((2 + (random 2)) * 60);
            private _goldCount = if ((ceil (random 5)) isEqualTo 1) then {2} else {1};

            private _barsSpawned = profileNameSpace getVariable ["serv_hospital_bars", 1];
            profileNameSpace setVariable ["serv_hospital_bars", _barsSpawned + _goldCount];
        } else {
            uiSleep (3 * 60);
        };
    };
};

switch (_caseType) do {

  // Spawned on mission start and cleanup
  case ("initMentalAsylum"): {

    _mentalData params [
      ["_missionStart", false, [false]],
      ["_robbersWon", false, [false]]
    ];

    //(nearestObjects [(getMarkerPos "life_mentalHospital"), ["Land_Hotel_02_F"], 150]) params ["_mentalHospital"];
    //(nearestObjects [(getMarkerPos "life_mentalHospital"), ["Land_OrthodoxChurch_03_F"], 150]) params ["_mentalChurchObj"];

    if (_missionStart) then {
        "life_mentalHospital" setMarkerColorLocal "ColorWEST";
        "life_mentalHospital" setMarkerTextLocal "Mental Asylum";
        "life_mentalHospital" setMarkerAlpha 1;

        [] spawn _spawnGoldbar;

        // private _smokeStack = (nearestObjects [[7203.04,17794.2,0], ["Land_Smokestack_01_factory_F"], 50]) param [0, objnull];
        // [_smokeStack, "mentalAsylumSmokeStack"] spawn TON_fnc_srvObjectMonitor;
    } else {
        [format ["The Mental Asylum is no longer tracking unauthorized breachers within the compound!"], "copalert"] remoteExec ["life_fnc_handleMessage", west];
    };

    // Lock gates after 5 minutes
    if !(_missionStart) then {
        [life_mentalHospital, life_mentalChurch_object, _robbersWon] spawn {
            params ["_mentalHospital", "_robbersWon"];

            if !(_robbersWon) then {
                uiSleep 15;

                ["All gates and doors will close and lock at the Mental Asylum in 5 minutes!"] remoteExec ["life_fnc_handleMessage", (allPlayers select {_x distance life_mentalHospital<= 300})];

                uiSleep 300;
            };

            // lockup church
            private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf life_mentalChurch_object) >> "numberOfDoors");
            for "_i" from 1 to _numberOfDoors do {
              life_mentalChurch_object animate [format ["door_%1_rot", _i], 0];
              life_mentalChurch_object setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
            };

            // Lockup hotel

          { life_mentalHospital animate [_x, 0] } forEach (animationNames life_mentalHospital);
            life_mentalHospital setVariable ["bis_disabled_Door_1", 1, true];

            { life_mentalGate3 animate [_x, 0] } forEach (animationNames life_mentalGate3);
            life_mentalGate3 setVariable ["bis_disabled_Door_1", 1, true];
        };
    } else {
        // lockup church
          { life_mentalHospital animate [_x, 0] } forEach (animationNames life_mentalHospital);
            life_mentalHospital setVariable ["bis_disabled_Door_1", 1, true];

            { life_mentalGate3 animate [_x, 0] } forEach (animationNames life_mentalGate3);
            life_mentalGate3 setVariable ["bis_disabled_Door_1", 1, true];
    };

    { _x setVariable ["ga_mentalLaptopHacked", false, true] } forEach [life_mentalLaptop1, life_mentalLaptop2, life_mentalLaptop3, life_mentalLaptop4, life_mentalLaptop5];

    life_mentalLaptopFrontDoor setVariable ["ga_mentalThermiteStarted", false, true];
    life_mentalLaptopFrontDoor setVariable ["ga_mentalThermiteEnded", false, true];

    life_mentalLaptopCop setVariable ["ga_mentalFirewallActive", true, true];
  };

  // Inital breach of the robbery, gates are breached, wait until main frame is hacked, then wait for all 5 laptops to continue
  case ("mentalAsylumBreached"): {

    _mentalData params [
      ["_playerObj", objNull, [objNull]]
    ];

    if (isNull _playerObj) exitWith {};

    private _mentalLocation = getMarkerPos "life_mentalHospital";
    private _robbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && _x distance (getMarkerPos "life_mentalHospital") <= 225 && side _x isEqualTo civilian};
    private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "life_mentalHospital") <= 225 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
    private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
    private _breachAlarm = createSoundSource ["Sound_Alarm", getPosATL life_mentalHospital, [], 0];
    private _initalBreachStarted = serverTime;

    // Create scripted charge at all gates
    {
        private _scriptedCharge = "ModuleExplosive_DemoCharge_F" createVehicle (getPosATL _x);
        _scriptedCharge setDamage 1;
        uiSleep 0.25;
    } forEach [life_mentalTrolleyFront, life_mentalTrolleyBack];

    { _x hideObjectGlobal true } forEach [life_mentalTrolleyFront, life_mentalTrolleyBack, life_mentalGate1];

    life_mentalGate3 setVariable ["bis_disabled_Door_1", 0, true];
    { life_mentalGate3 animate [_x, 1] } forEach (animationNames life_mentalGate3);

    [format ["The Mental Asylum has been breached by rebel terrorist!"], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
    [format ["The Mental Asylum has been breached! Find the mainframe laptop and stop the breach!"], "copalert"] remoteExec ["life_fnc_handleMessage", west];
    ["Breach The Mental Asylum Front Door!", "mentalrob_first"] remoteExec ["life_fnc_handleMessage", _robbers];

    ["mentalasylumbreached", 1] remoteExec ["life_fnc_statArrUpdate", _robbers];

    // MISSING CHARGE
    // {[74, _x] spawn TON_fnc_wantedAdd} forEach _robbers;
    [objNull, 6] spawn TON_fnc_requestSwat;

    format ["-FEDEVENT- -LOGGED(%1)- Mental Asylum Gate Breached. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;

    // Breach has started
    SRV_mentalAsylumData set [0, serverTime];
    SRV_mentalAsylumData set [1, true];
    publicVariable "SRV_mentalAsylumData";

    // Community Event
    ["activate"] spawn TON_fnc_communityEvent;

    "life_mentalHospital" setMarkerColorLocal "ColorRed";
    "life_mentalHospital" setMarkerAlpha 1;

    "life_mentalHospitalDefense" setMarkerTextLocal "Main Frame [Under Attack]";
    "life_mentalHospitalDefense" setMarkerColorLocal "ColorRed";
    "life_mentalHospitalDefense" setMarkerAlpha 1;

    life_mentalLaptopCop setVariable ["ga_mentalFirewallActive", false, true];

    // Wait until player has started the thermite breach or 5 minutes have passed or cops stopped robbery
    waitUntil {uiSleep 10; ((life_mentalLaptopFrontDoor getVariable ["ga_mentalThermiteStarted", false]) || (_initalBreachStarted < serverTime - _thermitePlantTime) || (life_mentalLaptopCop getVariable ["ga_mentalFirewallActive", false])) };

    // Cops disabled before inital upload finished
    if (life_mentalLaptopCop getVariable ["ga_mentalFirewallActive", false]) exitWith {
      [format ["The cops have disabled the thermite charge at the Mental Asylum!"], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
      [format ["The cops have disabled the thermite charge at the Mental Asylum"], "copalert"] remoteExec ["life_fnc_handleMessage", west];

      [[], [_breachAlarm], true] spawn _cleanUpAsylum;
    };

    if (life_mentalLaptopFrontDoor getVariable ["ga_mentalThermiteStarted", false]) then {
        private _toSend = (allPlayers - [allDeadMen]) select {(_x distance life_mentalGate2) <= 1200};
        ["thermiteEffects", [life_mentalGate2]] remoteExec ["life_fnc_mentalAsylum", _toSend];
    };

    // After thermite has started, wait 5 minutes or cops stopped
    waitUntil {uiSleep 10; (_initalBreachStarted < serverTime - _thermiteCutTime) || (life_mentalLaptopCop getVariable ["ga_mentalFirewallActive", false]) };

    // Cops disabled before thermite could explode
    if (life_mentalLaptopCop getVariable ["ga_mentalFirewallActive", false]) exitWith {
        [format ["The cops have disabled the thermite charge in time at the Mental Asylum!"], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
        [format ["The cops have disabled the thermite charge in time at the Mental Asylum"], "copalert"] remoteExec ["life_fnc_handleMessage", west];

      [[], [_breachAlarm], true] spawn _cleanUpAsylum;
    };

    if !(life_mentalLaptopFrontDoor getVariable ["ga_mentalThermiteStarted", false]) exitWith {
        [format ["The thermite charge wasn't primed in time at the Mental Asylum! The robbery has failed!"], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
        [format ["The thermite charge wasn't primed in time at the Mental Asylum! The robbery has failed!"], "copalert"] remoteExec ["life_fnc_handleMessage", west];
        [[], [_breachAlarm]] spawn _cleanUpAsylum;
    };

    "life_mentalHospitalDefense" setMarkerTextLocal "Main Frame [Breached]";
    "life_mentalHospitalDefense" setMarkerColorLocal "ColorWEST";
    "life_mentalHospitalDefense" setMarkerAlpha 1;

    // Scripted thermite charge
    private _scriptedCharge = "ModuleExplosive_DemoCharge_F" createVehicle (getPosATL life_mentalGate2);
    private _toSend = (allPlayers - [allDeadMen]) select {(_x distance life_mentalGate2) <= 250};

    ["The front door will be blown up in 10 seconds, get into cover!", "basic"] remoteExec ["life_fnc_handleMessage", _toSend];
    [life_mentalGate2, "bombarm"] remoteExec ["life_fnc_playSound", _toSend];

    life_mentalGate2 hideObjectGlobal true;

    uiSleep 7;

    life_mentalLaptopFrontDoor setVariable ["ga_mentalThermiteEnded", true, true];

    uiSleep 3;

    _scriptedCharge setDamage 1;

    // Unlock doors
    { life_mentalHospital animate [_x, 1] } forEach (animationNames life_mentalHospital);

    // Have 10 minutes to upload the virus to each laptop, then 10 mintues while it uploads
    private _secondVirusUpload = serverTime;

    ["Disable All Mainframe Laptops!", "mentalrob_second"] remoteExec ["life_fnc_handleMessage", _robbers];
    [format ["The Mental Asylum's front door has blown open. You have 10 minutes to stop the robbers from corrupting the mainframe!"], "copalert"] remoteExec ["life_fnc_handleMessage", west];

    // Wait until all laptops are hacked and 10 minutes has passed. time has passed and cops stopped hack
    waitUntil {uiSleep 10; ((_secondVirusUpload < serverTime - _virusHackTime) && (call _areAllLaptopsHacked)) || (_secondVirusUpload < serverTime - _virusHackTime) || (life_mentalLaptopCop getVariable ["ga_mentalFirewallActive", false]) };

    // Didn't hack all the laptops in time
    if ((_secondVirusUpload < serverTime - _virusHackTime) && !(call _areAllLaptopsHacked)) exitWith {
      [format ["The 5 laptops weren't hacked in time, the robbery has failed in result!"], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
      [format ["The 5 laptops weren't hacked in time, the robbery has failed in result!"], "copalert"] remoteExec ["life_fnc_handleMessage", west];

      [[], [_breachAlarm]] spawn _cleanUpAsylum;
    };

    // Cops disabled in time
    if (life_mentalLaptopCop getVariable ["ga_mentalFirewallActive", false]) exitWith {
      [format ["The cops have disabled the virus upload in time at the Mental Asylum!"], "basic"] remoteExec ["life_fnc_handleMessage", civilian];
      [format ["The cops have disabled the virus upload in time at the Mental Asylum"], "copalert"] remoteExec ["life_fnc_handleMessage", west];

      [[], [_breachAlarm], true] spawn _cleanUpAsylum;
    };

    // 10 minutes have surpassed and all laptops were hacked, continue to make patient remains
    ["mentalAsylumLaptopsHacked", [_mentalLocation, _robbers]] spawn TON_fnc_mentalAsylumSRV;
  };

  case ("mentalAsylumLaptopsHacked"): {

    _mentalData params [
      ["_mentalLocation", [], [[]]],
      ["_lastRobbers", [], [[]]]
    ];

    private _laptopsHackedTime = serverTime;
    private _robbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && _x distance (getMarkerPos "life_mentalHospital") <= 225 && side _x isEqualTo civilian};
    private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos "life_mentalHospital") <= 225 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
    private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
    private _chars = ["A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","1","2","3","4","5","6","7","8","9"] call BIS_fnc_arrayShuffle;
    private _hashString = "";
    for "_i" from 1 to 15 step 1 do {
    	_hashString = format ["%1%2", _hashString, selectRandom _chars];
    };

    // Charge robbers that are new
    {
        if !(_x in _lastRobbers) then {
            // MISSING CHARGE
            // [74, _x] spawn TON_fnc_wantedAdd;
        };
    } forEach _robbers;

    "life_mentalHospitalDefense" setMarkerTextLocal "Main Frame [Compromised]";
    "life_mentalHospitalDefense" setMarkerColorLocal "ColorWEST";
    "life_mentalHospitalDefense" setMarkerAlpha 1;

    SRV_mentalAsylumData set [0, _laptopsHackedTime];
    SRV_mentalAsylumData set [2, true]; // Laptops hacked
    SRV_mentalAsylumData set [3, _hashString]; // For clientside use
    publicVariable "SRV_mentalAsylumData";

    [format ["You have 10 minutes to gather the patient's remains in their tomb, before the tomb closes again! The tomb's keycard code is %1", _hashString], "warning"] remoteExec ["life_fnc_handleMessage", _robbers];
    format ["-FEDEVENT- -LOGGED(%1)- Mental Asylum All Laptops Hacked. Cops: %2, Robbers: %3", ASY_Server, _copPIDs, _robberPIDs] call A3Log;
    [format ["The APD has failed to stop the mainframe corruption and breaching at the Mental Asylum!"], "shortwarning"] remoteExec ["life_fnc_handleMessage", allPlayers];

    [350, true] remoteExec ["life_fnc_addInfamy", _robbers];

    // Consolation prestige for cops even though the laptops were hacked in time
    {
        [_x, 75, true] remoteExec ["life_fnc_addPrestige", _x];
    } forEach (call life_fnc_eventCops);

    // Create objects
    //private _mentalTabletObj = createSimpleObject ["Land_Tablet_01_F", [6572.35,17971.2,3.45901]];
    //_mentalTabletObj setVectorDirAndUp[[0,0,1],[0.15,-1,0]];

    private _mentalLootBox = createVehicle ["VirtualReammoBox_F",[27581.5,23651,0.167364], [], 0, "CAN_COLLIDE"];

    private _mentalRemainsObj = createSimpleObject ["Land_HumanSkeleton_F",[27582.9,23645.3,0.515341]];
    _mentalRemainsObj setDir 351;

    private _tomb = createSimpleObject ["Land_Grave_03_F",[27582.5,23647.4,0.266276]];
    _tomb setDir 351;
    private _spawnedObjects = [_mentalRemainsObj, _mentalLootBox, _tomb];

    // Tempest stuff
    private _tempestDevice = createVehicle["O_Truck_03_device_F",[27582.6,23637.1,0.00134039], [], 0, "CAN_COLLIDE"];
    _tempestDevice enableSimulation false;
    _tempestDevice allowDamage false;
    _tempestDevice setDir 83;
    _tempestDevice setDamage 0;
    _tempestDevice enableSimulation true;


    clearWeaponCargoGlobal _mentalLootBox;
    clearMagazineCargoGlobal _mentalLootBox;
    clearBackpackCargoGlobal _mentalLootBox;
    clearItemCargoGlobal _mentalLootBox;
    _mentalLootBox enableRopeAttach false;

    private _randomLoot = [
    	["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]],		12,
    	["srifle_DMR_03_multicam_F","20Rnd_762x51_Mag", round random [5, 7, 10]],		12,
    	["srifle_DMR_03_tan_F","20Rnd_762x51_Mag", round random [5, 7, 10]],			12,
    	["srifle_DMR_03_woodland_F","20Rnd_762x51_Mag", round random [5, 7, 10]],		12,
    	["srifle_EBR_F","20Rnd_762x51_Mag", round random [5, 7, 10]],					12,
    	["SMG_03C_TR_khaki","50Rnd_570x28_SMG_03", round random [5, 7, 10]],			13,
    	["arifle_MXM_F","30Rnd_65x39_caseless_mag", round random [5, 7, 10]],			12,
    	["LMG_03_F","200Rnd_556x45_Box_F", round random [1, 2, 3]],						7,
    	["launch_RPG7_F","RPG7_F", round random [1, 2, 3]],								4,
    	["V_HarnessOGL_brn", nil, nil],													5,
    	["HandGrenade", nil, nil],														5,
        ["LMG_Zafir_F","150Rnd_762x54_Box", round random [1, 2, 3]],					2,
    	["arifle_RPK12_arid_F","75rnd_762x39_AK12_Arid_Mag_F", round random [1, 2, 3]],	5
    ];

    private _pLoot = [];

    for "_i" from 1 to (selectRandom [3, 5, 7]) do {
    	private _item = selectRandomWeighted _randomLoot;

    	if (("LMG_Zafir_F" in _item && (_pLoot findIf {"LMG_Zafir_F" in _x} isEqualTo -1)) || !("LMG_Zafir_F" in _item)) then {
    		_pLoot append [[_item select 0, 1]];
    		if !(isNil {_item select 1}) then {
    			_pLoot append [[_item select 1, _item select 2]];
    			_pLoot append [["optic_Arco_blk_F", 1]];
    		};
    	};
    };

    { _mentalLootBox addItemCargoGlobal _x; } forEach _pLoot;

    // Init loot
    private _barsSpawned = profileNameSpace getVariable ["serv_hospital_bars", 2];
    private _lootTableV = [
    	["goldbar", floor _barsSpawned],
    	["goldnugget", 3],
      ["lockpick", 40]
    ];

    _mentalLootBox setVariable ["ga_vehOwners", [["76561198990000001", "Asylum"]], true];
    _mentalLootBox setVariable ["ga_vcap", 2000, true];
    _mentalLootBox setVariable ["ga_vinv", [_lootTableV, 2000], true];

    // Wipe saved gold bars and start again
    profileNameSpace setVariable ["serv_hospital_bars", 1];
    // [] spawn _spawnGoldbar;

    { _x allowDamage false } forEach _spawnedObjects;

    life_mentalTabletObj setVariable ["ga_buryInProgress", -1, true];
    life_mentalTabletObj setVariable ["ga_mentalUnlockedTomb", false, true];
    _mentalRemainsObj setVariable ["ga_remainsGathered", false, true];

    private _mentalRemainsPos = getPosATL _mentalRemainsObj;
    _mentalRemainsPos set [2, (_mentalRemainsPos param [2, 0]) + 0.1];
    _mentalRemainsObj setPosATL _mentalRemainsPos;

    //(nearestObjects [(getMarkerPos "life_mentalHospital"), ["Land_OrthodoxChurch_03_F"], 150]) params ["life_mentalChurch_object"];

    private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf life_mentalChurch_object) >> "numberOfDoors");
    for "_i" from 1 to _numberOfDoors do {
      life_mentalChurch_object animate [format ["door_%1_rot", _i], 0];
      life_mentalChurch_object setVariable [format ["bis_disabled_Door_%1", _i], 1, true];
    };

    private _remainSounds1 = createSoundSource ["Sound_SparklesWreck1", (getPosATL _mentalRemainsObj), [], 0];
    private _remainSounds2 = createSoundSource ["Sound_SparklesWreck2", (getPosATL _mentalRemainsObj), [], 0];
    private _spawnedSounds = [_remainSounds1, _remainSounds2];

    ["The tomb of the patient has spawned, you now have 10 minutes to grab the loot and run", "mentalrob_second"] remoteExec ["life_fnc_handleMessage", _robbers];

    SRV_mentalAsylumData set [5, _mentalRemainsObj];
    publicVariable "SRV_mentalAsylumData";

    private _patientRemainsMarker = createMarker ["life_mentalHospitalPatient",  getPos life_mentalChurch_object];
    _patientRemainsMarker setMarkerTypeLocal "mil_dot";
    _patientRemainsMarker setMarkerColorLocal "ColorRed";
    _patientRemainsMarker setMarkerText "Mental Patient Remains";

    // Init tempest
    [_tempestDevice] call life_fnc_clearVehicleAmmo;
    [_tempestDevice, 9999] spawn TON_fnc_setCleanTime;
    clearWeaponCargoGlobal _tempestDevice;
    clearMagazineCargoGlobal _tempestDevice;
    clearBackpackCargoGlobal _tempestDevice;
    clearItemCargoGlobal _tempestDevice;
    _tempestDevice enableRopeAttach false;
    _tempestDevice addEventHandler ["HandleDamage", {_this call life_fnc_handleVehicleDamage;}];
    _tempestDevice setVariable ["ga_vehOwners", [["000000000", "Mental Asylum Truck"]], true];
    _tempestDevice setVariable ["ga_canChop", false, true];
    _tempestDevice setVariable ["ga_mods", [1, 3, 2, 7, 0, 0, 0, 0, 0], true];
    _tempestDevice setVariable ["ga_side", "civ", true];
    _tempestDevice setVariable ["ga_vcap", 3000, true];
    _tempestDevice setVariable ["ga_vinv", [[], 0], true];
    _tempestDevice setVariable ["ga_defaultMass", getMass _tempestDevice, true];
    // _tempestDevice setVariable ["ga_nitro", 5, true];
    _tempestDevice setVariable ["ga_mentalTruck", true, true];

    private _robbers = (_robbers select {!isNull _x});
    private _robberKeychain = _robbers apply {[getPlayerUID _x, name _x]};
    _tempestDevice setVariable ["ga_vehOwners", _robberKeychain, true];
    [_tempestDevice, selectRandom _robbers] remoteExec ["life_fnc_addVehicle2Chain", _robbers];

    for "_i" from 0 to 4 do {
    	_tempestDevice setObjectMaterialGlobal [_i, "images\rvmat\Emerald_pearlecent.rvmat"];
    	_tempestDevice setObjectTextureGlobal [_i, "#(rgb,8,8,3)color(0.1,0.1,0.1,0.08,no)"]
    };

    uiSleep 2;

    [_tempestDevice] spawn {
        params ["_tempestDevice"];
        _tempestDevice allowDamage false;
        _tempestDevice setVariable ["ga_mentalCarLocked",true,true];
        waitUntil {uiSleep 5; (life_mentalTabletObj getVariable ["ga_mentalUnlockedTomb", false]) || (isNull life_mentalTabletObj)};
        if !(isNull _tempestDevice) then {
            _tempestDevice allowDamage true;
            _tempestDevice setVariable ["ga_mentalCarLocked", false,true];
        };
    };

    // Loop messages for robbers
    [_robbers, _hashString, _robberPIDs, life_mentalTabletObj] spawn {
      params ["_robbers", "_hashString", "_robberPIDs"];
      private _robberPIDs = _robbers apply {getPlayerUID _x};
      private _findRobbers = {
          params ["_robberPIDs"];
          private _onlineRobbers = allPlayers select {((getPlayerUID _x) in _robberPIDs) && !(isNull _x)};
          _onlineRobbers
      };

      // While remains not locked
      while {(SRV_mentalAsylumData param [4, false] && !(isNull life_mentalTabletObj))} do {
        [format ["The tomb's keycard code is %1", _hashString], "warning"] remoteExec ["life_fnc_handleMessage", ([_robberPIDs] call _findRobbers)];
        uiSleep (selectRandom [200, 350, 450]);
      };
    };

    [life_mentalChurch_object, life_mentalTabletObj] spawn {
        waitUntil {uiSleep 5; (life_mentalTabletObj getVariable ["ga_mentalUnlockedTomb", false]) || (isNull life_mentalTabletObj)};
        if (isNull life_mentalTabletObj) exitWith {};

        SRV_mentalAsylumData set [4, false];
        publicVariable "SRV_mentalAsylumData";

        { life_mentalChurch_object animate [_x, 1] } forEach (animationNames life_mentalChurch_object);
        life_mentalChurch_object setVariable ["bis_disabled_Door_1", 1, true];
    };

    // Clean up
    [[], (_spawnedObjects + _spawnedSounds), false, true, _tempestDevice, _robberPIDs] spawn _cleanUpAsylum;
  };
};
