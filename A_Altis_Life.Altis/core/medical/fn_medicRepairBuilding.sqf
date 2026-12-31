// File: fn_medicRepairBuilding.sqf

params [
    ["_caseType", "", [""]],
    ["_repairHouseData", [], [[]]]
];

switch (_caseType) do {

    // Requested recieved from a civ requesting repair on a broken house
    case ("requestRepair"): {
        _repairHouseData params [
            ["_ruins", objNull, [objNull]],
            ["_building", objNull, [objNull]],
            ["_homeOwner", objNull, [objNull]]
        ];

        if (isNull _ruins || isNull _building || isNull _homeOwner) exitWith {};

        private _nearestLocation = text (nearestLocations [_ruins, ["NameCityCapital", "NameCity", "NameVillage"], 5000] select 0);
        private _position = getPos _ruins;

        [format ["<t align='center' size='1.5' color='#ff1717'>AFD Dispatch</t><br/><br/>A building near %1 needs repairing and has been marked on your map.", _nearestLocation], "event"] spawn life_fnc_handleMessage;

        private _marker = createMarkerLocal [format ["building_repair%1", random 9999], _position];
        _marker setMarkerShapeLocal "ICON";
        _marker setMarkerTypeLocal "mil_pickup";
        _marker setMarkerTextLocal format ["%1 - Needs Repair", getText (configFile >> "CfgVehicles" >> typeOf _building >> "displayName")];
        _marker setMarkerColorLocal "ColorPink";

        [_marker, _homeOwner, _ruins] spawn{
            params ["_marker", "_homeOwner", "_ruins"];
            waitUntil {uiSleep 20; (isNull _homeOwner) || (isNull _ruins)};
            deleteMarker _marker;
        };
    };

    // Sent from buyer, pays medic
    case ("repairPayment"): {
        _repairHouseData params [
            ["_paymentFee", -1, [0]],
            ["_homeOwnerName", "", [""]],
            ["_houseType", "", [""]]
        ];

        if (_paymentFee isEqualTo -1) exitWith {};

        life_atmCash = life_atmcash + _paymentFee;
        life_uatmcashCacheC = ((life_atmcash / 2) + 8);
        [1] call life_fnc_ClupdatePartial;

        life_side_exp = life_side_exp + 150;

        [format ["You were paid $%1 for the repair work done to %2's %3", [_paymentFee] call life_fnc_numberText, _homeOwnerName, _houseType], "basic"] spawn life_fnc_handleMessage;
    };

    // Repair action for requested broken house
    case ("actionRepair"): {
        private _ruins = if ((((typeOf cursorObject) find "ruin") != -1) || (((typeOf cursorObject) find "dam") != -1)) then {cursorObject} else {objNull};
        if (isNull _ruins) exitWith {["You must be looking at the ruins of the building!"] spawn life_fnc_handleMessage};

        private _building = (nearestTerrainObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull];
        _building = if (isNull _building) then {(nearestObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull]} else {_building};

        if (isNull _building) exitWith {};
        if !(_building getVariable ["ga_repairRequested", false]) exitWith {};
        if !(damage _building isEqualTo 1) exitWith {};

        private _ownerIsOnline = !(isNull (allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo (_building getVariable ["ga_homeOwner", ""])}, objNull]));
        if !(_ownerIsOnline) exitWith {["You cannot repair this building as the home owner is currently offline.", "basic"] spawn life_fnc_handleMessage};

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

        private _homeOwner = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo (_building getVariable ["ga_homeOwner", ""])}, objNull];

        if (isNull _homeOwner) then {
            ["The repair was not completed as the home owner is offline and unable to pay.", "basic"] spawn life_fnc_handleMessage
        } else {
            [format ["House repair payment request sent to home owner of %1", getText (configFile >> "CfgVehicles" >> typeOf _building >> "displayName")], "basic"] spawn life_fnc_handleMessage;
            [["payForRequest", [_building, _ruins, player]], "life_fnc_civRepairBuilding", _homeOwner] spawn life_fnc_MP;
        };
    };
};
