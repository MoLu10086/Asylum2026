// File: fn_civRepairBuilding.sqf

params [
    ["_caseType", "", [""]],
    ["_repairHouseData", [], [[]]]
];

switch (_caseType) do {

    // Scroll wheeled on a broken house
    case ("requestRepair"): {
        private _ruins = if ((((typeOf cursorObject) find "ruin") != -1) || (((typeOf cursorObject) find "dam") != -1)) then {cursorObject} else {objNull};
        if (isNull _ruins) exitWith {["You must be looking at the ruins of the building!"] spawn life_fnc_handleMessage};

        if ((allPlayers select {(side _x isEqualTo independent) && (_x distance (getMarkerPos "Respawn_west") > 1000)}) isEqualTo []) exitWith {["There's currently no AFD medics available to repair your building. Please try again later.", "basic"] spawn life_fnc_handleMessage};

        private _building = (nearestTerrainObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull];
        _building = if (isNull _building) then {(nearestObjects [cursorObject, ["House"], 7, true, true] select {!(isObjectHidden _x)}) param [0, objNull]} else {_building};
        private _buildingSellPrice = ["getSellPrice", typeOf _building] call life_fnc_houseConfig;
        private _buildingRepairPrice = _buildingSellPrice * 0.16;

        if (_building getVariable ["ga_houseOnFire", false]) exitWith {["You can't request AFD repair on a burning building!"] spawn life_fnc_handleMessage};

        if (life_atmCash < _buildingRepairPrice) exitWith {[format ["You don't have enough money to have this building repaired. It requires $%1.", [_buildingRepairPrice] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage};

        private _confirm = [format ["Having this building repaired will cost $%1. Are you sure?", [_buildingRepairPrice] call life_fnc_numberText], "AFD Building Repair", "Yes", "No"] call BIS_fnc_guiMessage;
        if !(_confirm) exitWith {};

        [["requestRepair", [_ruins, _building, player]], "life_fnc_medicRepairBuilding", independent] spawn life_fnc_MP;
        _building setVariable ["ga_repairRequested", true, true];

        ["The AFD has been notified of your building repair request.", "basic"] spawn life_fnc_handleMessage;
    };

    // Charge player for successful medic repair
    case ("payForRequest"): {
        _repairHouseData params [
            ["_building", objNull, [objNull]],
            ["_ruins", objNull, [objNull]],
            ["_medic", objNull, [objNull]]
        ];

        if (isNull _building || isNull _medic) exitWith {};

        private _buildingSellPrice = ["getSellPrice", typeOf _building] call life_fnc_houseConfig;
        private _fee = _buildingSellPrice * 0.16;

        if (life_atmCash < _fee) exitWith {
            ["Your building was not successfully repaired due to your lack of funds.", "basic"] spawn life_fnc_handleMessage;
            [["The home owner failed to have enough funds to pay you for your repair of the building", "basic"], "life_fnc_handleMessage", _medic] spawn life_fnc_MP;
        };

        life_atmcash = life_atmcash - _fee;
        life_uatmcashCacheC = ((life_atmcash / 2) + 8);
        [1] call life_fnc_ClupdatePartial;

        // HandleQuestActions (Search me to find all handlers)
        [["action", "repairhouse", 1], "life_fnc_handleQuest", _medic] spawn life_fnc_MP;

        [format ["Your %1 was repaired by %2%3 and a fee of $%4 was taken from your bank account.", getText (configFile >> "CfgVehicles" >> typeOf _building >> "displayName"), [independent, _medic] call life_fnc_getRankString, name _medic, [_fee] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

        _building setVariable ["ga_repairRequested", false, true];

        [[player, _building, _ruins], "TON_fnc_repairBuildingSRV", 2] spawn life_fnc_MP;
        [["repairPayment", [_fee, profileName, getText (configFile >> "CfgVehicles" >> typeOf _building >> "displayName")]], "life_fnc_medicRepairBuilding", _medic] spawn life_fnc_MP;
        [["-HOUSEREPAIR-", player, (profileName), format ["House was repaired by AFD Medic: %1, House Type: %2, House ID: %3, Amount Paid to Medic: $%4, House Pos: %5", name _medic, typeOf _building, _building getVariable ["ga_houseID", -1], [_fee] call life_fnc_numberText, getPos _building]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
    };

    // RE'd from server
    case ("houseRepaired"): {
        _repairHouseData params [
            ["_newHouse", objNull, [objNull]],
            ["_oldHouse", objNull, [objNull]]
        ];

        // Remove old house
        private _index = life_vehicles find _oldHouse;
        if !(_index isEqualTo -1) then {
            life_vehicles set [_index, -1];
            life_vehicles = life_vehicles - [-1];
        };

        _index = [str(getPosATL _oldHouse), life_houses] call life_fnc_index;
        if !(_index isEqualTo -1) then {
            life_houses set [_index, -1];
            life_houses = life_houses - [-1];
        };

        // Add new
        life_vehicles pushBack _newHouse;
        life_houses pushBack [(str(getPosATL _newHouse)),[]];

        {
        	if !((_x find "phouse_") isEqualTo -1) then {
        		deleteMarker _x;
        	};
        } forEach allMapMarkers;

        [] spawn life_fnc_CLinitHouses;
    };

    // Self-repair own house for a fee (no AFD medic needed)
    case ("repairOwnHouse"): {
        private _ruins = if ((((typeOf cursorObject) find "ruin") != -1) || (((typeOf cursorObject) find "dam") != -1)) then {cursorObject} else {objNull};
        if (isNull _ruins) exitWith {["You must be looking at the ruins of the building!"] spawn life_fnc_handleMessage};

        private _building = (nearestTerrainObjects [player, ["House"], 6, true, true] select {!(isObjectHidden _x)}) param [0, objNull];
        _building = if (isNull _building) then {(nearestObjects [player, ["House"], 6, true, true] select {!(isObjectHidden _x)}) param [0, objNull]} else {_building};

        if (isNull _building) exitWith {};
        if !((_building getVariable ["ga_homeOwner", ""]) isEqualTo (getPlayerUID player)) exitWith {};
        if !((_building getVariable ["ga_house_gang", -1]) isEqualTo -1) exitWith {["This is a gang building - use the Repair Gang House option instead.", "basic"] spawn life_fnc_handleMessage;};
        if !(damage _building isEqualTo 1) exitWith {};
        if (_building getVariable ["ga_houseOnFire", false]) exitWith {["You can't repair a burning building!"] spawn life_fnc_handleMessage};

        private _buildingSellPrice = ["getSellPrice", typeOf _building] call life_fnc_houseConfig;
        private _repairFee = _buildingSellPrice * 0.2;

        private _action = [format ["You are going to pay $%1 to repair your house, do you want to continue?", [_repairFee] call life_fnc_numberText], "House Repair", "Yes", "No"] call BIS_fnc_GUIMessage;
        if !(_action) exitWith {["You decided not to pay.", "basic"] spawn life_fnc_handleMessage;};
        if (life_atmcash < _repairFee) exitWith {["You can't afford to pay the repairs!", "basic"] spawn life_fnc_handleMessage;};

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progress = _control_group controlsGroupCtrl 100;
        private _pgText = _control_group controlsGroupCtrl 200;
        private _text = format ["Repairing %1", getText (configFile >> "CfgVehicles" >> typeOf _building >> "displayName")];
        _pgText ctrlSetText format ["%2 (1%1)...","%", _text];
        _progress progressSetPosition 0.01;

        life_action_in_use = true;
        private _cP = 0.01;
        private _success = false;
        private _startPos = getPos player;
        private _nearbyPlayers = ((getPos player) nearEntities ["CAManBase", 10]) select {isPlayer _x};
        private _sleepDelay = if (count _nearbyPlayers > 1) then {0.7} else {0.6};

        if !(isNull (_building getVariable ["ga_repairingBuilding", objNull])) exitWith {["This building is already being repaired.", "basic"] spawn life_fnc_handleMessage};
        _building setVariable ["ga_repairingBuilding", player, true];

        ["Acts_carFixingWheel", 12] spawn life_fnc_handleAnim;

        [] spawn{
            for "_i" from 1 to 3 do {
                private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 100};
                [[player, "houseRepair"], "life_fnc_playSound", _toSend] spawn life_fnc_MP;
                uiSleep 9;
            };
        };

        for "_i" from 0 to 1 step 0 do {
            uiSleep _sleepDelay;
            _cP = _cP + 0.01;
            _progress progressSetPosition _cP;
            _pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
            if (life_isDowned || !(alive player) || !(life_action_in_use) || isWeaponDeployed player || player getVariable ["ga_restrained", false]) exitWith {};
            if (player distance _startPos > 4 || !(damage _building isEqualTo 1) || !(player isEqualTo (_building getVariable ["ga_repairingBuilding", objNull]))) exitWith {};
            if (_cP >= 1) exitWith {_success = true};
        };

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        life_action_in_use = false;
        [] spawn life_fnc_handleAnim;
        _building setVariable ["ga_repairingBuilding", nil, true];
        if !(_success) exitWith {};

        if (life_atmcash < _repairFee) exitWith {["You can't afford to pay the repairs!", "basic"] spawn life_fnc_handleMessage;};

        life_atmcash = life_atmcash - _repairFee;
        life_uatmcashCacheC = ((life_atmcash / 2) + 8);
        [1] call life_fnc_ClupdatePartial;

        _building setVariable ["ga_repairRequested", false, true];

        [[player, _building, _ruins, true], "TON_fnc_repairBuildingSRV", 2] spawn life_fnc_MP;
        [["-HOUSEREPAIR-", player, (profileName), format ["self-repaired their house. Amount paid: %1, House Type: %2, House ID: %3, House Pos: %4", [_repairFee] call life_fnc_numberText, typeOf _building, _building getVariable ["ga_houseID", -1], getPosATL _building]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
    };

    // Repair gang house lvl 3+
    case ("repairGangHouse"): {
        if ((life_gang_data param [0, -1]) isEqualTo -1 || {(life_gang_data param [2, 5]) > 3}) exitWith {};

        private _ruins = if ((((typeOf cursorObject) find "ruin") != -1) || (((typeOf cursorObject) find "dam") != -1)) then {cursorObject} else {objNull};
        if (isNull _ruins) exitWith {["You must be looking at the ruins of the building!"] spawn life_fnc_handleMessage};

        private _building = (nearestTerrainObjects [player, ["House"], 6, true, true] select {!(isObjectHidden _x)}) param [0, objNull];
        _building = if (isNull _building) then {(nearestObjects [player, ["House"], 6, true, true] select {!(isObjectHidden _x)}) param [0, objNull]} else {_building};
        private _isHomeOwner = (_building getVariable ["ga_homeOwner", ""] isEqualTo (getPlayerUID player));

        if (isNull _building) exitWith {};
        if !(damage _building isEqualTo 1) exitWith {};

        private _buildingSellPrice = ["getSellPrice", typeOf _building] call life_fnc_houseConfig;
        private _repairFee = selectMin [45000, _buildingSellPrice * 0.35];

        private _action = [format ["You are going to pay $%1 to repair the gang house, do you want to continue?", [_repairFee] call life_fnc_numberText], "Gang House Repair", "Yes", "No"] call BIS_fnc_GUIMessage;
        if !(_action) exitWith {["You decided not to pay.", "basic"] spawn life_fnc_handleMessage;};
        if (life_atmcash < _repairFee) exitWith {["You can't afford to pay the repairs!", "basic"] spawn life_fnc_handleMessage;};

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progress = _control_group controlsGroupCtrl 100;
        private _pgText = _control_group controlsGroupCtrl 200;
        private _text = format ["Repairing %1", getText (configFile >> "CfgVehicles" >> typeOf _building >> "displayName")];
        _pgText ctrlSetText format ["%2 (1%1)...","%", _text];
        _progress progressSetPosition 0.01;

        life_action_in_use = true;
        private _cP = 0.01;
        private _success = false;
        private _startPos = getPos player;
        private _nearbyPlayers = ((getPos player) nearEntities ["CAManBase", 10]) select {isPlayer _x};
        private _sleepDelay = if (count _nearbyPlayers > 1) then {0.7} else {0.6};

        if !(isNull (_building getVariable ["ga_repairingBuilding", objNull])) exitWith {["This building is already being repaired.", "basic"] spawn life_fnc_handleMessage};
        _building setVariable ["ga_repairingBuilding", player, true];

        ["Acts_carFixingWheel", 12] spawn life_fnc_handleAnim;

        [] spawn{
            for "_i" from 1 to 3 do {
                private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 100};
                [[player, "houseRepair"], "life_fnc_playSound", _toSend] spawn life_fnc_MP;
                uiSleep 9;
            };
        };

        for "_i" from 0 to 1 step 0 do {
            uiSleep _sleepDelay;
            _cP = _cP + 0.01;
            _progress progressSetPosition _cP;
            _pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
            if (life_isDowned || !(alive player) || !(life_action_in_use) || isWeaponDeployed player || player getVariable ["ga_restrained", false]) exitWith {};
            if (player distance _startPos > 4 || !(damage _building isEqualTo 1) || !(player isEqualTo (_building getVariable ["ga_repairingBuilding", objNull]))) exitWith {};
            if (_cP >= 1) exitWith {_success = true};
        };

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        life_action_in_use = false;
        [] spawn life_fnc_handleAnim;
        _building setVariable ["ga_repairingBuilding", nil, true];
        if !(_success) exitWith {};

        if (life_atmcash < _repairFee) exitWith {["You can't afford to pay the repairs!", "basic"] spawn life_fnc_handleMessage;};

        life_atmcash = life_atmcash - _repairFee;
        life_uatmcashCacheC = ((life_atmcash / 2) + 8);
        [1] call life_fnc_ClupdatePartial;

        [[player, _building, _ruins, _isHomeOwner], "TON_fnc_repairBuildingSRV", 2] spawn life_fnc_MP;
        [["-HOUSEREPAIR-", player, (profileName), format ["repaired gang house. Amount paid: %1, House Type: %2, House ID: %3, House Pos: %4", [_repairFee] call life_fnc_numberText, typeOf _building, _building getVariable ["ga_houseID", -1], getPosATL _building]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
    };

    // RE'd from server
    case ("gangHouseRepaired"): {
        _repairHouseData params [
            ["_newHouse", objNull, [objNull]],
            ["_oldHouse", objNull, [objNull]]
        ];

        if !((life_gang_data param [3, [0,0,0]]) isEqualTo [0,0,0]) then {
        	if !(isNull _newHouse) then {
        		waitUntil {uiSleep 1; !(isNil {_newHouse getVariable "ga_house_gang"})};

        		private _gangID = _newHouse getVariable ["ga_house_gang", -1];
        		private _gangOwner = _newHouse getVariable ["ga_homeOwner", ""];
        		private _houseTypes = ["getHouses"] call life_fnc_houseConfig;

        		if (_gangID isEqualTo -1 || _gangOwner isEqualTo "") exitWith {};
        		if !((typeOf _newHouse) in _houseTypes) exitWith {};

        		life_gangBuilding = [_newHouse, getPosATL _newHouse];

        		// Check if this is my house? Don't make 2 map markers...
        		if (_gangOwner isEqualTo (getPlayerUID player)) exitWith {};

                life_vehicles deleteAt (life_vehicles find _oldHouse);
                life_houses deleteAt (life_houses find (str (getPosATL _oldHouse)));
                deleteMarkerLocal life_gangBldgMark;
                life_gangBldgMark = "";

        		private _marker = createMarkerLocal [format ["phouse_%1%2", _gangID, _gangOwner], getPosATL _newHouse];
        		_marker setMarkerTextLocal "Gang Building";
        		_marker setMarkerColorLocal "ColorGreen";
        		_marker setMarkerTypeLocal "mil_end";
        		life_gangBldgMark = _marker;
        	};
        };
    };
};
