// File: fn_dominationSRT.sqf
// Author: Mr. Slick
// Description: All SRT related stuff clientside

params [
    ["_caseType", "", [""]],
    "_srtData"
];

switch (_caseType) do {

    // Spawned on respawn for SRT
    case ("respawnedSRT"): {

        private _respawnFee = 5000;
        private _defaultLoadout = [["arifle_Mk20_plain_F","","","optic_Arco",["30Rnd_556x45_Stanag_red",30],[],""],[],[],["U_B_CombatUniform_mcam_worn",[["30Rnd_556x45_Stanag_red",4,30],["30Rnd_556x45_Stanag",1,30]]],["V_PlateCarrier1_blk",[["SmokeShellBlue",2,1],["30Rnd_556x45_Stanag_red",9,30]]],["B_AssaultPack_blk",[["ToolKit",1]]],"H_CrewHelmetHeli_B","G_Balaclava_blk",["Rangefinder","","","",[],[],""],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]];

        if (life_atmcash < _respawnFee) exitWith {
            [format ["You do not have $%1 in your bank account, to afford spawning in as SRT!", [_respawnFee] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
            uiSleep 5;
            ["SRTnotEnoughMoney",false,false] call BIS_fnc_endMission;
        };

        player setUnitLoadout _defaultLoadout;

        life_atmcash = life_atmcash - _respawnFee;
        life_uatmcashCacheC = ((life_atmcash / 2) + 8);
        [0] call life_fnc_ClUpdatePartial;

	    ["payGovernor", [_respawnFee]] spawn life_fnc_govSystem;
        life_uniformBackpack_skins = [14, 15];
        [] call life_fnc_giveMedkits;

        [] spawn{
          uiSleep 0.5;
          [uniform player, "setUniform", ""] call life_fnc_clothingTextures;
          [backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
        };

        [format ["You have paid $%1 for your respawn. This has been added to the prize pool!", [_respawnFee] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;

        life_dominationStatCache pushBack [getPlayerUID player, profileName, "SRT", (life_gang_data param [0, -1]), "moneyspent", _respawnFee];
    };

    case ("killedPlayer"): {

        _srtData params [
            ["_bonusCash", false, [false]]
        ];

        private _killReward = if (_bonusCash) then {3000} else {2000};

        systemChat format ["Your statistic for SRT kills has increased by %1 to %2", 1, (A_stats_dominationStatsSRT param [0, 0]) + 1];

        A_stats_dominationStatsSRT set [0, (A_stats_dominationStatsSRT param [0, 0]) + 1];
        ["srtdominationkills", 1] call life_fnc_statArrUpdate;

        life_atmcash = life_atmcash + _killReward;
        life_uatmcashCacheC = ((life_atmcash / 2) + 8);
        [1] call life_fnc_ClUpdatePartial;

        life_dominationStatCache pushBack [getPlayerUID player, profileName, "SRT", (life_gang_data param [0, -1]), "kill", 1];

    	["srtKill", [format ["%1 increased by 1", toUpper "SRT KILLS"]]] call BIS_fnc_showNotification;

        // Display if their unlocked some new weapons!
        switch (A_stats_dominationStatsSRT param [0, 0]) do {
            case (10): {["You have unlocked the MX 6.5 mm (Black) after earning 25 SRT kills!", "copalert"] spawn life_fnc_handleMessage};
            case (25): {["You have unlocked the MXM 6.5 mm (Black) after earning 50 SRT kills!", "copalert"] spawn life_fnc_handleMessage};
            case (75): {["You have unlocked the Mk14 7.62 mm (Camo) after earning 100 SRT kills!", "copalert"] spawn life_fnc_handleMessage};
            case (100): {["You have unlocked the Mk18 ABR 7.62 mm after earning 150 SRT kills!", "copalert"] spawn life_fnc_handleMessage};
            case (200): {["You have unlocked the Mk1 7.62 mm (Black) after earning 250 SRT kills!", "copalert"] spawn life_fnc_handleMessage};
            case (500): {["You have unlocked the MX SW (Black) after earning 750 SRT kills!", "copalert"] spawn life_fnc_handleMessage};
            case (750): {["You have unlocked the CMR-76 for 750 SRT kills", "copalert"] spawn life_fnc_handleMessage};
            case (900): {["You have unlocked the SPAR-16S for 900 SRT kills", "copalert"] spawn life_fnc_handleMessage};
            case (1000): {["Touch Grass 1000 Kills!", "copalert"] spawn life_fnc_handleMessage};
            case (1100): {["You have unlocked the MK200 for 1100 SRT kills", "copalert"] spawn life_fnc_handleMessage};
            case (1250): {["You have unlocked the LIM-85 for 1250 SRT kills", "copalert"] spawn life_fnc_handleMessage};
            case (1400): {["You have unlocked the RPK-12 for 1400 SRT Kills", "copalert"] spawn life_fnc_handleMessage};
            case (2500): {["You have unlocked the ZAFIR for 2500 SRT Kills", "copalert"] spawn life_fnc_handleMessage};
        };
    };

    case ("killedByPlayer"): {

        systemChat format ["Your statistic for SRT deaths has increased by %1 to %2", 1, (A_stats_dominationStatsSRT param [1, 0]) + 1];

        A_stats_dominationStatsSRT set [1, (A_stats_dominationStatsSRT param [1, 0]) + 1];
        ["srtdominationdeaths", 1] call life_fnc_statArrUpdate;

        life_dominationStatCache pushBack [getPlayerUID player, profileName, "SRT", (life_gang_data param [0, -1]), "death", 1];

        ["srtDeath", [format ["%1 increased by 1", toUpper "SRT DEATHS"]]] call BIS_fnc_showNotification;
    };

    // Pay for uncapping
    case ("uncappedPoint"): {

        _srtData params [
            ["_captureFlagObj", objNull, [objNull]]
        ];

        private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _captureFlagObj, "Capture Point"];

    private _srtKills = A_stats_dominationStatsSRT param [0, 0];
     private _capReward = 20000;
    switch (true) do {
        case ((_srtKills >= 2750)): {_capReward = 45000};
        case ((_srtKills >= 2500)): {_capReward = 40000};
        case ((_srtKills >= 1750)): {_capReward = 37500};
        case ((_srtKills >= 1250)): {_capReward = 35000};
        case ((_srtKills >= 750)): {_capReward = 27500};
        case ((_srtKills >= 500)): {_capReward = 25000};
        case ((_srtKills >= 250)): {_capReward = 22500};
        };

        A_stats_dominationStatsSRT set [2, (A_stats_dominationStatsSRT param [2, 0]) + 1];

        ["srtdominationuncaps", 1] call life_fnc_statArrUpdate;

        life_dominationStatCache pushBack [getPlayerUID player, profileName, "SRT", (life_gang_data param [0, -1]), "capture", 1];

        [[0, 1, 2], format ["You were awarded $%1 for uncapping %2!", [_capReward] call life_fnc_numberText, _defaultFlagName]] spawn life_fnc_broadcast;

        life_atmcash = life_atmcash + _capReward;
        life_uatmcashCacheC = ((life_atmcash / 2) + 8);
        [1] call life_fnc_ClUpdatePartial;

        ["srtUncap", [format ["%1 increased by 1", toUpper "SRT UNCAPS"]]] call BIS_fnc_showNotification;
    };

    case ("unCapPoint"): {
        _srtData params [
            ["_captureFlagObj", objNull, [objNull]]
        ];

        (_captureFlagObj getVariable ["ga_domEvent_data", [-1, "Unknown"]]) params [
            ["_gangID", -1, [0]],
            ["_gangName", "Unknown", [""]]
        ];

        if (_gangID isEqualTo -1) exitWith {["No gang is in control of this capture point!", "basic"] spawn life_fnc_handleMessage;};

        private _getSrtMembers = {
            allPlayers select {_x getVariable ["ga_srtActive",false]}
        };

        if (playerSide isNotEqualTo west) exitWith {};
        if !(SRV_dominationEvent select 0) exitWith {};
        if (life_dominationCapturingFlag) exitWith {};
        if !(player getVariable ["ga_srtActive", false]) exitWith {};

        private _friendlyInArea = call _getSrtMembers;
        if (count _friendlyInArea > 10) exitWith {["Capture Points can't be uncapped with more than 10 SRT members in the warzone!", "basic"] spawn life_fnc_handleMessage;};

        life_dominationCapturingFlag = true;

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progressBar = _control_group controlsGroupCtrl 100;
        private _progressText = _control_group controlsGroupCtrl 200;

        private _increment = 1;
        private _totalTime = 20;
        private _srtKills = A_stats_dominationStatsSRT param [0, 0];

        switch (true) do {
            case ((_srtKills >= 250)): {_totalTime = 19};
            case ((_srtKills >= 500)): {_totalTime = 17};
            case ((_srtKills >= 750)): {_totalTime = 15};
            case ((_srtKills >= 1250)): {_totalTime = 14};
            case ((_srtKills >= 1750)): {_totalTime = 12};
            case ((_srtKills >= 2500)): {_totalTime = 11};
            case ((_srtKills >= 2750)): {_totalTime = 10};
        };

        private _currentPoint = 0;
        private _loopDelay = _totalTime / floor(100 / _increment);
        private _defaultFlagName = ["Capture Point: Alpha", "Capture Point: Bravo", "Capture Point: Charlie", "Capture Point: Delta"] param [domination_flags find _captureFlagObj, "Capture Point"];
        private _text = format ["Uncapping %1", _defaultFlagName];
        private _pos = getPosATL _captureFlagObj;

        // Start progress bar
        private _startCount = 0;
        _progressBar progressSetPosition _startCount;
        _progressText ctrlSetText format["%1 (%2%3)", _text, _startCount, "%"];

        // Animate progress bar and return result
        private _isSuccess = for "_i" from 0 to 1 step 0 do {

            // Loop delay
            uiSleep _loopDelay;

            // Error checks
            if (isNull _progressBar) exitWith {["You have failed to cap!", "basic"] spawn life_fnc_handleMessage; false};

            // Update current position
            _currentPoint = (progressPosition _progressBar) + (_increment / 100);

            // Update progress bar
            _progressBar progressSetPosition _currentPoint;
            _progressText ctrlSetText format["%1 (%2%3)", _text, round (_currentPoint * 100), "%"];

            // Check to exit
            private _checkToExit = !(SRV_dominationEvent select 0);
            private _friendlyInArea = call _getSrtMembers;
            private _hasTooManyPlayers = (count _friendlyInArea > 10);

            (_captureFlagObj getVariable ["ga_domEvent_data", [-1, "Unknown"]]) params [
                ["_gangID", -1, [0]],
                ["_gangName", "Unknown", [""]]
            ];

            if (_gangID isEqualTo -1) exitWith {false};

            if (player distance _pos > 8 || life_isDowned || player getVariable ["ga_restrained", false] || !alive player) exitWith {false};
            if (_checkToExit) exitWith {false};
            if (_hasTooManyPlayers) exitWith {["Capture points during domination can't be captured with more than 10 friendlies in the warzone!", "basic"] spawn life_fnc_handleMessage; false};
            if !(isNull objectParent player) exitWith {false};
            if (_currentPoint >= 1) exitWith {true};

            false;
        };

        life_dominationCapturingFlag = false;

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        if !(_isSuccess) exitWith {};

        // Init
        private _allSrtOfficers = call _getSrtMembers;
        private _warzonePlayers = allPlayers select {(getPos _x inPolygon life_dominationPoly) && (side _x isEqualTo civilian)};

        // Set flag data

        _captureFlagObj setvariable ["ga_domEvent_data", [-1, "Uncontrolled"], true];


        private _xMarkerIDX = (domination_flags find _captureFlagObj) + 1;
        private _xMarker = format ["domination_cap_%1", _xMarkerIDX];
        _xMarker setMarkerText format ["%1 - %2", _defaultFlagName, "Uncapped"];

        [[3, format ["%1 has been sacked and uncapped by SRT!", _defaultFlagName]], "life_fnc_broadcast", allPlayers select {(side _x in [civilian,west]) && (getPlayerUID _x in SRV_dominationPlayers)}] spawn life_fnc_MP;
        [["uncappedPoint", [_captureFlagObj]], "life_fnc_dominationSRT", _allSrtOfficers] spawn life_fnc_MP;
    };
};