// File: fn_jewelryEmporium.sqf
// Author: Mr. Slick

params [
  ["_caseType", "", [""]],
  "_jewelryData"
];

switch (_caseType) do {

    case ("startDrill"): {

        if (SRV_jewelryEmporiumSRV param [1, false]) exitWith {["The Jewelry Emporium is already being drilled!"] spawn life_fnc_handleMessage};


        if !(playerSide isEqualTo civilian) exitWith {};
        if (toLower (primaryWeapon player) in life_nonCartelGuns) exitWith {["You'll need a bigger gun to pull this off...", "basic"] spawn life_fnc_handleMessage;};
        if (life_inv_drill <= 0 || life_inv_jewelCrowbar <= 0) exitWith {["You need a diamond tip drill to do this and a crowbar for later.", "basic"] spawn life_fnc_handleMessage;};
        if !((vehicle player) isEqualTo player) exitWith {[2, "You cannot do this from within a vehicle."] call life_fnc_broadcast};
        if ([] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;};
        if !([SRV_jewelryEmporiumSRV select 6] call life_fnc_policeRequired) exitWith {};
        if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot start the robbery. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast};
        if ((SRV_jewelryEmporiumSRV param [0, -1800]) > serverTime - 1800) exitWith {
            [format ["The Jewelry Emporium has recently been breached! Try again in %1 minute(s).", ceil( (((SRV_jewelryEmporiumSRV param [0, -1800]) + 1800) - serverTime) / 60 ) ], "basic"] spawn life_fnc_handleMessage;
        };

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progressBar = _control_group controlsGroupCtrl 100;
        private _progressText = _control_group controlsGroupCtrl 200;
        life_action_in_use = true;

        // Init [out of 100]
        private _increment = 1;
        private _totalTime = 10;
        private _currentPoint = 0;
        private _loopDelay = _totalTime / floor(100 / _increment);
        private _text = format ["Placing Drill On Jewelry Emporium Door"];

        // Start progress bar
        private _startCount = 0;
        _progressBar progressSetPosition _startCount;
        _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

        // Animate action
        [["Acts_TerminalOpen", (_totalTime * 5), "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 40})] spawn life_fnc_MP;

        // Animate progress bar and return result
        private _isSuccess = for "_i" from 0 to 1 step 0 do {

        // Loop delay
        uiSleep _loopDelay;

        // Error checks
        if (isNull _progressBar) exitWith {["You have failed to start the drill", "basic"] spawn life_fnc_handleMessage; false};

        // Update current position
        _currentPoint = (progressPosition _progressBar) + (_increment / 100);

        // Update progress bar
        _progressBar progressSetPosition _currentPoint;
        _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

        // Check to exit
        if (_currentPoint >= 1) exitWith {true};
        if ((speed player) >= 3) exitWith {["You have failed to start the drill", "basic"] spawn life_fnc_handleMessage; false};
        if !(isNull objectParent player) exitWith {["You have failed to start the drill", "basic"] spawn life_fnc_handleMessage; false};
        if (!life_action_in_use || !alive player) exitWith {["You have failed to start the drill", "basic"] spawn life_fnc_handleMessage; false};

        false;
        };

        ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

        life_action_in_use = false;

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        if !(_isSuccess) exitWith {};

        if ([] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;};
        if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot start the robbery. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast};
        // Re-checked here too, otherwise cops disconnecting during the 10 second placement lets the event start under the threshold
        if !([SRV_jewelryEmporiumSRV select 6] call life_fnc_policeRequired) exitWith {};

        uiSleep (random 2);
        uiSleep (random 1);

        if (SRV_jewelryEmporiumSRV param [1, false]) exitWith {["The Jewelry Emporium is already being drilled!"] spawn life_fnc_handleMessage};

        ["jewelrydrilled", 1] call life_fnc_statArrUpdate;
        [["robberyStarted", [player]], "TON_fnc_jewelryEmporiumSRV", 2] spawn life_fnc_MP;
    };

    case ("breakGlassCase"): {

        _jewelryData params [
        ["_oldCase", objNull, [objNull]]
        ];

        if (life_inv_jewelCrowbar <= 0) exitWith {[2, "You need a Crow Bar to open this safe."] call life_fnc_broadcast};
        if !(SRV_jewelryEmporiumSRV param [2, false]) exitWith {["You can't open this until the drilling has completed!", "basic"] spawn life_fnc_handleMessage;};
        if (life_action_in_use) exitWith {};
        if (isObjectHidden _oldCase) exitWith {};
        if (_oldCase getVariable ["ga_jewelCaseLooted", false]) exitWith {};
        if !(_oldCase in [life_jewerlyCase1, life_jewerlyCase2, life_jewerlyCase3, life_jewerlyCase4, life_jewerlyCase5, life_jewerlyCase6, life_jewerlyCase7, life_jewerlyCase8, life_jewerlyCase9, life_jewerlyCase10]) exitWith {};

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progressBar = _control_group controlsGroupCtrl 100;
        private _progressText = _control_group controlsGroupCtrl 200;
        life_action_in_use = true;

        // Init [out of 100]
        private _increment = 1;
        private _totalTime = 10;
        private _currentPoint = 0;
        private _loopDelay = _totalTime / floor(100 / _increment);
        private _text = format ["Prying Open Jewelry Case"];

        // Start progress bar
        private _startCount = 0;
        _progressBar progressSetPosition _startCount;
        _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

        // Animate action
        player switchMove "acts_millerDisarming_deskCrouch_loop";

        // Animate progress bar and return result
        private _isSuccess = for "_i" from 0 to 1 step 0 do {

            // Loop delay
            uiSleep _loopDelay;

            // Error checks
            if (isNull _progressBar) exitWith {["You have failed to break open the case", "basic"] spawn life_fnc_handleMessage; false};

            // Update current position
            _currentPoint = (progressPosition _progressBar) + (_increment / 100);

            // Update progress bar
            _progressBar progressSetPosition _currentPoint;
            _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

            // Check to exit
            if (_currentPoint >= 1) exitWith {true};
            if ((speed player) >= 3) exitWith {["You have failed to break open the case", "basic"] spawn life_fnc_handleMessage; false};
            if !(isNull objectParent player) exitWith {["You have failed to break open the case", "basic"] spawn life_fnc_handleMessage; false};
            if (!life_action_in_use || !alive player) exitWith {["You have failed to break open the case", "basic"] spawn life_fnc_handleMessage; false};

            false;
        };

        player switchMove "";
        life_action_in_use = false;

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        if !(_isSuccess) exitWith {};

        ["jewelrycasesopened", 1] call life_fnc_statArrUpdate;
        [["createCase", [_oldCase]], "TON_fnc_jewelryEmporiumSRV", 2] spawn life_fnc_MP;
    };

    case ("takeJewelryContents"): {

        _jewelryData params [
            ["_cursorObject", objNull, [objNull]]
        ];

        if ((typeOf _cursorObject) isNotEqualTo "Land_Trophy_01_gold_F") exitWith {};

        if !(_cursorObject getVariable ["ga_jewelHopeDiamond", false]) then {
            // Give virtual item
            if ([true, "jewelBag", 1] call life_fnc_handleInv) then {
                deleteVehicle _cursorObject;
                ["Put this bag of jewelry inside the Qilin in the garage!", "basic"] spawn life_fnc_handleMessage;
            } else {
                ["You do not have room to grab the jewelry bag!", "basic"] spawn life_fnc_handleMessage;
            };
        } else {
            // Handle hope diamond case
            if ([true, "jewelHope", 1] call life_fnc_handleInv) then {
                deleteVehicle _cursorObject;
                [["-HOPEDIAMOND-", player, profileName, format ["obtained the hope diamond."]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
                ["You have taken the hope diamond! You can store this in any vehicle or your inventory. Don't lose it! You cannot store it in the Qilin until you have completed the heist however.", "basic"] spawn life_fnc_handleMessage;
            } else {
                ["You do not have room to grab the hope diamond!", "basic"] spawn life_fnc_handleMessage;
            };
        };
    };

    case ("loadOutsideContainer"): {

        _jewelryData params [
            ["_vehicle", objNull, [objNull]]
        ];

        if !(_vehicle getVariable ["ga_jewelryCar", false]) exitWith {["This is not a jewelry vehicle!", "basic"] spawn life_fnc_handleMessage;};
        if !(_vehicle getVariable ["ga_invDisable", false]) exitWith {["You cannot load items into this vehicle!", "basic"] spawn life_fnc_handleMessage;};

        private _itemsForStore = ["jewelBag"];
        private _itemToStore = [];

        {
            _invCount = missionNamespace getVariable [format ["life_inv_%1", _x], 0];
            if (_invCount >= 1) then {
                _itemToStore pushBack [_x, _invCount];
            };
        } forEach _itemsForStore;

        private _itemToStore = switch (true) do {
            case (count _itemToStore isEqualTo 0): {[]};
            case (count _itemToStore isEqualTo 1): {_itemToStore param [0, []]};
            case (count _itemToStore > 1): {selectRandom _itemToStore};
        };

        if (_itemToStore isEqualTo []) exitWith {};

        _itemToStore params ["_invItem", "_invCount"];

        // Take virtual item
        if ([false, _invItem, _invCount] call life_fnc_handleInv) then {
            [format ["You have stored %1 %2(s) inside the jewelry loading container!", _invCount, ["getName", _invItem] call life_fnc_virtItemCfg], "basic"] spawn life_fnc_handleMessage;
            // life_jewerlyContainer is objNull on clients; the server tallies it against the vehicle instead.
            [["loadContainer", [_vehicle, _invCount, player]], "TON_fnc_jewelryEmporiumSRV", 2] spawn life_fnc_MP;
        } else {
            ["You do not have any jewelry bags to load!", "basic"] spawn life_fnc_handleMessage;
        };
    };

    // Spawned on server init, for persistent sounds
    case ("clientInit"): {
        [{
            if (SRV_jewelryEmporiumSRV param [1, false]) then {
                life_jewerlyEmporium say3D ["jewelryAlarm", 500];
            };
        }, [], 1.212
        ] call life_fnc_addPerFrameHandler;
    };
};
