// File: fn_bankRobbery.sqf
// Author: Henry
// Description: Handles bank robbery for civs and cops

params [
	["_unit", objNull, [objNull]],
	["_bankObject", objNull, [objNull]]
];

// Exit check
if (isNull _unit || isNull _bankObject) exitWith {};
if (!(_bankObject isEqualTo life_bank_building)) exitWith {};

private _marker = "life_bank";
private _bankName = "Pyrgos";
private _bankObject = life_bank_building;
private _robbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && _x distance _bankObject <= 150 && side _x isEqualTo civilian};

switch (side _unit) do {

	// Civilians started robbery
	case civilian: {

		// Exit checks
		if ([] call life_fnc_activeFederalEvent) exitWith {};
		if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {};

		// Send out robbery start
		life_bank_robbed set [0, true];
		publicVariable "life_bank_robbed";

		// Notify cops
		private _copsOnlineStart = call life_fnc_copsOnline;
		[[0, 1, 2], format ["The alarm at the Bank of Altis near %1 has been activated!", _bankName]] remoteExec ["life_fnc_broadcast", west];

		// Apply bank robbery charge to civilians
		{["bank_robbery", _x] spawn TON_fnc_wantedAdd} forEach _robbers;

		// Change marker text
		_marker setMarkerColor "ColorRed";
		_marker setMarkerText "Bank Robbery in Progress";

		// Lockup bank door
		_bankObject setVariable ["bis_disabled_Door_4", 1, true];
		_bankObject animate ["door_4_rot", 0];

		// Community Event
		["activate"] spawn TON_fnc_communityEvent;

		// Create bank drill
		private _drillPos = [14767.862,10729.3,1.345];
		private _drillDir = 280;
		private _drill = "Land_DrillAku_F" createVehicle _drillPos;
		_drill enableSimulationGlobal false;
		_drill setDir _drillDir;
		_drill setPos _drillPos;
		_drill setVariable ["ga_owner", _robbers select 0, true];
		[_drill, "drilling"] remoteExec ["life_fnc_playSound", (allPlayers - [allDeadMen]) select {(_x distance player) <= 50}];

		["Robbery in Progress!", "bank_robbery", {life_bank_robbed select 0}] remoteExec ["life_fnc_handleMessage", _robbers];
		[_unit, 2] spawn TON_fnc_requestSwat;

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos _marker) <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Bank Robbery started. Location: %2, Cops: %3, Robbers: %4", ASY_Server, _bankName, _copPIDs, _robberPIDs] call A3Log;

		// Loop bank timer
		private _success = false;
		for "_i" from 0 to 120 step 1 do {
			// 10 minute timer
			uiSleep 5;
			if !(life_bank_robbed select 0) exitWith {};
			playSound3D [MISSION_ROOT + "sounds\bankalarm.ogg", _bankObject, false, (getPosATL _bankObject), 5, 1, 50];
			if (_i isEqualTo 120) exitWith {_success = true};
		};

		// Initialise global variable

		private _newCopsRequiredNumber = life_bank_robbed select 2;
		if (_success && {(life_bank_robbed select 2) < 7}) then {
			_newCopsRequiredNumber = _newCopsRequiredNumber + 1;
		};

		life_bank_robbed = [false, serverTime, _newCopsRequiredNumber];
		publicVariable "life_bank_robbed";
		SRV_lastRobbery = serverTime;
		publicVariable "SRV_lastRobbery";

		// Elevated security
		_marker setMarkerText "Bank of Altis (Elevated Security)";
		_marker setMarkerColor "ColorOrange";

		// Delete drill
		deleteVehicle _drill;

		// Robbers succeded
		if (_success) then {
			private _bankFunds = 100000;

			// More cop bonus calculations
			private _copsOnlineEnd = call life_fnc_copsOnline;
			private _copsOnline = if (_copsOnlineEnd > _copsOnlineStart) then {_copsOnlineEnd} else {_copsOnlineStart};

			// Turf owner variables
			private _robberGangId = (_unit getVariable ["gang_data", []]) param [0, -2];
			private _panagiaOwnerId = (panagia_flag getVariable ["ga_turf_data", []]) param [0, -1];
			private _isPanagiaOwner = _robberGangId isEqualTo _panagiaOwnerId;

			// Apply bonuses to bank funds
			private _copsMultiplier = ((_copsOnline - 4) * 30000) max 0;
			private _turfMultiplier = if (_isPanagiaOwner) then {1.10} else {1};
			_bankFunds = (_bankFunds + _copsMultiplier) * _turfMultiplier;

			// Notify everyone that the bank was robbed
			[[0, 1], format ["The Bank of %1 has been robbed! $%2 has been stolen by the robbers!", worldName, [_bankFunds] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", -2];

			// Create cash pile
			private _cashPos = [14765.8,10732.2,0.58];
			private _cash = createVehicle ["Land_Suitcase_F", _cashPos];
			_cash setPosATL _cashPos;
			_cash setVectorUp [0, 0, 1];
			_cash setVariable ["ga_droppedItems", [["bank_money", floor _bankFunds]], true];
			_cash setVariable ["ga_owner", _robbers select 0, true];
			// Open bank vault
			{_bankObject animate [_x, 0] } forEach (animationNames _bankObject);
                private _numberofdoors = getNumber(configFile >> "CfgVehicles" >> (typeOf _bankObject) >> "numberOfDoors");
                for "_i" from 1 to _numberOfDoors do {
                    _bankObject animate [format ["door_%1_rot", _i], 1];
                    _bankObject setVariable [format ["bis_disabled_Door_%1", _i], 0, true];
                };
			[[0, 1, 2],"The vault door has finished drilling and is now open FOR THREE MINUTES."] remoteExec ["life_fnc_broadcast", _robbers];

			[350, true] remoteExec ["life_fnc_addInfamy", _robbers];

			// Consolation prestige for cops even though the robbery succeeded
			{
				[_x, 75, true] remoteExec ["life_fnc_addPrestige", _x];
			} forEach (call life_fnc_eventCops);

			// Count robbers and cops
			private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos _marker) <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
			private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

			["banksdone", 1] remoteExec ["life_fnc_statArrUpdate", _robbers];
			["bankmoneystolen", _bankFunds] remoteExec ["life_fnc_statArrUpdate", _robbers];

			// Log robbery
			format ["-FEDEVENT- -LOGGED(%1)- Bank of Altis was robbed successfully. Location: %2, Cops: %3, Robbers: %4, Cash: %5", ASY_Server, _bankName, _copPIDs, _robberPIDs, [_bankFunds] call life_fnc_numberText] call A3Log;

			uiSleep (3 * 60);
			if !(isNull _cash) then {deleteVehicle _cash};
		};

		// Lockup bank door
		{life_bank_building animate [_x, 0] } forEach (animationNames life_bank_building);
		life_bank_building animate ["door_3_rot", 0];
		life_bank_building setVariable ["bis_disabled_Door_3", 1, true];
		life_bank_building animate ["door_4_rot", 0];
		life_bank_building setVariable ["bis_disabled_Door_4", 1, true];

	    if (random 3 < 1) then {
			[] spawn TON_fnc_randomHotzone;
		};

		uiSleep (30 * 60); // 30 minutes

		// Off cooldown
		_marker setMarkerText "Bank of Altis";
		_marker setMarkerColor "ColorWEST";
	};

	// Cops stopped robbery
	case west: {

		// Exit checks
		if !(life_bank_robbed select 0) exitWith {};

		life_bank_robbed set [0, false];
		publicVariable "life_bank_robbed";
		SRV_lastRobbery = serverTime;
		publicVariable "SRV_lastRobbery";

		[[0, 1, 2], "The Bank of Altis robbery has been stopped by the APD!"] remoteExec ["life_fnc_broadcast", _robbers];

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && (_x distance getMarkerPos _marker) <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Bank Robbery ended by APD. Location: %2, Cops: %3, Robbers: %4", ASY_Server, _bankName, _copPIDs, _robberPIDs] call A3Log;

		// Reward cops
		private _cops = (call life_fnc_eventCops) select {(_x distance getMarkerPos "Respawn_west") > 800 && ((_x distance getMarkerPos _marker) < 2000)};
		//private _robbers = allPlayers select {alive _x && (_x distance getMarkerPos _marker) <= 200 && side _x isEqualTo civilian && !(_x getVariable ["ga_restrained", false])};
		private _robberCount = count _robbers;
		private _copCount = count _cops;
		private _copPayout = 5000 * _robberCount; // * _robberCount * _copCount;

		if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0)) then {
			[2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
			[[0, 1], format ["You received $%1 for stopping the Bank Robbery.", [_copPayout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
		};

		{
			[_x, 150, true] remoteExec ["life_fnc_addPrestige", _x];
		} forEach (call life_fnc_eventCops);
	};
};
