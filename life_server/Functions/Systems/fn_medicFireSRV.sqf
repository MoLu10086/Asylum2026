// File: fn_medicFireSRV.sqf
// Author: Mr. Slick & ObiWoki
// Description: Handles server side fire stuff

params [
    ["_caseType", "", [""]],
    "_fireData"
];

private _initialWaitTime = 1800; // 1800
private _houseFireDuration = 900; // 900

switch (_caseType) do {
    case ("initArson"): {
        _fireData params [
            ["_houseOnFireObj", objNull, [objNull]]
        ];
        if (count SRV_houseOnFire >= 5) exitWith {};

        SRV_houseOnFire pushBack _houseOnFireObj;
        publicVariable "SRV_houseOnFire";

        private _nearbyPlayers = allPlayers select {_x distance2D _houseOnFireObj <= 25};
        ["A house nearby you is about to catch on fire! Run Run Run!"] remoteExec ["life_fnc_handleMessage", _nearbyPlayers];

        sleep 3;

        private _houseOwnerObj = allPlayers param [(allPlayers findIf {((_houseOnFireObj getVariable ["ga_homeOwner", "Error UID"]) isEqualTo (getPlayerUID _x))}), objNull];
        private _nearestLocation = text (nearestLocations [_houseOnFireObj, ["NameCityCapital", "NameCity", "NameVillage"], 5000] param [0, "Unknown Location"]);
        private _houseType = typeOf _houseOnFireObj;
        private _fireStarted = serverTime;

        _houseOnFireObj setVariable ["ga_houseOnFire", true, true];
        _houseOnFireObj setVariable ["ga_firePriority", false, true];

        if !(isNull _houseOwnerObj) then {
            [format ["Your building near %1 has been set on fire, AFD have been dispatched to the scene!", _nearestLocation]] remoteExec ["life_fnc_handleMessage", _houseOwnerObj];
        };

        // Medic info is also sent here
        ["clientFireEffects", [_houseOnFireObj, _houseType]] remoteExec ["life_fnc_medicFireClient", -2];

        // For putting out the fire serverside
        ["handleFire", [_houseOnFireObj, _houseOwnerObj]] spawn TON_fnc_medicFireSRV;

        waitUntil {uiSleep 10; !(_houseOnFireObj getVariable ["ga_houseOnFire", false]) || (_fireStarted < serverTime - _houseFireDuration)};

        _houseOnFireObj setVariable ["ga_houseOnFire", false, true];

        SRV_houseOnFire = SRV_houseOnFire - [_houseOnFireObj];
        publicVariable "SRV_houseOnFire";
    };

    // Spawned from this file when a house is targeted to be on fire. Loops until fire is put out
	case ("handleFire"): {

		_fireData params [
		  ["_houseOnFireObj", objNull, [objNull]],
		  ["_houseOwnerObj", objNull, [objNull]]
		];

        _houseOnFireObj setDamage 0.9;
        _houseOnFireObj allowDamage false;

        private _nearestLocation = text (nearestLocations [_houseOnFireObj, ["NameCityCapital", "NameCity", "NameVillage"], 5000] param [0, "Unknown Location"]);
		private _findNearbyFireFightersCompleted = {
            allPlayers select {(side _x isEqualTo independent) && !(isNull _x) && (_x getVariable ["ga_hoseComplete", false]) && (_x distance2D _houseOnFireObj <= 45)};
		};
        private _findNearbyFireFighters = {
            allPlayers select {(side _x isEqualTo independent) && !(isNull _x) && (uniform _x isEqualTo "U_C_ConstructionCoverall_Red_F") && (_x distance2D _houseOnFireObj <= 45)};
        };

        private _timeNeeded = {
            params ["_fireFighterCount"];
            private _time = switch (true) do {
                case (_fireFighterCount >= 5): {60}; // 1 Minutes
                case (_fireFighterCount isEqualTo 4): {120}; // 2 Minutes
                case (_fireFighterCount isEqualTo 3): {180}; // 3 Minutes
                case (_fireFighterCount isEqualTo 2): {240}; // 4 Minutes
                case (_fireFighterCount isEqualTo 1): {300}; // 5 Minutes
                default {600}; // 10 Minutes
            };
            _time
        };

        // Init loop stuff
        private _fireActive = true;
        private _fireFightersFinishedInTime = false;
        private _fireExtinguished = false;
        private _fireStarted = serverTime;
        private _firstFireFighterArrived = -2200;

		while {_fireActive} do {
            if (_fireStarted < serverTime - _houseFireDuration) exitWith {_fireActive = false};
            if (_fireFightersFinishedInTime) exitWith {_fireActive = false};
            if !(_houseOnFireObj getVariable ["ga_houseOnFire", true]) exitWith {_fireActive = false; _fireExtinguished = true;};

            if (_houseOnFireObj getVariable ["ga_firePriority",false]) then {
                // Sorry for whoever is looking at this
                private _nearbyFireFightersObjs = call _findNearbyFireFighters;
                private _nearbyFireFighersDoneObjs = call _findNearbyFireFightersCompleted;

                private _doneFireFighterCount = count _nearbyFireFighersDoneObjs;
                private _fireFighterCount = count _nearbyFireFightersObjs;

                private _timeToSleep = [_fireFighterCount] call _timeNeeded;

                private _firstFireFighterArrived = if ((_firstFireFighterArrived isEqualTo -2200) && (_fireFighterCount isNotEqualTo 0)) then {serverTime} else {_firstFireFighterArrived};
                private _firstFireFighterArrived = if ((_firstFireFighterArrived isNotEqualTo -2200) && (_fireFighterCount isEqualTo 0)) then {-2200} else {_firstFireFighterArrived};
                private _fireFightersArrived = (_firstFireFighterArrived isNotEqualTo -2200);

                if ((_fireFightersArrived) && (_fireStarted < serverTime - _timeToSleep) && (_doneFireFighterCount >= 1)) exitWith {
                    _fireActive = false;
                    _fireFightersFinishedInTime = true;
                };
            };

            uiSleep 10;
        };

        // Pay out if fighters put out flames
		if (_fireFightersFinishedInTime) then {

            // [format ["<t align='center' size='1.5' color='#ff1717'>AFD House Fire</t><br/><br/>A building near %1 has had it flames put out by AFD firefighters. Every firefighter has been paid for their swift response. Thank you for keeping Altis safe!", _nearestLocation], "event"] remoteExec ["life_fnc_handleMessage", independent];

            _houseOnFireObj setVariable ["ga_houseOnFire", false, true];
            _houseOnFireObj setDamage 0;
            _houseOnFireObj allowDamage true;

            private _buildingSellPrice = ["getSellPrice", typeOf _houseOnFireObj] call life_fnc_houseConfig;
            private _fee = _buildingSellPrice * 0.18;

            ["fireFighterPayment", [_fee, (_houseOnFireObj getVariable ["ga_homeOwner", "Error UID"]), typeOf _houseOnFireObj, _houseOnFireObj]] remoteExec ["life_fnc_medicFireClient", (call _findNearbyFireFighters)];
		} else {
            if !(_fireExtinguished) then {
                _houseOnFireObj allowDamage true;
                _houseOnFireObj setDamage 1;
                // [format ["<t align='center' size='1.5' color='#ff1717'>AFD House Fire</t><br/><br/>A building near %1 was engulfed in flames which destroyed the entire house.", _nearestLocation], "event"] remoteExec ["life_fnc_handleMessage", independent];
            };
        };
        };

    // Civilian uses fire extinguisher to fully extinguish fire
    case ("useFireExtinguisher"): {
        _fireData params [
            ["_houseOnFireObj", objNull, [objNull]],
            ["_playerObj", objNull, [objNull]]
        ];

        if (isNull _houseOnFireObj || isNull _playerObj) exitWith {};
        if !(_houseOnFireObj getVariable ["ga_houseOnFire", false]) exitWith {};

        private _nearestLocation = text (nearestLocations [_houseOnFireObj, ["NameCityCapital", "NameCity", "NameVillage"], 5000] param [0, "Unknown Location"]);

        // Fully extinguish the fire
        _houseOnFireObj setVariable ["ga_houseOnFire", false, true];
        _houseOnFireObj setDamage 0;
        _houseOnFireObj allowDamage true;

        SRV_houseOnFire = SRV_houseOnFire - [_houseOnFireObj];
        publicVariable "SRV_houseOnFire";

        // Notify nearby players
        private _nearbyPlayers = allPlayers select {_x distance2D _houseOnFireObj <= 100};
        [format ["%1 used a fire extinguisher and fully extinguished the fire near %2!", name _playerObj, _nearestLocation]] remoteExec ["life_fnc_handleMessage", _nearbyPlayers];

        // Log the action
        [["-FIRE-", _playerObj, (profileName), format ["used fire extinguisher to fully extinguish fire at %1", getPosATL _houseOnFireObj]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
    };
};
