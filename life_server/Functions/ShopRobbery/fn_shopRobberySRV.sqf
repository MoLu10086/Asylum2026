// File: fn_shopRobberySRV.sqf
// Description: Server side of the Pawn Shop / Gun Store / Blueprint Workshop robberies.

params [
    ["_caseType", "", [""]],
    "_shopData"
];

private _lootTime = 900;  // gate and vault re-lock 15 minutes after opening
private _zoneSize = 35;  // robbers must stay within this range of the gate

private _setGateLocked = {
    params ["_gate", "_locked"];
    private _doorCount = (getNumber (configFile >> "CfgVehicles" >> (typeOf _gate) >> "numberOfDoors")) max 1;
    for "_i" from 1 to _doorCount do {
        _gate setVariable [format ["bis_disabled_Door_%1", _i], [0, 1] select _locked, true];
        _gate animate [format ["Door_%1_rot", _i], [1, 0] select _locked];
    };
};

// Rolls a weighted loot table into the [[item, count], ...] shape the trunk menu reads, plus its total weight.
private _rollTable = {
    params ["_table", "_pulls", "_virtual"];

    private _inv = [];
    private _weight = 0;
    if (_table isEqualTo [] || _pulls < 1) exitWith {[_inv, _weight]};

    for "_i" from 1 to _pulls do {
        (selectRandomWeighted _table) params ["_item", ["_count", 1, [0, []]]];
        // A count may be a fixed number or a [min, max] pair rolled per spawn
        if (_count isEqualType []) then {_count = (_count select 0) + floor (random (((_count select 1) - (_count select 0)) + 1))};
        private _index = _inv findIf {(_x select 0) isEqualTo _item};
        if (_index isEqualTo -1) then {
            _inv pushBack [_item, _count];
        } else {
            (_inv select _index) set [1, ((_inv select _index) select 1) + _count];
        };

        private _itemWeight = if (_virtual) then {
            ["getItemWeight", _item] call life_fnc_virtItemCfg
        } else {
            getNumber (missionConfigFile >> "CfgWeights" >> _item >> "weight")
        };
        _weight = _weight + (_itemWeight * _count);
    };

    [_inv, _weight]
};

// Sets drawn from a weighted pool a random number of times, on top of the weighted pulls -- a set is loot that has to arrive together (a gun and its ammo), and a one-entry table drawn once is how a shop guarantees loot.
private _rollSets = {
    params ["_result", "_sets", ["_virtual", false]];
    _result params ["_inv", "_weight"];
    _sets params [["_min", 0, [0]], ["_max", 0, [0]], ["_table", [], [[]]]];

    if (_table isEqualTo [] || _max < 1) exitWith {[_inv, _weight]};

    private _draws = _min + floor (random ((_max - _min) + 1));
    for "_i" from 1 to _draws do {
        {
            _x params ["_item", ["_count", 1, [0, []]]];
            // A count may be a fixed number or a [min, max] pair rolled per spawn
            if (_count isEqualType []) then {_count = (_count select 0) + floor (random (((_count select 1) - (_count select 0)) + 1))};

            private _index = _inv findIf {(_x select 0) isEqualTo _item};
            if (_index isEqualTo -1) then {
                _inv pushBack [_item, _count];
            } else {
                (_inv select _index) set [1, ((_inv select _index) select 1) + _count];
            };

            private _itemWeight = if (_virtual) then {
                ["getItemWeight", _item] call life_fnc_virtItemCfg
            } else {
                getNumber (missionConfigFile >> "CfgWeights" >> _item >> "weight")
            };
            _weight = _weight + (_itemWeight * _count);
        } forEach (selectRandomWeighted _table);
    };

    [_inv, _weight]
};

// Fills the vault from life_fnc_shopLootCfg. ga_shopVault is the flag the loot menu and scroll action gate on.
private _stockVault = {
    params ["_lootObj", "_shopKey"];
    if (isNull _lootObj) exitWith {};

    ([_shopKey] call life_fnc_shopLootCfg) params [["_vCap", 100], ["_pCap", 0], ["_vPulls", 0], ["_pPulls", 0], ["_vTable", []], ["_pTable", []], ["_pSets", []], ["_vSets", []]];

    // One extra virtual pull per cop online, so a busier server is worth the heat
    private _vInv = [_vTable, _vPulls + (call life_fnc_copsOnline), true] call _rollTable;
    private _pInv = [_pTable, _pPulls, false] call _rollTable;
    _vInv = [_vInv, _vSets, true] call _rollSets;
    _pInv = [_pInv, _pSets] call _rollSets;

    _lootObj setVariable ["ga_vcap", _vCap max (_vInv select 1), true];
    _lootObj setVariable ["ga_phys_cap", _pCap max (_pInv select 1), true];
    _lootObj setVariable ["ga_vinv", _vInv, true];
    _lootObj setVariable ["ga_pinv", _pInv, true];
    _lootObj setVariable ["ga_shopVault", _shopKey, true];
};

