// File: fn_gasMart.sqf
// Author: Fitz
// Description: This file adds the minor event, of Ivan and Hugo's GasMarts for robbing!

params [
	["_unit", objNull, [objNull]],
	["_martobject", objNull, [objNull]]
];

// Exit check
if (isNull _unit || isNull _martObject) exitWith {};
if (!(_martObject isEqualTo life_mart_building_2)) exitWith {};

private _playername = name _unit;
private _isKavMart = false;
private _markers = "checkpoint_alpha";
private _markers1 = if (_isKavMart) then [{[16881.1,15454.4,0]}, {[13829.7,16117,0]}];
private _martName = "APD Checkpoint Alpha";
private _robbers = allPlayers select {alive _x && !(_x getVariable ["ga_restrained", false]) && _x distance _martObject <= 150 && side _x isEqualTo civilian};

switch (side _unit) do {

	// Civilians started robbery
	case civilian: {

		// Exit checks
		if ([] call life_fnc_activeFederalEvent) exitWith {};
		if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {};

		// Send out robbery start
		life_mart_robbed set [0, true];
		publicVariable "life_mart_robbed";

		// Notify cops
		private _copsOnlineStart = call life_fnc_copsOnline;
		[[0, 1, 2], format ["The alarm at %1 has been activated",_martName]] remoteExec ["life_fnc_broadcast", west];
		[[1, format ["%2 is being robbed by %1!", _playerName,_martName]],"life_fnc_broadcast",[civilian, independent],false,false] spawn life_fnc_MP;
		[[format["%2s is being robbed by %1.", _playerName, _martName], "copalert"],"life_fnc_handleMessage",west,false,false] spawn life_fnc_MP;

		// MISSING CHARGE
		// {[82, _x] spawn TON_fnc_wantedAdd} forEach _robbers;

		// Change marker text

		createMarkerLocal ["gasMartMarker_1",  _markers1];
		"gasMartMarker_1" setMarkerShapeLocal "ICON";
		"gasMartMarker_1" setMarkerTypeLocal "Contact_dot1";
		"gasMartMarker_1" setMarkerSizeLocal [1.3, 1.3];
		"gasMartMarker_1" setMarkerColorLocal "ColorRed";
		"gasMartMarker_1" setMarkerText "Robbery in Progress";

		_martObject setVariable ["bis_disabled_Door_3", 1, true];
		_martObject animate ["door_3_rot", 0];

		//Call Swat Function, Unsure if want to implement as this is baby event? Maybe if Group size >x #?
		["Robbery in Progress!", "bank_robbery", {life_mart_robbed select 0}] remoteExec ["life_fnc_handleMessage", _robbers];

		if (_isKavMart) then {
			[_unit, 18] spawn TON_fnc_requestSwat;
		};

		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos _markers) <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- Checkpoint Alpha Robbery  started. Location: %2, Cops: %3, Robbers: %4", ASY_Server, _martName, _copPIDs, _robberPIDs] call A3Log;

		// Loop bank timer
		private _success = false;
		for "_i" from 0 to 120 step 1 do {
			// 10 minute timer
			uiSleep 5;
			if !(life_mart_robbed select 0) exitWith {};
			playSound3D [MISSION_ROOT + "sounds\bankalarm.ogg", _martObject, false, (getPosATL _martobject), 5, 1, 50];
			if (_i isEqualTo 120) exitWith {_success = true};
		};

		//Create crate
		if (_success) then {
			private _lootPos = if (_isKavMart) then [{[16835.9,15473.3,11.95]}, {[13831.4,16118.8,0.267466]}];
			private _gasMartDrop = "B_CargoNet_01_ammo_F" createVehicle _lootPos;

			//Clear Invs Set Despawn Time
			clearWeaponCargoGlobal _gasMartDrop;
			clearMagazineCargoGlobal _gasMartDrop;
			clearBackpackCargoGlobal _gasMartDrop;
			clearItemCargoGlobal _gasMartDrop;

			[_gasMartDrop, 14400] spawn TON_fnc_setCleanTime;

			uiSleep 1;

			//Wipe Crate and add loot
			private _copsMultiplier =  (call life_fnc_copsOnline) + 5;
			private _totalItemsV = round random [5, 15, 25];
			_totalItemsV = (_totalItemsV + _copsMultiplier);
			private _lootSpawnedV = [];

			//Loot Table
			private _lootTableV = [
				["jewelHope", 1], 2,
				["jewelRolex", 1], 14,
				["jewelAP", 1], 14,
				["jewelDiamonds", 1], 14,
				["jewelGoldBag", 1], 14,
				["jewelExoJewels", 1], 14,
				["jewelRing", 1], 14,
				["jewelBling", 1], 14,
				["rubber", round random ([5, 15, 20])], 25
			];

			// Generate and add virtual loot
			for "_i" from 1 to _totalItemsV do {
				private _itemV = selectRandomWeighted _lootTableV;
				_lootSpawnedV append [[(_itemV select 0), (_itemV select 1)]];
			};

			_gasMartDrop setVariable ["ga_vinv", [_lootSpawnedV, 1000], true];

			// Open Mart vault
			_martObject setVariable ["bis_disabled_Door_3", 0, true];
			_martObject animate ["door_3_rot", 1];
			[75, true] remoteExec ["life_fnc_addInfamy", _robbers];

			// Consolation prestige for cops even though the robbery succeeded
			{
				[_x, 25, true] remoteExec ["life_fnc_addPrestige", _x];
			} forEach (allPlayers select {side _x isEqualTo west});
			[[0, 1, 2],"The vault door has finished drilling and is now open FOR THREE MINUTES."] remoteExec ["life_fnc_broadcast", _robbers];

			// Count robbers and cops
			private _robberPIDs = (allPlayers select {alive _x && _x distance (getMarkerPos _markers) <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
			private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};
			// Log robbery
			format ["-FEDEVENT- -LOGGED(%1)- The Checkpoint Alpha was robbed successfully. Location: %2, Cops: %3, Robbers: %4", ASY_Server, _martName, _copPIDs, _robberPIDs] call A3Log;

			// Off cooldown
			deleteMarker "gasMartMarker_1";

			life_mart_robbed set [0, false];
			publicVariable "life_mart_robbed";

			SRV_lastRobbery = serverTime;
			publicVariable "SRV_lastRobbery";

			[[format ["%1 is no longer being robbed", _martName], "copalert"], "life_fnc_handleMessage",west] spawn life_fnc_MP;

			uiSleep (3 * 60);

			if !(isNull _gasMartDrop) then {deleteVehicle _gasMartDrop};
		} else {
			life_mart_robbed set [0, false];
			publicVariable "life_mart_robbed";

			SRV_lastRobbery = serverTime;
			publicVariable "SRV_lastRobbery";
		};

		// Lockup mart door
		_martObject setVariable ["bis_disabled_Door_3", 1, true];
		_martObject animate ["door_3_rot", 0];
	};

	// Cops stopped robbery
	case west: {

		// Exit checks
		if !(life_mart_robbed select 0) exitWith {};

		life_mart_robbed set [0, false];
		publicVariable "life_mart_robbed";

		SRV_lastRobbery = serverTime;
		publicVariable "SRV_lastRobbery";

		[[0, 1, 2], "%1 robbery has been stopped by the APD!", _martName] remoteExec ["life_fnc_broadcast", _robbers];

		deleteMarker "gasMartMarker_1";
		// Count robbers and cops
		private _robberPIDs = (allPlayers select {alive _x && (_x distance getMarkerPos _markers) <= 200 && side _x isEqualTo civilian}) apply {getPlayerUID _x};
		private _copPIDs = (allPlayers select {side _x isEqualTo west}) apply {getPlayerUID _x};

		// Log robbery
		format ["-FEDEVENT- -LOGGED(%1)- %2 ended by APD. Location: %2, Cops: %3, Robbers: %4", ASY_Server, _martName, _copPIDs, _robberPIDs] call A3Log;

		// Reward cops
		// Sheriffs share this one, unlike the federal events -- deliberate, do not swap in life_fnc_eventCops.
		private _cops = allPlayers select {side _x isEqualTo west && (_x distance getMarkerPos "Respawn_west") > 800 && ((_x distance getMarkerPos _markers) < 2000)};
		//private _robbers = allPlayers select {alive _x && (_x distance getMarkerPos _markers) <= 200 && side _x isEqualTo civilian && !(_x getVariable ["ga_restrained", false])};
		private _robberCount = count _robbers;
		private _copCount = count _cops;
		private _copPayout = 5000 * _robberCount; // * _robberCount * _copCount;

		if ((_copCount isNotEqualTo 0) && (_copPayout isNotEqualTo 0)) then {
			[2, _copPayout, "copSplit"] remoteExec [ "life_fnc_adjustMoney", _cops];
			[[0, 1], format ["You received $%1 for Checkpoint Breach.", [_copPayout] call life_fnc_numberText]] remoteExec ["life_fnc_broadcast", _cops];
		};

		{
			[_x, 50, true] remoteExec ["life_fnc_addPrestige", _x];
		} forEach (allPlayers select {side _x isEqualTo west});
	};
};
