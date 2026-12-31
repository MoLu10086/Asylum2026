// File: fn_boomBox.sqf
// Author: Fitz
// Description: Handles the Boom Box.

params [
  ["_caseType", "", [""]],
  "_boombox"
];

//if (_caseType isEqualTo "" || isNull _boomBox) exitWith {};

switch (_caseType) do {
	case ("enableBomb"): {

        _boombox params [
            ["_boomBox", objNull, [objNull]]
        ];
        if (typeOf _boomBox isNotEqualTo "Land_BatteryPack_01_closed_black_F") exitWith {};
        if (life_IED isNotEqualTo [objnull]) exitWith {["You already have an IED active!"] spawn life_fnc_handleMessage};

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progress = _control_group controlsGroupCtrl 100;
        private _pgText = _control_group controlsGroupCtrl 200;
        private _text = format ["Attaching the IED wires"];
        _pgText ctrlSetText format ["%2 (1%1)...","%", _text];
        _progress progressSetPosition 0.01;
        private _cP = 0.01;
        private _success = false;
        life_action_in_use = true;

        [["Acts_TerminalOpen", 30, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

        for "_i" from 0 to 1 step 0 do {
            uiSleep 0.15;
            _cP = _cP + 0.01;
            _progress progressSetPosition _cP;
            _pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
            if (_cP >= 1) exitWith {_success = true;};
            if !(isNull objectParent player) exitWith {["You cannot enter a vehicle while connecting the wires."] spawn life_fnc_handleMessage};
            if (speed (vehicle player) > 0) exitWith {["The vehicle cannot move while connecting the wires."] spawn life_fnc_handleMessage};
            if !(alive player) exitWith {};
            if !(life_action_in_use) exitWith {};
        };

        ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        life_action_in_use = false;

       if (_success) then {

        life_side_exp = life_side_exp + 20;

        [["-IED-", player, profileName, format [" %1 Placed an IED at POS: %2.",player, getPosATL _boomBox]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

        [format ["You have successfully connected the wires on the IED, you can detonate it by calling the number on your cellphone"]] spawn life_fnc_handleMessage;

        life_IED = +[_boomBox];

        _boomBox setVariable ["ga_activeBoomBox", true, true];
       } else {[true, "ied", 1] call life_fnc_handleInv; deleteVehicle _boomBox;};


	};

	case ("detonateBomb"): {

		_boombox params [
		["_boomBox", objNull, [objNull]]
	    ];
		if (typeOf _boomBox isNotEqualTo "Land_BatteryPack_01_closed_black_F") exitWith {};


        private _distanceMeters = round (player distance2D _boomBox);
        private _damageRadius = 15;

        if (_distanceMeters >= 1000) exitWith {[format ["You must be within 1km of your IED to reach its signal. You are currently %1 meters away.", _distanceMeters], "basic"] spawn life_fnc_handleMessage};

        // Send phone call request
        [] spawn{
            life_phoneCallStatus = 1; // ringing
            if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
            uiSleep 3;
            life_phoneCallStatus = 2; // Accepted
            if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
            uiSleep 5;
            life_phoneCallStatus = 0;
            if !(isNull (findDisplay 9500)) then {[] spawn life_fnc_cellphone_call;};
        };

        ["You have started calling your remote detonator...", "basic"] spawn life_fnc_handleMessage;

        playSound "bombPhoneInit";
        uiSleep 3.7;
        playSound "bombPhoneAnswer";
        uiSleep 0.5;
        playSound "tacnuke";
        uiSleep 1;

        // Explode car
        private _bomb = "Bo_Mk82" createVehicle [0, 0, 9999];
        private _asy_pos = getPosATL _boomBox;
        _bomb setPosATL _asy_pos;
        _bomb setVelocity [100, 0, 0];

        private _nearVehicles = nearestObjects [_boomBox, ["Car", "Truck", "Air", "Ship"], 15];
        {
            private _asy_dmg = _x;
            _asy_dmg setDamage 1;
        } forEach _nearVehicles;

        [["-IED-", player, profileName, format ["%1 detonated their IED POS: %2.", player, getPos _boomBox]], "TON_fnc_logIt", 2, false, false] call life_fnc_MP;

        [[0, format ["An IED planted by %1 has detonated!", profileName]], "life_fnc_broadcast", -2] spawn life_fnc_MP;
        [["explosive_terrorism", player], "TON_fnc_wantedAdd", 2] spawn life_fnc_MP;

        life_IED = +[objNull];
		deleteVehicle _boomBox;
	};

	case ("disableBombOwner"): {

        _boombox params [
            ["_boomBox", objNull, [objNull]]
        ];
        if (typeOf _boomBox isNotEqualTo "Land_BatteryPack_01_closed_black_F") exitWith {};
        if !(_boomBox getvariable ["ga_activeBoomBox", false]) exitWith {["This IED is not live"] spawn life_fnc_handleMessage};
        if (_boomBox getvariable ["ga_defusing", false]) exitWith {["This IED is already being defused."] spawn life_fnc_handleMessage};
        _boomBox setVariable ["ga_defusing", true, true];

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progress = _control_group controlsGroupCtrl 100;
        private _pgText = _control_group controlsGroupCtrl 200;
        private _text = format ["Cutting the IED wires"];
        _pgText ctrlSetText format ["%2 (1%1)...","%", _text];
        _progress progressSetPosition 0.01;
        private _cP = 0.01;
        private _success = false;
        life_action_in_use = true;

        [["Acts_TerminalOpen", 30, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

        for "_i" from 0 to 1 step 0 do {
            uiSleep 0.15;
            _cP = _cP + 0.01;
            _progress progressSetPosition _cP;
            _pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
            if (_cP >= 1) exitWith {_success = true;};
            if !(isNull objectParent player) exitWith {["You cannot enter a vehicle while cutting the wires."] spawn life_fnc_handleMessage};
            if (speed (vehicle player) > 0) exitWith {["The vehicle cannot move while cutting the wires."] spawn life_fnc_handleMessage};
            if !(alive player) exitWith {};
            if !(life_action_in_use) exitWith {};
        };

        ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        life_action_in_use = false;
        if (_success) then {[true, "ied", 1] call life_fnc_handleInv;};
        life_side_exp = life_side_exp + 20;

        [["-IED-", player, profileName, format [" %1 disabled an IED at POS: %2.",player, getPosATL _boomBox]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

        [format ["You have successfully cut the wires on the IED, you can now safely move the device"]] spawn life_fnc_handleMessage;

        life_IED = +[objNull];

        _boomBox setVariable ["ga_activeBoomBox", false, true];
        _boomBox setVariable ["ga_defusing", false, true];

		deleteVehicle _boomBox;

	};

	case ("disableBombRandom"): {

        _boombox params [
            ["_boomBox", objNull, [objNull]]
        ];
        if (typeOf _boomBox isNotEqualTo "Land_BatteryPack_01_closed_black_F") exitWith {};
        if !(_boomBox getvariable ["ga_activeBoomBox", false]) exitWith {["This IED is not live"] spawn life_fnc_handleMessage};
        if (_boomBox getvariable ["ga_defusing", false]) exitWith {["This IED is already being defused."] spawn life_fnc_handleMessage};
        _boomBox setVariable ["ga_defusing", true, true];

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progress = _control_group controlsGroupCtrl 100;
        private _pgText = _control_group controlsGroupCtrl 200;
        private _text = format ["Examining which wires to cut"];
        _pgText ctrlSetText format ["%2 (1%1)...","%", _text];
        _progress progressSetPosition 0.01;
        private _cP = 0.01;
        private _success = false;
		private _detonate = false;
        life_action_in_use = true;

        [["Acts_TerminalOpen", 30, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

        for "_i" from 0 to 1 step 0 do {
            uiSleep 0.15;
            _cP = _cP + 0.01;
            _progress progressSetPosition _cP;
            _pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
            if (_cP >= 1) exitWith {_success = true;};
            if !(isNull objectParent player) exitWith {["You cannot enter a vehicle while cutting the wires."] spawn life_fnc_handleMessage};
            if (speed (vehicle player) > 0) exitWith {["The vehicle cannot move while cutting the wires."] spawn life_fnc_handleMessage};
            if !(alive player) exitWith {};
            if !(life_action_in_use) exitWith {};
        };

        ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        life_action_in_use = false;

		if ((random 1) <= .75) then {_success = true} else {_detonate = true};

		if (_detonate) exitWith {
        ["detonateBomb", _boomBox] spawn life_fnc_boomBox;
        playSound "itwasathismoment"};

        if (_success) then {[true, "ied", 1] call life_fnc_handleInv;};

        life_side_exp = life_side_exp + 20;

        [["-IED-", player, profileName, format [" %1 disabled an IED at POS: %2.",player, getPosATL _boomBox]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

        [format ["You have successfully cut the wires on the IED, you can now safely move the device"]] spawn life_fnc_handleMessage;

        life_IED = +[objNull];

        _boomBox setVariable ["ga_activeBoomBox", false, true];
        _boomBox setVariable ["ga_defusing", false, true];

		deleteVehicle _boomBox;
	};

    case ("gearUpBombSquad"): {

        _boombox params [
            ["_boomBox", objNull, [objNull]]
        ];
        if !(typeOf _boomBox isKindOf "Car") exitWith {};

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progress = _control_group controlsGroupCtrl 100;
        private _pgText = _control_group controlsGroupCtrl 200;
        private _text = format ["Gearing Up"];
        _pgText ctrlSetText format ["%2 (1%1)...","%", _text];
        _progress progressSetPosition 0.01;
        private _cP = 0.01;
        private _success = false;
        life_action_in_use = true;

        [["Acts_TerminalOpen", 30, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

        for "_i" from 0 to 1 step 0 do {
            uiSleep 0.15;
            _cP = _cP + 0.01;
            _progress progressSetPosition _cP;
            _pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
            if (_cP >= 1) exitWith {_success = true;};
            if !(isNull objectParent player) exitWith {["You cannot enter a vehicle while gearing up"] spawn life_fnc_handleMessage};
            if (speed (vehicle player) > 0) exitWith {["The vehicle cannot move while gearing up."] spawn life_fnc_handleMessage};
            if !(alive player) exitWith {};
            if !(life_action_in_use) exitWith {};
        };

        ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        life_action_in_use = false;

        private _loadout = getUnitLoadout player;
        player setUnitLoadout [[],[],[],["U_B_GEN_Soldier_F",[]],["V_EOD_blue_F",[]],["B_RadioBag_01_black_F",[]],"H_PASGT_basic_blue_F","G_EyeProtectors_F",[],["ItemMap","ItemGPS","","ItemCompass","ItemWatch",""]];
        player setVariable ["ga_bombSquad", true, true];

        [["-BOMBSQUAD-", player, profileName, format [" %1 geared up for the bomb squad at POS: %2.",player, getPosATL _boomBox]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

        [format ["You have successfully geared up for the bomb squad"]] spawn life_fnc_handleMessage;

        waitUntil {!(player getVariable ["ga_bombSquad", false])};
        player setUnitLoadout _loadout;
    };

    case ("disableBombSquad"): {

        _boombox params [
            ["_boomBox", objNull, [objNull]]
        ];

        if (typeOf _boomBox isNotEqualTo "Land_BatteryPack_01_closed_black_F") exitWith {};
        if !(_boomBox getvariable ["ga_activeBoomBox", false]) exitWith {["This IED is not live"] spawn life_fnc_handleMessage};
        if !(player getVariable ["ga_bombSquad", false]) exitWith {["You are not properly trained to disable this bomb"] spawn life_fnc_handleMessage};
        if (_boomBox getvariable ["ga_defusing", false]) exitWith {["This IED is already being defused."] spawn life_fnc_handleMessage};
        _boomBox setVariable ["ga_defusing", true, true];

        // Create the progress bar
        disableSerialization;
        private _control_group = [] call life_fnc_createProgressBar;
        private _progress = _control_group controlsGroupCtrl 100;
        private _pgText = _control_group controlsGroupCtrl 200;
        private _text = format ["Examining which wires to cut"];
        _pgText ctrlSetText format ["%2 (1%1)...","%", _text];
        _progress progressSetPosition 0.01;
        private _cP = 0.01;
        private _success = false;
		private _detonate = false;
        life_action_in_use = true;

        [["Acts_TerminalOpen", 30, "switchMove", player], "life_fnc_handleAnim", (allPlayers select {(_x distance player) <= 100})] spawn life_fnc_MP;

        for "_i" from 0 to 1 step 0 do {
            uiSleep 0.35;
            _cP = _cP + 0.01;
            _progress progressSetPosition _cP;
            _pgText ctrlSetText format ["%3 (%1%2)...", round (_cP * 100), "%", _text];
            if (_cP >= 1) exitWith {_success = true;};
            if !(isNull objectParent player) exitWith {["You cannot enter a vehicle while cutting the wires."] spawn life_fnc_handleMessage};
            if (speed (vehicle player) > 0) exitWith {["The vehicle cannot move while cutting the wires."] spawn life_fnc_handleMessage};
            if !(alive player) exitWith {player setVariable ["ga_bombSquad", false, true];};
            if !(life_action_in_use) exitWith {};
        };

        ["", 0, "switchMove", player] spawn life_fnc_handleAnim;

        // Close progress bar
        [_control_group] call life_fnc_deleteProgressBar;

        life_action_in_use = false;

		if ((random 1) <= .5) then {_success = true} else {_detonate = true};

		if (_detonate) exitWith {["detonateBomb", _boomBox] spawn life_fnc_boomBox; player setVariable ["ga_bombSquad", false, true];};
        if (_success) then {[true, "iedD", 1] call life_fnc_handleInv;};

        life_side_exp = life_side_exp + 20;

        [["-IED-", player, profileName, format [" %1 disabled an IED at POS: %2.",player, getPosATL _boomBox]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

        [format ["You have successfully cut the wires on the IED, you can now safely move the device back to HQ for destruction."]] spawn life_fnc_handleMessage;

        _boomBox setVariable ["ga_activeBoomBox", false, true];
        _boomBox setVariable ["ga_defusing", false, true];
        player setVariable ["ga_bombSquad", false, true];
		deleteVehicle _boomBox;
	};
};