// Clearing ga_shopVault closes the menu on anyone still in it, so wipe the contents in the same pass.
private _wipeVault = {
    params ["_lootObj"];
    if (isNull _lootObj) exitWith {};

    _lootObj setVariable ["ga_shopVault", nil, true];
    _lootObj setVariable ["ga_vinv", [[], 0], true];
    _lootObj setVariable ["ga_pinv", [[], 0], true];
    _lootObj setVariable ["ga_activeTrunk", nil, true];
};

switch (_caseType) do {

    case ("initShops"): {

        // Gates stay locked until the breaker has been shorted
        {
            (["getConfig", [_x]] call life_fnc_shopRobbery) params ["", "_breaker", "_gate", "_lootObj"];
            [_gate, true] call _setGateLocked;
            _gate allowDamage false;
            [_lootObj] call _wipeVault;
            _lootObj setVariable ["ga_shopSecured", false, true];
        } forEach ["pawn", "gunstore", "blueprint"];

        // Permanently lock the back door of each shop house so the breached gate is the only way in
        {
            private _targetPos = _x;
            private _house = nearestObject [_targetPos, "House_F"];
            if (isNull _house) then {
                diag_log format ["[shopRobbery] No house found near %1, back door not locked", _targetPos];
            } else {
                _house setVariable ["bis_disabled_Door_3", 1, true];
                _house animate ["Door_3_rot", 0];
            };
        } forEach [
            [20952.2, 16853.8, 2.726],  // Paros Gun Store
            [16631.7, 16132.9, 1.496],  // Pawn Shop
            [9412.8, 15887.5, 1.431]    // Blueprint Workshop
        ];
    };

    case ("robberyStarted"): {
        _shopData params [
            ["_unit", objNull, [objNull]],
            ["_shopKey", "", [""]]
        ];

        if (isNull _unit) exitWith {};
        (["getConfig", [_shopKey]] call life_fnc_shopRobbery) params ["_name", "_breaker", "_gate", "_lootObj", "_marker", "_stateVar", ["_holdTime", 420]];
        if (_name isEqualTo "") exitWith {};
        private _state = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];

        // Re-validate on the server
        if ([] call life_fnc_activeFederalEvent) exitWith {};
        if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {};
        if (_state param [1, false] || _state param [2, false]) exitWith {};
        if ((["cooldownRemaining"] call life_fnc_shopRobbery) > 0) exitWith {};
        if ({private _s = missionNamespace getVariable [format ["SRV_%1Robbery", _x], []]; (_s param [1, false]) || (_s param [2, false])} count ["pawn", "gunstore", "blueprint"] > 0) exitWith {};

        // Robbery is live
        _state set [1, true];
        publicVariable _stateVar;

        private _zonePos = getPosATL _gate;
        private _getRobbers = {allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && ((_x distance2D _zonePos) <= _zoneSize) && side _x isEqualTo civilian}};
        private _robbers = call _getRobbers;
        private _robberPIDs = _robbers apply {getPlayerUID _x};
        private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

        format ["-SHOPROBBERY- -LOGGED(%1)- %2 robbery started by %3. Cops: %4, Robbers: %5", ASY_Server, _name, name _unit, _copPIDs, _robberPIDs] call A3Log;

        // Notify players
        [[0, 1, 2], format ["The alarm at the %1 has been triggered!", _name]] remoteExec ["life_fnc_broadcast", west];
        [format ["The %1 is being robbed!", _name], "copalert"] remoteExec ["life_fnc_handleMessage", west];
        [format ["You shorted the %1 breaker! Hold the area for %2 minutes while the gate security cycles.", _name, round (_holdTime / 60)], "warning"] remoteExec ["life_fnc_handleMessage", _robbers];

        _marker setMarkerColor "ColorRed";
        _marker setMarkerText format ["%1 (ROBBERY IN PROGRESS)", _name];

        // Alarm runs in its own thread like the gas station raid, so the first blast lands on the breach instead of ten seconds later; it stops when the robbery does or the gate opens.
        [_gate, _stateVar, _holdTime] spawn {
            params ["_gate", "_stateVar", "_holdTime"];

            private _until = serverTime + _holdTime;
            while {serverTime < _until} do {
                private _alarmState = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];
                if !(_alarmState param [1, false]) exitWith {};
                if (_alarmState param [2, false]) exitWith {};

                // The position is ASL -- getPosATL buried it the terrain height below the listener, so the higher a shop sat the quieter (or inaudible) it got.
                playSound3D [MISSION_ROOT + "sounds\bankalarm.ogg", _gate, false, getPosASL _gate, 5, 1, 50];
                uiSleep 5;
            };
        };

        // Hold the area for the full timer; cops can end it early by repairing the breaker
        _breaker setVariable ["ga_breakerRepaired", false, true];
        private _startTime = serverTime;
        private _success = false;
        while {true} do {
            uiSleep 10;
            if (_breaker getVariable ["ga_breakerRepaired", false]) exitWith {};
            if ((count (call _getRobbers)) isEqualTo 0) exitWith {};
            if (_startTime < serverTime - _holdTime) exitWith {_success = true};
        };

        // Breaker repaired, or all robbers dead, restrained, or gone. Index 0 is left alone -- nothing was breached, so the shared cooldown does not start and the next crew can go straight away.
        if !(_success) exitWith {
            private _repaired = _breaker getVariable ["ga_breakerRepaired", false];
            _breaker setVariable ["ga_breakerRepaired", false, true];
            _state set [1, false];
            publicVariable _stateVar;

            _marker setMarkerColor "ColorOrange";
            _marker setMarkerText _name;

            if (_repaired) then {
                [format ["The %1 breaker has been repaired and the robbery stopped!", _name], "copalert"] remoteExec ["life_fnc_handleMessage", west];
                [[0, 1], format ["The APD has repaired the %1 breaker and stopped the robbery!", _name]] remoteExec ["life_fnc_broadcast", civilian];
            } else {
                [format ["The robbery at the %1 has been stopped!", _name], "copalert"] remoteExec ["life_fnc_handleMessage", west];
                [[0, 1], format ["The APD has stopped the robbery at the %1!", _name]] remoteExec ["life_fnc_broadcast", civilian];
            };

            // Sheriffs share this one, unlike the federal events -- deliberate, do not swap in life_fnc_eventCops.
            private _cops = allPlayers select {side _x isEqualTo west && ((_x distance (getMarkerPos "Respawn_west")) > 800) && ((_x distance2D _zonePos) < 2000)};
            private _copPayout = 5000 * (count _robbers);
            if ((count _cops) > 0 && _copPayout > 0) then {
                [2, _copPayout, "copSplit"] remoteExec ["life_fnc_adjustMoney", _cops];
                [[0, 1], format ["You received $%1 for stopping the %2 robbery.", [_copPayout] call life_fnc_numberText, _name]] remoteExec ["life_fnc_broadcast", _cops];
            };
            {[_x, 50, true] remoteExec ["life_fnc_addPrestige", _x];} forEach (allPlayers select {side _x isEqualTo west});

            format ["-SHOPROBBERY- -LOGGED(%1)- %2 robbery stopped by the APD.", ASY_Server, _name] call A3Log;
        };

        // Unlock the back gate and stock the vault
        [_gate, false] call _setGateLocked;
        [_lootObj, _shopKey] call _stockVault;

        _state set [0, serverTime];
        _state set [2, true];
        publicVariable _stateVar;

        SRV_lastRobbery = serverTime;
        publicVariable "SRV_lastRobbery";

        _robbers = call _getRobbers;
        _robberPIDs = _robbers apply {getPlayerUID _x};
        [75, true] remoteExec ["life_fnc_addInfamy", _robbers];
        {[_x, 25, true] remoteExec ["life_fnc_addPrestige", _x];} forEach (allPlayers select {side _x isEqualTo west});

        [[0, 1], format ["The %1 back gate is open! Security will re-lock it in %2 minutes.", _name, round (_lootTime / 60)]] remoteExec ["life_fnc_broadcast", _robbers];
        [format ["The %1 back gate has been breached!", _name], "copalert"] remoteExec ["life_fnc_handleMessage", west];

        format ["-SHOPROBBERY- -LOGGED(%1)- %2 breached. Cops: %3, Robbers: %4", ASY_Server, _name, _copPIDs, _robberPIDs] call A3Log;

        // Looting window, closes early if picked clean or if a cop secures the vault
        private _openedTime = serverTime;
        private _vaultEmpty = {
            (((_this getVariable ["ga_vinv", [[], 0]]) param [0, []]) isEqualTo []) && (((_this getVariable ["ga_pinv", [[], 0]]) param [0, []]) isEqualTo [])
        };
        waitUntil {uiSleep 10; (_openedTime < serverTime - _lootTime) || (_lootObj call _vaultEmpty) || (_lootObj getVariable ["ga_shopSecured", false])};

        // A cop locking it up takes effect at once. The timer and a picked-clean shop still get the minute.
        if !(_lootObj getVariable ["ga_shopSecured", false]) then {
            [format ["The %1 gate will re-lock in 1 minute!", _name], "warning"] remoteExec ["life_fnc_handleMessage", (allPlayers select {(_x distance2D _zonePos) <= 75})];
            uiSleep 60;
        };

        // Lock everything back up. Anything still sitting in the vault is gone.
        [_gate, true] call _setGateLocked;
        [_lootObj] call _wipeVault;
        _lootObj setVariable ["ga_shopSecured", false, true];

        _state set [1, false];
        _state set [2, false];
        publicVariable _stateVar;

        _marker setMarkerColor "ColorOrange";
        _marker setMarkerText _name;

        [format ["The %1 has been secured and the gate re-locked.", _name], "copalert"] remoteExec ["life_fnc_handleMessage", west];
        format ["-SHOPROBBERY- -LOGGED(%1)- %2 robbery finished, gate re-locked.", ASY_Server, _name] call A3Log;
    };

    case ("robberyStopped"): {
        _shopData params [
            ["_unit", objNull, [objNull]],
            ["_shopKey", "", [""]]
        ];

        if (isNull _unit || !(side _unit isEqualTo west)) exitWith {};
        (["getConfig", [_shopKey]] call life_fnc_shopRobbery) params ["_name", "_breaker", "", "", "", "_stateVar"];
        if (_name isEqualTo "") exitWith {};
        private _state = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];

        // Only while the hold is running and the gate is still shut
        if !(_state param [1, false]) exitWith {};
        if (_state param [2, false]) exitWith {};
        if (_breaker getVariable ["ga_breakerRepaired", false]) exitWith {};

        _breaker setVariable ["ga_breakerRepaired", true, true];
        [_unit, 100, true] remoteExec ["life_fnc_addPrestige", _unit];
        [[0, 1], "You repaired the breaker and stopped the robbery!"] remoteExec ["life_fnc_broadcast", _unit];

        format ["-SHOPROBBERY- -LOGGED(%1)- %2 breaker repaired by %3.", ASY_Server, _name, name _unit] call A3Log;
    };

    case ("vaultSecured"): {
        _shopData params [
            ["_unit", objNull, [objNull]],
            ["_shopKey", "", [""]]
        ];

        if (isNull _unit || {!(side _unit isEqualTo west)}) exitWith {};
        // The sender is whoever remoteExec'd this, not whoever the payload names.
        if (!isRemoteExecuted || {(owner _unit) isNotEqualTo remoteExecutedOwner}) exitWith {};

        (["getConfig", [_shopKey]] call life_fnc_shopRobbery) params ["_name", "", "_gate", "_lootObj", "", "_stateVar"];
        if (_name isEqualTo "") exitWith {};
        if (isNull _lootObj || {isNull _gate}) exitWith {};

        private _state = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];
        // Only while the gate is actually open, and only once.
        if !(_state param [2, false]) exitWith {};
        if (_lootObj getVariable ["ga_shopSecured", false]) exitWith {};
        if !(alive _unit && {(_unit distance _lootObj) < 8}) exitWith {};

        // The robberyStarted loop watches this and locks the gate and the vault without the usual minute.
        _lootObj setVariable ["ga_shopSecured", true, true];

        // Emptied here rather than waiting on that loop, so nobody keeps looting for another 10 seconds.
        [_lootObj] call _wipeVault;

        [_unit, 100, true] remoteExec ["life_fnc_addPrestige", _unit];
        [format ["The %1 vault has been secured and the gate is being locked!", _name], "copalert"] remoteExec ["life_fnc_handleMessage", west];
        [[0, 1], format ["The APD secured the %1 vault, the looting is over!", _name]] remoteExec ["life_fnc_broadcast", civilian];

        format ["-SHOPROBBERY- -LOGGED(%1)- %2 vault secured by %3.", ASY_Server, _name, name _unit] call A3Log;
    };
};
