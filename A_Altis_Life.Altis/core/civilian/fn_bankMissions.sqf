// File: fn_bankMissions.sqf
// Description: Handles Vehicle Theft and Crate Delivery missions
//Fitz

if ([] call life_fnc_checkIntegrity) exitWith {};

params ["_target", "_caller", "_actionId", "_arguments"];

["<t align='center'>Wanna call Carl? or Vinny?</t>", "Payphone", "Submit"] call life_fnc_inputMenu;
	if (life_input_response isEqualTo "") exitWith {["You failed to enter a name.",""] spawn life_fnc_handleMessage;};
	_name = life_input_response;

	if !(_name in ["carl","Carl","Vinny","vinny"]) exitWith {["There is no-one here by that name buddy? Are you a fucking cop?",""] spawn life_fnc_handleMessage;};
	life_input_response = "";


private _contractType = switch (_name) do {
	case "vinny" : {1};
	case "Vinny" : {1};
	case "carl"  : {2};
	case "Carl" : {2};
};

if (_contractType == 0) exitWith {
    systemChat "You declined the contract.";
    life_contract_stage = 0;
};

private _getRandomLandPos = {
    private _pos = [];
    while {true} do {
        _pos = [random 24000, random 24000, 0];
        if (surfaceIsWater _pos) then { continue; };
        break;
    };
    _pos
};


life_contract_stage = 1;



