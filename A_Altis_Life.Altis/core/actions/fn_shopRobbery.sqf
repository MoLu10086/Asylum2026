// File: fn_shopRobbery.sqf
// Description: Pawn Shop / Gun Store / Blueprint Workshop robberies. Short the breaker, hold the area, loot through the unlocked back gate.

params [
    ["_caseType", "", [""]],
    "_shopData"
];

switch (_caseType) do {

    case ("getConfig"): {
        _shopData params [["_shopKey", "", [""]]];

        // [display name, breaker, gate, vault, marker, state variable, hold seconds] -- what the vault gets stocked with lives in life_fnc_shopLootCfg
        switch (_shopKey) do {
            case ("pawn"): {
                ["Pawn Shop", pawn_breaker, pawn_gate, pawn_fridge, "rob_pawnshop", "SRV_pawnRobbery", 420]
            };
            case ("gunstore"): {
                ["Paros Gun Store", gunstore_breaker, gunstore_gate, gunstore_vault, "rob_gunstore", "SRV_gunstoreRobbery", 600]
            };
            case ("blueprint"): {
                ["Blueprint Workshop", blueprint_breaker, blueprint_gate, blueprint_box, "rob_blueprint", "SRV_blueprintRobbery", 600]
            };
            default {["", objNull, objNull, objNull, "", "", 420]};
        };
    };

    // Shops whose robbery is live. Pull a key out and its breaker goes dead and the scroll action disappears.
    // Disabled: the breach step used the web UI wire-matching minigame, which no longer exists.
    case ("enabledShops"): {[]};

    case ("enabledBreakers"): {
        (["enabledShops"] call life_fnc_shopRobbery) apply {(["getConfig", [_x]] call life_fnc_shopRobbery) param [1, objNull]}
    };

    // Seconds left on the 20 minute cooldown the three shops share -- 0 when a robbery can start.
    // Only a successful breach stamps index 0, so a hold that the cops break leaves this at 0.
    case ("cooldownRemaining"): {
        private _cooldown = 1200;
        private _last = -1800;

        {
            private _robbedAt = (missionNamespace getVariable [format ["SRV_%1Robbery", _x], []]) param [0, -1800];
            if (_robbedAt > _last) then {_last = _robbedAt};
        } forEach ["pawn", "gunstore", "blueprint"];

        ((_last + _cooldown) - serverTime) max 0
    };

    // True when _pos is within _range of a shop whose robbery is live. Spawn gating uses this -- see fn_spawnPointCfg / fn_spawnConfirm.
    case ("nearActiveRobbery"): {
        _shopData params [["_pos", [0,0,0], [[]]], ["_range", 1000, [0]]];

        // State flag first, so getConfig is only touched while something is actually being robbed.
        ({
            ((missionNamespace getVariable [format ["SRV_%1Robbery", _x], []]) param [1, false])
            && {(_pos distance2D (getMarkerPos ((["getConfig", [_x]] call life_fnc_shopRobbery) param [4, ""]))) <= _range}
        } count ["pawn", "gunstore", "blueprint"]) > 0
    };

    case ("findShop"): {
        _shopData params [["_object", objNull, [objNull]]];

        private _found = "";
        {
            (["getConfig", [_x]] call life_fnc_shopRobbery) params ["", "_breaker", "", "_lootObj"];
            if (_object in [_breaker, _lootObj]) exitWith {_found = _x};
        } forEach ["pawn", "gunstore", "blueprint"];
        _found
    };

    case ("findShopState"): {
        _shopData params [["_object", objNull, [objNull]]];

        private _shopKey = ["findShop", [_object]] call life_fnc_shopRobbery;
        if (_shopKey isEqualTo "") then {
            [-1800, false, false, 2]
        } else {
            missionNamespace getVariable [format ["SRV_%1Robbery", _shopKey], [-1800, false, false, 2]]
        };
    };

    case ("startBreaker"): {
        _shopData params [["_breaker", objNull, [objNull]]];

        private _shopKey = ["findShop", [_breaker]] call life_fnc_shopRobbery;
        if (_shopKey isEqualTo "") exitWith {};
        (["getConfig", [_shopKey]] call life_fnc_shopRobbery) params ["_name", "", "", "", "", "_stateVar"];
        if !(_shopKey in (["enabledShops"] call life_fnc_shopRobbery)) exitWith {[format ["The %1 breaker box has been replaced with a panel you cannot crack.", _name], "basic"] spawn life_fnc_handleMessage};
        private _state = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];

        if !(playerSide isEqualTo civilian) exitWith {};
        if !((vehicle player) isEqualTo player) exitWith {[2, "You cannot do this from within a vehicle."] call life_fnc_broadcast};
        // Gear checks up here with the other checks on yourself, same order and wording the convoy uses. The boltcutter is required, not spent.
        if ((primaryWeapon player) isEqualTo "") exitWith { ["You'll need a bigger gun to pull this off...", "basic"] spawn life_fnc_handleMessage; };
        if (life_inv_boltCutter <= 0) exitWith { ["You need a boltcutter to do this.", "basic"] spawn life_fnc_handleMessage; };
        if (_state param [1, false]) exitWith {[format ["The %1 is already being robbed!", _name], "basic"] spawn life_fnc_handleMessage};
        if (_state param [2, false]) exitWith {[format ["The %1 back gate is already open!", _name], "basic"] spawn life_fnc_handleMessage};
        if ({private _s = missionNamespace getVariable [format ["SRV_%1Robbery", _x], []]; (_s param [1, false]) || (_s param [2, false])} count ["pawn", "gunstore", "blueprint"] > 0) exitWith {["Another shop robbery is already in progress!", "basic"] spawn life_fnc_handleMessage};
        if ([] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage};
        if !([_state param [3, 2]] call life_fnc_policeRequired) exitWith {};
        if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot do this. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast};
        private _cooldownLeft = ["cooldownRemaining"] call life_fnc_shopRobbery;
        if (_cooldownLeft > 0) exitWith {[format ["The shops are on alert after a recent robbery! Try again in %1 minute(s).", ceil (_cooldownLeft / 60)], "basic"] spawn life_fnc_handleMessage};
        if ((missionNamespace getVariable ["life_breakerFailTime", 0]) > time) exitWith {["The panel is still sparking from your last attempt. Give it a few seconds.", "basic"] spawn life_fnc_handleMessage};
        if (life_action_in_use) exitWith {};

        // Wire matching minigame instead of a plain progress bar
        life_action_in_use = true;
        private _isSuccess = ["play"] call life_fnc_breakerMinigame;
        life_action_in_use = false;

        if !(_isSuccess) exitWith {
            life_breakerFailTime = time + 10;
            ["The panel locks up as you botch the wiring! Wait for it to reset.", "basic"] spawn life_fnc_handleMessage;
        };
        if (!alive player || player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {};
        if ((player distance _breaker) >= 6) exitWith {["You have failed to short the breaker.", "basic"] spawn life_fnc_handleMessage};

        // Re-validate, the state may have changed during the bar
        if ((missionNamespace getVariable [_stateVar, [-1800, false]]) param [1, false]) exitWith {[format ["The %1 is already being robbed!", _name], "basic"] spawn life_fnc_handleMessage};
        if ([] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage};
        if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot do this. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast};

        ["robberyStarted", [player, _shopKey]] remoteExec ["TON_fnc_shopRobberySRV", 2];
    };

    // The vault itself is the container, so the loot menu is just life_fnc_openInventory -- guards live there.
    case ("lootShop"): {
        _shopData params [["_lootObj", objNull, [objNull]]];

        if (isNull _lootObj) exitWith {};
        if (life_action_in_use) exitWith {};

        [_lootObj] spawn life_fnc_openInventory;
    };

    case ("repairBreaker"): {
        _shopData params [["_breaker", objNull, [objNull]]];

        private _shopKey = ["findShop", [_breaker]] call life_fnc_shopRobbery;
        if (_shopKey isEqualTo "") exitWith {};
        (["getConfig", [_shopKey]] call life_fnc_shopRobbery) params ["_name", "", "", "", "", "_stateVar"];

        if !(playerSide isEqualTo west) exitWith {};
        if !((vehicle player) isEqualTo player) exitWith {[2, "You cannot do this from within a vehicle."] call life_fnc_broadcast};
        private _state = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];
        if !(_state param [1, false]) exitWith {[format ["The %1 breaker is not shorted.", _name], "basic"] spawn life_fnc_handleMessage};
        if (_state param [2, false]) exitWith {[format ["Too late, the %1 gate is already open!", _name], "basic"] spawn life_fnc_handleMessage};
        if (life_action_in_use) exitWith {};

        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progressBar = _control_group controlsGroupCtrl 100;
        private _progressText = _control_group controlsGroupCtrl 200;
        life_action_in_use = true;

        private _increment = 1;
        private _totalTime = 30;
        private _currentPoint = 0;
        private _loopDelay = _totalTime / floor(100 / _increment);
        private _text = format ["Repairing The %1 Breaker", _name];

        private _startCount = 0;
        _progressBar progressSetPosition _startCount;
        _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

        [["Acts_TerminalOpen", (_totalTime * 5), "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 40})] spawn life_fnc_MP;

        private _isSuccess = for "_i" from 0 to 1 step 0 do {

            uiSleep _loopDelay;

            if (isNull _progressBar) exitWith {["You have failed to repair the breaker.", "basic"] spawn life_fnc_handleMessage; false};

            _currentPoint = (progressPosition _progressBar) + (_increment / 100);

            _progressBar progressSetPosition _currentPoint;
            _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

            if (_currentPoint >= 1) exitWith {true};
            if ((speed player) >= 3) exitWith {["You have failed to repair the breaker.", "basic"] spawn life_fnc_handleMessage; false};
            if !(isNull objectParent player) exitWith {["You have failed to repair the breaker.", "basic"] spawn life_fnc_handleMessage; false};
            if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {["You have failed to repair the breaker.", "basic"] spawn life_fnc_handleMessage; false};
            if (!life_action_in_use || !alive player || ((player distance _breaker) >= 5)) exitWith {["You have failed to repair the breaker.", "basic"] spawn life_fnc_handleMessage; false};
            if !((missionNamespace getVariable [_stateVar, [-1800, false]]) param [1, false]) exitWith {[format ["The %1 robbery has already ended.", _name], "basic"] spawn life_fnc_handleMessage; false};
            if ((missionNamespace getVariable [_stateVar, [-1800, false, false]]) param [2, false]) exitWith {[format ["Too late, the %1 gate is already open!", _name], "basic"] spawn life_fnc_handleMessage; false};

            false;
        };

        ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

        life_action_in_use = false;

        [_control_group] call life_fnc_deleteProgressBar;

        if !(_isSuccess) exitWith {};

        // Re-validate, the robbery may have ended during the bar
        _state = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];
        if !(_state param [1, false]) exitWith {[format ["The %1 robbery has already ended.", _name], "basic"] spawn life_fnc_handleMessage};
        if (_state param [2, false]) exitWith {[format ["Too late, the %1 gate is already open!", _name], "basic"] spawn life_fnc_handleMessage};

        ["robberyStopped", [player, _shopKey]] remoteExec ["TON_fnc_shopRobberySRV", 2];
    };

    // The cop answer to a breach that already happened: shut the looting down before the 10 minutes are up.
    // Same shape as repairBreaker, one stage later -- that one needs the gate shut, this one needs it open.
    case ("secureVault"): {
        _shopData params [["_lootObj", objNull, [objNull]]];

        private _shopKey = ["findShop", [_lootObj]] call life_fnc_shopRobbery;
        if (_shopKey isEqualTo "") exitWith {};
        (["getConfig", [_shopKey]] call life_fnc_shopRobbery) params ["_name", "", "", "", "", "_stateVar"];

        if !(playerSide isEqualTo west) exitWith {};
        if !((vehicle player) isEqualTo player) exitWith {[2, "You cannot do this from within a vehicle."] call life_fnc_broadcast};
        private _state = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];
        if !(_state param [2, false]) exitWith {[format ["The %1 gate is not open.", _name], "basic"] spawn life_fnc_handleMessage};
        if (_lootObj getVariable ["ga_shopSecured", false]) exitWith {[format ["The %1 vault is already secured.", _name], "basic"] spawn life_fnc_handleMessage};
        if (life_action_in_use) exitWith {};

        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progressBar = _control_group controlsGroupCtrl 100;
        private _progressText = _control_group controlsGroupCtrl 200;
        life_action_in_use = true;

        private _increment = 1;
        private _totalTime = 20;
        private _currentPoint = 0;
        private _loopDelay = _totalTime / floor(100 / _increment);
        private _text = format ["Securing The %1 Vault", _name];

        private _startCount = 0;
        _progressBar progressSetPosition _startCount;
        _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

        [["Acts_TerminalOpen", (_totalTime * 5), "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 40})] spawn life_fnc_MP;

        private _isSuccess = for "_i" from 0 to 1 step 0 do {

            uiSleep _loopDelay;

            if (isNull _progressBar) exitWith {["You have failed to secure the vault.", "basic"] spawn life_fnc_handleMessage; false};

            _currentPoint = (progressPosition _progressBar) + (_increment / 100);

            _progressBar progressSetPosition _currentPoint;
            _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

            if (_currentPoint >= 1) exitWith {true};
            if ((speed player) >= 3) exitWith {["You have failed to secure the vault.", "basic"] spawn life_fnc_handleMessage; false};
            if !(isNull objectParent player) exitWith {["You have failed to secure the vault.", "basic"] spawn life_fnc_handleMessage; false};
            if (player getVariable ["ga_downed", false] || player getVariable ["ga_restrained", false]) exitWith {["You have failed to secure the vault.", "basic"] spawn life_fnc_handleMessage; false};
            if (!life_action_in_use || !alive player || ((player distance _lootObj) >= 5)) exitWith {["You have failed to secure the vault.", "basic"] spawn life_fnc_handleMessage; false};
            if !((missionNamespace getVariable [_stateVar, [-1800, false, false]]) param [2, false]) exitWith {[format ["The %1 gate has already re-locked.", _name], "basic"] spawn life_fnc_handleMessage; false};
            if (_lootObj getVariable ["ga_shopSecured", false]) exitWith {[format ["The %1 vault is already secured.", _name], "basic"] spawn life_fnc_handleMessage; false};

            false;
        };

        ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

        life_action_in_use = false;

        [_control_group] call life_fnc_deleteProgressBar;

        if !(_isSuccess) exitWith {};

        // Re-validate, the window may have closed during the bar
        _state = missionNamespace getVariable [_stateVar, [-1800, false, false, 2]];
        if !(_state param [2, false]) exitWith {[format ["The %1 gate has already re-locked.", _name], "basic"] spawn life_fnc_handleMessage};

        ["vaultSecured", [player, _shopKey]] remoteExec ["TON_fnc_shopRobberySRV", 2];
    };
};