switch (_contractType) do {
    case 1: {
		playSound "sms";
		[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>Hey, so I just heard we've got a vehicle stashed out waiting for pickup, I've marked it on your map, go grab it and bring it to the drop-point to get paid!","Vinny",0,0,"Vehicle Mafia",0], "playermsg"] spawn life_fnc_handleMessage;
		systemChat "Mission: Steal the target vehicle and deliver it to the drop point.";

        private _markerPos = call _getRandomLandPos;
        private _dropPos = call _getRandomLandPos;
        private _spawnPos = _markerPos getPos [random 20, random 360];

        private _vehMarker = createMarkerLocal ["VehicleMarker", _markerPos];
        _vehMarker setMarkerTypeLocal "hd_destroy";
        _vehMarker setMarkerTextLocal "Vehicle Location";
        _vehMarker setMarkerColorLocal "ColorRed";

		private _vehClassName = "";
		private _payoutRate = 0;
		private _vehicleDeliveries = ["vehicleDelivery"] call life_fnc_getStatValue;
		switch (true) do {
        case ((503 in life_completedLifetimeQuests)): {_vehClassName = "O_Truck_03_transport_F"; _payoutRate = 2.7;};
        case ((502 in life_completedLifetimeQuests)): {_vehClassName = "C_Truck_02_fuel_F"; _payoutRate =2.5;};
        case ((501 in life_completedLifetimeQuests)): {_vehClassName = "B_Truck_01_box_F"; _payoutRate = 2.3;};
        case ((500 in life_completedLifetimeQuests)): {_vehClassName = "B_Truck_01_fuel_F"; _payoutRate = 2.1;};
        case ((499 in life_completedLifetimeQuests)): {_vehClassName = "C_Van_01_box_F"; _payoutRate = 1.9;};
        case ((498 in life_completedLifetimeQuests)): {_vehClassName = "B_G_Offroad_01_F"; _payoutRate = 1.7;};
        default {_vehClassName = "C_SUV_01_F"; _payoutRate = 1.2;};
        };

        private _targetVehicle = _vehClassName createVehicle _spawnPos;
		_targetVehicle setVariable ["ga_side", "civ",true];
        _targetVehicle setDir random 360;
        _targetVehicle setVariable ["stolen", false, true];
		_targetVehicle setVariable ["ga_vehOwners", [[getPlayerUID player, profileName]], true];
		[[player, _targetVehicle, 1], "TON_fnc_keyManagement", 2] spawn life_fnc_MP;

        ["TargetVehicle", "Steal the Vehicle", "Steal the vehicle and bring it to the drop point.", _spawnPos] call BIS_fnc_taskCreate;
		(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {(_this select 0) drawLine [getPosATL player, getMarkerPos "VehicleMarker", [0,0,1,1]]}];

        waitUntil {
			if (isNull _targetVehicle) exitWith {
			playSound "sms";
			[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>You fucking imbecile! You had one JOB, I'd watch your back pal.","Vinny",0,0,"Vehicle Mafia",0], "playermsg"] spawn life_fnc_handleMessage;
                deleteMarkerLocal _vehMarker;
				(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
                life_contract_stage = 0;
                ["TargetVehicle", "Failed"] call BIS_fnc_taskSetState;
                true
            };

		!(isNull _targetVehicle) && (player in _targetVehicle) && life_contract_stage == 1};
        if (life_contract_stage == 0) exitWith {
		deleteMarkerLocal _vehMarker;
		deleteVehicle _targetVehicle;
		playSound "sms";
   		[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>You don't wanna get paid? Fine by me, I'll find some other schmuck and figure it out.","Vinny",0,0,"Warehouse",0], "playermsg"] spawn life_fnc_handleMessage;
 	};

        systemChat "You stole the vehicle! Bring it to the drop-off location.";
		["You stole the vehicle! Bring it to the drop-off location.", "basic"] spawn life_fnc_handleMessage;

		playSound "sms";
		[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>Good job getting the vehicle! I've marked the drop-point on your map!","Vinny",0,0,"Vehicle Mafia",0], "playermsg"] spawn life_fnc_handleMessage;

        life_contract_stage = 2;

        private _dropMarker = createMarkerLocal ["DropMarker", _dropPos];
        _dropMarker setMarkerTypeLocal "hd_objective";
        _dropMarker setMarkerTextLocal  "Drop-off Point";
        _dropMarker setMarkerColorLocal "ColorGreen";

		(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";

        ["DropPoint", "Deliver the Vehicle", "Bring the stolen vehicle to the drop point.", _dropPos] call BIS_fnc_taskCreate;

        private _totalDistance = (player distance _spawnPos) + (_spawnPos distance _dropPos);
        private _payout = round(_totalDistance * _payoutRate);

        waitUntil {
		if (isNull _targetVehicle) exitWith {
			playSound "sms";
			[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>You fucking imbecile! You had one JOB, I'd watch your back pal.","Vinny",0,0,"Vehicle Mafia",0], "playermsg"] spawn life_fnc_handleMessage;
				deleteMarkerLocal _dropMarker;
				(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
				life_contract_stage = 0;
				["TargetVehicle", "Failed"] call BIS_fnc_taskSetState;
				true
				};

		(_targetVehicle distance _dropPos) < 20 && life_contract_stage == 2} && ((vehicle player) isNotEqualTo _targetVehicle);
        if (life_contract_stage == 0) exitWith {
		deleteMarkerLocal _dropMarker;
		deleteVehicle _targetVehicle;
		playSound "sms";
   		[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>You don't wanna get paid? Fine by me, I'll find some other schmuck and figure it out.","Vinny",0,0,"Warehouse",0], "playermsg"] spawn life_fnc_handleMessage;
 };

		playSound "sms";
		[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>Thanks for the help! Hop on out, we will take it from here, you have $%5 cash on you now, there's always work if you need it. We've left you a get-away car nearby.","Vinny",0,0,"Vehicle Mafia",_payout], "playermsg"] spawn life_fnc_handleMessage;

		(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";

        deleteMarkerLocal _vehMarker;
        deleteMarkerLocal _dropMarker;

        life_contract_stage = 3;


        life_atmcash = life_atmcash + _payout;
        life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		uiSleep 3;
		deleteVehicle _targetVehicle;

		private _getawayCar = "C_Offroad_01_F" createVehicle (getpos player);
		_getawayCar setVariable ["ga_vehOwners", [[getPlayerUID player, profileName]], true];
		[[player, _getawayCar, 1], "TON_fnc_keyManagement", 2] spawn life_fnc_MP;
        ["TargetVehicle", "Succeeded"] call BIS_fnc_taskSetState;
        ["DropPoint", "Succeeded"] call BIS_fnc_taskSetState;
        life_contract_stage = 0;
		["action", "vehicleDelivery", 1] call life_fnc_handleQuest;

    };
	case 2: {
    playSound "sms";
    [format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>We've got a truck waiting for you at the marked location. Pick it up and start loading the cargo.","Carl",0,0,"Warehouse",0], "playermsg"] spawn life_fnc_handleMessage;
    systemChat "Mission: Retrieve the delivery truck.";

    private _truckSpawnPos = call _getRandomLandPos;
    private _cratePos = [call _getRandomLandPos, call _getRandomLandPos, call _getRandomLandPos];
    private _dropPos = call _getRandomLandPos;

    private _truckMarker = createMarkerLocal ["TruckMarker", _truckSpawnPos];
    _truckMarker setMarkerTypeLocal "hd_objective";
    _truckMarker setMarkerTextLocal "Vehicle Pick-up Point";
    _truckMarker setMarkerColorLocal "ColorYellow";

    private _truck = "B_Truck_01_transport_F" createVehicle _truckSpawnPos;
    _truck setDir random 360;
    _truck setVariable ["crateCount", 0, true];
    _truck setVariable ["ga_vehOwners", [[getPlayerUID player, profileName]], true];
    [[player, _truck, 1], "TON_fnc_keyManagement", 2] spawn life_fnc_MP;
    [[_truck], "TON_fnc_igiInit", 2] spawn life_fnc_MP;

    ["TruckPickup", "Retrieve the Truck", "Go to the marked location and enter the truck to begin crate collection.", _truckSpawnPos] call BIS_fnc_taskCreate;

    private _arrowID = (findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {(_this select 0) drawLine [getPosATL player, getMarkerPos "TruckMarker", [0,0,1,1]]}];

    waitUntil {
        if (isNull _truck) exitWith {
            playSound "sms";
            deleteMarkerLocal _truckMarker;
            (findDisplay 12 displayCtrl 51) ctrlRemoveEventHandler ["Draw", _arrowID];
            life_contract_stage = 0;
            ["TruckPickup", "Failed"] call BIS_fnc_taskSetState;
            true
        };

        !(isNull _truck) && (player in _truck) && life_contract_stage == 1
    };
    if (life_contract_stage == 0) exitWith {
		deleteVehicle _truck;
		playSound "sms";
   		[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>You don't wanna get paid? Fine by me, I'll find some other schmuck and figure it out.","Vinny",0,0,"Warehouse",0], "playermsg"] spawn life_fnc_handleMessage;
 };

    systemChat "Truck acquired. Proceed to the crate locations.";
    deleteMarkerLocal _truckMarker;
    (findDisplay 12 displayCtrl 51) ctrlRemoveEventHandler ["Draw", _arrowID];

    playSound "sms";
    [format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>Good job! I've marked the crates on your map. Pick them up and load them into the truck.","Vinny",0,0,"Warehouse",0], "playermsg"] spawn life_fnc_handleMessage;

    life_contract_stage = 2;

    private _crates = [];
    private _crateMarkers = [];
    private _totalDistance = 0;

    {
        private _spawnPos = _x getPos [random 20, random 360];
        private _crate = "Land_CargoBox_V1_F" createVehicle _spawnPos;
        _crate setVariable ["canBeLoaded", true, true];

        _totalDistance = _totalDistance + (player distance _spawnPos);
        _crates pushBack _crate;

        private _crateMarker = createMarkerLocal [format ["CrateMarker_%1", _forEachIndex], _spawnPos];
        _crateMarker setMarkerTypeLocal "hd_objective";
        _crateMarker setMarkerTextLocal format ["Crate %1", _forEachIndex + 1];
        _crateMarker setMarkerColorLocal "ColorBlue";
        _crateMarkers pushBack _crateMarker;
    } forEach _cratePos;

    waitUntil {
        if (isNull _truck) exitWith {
            playSound "sms";
            { deleteMarkerLocal _x; } forEach _crateMarkers;
            life_contract_stage = 0;
            ["CratePickup", "Failed"] call BIS_fnc_taskSetState;
            true
        };

         (player distance _truck < 15) && {count (_crates select {player distance _x < 15}) == 3};
    };
    if (life_contract_stage == 0) exitWith {
		 deleteVehicle _truck;
		playSound "sms";
   		[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>You don't wanna get paid? Fine by me, I'll find some other schmuck and figure it out.","Vinny",0,0,"Warehouse",0], "playermsg"] spawn life_fnc_handleMessage;
 };

    systemChat "All crates loaded! Deliver them to the drop-off point.";

    playSound "sms";
    [format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>Nice work! Now get those crates to the drop-off. I've marked it on your map.","Vinny",0,0,"Warehouse",0], "playermsg"] spawn life_fnc_handleMessage;

    life_contract_stage = 3;

    private _dropMarker = createMarkerLocal ["DropMarker", _dropPos];
    _dropMarker setMarkerTypeLocal "hd_objective";
    _dropMarker setMarkerTextLocal "Drop-off Point";
    _dropMarker setMarkerColorLocal "ColorGreen";
	(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {(_this select 0) drawLine [getPosATL player, getMarkerPos "DropMarker", [0,0,1,1]]}];

    waitUntil {
        if (isNull _truck) exitWith {
            playSound "sms";
            deleteMarkerLocal _dropMarker;
            life_contract_stage = 0;
            true
        };

        (_truck distance _dropPos) < 20
    };
    if (life_contract_stage == 0) exitWith { deleteVehicle _truck; };

    deleteMarkerLocal _dropMarker;
    { deleteMarkerLocal _x; } forEach _crateMarkers;

    life_contract_stage = 4;
	private _payout = _totalDistance * 2.3;

    life_atmcash = life_atmcash +_payout;
    life_uatmcashCacheC = ((life_atmcash / 2) + 8);

    uiSleep 3;
    deleteVehicle _truck;
	{
		deleteVehicle _x
	} forEach _crates;

	(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";

	playSound "sms";
	[format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>Thanks for the help! Hop on out, we will take it from here, you have $%5 cash on you now, there's always work if you need it. We've left you a get-away car nearby.","Vinny",0,0,"Vehicle Mafia",_payout], "playermsg"] spawn life_fnc_handleMessage;

	private _getawayCar = "C_Offroad_01_F" createVehicle (getpos player);
	_getawayCar setVariable ["ga_vehOwners", [[getPlayerUID player, profileName]], true];
	[[player, _getawayCar, 1], "TON_fnc_keyManagement", 2] spawn life_fnc_MP;
    life_contract_stage = 0;
};

case 3: { // 🎯 ASSASSINATION CONTRACT
    playSound "sms";
    [format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>You wanna take someone out? Let me check with the boss to see if there's anyone.","Ahmed",0,0,"Warehouse",0], "playermsg"] spawn life_fnc_handleMessage;

    // ✅ Find a valid assassination target
    private _targets = (playableUnits select {
        (side _x isEqualTo civilian && {_x getVariable ["ga_wantedAmt", 0] > 50000}) ||
        (side _x isEqualTo west && {_x getVariable ["life_cop_level", 0] > 3})
    });

    if (count _targets == 0) exitWith {
        playSound "sms";
   	 [format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/><t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/><t color='#33CC33'>From: <t color='#%3'>%1<br/><br/><t color='#33CC33'>Message:<br/><t color='#ffffff'>Looks like there's a detente at the moment, check back later to see if we need anyone gone.","Ahmed",0,0,"Warehouse",0], "playermsg"] spawn life_fnc_handleMessage;
        life_contract_stage = 0;
    };

    private _target = selectRandom _targets;
    private _targetName = name _target;
    private _targetPos = getPos _target;

    // ✅ Create and display the bounty message
    playSound "sms";
    [format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/>
              <t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/>
              <t color='#33CC33'>From: <t color='#%3'>%1<br/><br/>
              <t color='#33CC33'>Message:<br/><t color='#ffffff'>We've got a contract for you.
              The target is <t color='#FF0000'>%2</t>. Find and eliminate them, and the reward is yours.",
              "Anonymous", _targetName, "Contractor"], "playermsg"] spawn life_fnc_handleMessage;

    // ✅ Set up target marker
    private _targetMarker = createMarkerLocal ["TargetMarker", _targetPos];
    _targetMarker setMarkerTypeLocal "hd_dot";
    _targetMarker setMarkerTextLocal format ["Bounty: %1", _targetName];
    _targetMarker setMarkerColorLocal "ColorRed";

    ["BountyHunt", "Eliminate the Target", format ["Find and eliminate %1.", _targetName], _targetPos] call BIS_fnc_taskCreate;
    life_contract_stage = 1;

    // ✅ Update the marker every minute until the target is eliminated or the mission fails
    private _bountyActive = true;
    private _updateMarker = [] spawn {
        while {_bountyActive} do {
            uiSleep 60;
            if (!alive _target || isNull _target || life_contract_stage == 0) exitWith { _bountyActive = false; };
            _targetMarker setMarkerPosLocal getPos _target;
        };
    };

    // ✅ Wait until the target is eliminated
    waitUntil {
        if (isNull _target || !alive _target) exitWith {
            playSound "sms";
            systemChat "Target eliminated. Contract completed.";
            true;
        };

        if (life_contract_stage == 0) exitWith { // Mission failed or abandoned
            systemChat "Contract abandoned.";
            deleteMarkerLocal _targetMarker;
            false;
        };

        false;
    };

    if (life_contract_stage == 0) exitWith { deleteMarkerLocal _targetMarker; };

    // ✅ Target eliminated, reward the player
    deleteMarkerLocal _targetMarker;
    _bountyActive = false;

    private _payout = 100000; // Base payout for assassination contract

    playSound "sms";
    [format ["<t color='#FFCC00'><t size='1.8'><t align='center'>New Message<br/>
              <t color='#33CC33'><t align='left'><t size='0.8'>To: <t color='#ffffff'>You<br/>
              <t color='#33CC33'>From: <t color='#%3'>%1<br/><br/>
              <t color='#33CC33'>Message:<br/><t color='#ffffff'>Nice work. The bounty has been deposited: <t color='#00FF00'>$%4</t>.
              There's always more work if you're interested.",
              "Anonymous", _targetName, "Contractor", _payout], "playermsg"] spawn life_fnc_handleMessage;

    life_contract_stage = 3;

    // ✅ PAYMENT SYSTEM
    life_atmcash = life_atmcash + _payout;
    life_uatmcashCacheC = ((life_atmcash / 2) + 8);

    life_contract_stage = 0;
};



};

systemChat "Contract completed.";













/*
// File: fn_bankMissions.sqf
// Description: Creates bank run mission tasks

if ([] call life_fnc_checkIntegrity) exitWith {};

params ["_target", "_caller", "_actionId", "_arguments"];
_arguments params [["_start", 0, [0]]];

// Player wants to abandon
if (_start isEqualTo 0) exitWith {

	// Double check that player wants to abandon
	if !(["Are you sure you want to abandon the job? The bank will take $5,000 for their troubles.", "Bank Mission", "Yes, I'm sure!", "No, keep going", findDisplay 46, false, false] call BIS_fnc_guiMessage) exitWith {};
	life_bank_stage = 4;
};

// Error checks
if !(playerSide isEqualTo civilian) exitWith {["Only civilians can perform bank delivery missions!", "basic"] spawn life_fnc_handleMessage};
if ((count (nearestObjects [getMarkerPos format ["bank_spawn_%1", _start], ["Car", "Ship", "Air"], 5])) >= 1) exitWith {["Unable to continue as there's another vehicle on the truck spawn point!", "basic"] spawn life_fnc_handleMessage};

// Double check to do mission
if !(["We'll supply you with the truck, but if you fail you'll be held liable for $20,000! Are you up for it?", "Bank Mission", "I'll do it!", "No, I'm afraid.", findDisplay 46, false, false] call BIS_fnc_guiMessage) exitWith {};

private _spawn = switch (_start) do {
	case 1: {1};
	case 2: {2};
	case 3: {3};
	case 4: {4};
	case 5: {1};
	case 6: {2};
	case 7: {3};
	case 8: {4};
};
// Check that the player can afford to do a mission
if (life_atmcash < 20000) exitWith {["You don't have enough money in your bank account to put a deposit on the cash!", "basic"] spawn life_fnc_handleMessage};
life_atmcash = life_atmcash - 20000;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClupdatePartial;
[format ["A deposit of $%1 was taken from your bank account.", [20000] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

// Create Truck
private _truck = "B_MRAP_01_F" createVehicle (getMarkerPos format ["bank_spawn_%1", _spawn]);
_truck setDir (markerDir format ["bank_spawn_%1", _spawn]);
_truck setFuel 0.75;

// Configure Truck variables
_truck setVariable ["ga_side", "civ", true];
_truck setVariable ["ga_vinv", [[],0], true];
_truck setVariable ["ga_vcap", ["getVirtCap", "", typeOf _truck] call life_fnc_vehicleConfig, true];
_truck setVariable ["ga_vehOwners", [[getPlayerUID player, profileName]], true];
_truck setVariable ["ga_canChop", false, true];
clearWeaponCargoGlobal _truck;
clearMagazineCargoGlobal _truck;
clearBackpackCargoGlobal _truck;
clearItemCargoGlobal _truck;
_truck enableRopeAttach false;
_truck lock true;

// All drug running locations
private _pickups = ([1,2,3,4,5,6,7,8]);
private _banks = ([1,2,3,4]);
private _legal = "legal";

if (_start >= 5) then {
	_legal ="illegal";
	_pickups = ([9,10,11]);
};
private _targetID = selectRandom _pickups;

life_bank_pickup = missionNamespace getVariable (format ["bankpickup_%1", _targetID]);
life_bank_start = _target;

// Figure total time - [1/4 mins/meter + 1 min]
private _totalDistance = life_bank_start distance life_bank_pickup;
private _timer = time + (floor (((life_bank_start distance life_bank_pickup) * (1.1 / 1000)) * 60)) + 60;
_timer = if (_timer < (time + 180)) then [{time + 180}, {_timer}];
private _startTime = time;

if (_start >= 5) then {
	_truck setObjectTextureGlobal [0,'images\pp1.jpg'];
	_truck setObjectTextureGlobal [1,'images\pp2.jpg'];
} else {
	_truck setObjectTextureGlobal [0,'images\bank1.jpg'];
	_truck setObjectTextureGlobal [1,'images\bank2.jpg'];
};

// Log start
private _instanceID = floor (random 999999);
private _startLogTime = time;
[["-BANKDELMISSION-", player, (profileName), format ["Bank Delivery Mission Started (ID: %1), Start Bank: %2, Start Pos: %3, Time To Collect: %4 minutes", _instanceID, _start, getPosATL player, ((_timer - 60) / 60)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

life_bank_distanceTraveled = 0;


private _nearestLocation = text (nearestLocations [(getPosATL life_bank_pickup), ["NameCityCapital", "NameCity"], 5000] select 0);
private _nearestStart = text (nearestLocations [(getPosATL player), ["NameCityCapital", "NameCity"], 5000] select 0);

// Create task and inform player
private _task = player createSimpleTask [format ["Delivery_%1", _start]];
["DeliveryAssigned", ["Collect the cash"]] call BIS_fnc_showNotification;

private _locationName = "gas station";
if (_start >= 5) then {_locationName ="drug den"};

// Inform the police
if (_start >= 5) then {
	private _message = format ["You receive word that a truck has been dispatched from the %1 bank to pickup laundered cash near %2, they are expected to arrive within the next %3 minutes.",_nearestStart ,_nearestLocation , floor ((_timer - time) / 60)];
	[[_message, "copalert"], "life_fnc_handleMessage", west] spawn life_fnc_MP;
};

private _notice = format ["Bring the truck to the %3 near %1 and load it with the cash. You have %2 minutes!", _nearestLocation, floor((_timer - time) / 60), _locationName];

_task setSimpleTaskDescription [_notice, "Secure Truck Driving", "Secure Truck Driving"];
_task setSimpleTaskDestination (getPosATL life_bank_pickup);
_task setTaskState "Assigned";
player setCurrentTask _task;
systemChat _notice;
[_notice, "basic"] spawn life_fnc_handleMessage;

// Draw line to target destination when map is open
(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {(_this select 0) drawLine [getPosATL player, getPosATL life_bank_pickup, [0,0,1,1]]}];

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _progressText = _control_group controlsGroupCtrl 200;
_progressText ctrlSetText "Time to collect";
_progressBar progressSetPosition 1;

// Set drug stage
life_bank_stage = 1;

// Start mission one conditions [COLLECT]
private _completed = while {(_timer - time) >= 0} do {

	// Create time remaining string
	private _timeRemaining = toArray([_timer - time, "MM:SS"] call BIS_fnc_secondsToString);
	if ((_timeRemaining select 0) in [48]) then {_timeRemaining deleteAt 0};
	private _isSeconds = ((_timeRemaining select 0) in [48]);
	_timeRemaining = toString(_timeRemaining);

	// Update progress bar
	_progressText ctrlSetText format ["Time to collect: %1 %2", _timeRemaining, if (_isSeconds) then [{"seconds"}, {"minutes"}]];
	_progressBar progressSetPosition (1 - ((time - _startTime) / (_timer - _startTime)));

	// Success condition
	private _success = if (life_bank_stage isEqualTo 2) then {

		// Error checks
		if (isNull _truck) exitWith {["Your truck could not be found!", "basic"] spawn life_fnc_handleMessage; life_bank_stage = 1; false};
		if ((_truck distance life_bank_pickup) > 50) exitWith {["The supplied truck must be within 50 meters to load the cash!", "basic"] spawn life_fnc_handleMessage; life_bank_stage = 1; false};

		true
	} else {false};

	// Condition checks
	if (_success) exitWith {[true, 0]};
	if (!alive player) exitWith {[false, 1]};
	if ((isNull _truck) || (!alive _truck)) exitWith {[false, 2]};
	if (life_bank_stage isEqualTo 4) exitWith {[false, 3]};

	// Failed
	[false, 0];
};

// Check if mission failed
if !(_completed select 0) exitWith {

	// Inform player
	systemChat "The bank keep the $20,000 you loaned them to cover their expenses";
	switch (_completed select 1) do {

		// Died
		case 1: {
			["DeliveryFailed", ["You failed to collect the cash because you died!"]] call BIS_fnc_showNotification;
		};

		// Crash
		case 2: {
			["DeliveryFailed", ["Your truck has been destroyed. You've failed!"]] call BIS_fnc_showNotification;
		};

		// Quit
		case 3: {
			[[0,1,2], "You've abandoned the job! The bank keep $5,000 from the money you loaned them."] call life_fnc_broadcast;
			life_atmcash = life_atmcash + 15000;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			if (!isNull _truck) then {
			while {!isNull _truck} do {
			if ({alive _x} count (crew _truck) isEqualTo 0) exitWith {
			deleteVehicle _truck;
			(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
			};
		};
	};		};

		// Timer
		default {
			["DeliveryFailed", ["You've taken too long to get the cash. You've failed!"]] call BIS_fnc_showNotification;
		};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	// Fail mission
	_task setTaskState "Failed";
	player removeSimpleTask _task;
	life_bank_stage = 0;

	// Wait to remove plane
	if (!isNull _truck) then {
		while {!isNull _truck} do {
			if ({alive _x} count (crew _truck) isEqualTo 0) exitWith {
				uiSleep 90;
				deleteVehicle _truck;
				(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
			};
		};
	};
};

// Prepare for mission two
if (isNull _truck) exitWith {["Your truck could not be found!", "basic"] spawn life_fnc_handleMessage};
if ((_truck distance life_bank_pickup) > 50) exitWith {["The supplied truck must be within 50 meters to load the cash!", "basic"] spawn life_fnc_handleMessage};

life_bank_distanceTraveled = life_bank_distanceTraveled + ((getPosATL life_bank_start) distance2D (getPosATL life_bank_pickup));
private _collectID = _targetID;

// Find next delivery location
life_bank_start = life_bank_pickup;
_targetID = selectRandom _banks;

//Bank near......
life_bank_deliver = missionNamespace getVariable format ["bank_%1", _targetID];

// Reset timer [1/4 mins/meter + 1 min]
_totalDistance = _totalDistance + (life_bank_start distance life_bank_deliver);
_timer = time + (floor (((life_bank_start distance life_bank_deliver) * (1.1 / 1000)) * 60)) + 60;
_timer = if (_timer < (time + 180)) then [{time + 180}, {_timer}];
_startTime = time;

[["-BANKDELMISSION-", player, (profileName), format ["Bank Mission Cash Collected (ID: %1), Start Bank: %2, Collect Pos: %3, Time To Deliver: %4 minutes", _instanceID, _collectID, getPosATL player, ((_timer - 60) / 60)]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

private _nearestLocation = text (nearestLocations [(getPosATL life_bank_deliver), ["NameCityCapital", "NameCity"], 5000] select 0);
private _nearestStart = text (nearestLocations [(getPosATL player), ["NameCityCapital", "NameCity"], 5000] select 0);

// Update task information
_task setTaskState "Succeeded";
player removeSimpleTask _task;
_task = player createSimpleTask [format ["Delivery_%1", _targetID]];
systemChat "The truck is now loaded with cash. Don't get killed!";
["DeliveryAssigned", ["Deliver cash to the bank"]] call BIS_fnc_showNotification;
_notice = format ["Return the truck, with the cash, to the bank near %1. You have %2 minutes.", _nearestLocation, floor ((_timer - time) / 60)];
_task setSimpleTaskDescription [_notice, "Secure Truck Driving"," Secure Truck Driving"];
_task setSimpleTaskDestination (getPosATL life_bank_deliver);
_task setTaskState "Assigned";
player setCurrentTask _task;
systemChat _notice;
[_notice, "basic"] spawn life_fnc_handleMessage;
(findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", {(_this select 0) drawLine [getPosATL player, getPosATL life_bank_deliver, [0,0,1,1]]}];

// Set variable
_truck setVariable ["ga_bankdriving", true, true];

if (_start >= 5) then {
	_truck setVariable ["ga_bankIllegal", true, true];
	private _message = format ["You receive word that a truck has picked up the laundered cash from near %1, enroute to the bank at %2, they are expected to arrive within the next %3 minutes.",_nearestStart ,_nearestLocation , floor ((_timer - time) / 60)];
	[[_message, "copalert"], "life_fnc_handleMessage", west] spawn life_fnc_MP;
};

// Start mission two conditions [DELIVER]
_completed = while {(_timer - time) >= 0} do {

	// Create time remaining string
	private _timeRemaining = toArray([_timer - time, "MM:SS"] call BIS_fnc_secondsToString);
	if ((_timeRemaining select 0) in [48]) then {_timeRemaining deleteAt 0};
	private _isSeconds = ((_timeRemaining select 0) in [48]);
	_timeRemaining = toString(_timeRemaining);

	// Update progress bar
	_progressText ctrlSetText format ["Time to deliver: %1 %2", _timeRemaining, if (_isSeconds) then [{"seconds"}, {"minutes"}]];
	_progressBar progressSetPosition (1 - ((time - _startTime) / (_timer - _startTime)));

	// Success condition
	private _success = if (life_bank_stage isEqualTo 3) then {

		// Error checks
		if (isNull _truck) exitWith {["Your truck could not be found!", "basic"] spawn life_fnc_handleMessage; life_bank_stage = 2; false};
		if ((_truck distance life_bank_deliver) > 50) exitWith {["The supplied truck must be within 50 meters to deliver the cash!", "basic"] spawn life_fnc_handleMessage; life_bank_stage = 2; false};

		true
	} else {false};

	// Condition checks
	if (_success) exitWith {[true, 0]};
	if (!alive player) exitWith {[false, 1]};
	if ((isNull _truck) || (!alive _truck)) exitWith {[false, 2]};
	if (life_bank_stage isEqualTo 4) exitWith {[false, 3]};

	// Failed
	[false, 0];
};

// Check if mission failed
if !(_completed select 0) exitWith {

	// Inform player
	systemChat "The bank keep the $20,000 you loaned them to cover their expenses!";
	switch (_completed select 1) do {

		// Died
		case 1: {
			["DeliveryFailed", ["You failed to deliver the cash because you died!"]] call BIS_fnc_showNotification;
		};

		// Crash
		case 2: {
			["DeliveryFailed", ["Your truck has been destroyed. You've failed!"]] call BIS_fnc_showNotification;
		};

		// Quit
		case 3: {
			[[0,1,2], "You've abandoned the job! The bank keep $5,000 from the money you loaned them."] call life_fnc_broadcast;
			life_atmcash = life_atmcash + 15000;
			life_uatmcashCacheC = ((life_atmcash / 2) + 8);
			if (!isNull _truck) then {
			while {!isNull _truck} do {
				if ({alive _x} count (crew _truck) isEqualTo 0) exitWith {
					deleteVehicle _truck;
					(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
				};
			};
		};
	};

		// Timer
		default {
			["DeliveryFailed", ["You've taken too long to deliver the drugs. You've failed!"]] call BIS_fnc_showNotification;
		};
	};

	// Close progress bar
	[_control_group] call life_fnc_deleteProgressBar;

	// Fail mission
	_task setTaskState "Failed";
	player removeSimpleTask _task;
	life_bank_stage = 0;

	// Wait to remove plane
	if (!isNull _truck) then {
		while {!isNull _truck} do {
			if ({alive _x} count (crew _truck) isEqualTo 0) exitWith {
				uiSleep 90;
				deleteVehicle _truck;
				(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
			};
		};
	};
};

// Give reward
private _reward = (floor(_totalDistance * .75)); //2.5k per km
if (_start >= 5) then {
	_reward = (floor(_totalDistance * .8)); //3k per km
};

life_cash = life_cash + _reward;
life_ucashCacheC = ((life_cash / 2) + 5);
life_atmcash = life_atmcash + 20000;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[format ["You were rewarded $%1 for completing the cash delivery mission and $%2 was transferred back to your bank account.", [_reward] call life_fnc_numberText, [20000] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
life_side_exp = life_side_exp + 10;

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

// Reset and exit
deleteVehicle _truck;
(findDisplay 12 displayCtrl 51) ctrlRemoveAllEventHandlers "Draw";
_task setTaskState "Succeeded";
player removeSimpleTask _task;
life_bank_stage = 0;

life_bank_distanceTraveled = life_bank_distanceTraveled + ((getPosATL life_bank_start) distance2D (getPosATL life_bank_deliver));
[["-BANKDELMISSION-", player, (profileName), format ["Bank Cash Mission (ID: %1), Complete Bank: %2, Complete Pos: %3, Took: %4 minutes, Time Left To Deliver: %5 minutes, Total Distance Traveled: %6 meters, Payment: $%7, The mission was %8", _instanceID, _targetID, getPosATL player, ((time - _startLogTime) / 60), ((_timer - time) / 60), [life_bank_distanceTraveled] call life_fnc_numberText, [_reward] call life_fnc_numberText, _legal]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
*/