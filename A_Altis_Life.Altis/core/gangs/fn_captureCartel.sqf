// File: fn_captureCartel
// Author: Poseidon

params [
	["_zone","",[""]]
];

private _zoneLocation = getMarkerPos format ["%1_cartel", _zone];
private _flagObject = missionNamespace getVariable format ["%1_flag", _zone];

if (isNil {player getVariable "gang_data"}) then {
	player setVariable ["gang_data", life_gang_data, true];
};

//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
if (ASY_Server isEqualTo 2) exitWith {["This action is currently disabled on Server 2.", "basic"] spawn life_fnc_handleMessage;};
if (_zone isEqualTo "" || life_capturingCartel || (isNil "_flagObject" || isNull _flagObject) || (player getVariable ["ga_restrained",false]) || !(isNull objectParent player) || (eyePos player select 2 < 0.3)) exitWith {};
if (!license_civ_rebel || player getVariable ["ga_isBountyHunter", false]) exitWith {};
if ((player inPolygon life_polygonDomination) && (SRV_dominationEvent select 0)) exitWith {};
if (_flagObject getVariable ["ga_srtDisabled", false]) exitWith {["This cartel has been disabled by SRT, the funds are stored at the SRT Base.", "basic"] spawn life_fnc_handleMessage;};
if (_flagObject getVariable ["ga_raidOngoing", false]) exitWith {["This cartel is being disabled by SRT, disable the raid by scrolling on the flag.", "basic"] spawn life_fnc_handleMessage;};

life_capturingCartel = true;
player setVariable ["ga_cartCap", true, true];

private _captureData = _flagObject getVariable ["ga_capData", [0, "Neutral", 0.5]];
private _zoneName = switch (_zone) do {
	case "arms": {"Arms Dealer"};
	case "drug": {"Drug Cartel"};
	case "oil": {"Oil Cartel"};
	case "wongs": {"Wong Triad"};
	default {""};
};

private _cartelID = switch (_zone) do {
	case "arms": {0};
	case "drug": {1};
	case "oil": {2};
	case "wongs": {3};
};

private _playersGangID = life_gang_data select 0;
private _playerGangName = life_gang_data select 1;

private _playerGroupMembers = units group player;
private _isLeader = player isEqualTo (leader (group player));
private _nonGangGroup = ((_playerGroupMembers findIf {(_x getVariable ["gang_data", [0]] param [0, 0]) isNotEqualTo _playersGangID}) isNotEqualTo -1);

if (_nonGangGroup && !_isLeader) exitWith {
	life_capturingCartel = false;
	if (player getVariable ["ga_cartCap", false]) then {
		player setVariable ["ga_cartCap", true, true];
	};
	[format ["This %1 is being captured for %2's gang!", _zoneName, name (leader (group player))]] spawn life_fnc_handleMessage;
};

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progressBar = _control_group controlsGroupCtrl 100;
private _titleText = _control_group controlsGroupCtrl 200;

// ..
private _cpRate = 0;
private _title = format ["You have entered the %1 zone.", _zoneName];
_titleText ctrlSetText _title;
private _currentCaptureProgress = ((round((_captureData select 2) * 3000)) / 3000);
_progressBar progressSetPosition _currentCaptureProgress;
private _cP = _currentCaptureProgress;
private _updateTime = time + 10;
private _pot = 0;
private _potRate =1;


while {true} do {
	//Checks to determine if capture should continue (left zone?, dead?)
	if !(alive player) exitWith {};
	if ([getPos player select 0, getPos player select 1, 0] distance2D _zoneLocation > 50) exitWith {};
	if !(life_capturingCartel) exitWith {};
	if (player getVariable ["ga_restrained", false]) exitWith {};
	if !(isNull objectParent player) exitWith {};
	// If UI is not present, add progress bar.
	if (isNull _control_group) then {
		_control_group = [] call life_fnc_createProgressBar;
		_progressBar = _control_group controlsGroupCtrl 100;
		_titleText = _control_group controlsGroupCtrl 200;
	};


	uiSleep 1;

	// lets keep grabbing the latest data
	_captureData = _flagObject getVariable ["ga_capData", [0, "Neutral", 0.5]];
	_captureData params ["_currentDataID", "_currentGangName"];

	//People in the zone
	private _myGangID = life_gang_data select 0;
	private _myGangBois = [];
	{
		if (_x isKindOf "CAManBase") then {
			if (isNull objectParent _x && isPlayer _x && ((_x getVariable ["gang_data", [0]] select 0) isEqualTo _myGangID)) then {_myGangBois pushBack _x};
		} else {
			if !(crew _x isEqualTo []) then {_myGangBois append (crew _x select {isPlayer _x && (_x getVariable ["gang_data", [0]] select 0) isEqualTo _myGangID})};
		};
	} forEach (_zoneLocation nearEntities [["CAManBase", "Car"], 250]);

	// Converts the current percentage to a more friendly format.
	_currentCaptureProgress = ((round((_captureData select 2) * 3000)) / 3000);
	private _cartelMarker = format ["%1_cartel", _zone];
	private _cartelMarkerText = markerText _cartelMarker;
	private _newCartelMarkerText = _cartelMarkerText;

	private _nearbyPlayers = (_zoneLocation nearEntities [["CAManBase"], 60]) select {
		isPlayer _x && isNull objectParent _x && side _x isEqualTo civilian && alive _x && !(_x getVariable ["gang_data", [0]] isEqualTo 0) && !(toLower (primaryWeapon _x) in life_nonCartelGuns)
		&& _x getVariable ["ga_cartCap", false] && !(_x getVariable ["ga_isBountyHunter", false])
	};

	private _nearbyGangs = [];
	{
		_nearbyGangs pushBackUnique (_x getVariable ["gang_data", [0]] select 0);
	} forEach _nearbyPlayers;

	private _playerGroupMembers = units group player;
	private _isLeader = player isEqualTo (leader (group player));
	private _nonGangGroup = ((_playerGroupMembers findIf {(_x getVariable ["gang_data", [0]] param [0, 0]) isNotEqualTo _playersGangID}) isNotEqualTo -1);
	private _groupGangIDs = _playerGroupMembers apply {_x getVariable ["gang_data", [0]] param [0, 0]};
	private _isContested = ((_nearbyGangs findIf {(_x isNotEqualTo -1) && !(_x in _groupGangIDs)}) isNotEqualTo -1);

	if (!_isLeader && _nonGangGroup) exitWith {
		life_capturingCartel = false;
		if (player getVariable ["ga_cartCap", false]) then {
			player setVariable ["ga_cartCap", true, true];
		};
		[format ["This %1 is being captured for %2's gang!", _zoneName, name (leader (group player))]] spawn life_fnc_handleMessage;
	};

	private _upCappedButNotCappedFully = (_currentDataID isEqualTo _playersGangID && _currentCaptureProgress < 1);
	private _notOwnedByUs = (_currentDataID isNotEqualTo _playersGangID);
	private _onlyUsInRadius = (((count _nearbyGangs) isEqualTo 1) && ((_nearbyGangs param [0, 0]) isEqualTo (_playersGangID)));

	if ((_upCappedButNotCappedFully || _notOwnedByUs) && (_onlyUsInRadius || (_nonGangGroup && !_isContested))) then {
	// if flag is not ours, or if it is ours and we have less than full cap continue. And if only 1 gang is within the zone, continue.
		if (serverTime < (_flagObject getVariable ["ga_capture_cooldown", serverTime - 100])) exitWith { // Exit capture attempt if on cooldown
			_title = format ["Capture cooldown - %1 + minutes remaining.", round (((_flagObject getVariable ["ga_capture_cooldown", serverTime - 100]) - serverTime) / 60)];
			_titleText ctrlSetText format ["%1", _title];
		};

		if (((_currentDataID) isNotEqualTo _playersGangID) && _cp > 0) then {
			_cpRate = -0.00208333; // 8 minutes to drop a full capture (1 / (8*60))
			_title = format ["Your gang is taking ownership of %1.", _zoneName];
			_newCartelMarkerText = format ["%1 - %2 (Contested)", _zoneName, _currentGangName];
		} else {
			if !(_currentDataID isEqualTo _playersGangID) then {
				// The gang taking ownership has gotten the zone to less than 0%, so lets give them ownership now while they finish capturing.

				// Payout cartel cache to previous owner
				[[1, _cartelID, -1, _captureData select 0, _flagObject, _playersGangID], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;

				// Add previous full cap owner to benefits list
				call
				{

					// Get the last gang to fully capture the cartel and exit if there was no gang
					private _last_gang_to_full_capture_id = _flagObject getVariable ["ga_last_gang_to_full_capture_id", -1];
					if (_last_gang_to_full_capture_id isEqualTo -1) exitWith {};

					// Reset the last gang to fully capture the cartel
					_flagObject setVariable ["ga_last_gang_to_full_capture_id", -1, true];

					// Get the list of gangs that recently captured the cartel
					private _gangs_that_recently_captured = +(_flagObject getVariable ["ga_recent_full_captures", []]);

					// Remove any captures that are older than 15 minutes
					_gangs_that_recently_captured = _gangs_that_recently_captured select {((_x select 1) + (call life_cartel_benefits_duration)) <= serverTime};

					// Find the index of the gang if they already recently captured the cartel
					private _gang_index_in_recent_captures = _gangs_that_recently_captured findIf {(_x select 0) isEqualTo _last_gang_to_full_capture_id};

					// ...
					if (_gang_index_in_recent_captures isEqualTo -1) then
					{

						// Add the gang to the list of gangs that recently captured the cartel
						_gangs_that_recently_captured pushBack [_last_gang_to_full_capture_id, serverTime];

					}
					else
					{

						// If the gang has recently captured the cartel, update the time
						_gangs_that_recently_captured set [_gang_index_in_recent_captures, [_last_gang_to_full_capture_id, serverTime]];

					};

					// Set the list of gangs that recently captured the cartel
					_flagObject setVariable ["ga_recent_full_captures", _gangs_that_recently_captured, true];

				};

				_captureData set [0, _playersGangID];
				_captureData set [1, _playerGangName];
				_captureData set [2, 0];
				_flagObject setVariable ["ga_capData", _captureData, true];
			};

			_newCartelMarkerText = format ["%1 - %2 (Contested)", _zoneName, _currentGangName];
			_title = format ["Your gang is capturing %1.", _zoneName];
			_cpRate = 0.00333333; // 5 minutes to put a capture in your gang's name (1 / (5*60))
		};

		switch (true) do {
			case (count(_myGangBois) >= 4) : {_cpRate = _cpRate * 2};
			case (count(_myGangBois) >= 2) : {_cpRate = _cpRate * 1.33333};
			default {_cpRate= _cpRate};
		};

		switch (true) do {
			case (count(_myGangBois) >= 4) : {_potRate = 2};
			case (count(_myGangBois) >= 2) : {_potRate = 1.33333};
			default {_potRate= 1};
		};

		_cP = _cP + _cpRate;
		_cP = (round((_cP) * 3000)) / 3000;
		_pot = _pot + (_potRate);

		if (_cP > 1) then {_cP = 1} else {if (_cP < 0) then {_cp = 0};};
		_progressBar progressSetPosition _cP;
		_titleText ctrlSetText format ["%3 (%1%2)",round(_cP * 100),"%",_title];

		if (_currentDataID isEqualTo _playersGangID && _cp >= 1) exitWith {
		// We have full cap no need to continue.
			_captureData set [0, _currentDataID];
			_captureData set [1, _currentGangName];
			_captureData set [2, _cP];
			_flagObject setVariable ["ga_capData", _captureData, true];
			_flagObject setVariable ["ga_capture_cooldown", serverTime + 200, true];
			_flagObject setVariable ["ga_last_gang_to_full_capture_id", _playersGangID, true];

			// We got full cap lets put our name on the marker...
			_newCartelMarkerText = format ["%1 - %2", _zoneName, _playerGangName];

			[[3, _cartelID, -1, _captureData select 0], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;

			[2, 5] call life_fnc_updateRemoteStat;

			if !(_myGangBois isEqualTo []) then {
				[[2, 5],"life_fnc_updateRemoteStat",_myGangBois] call life_fnc_MP;
				["cartelscaptured", 1] remoteExec ["life_fnc_statArrUpdate", _myGangBois];
			};

			life_gang_exp = life_gang_exp + 5;
			[[[life_gang_exp, life_gang_talents], life_gang_data select 0],"TON_fnc_update1GangTalents",2] call life_fnc_MP;

			// Drop airdrop if able
			[[life_gang_data select 0], "TON_fnc_airDrop", 2] call life_fnc_MP;

			//Cartel Payouts
			 private _playerCount = (civilian countSide allPlayers) - count (_myGangBois);
			 private _perPlayerCount = 25;
			 switch (true) do {
			 	case (_playerCount >= 65) : {_perPlayerCount = 175};
			 	case (_playerCount >= 50) : {_perPlayerCount = 150};
			 	case (_playerCount >= 40) : {_perPlayerCount = 125};
			 	case (_playerCount >= 30) : {_perPlayerCount = 105};
			 	default {_perPlayerCount = 25};
			 };

			 private _moneyPrice = round(_perPlayerCount * _pot);
			 if (_moneyPrice > 175000) then {_moneyPrice = 175000;};

			 [[5, [player, _playersGangID, _zone, _moneyPrice]], "TON_fnc_gangBank", 2] call life_fnc_mp;

			 [format ["You have successfully captured the cartel, your gang bank has been rewarded with %1", _moneyPrice], "basic"] spawn life_fnc_handleMessage;

			 private _lastCartelInfamyTime = player getVariable ["ga_lastCartelInfamy", 0];
			 if ((time - _lastCartelInfamyTime) >= 900) then {
			 	[125, true] call life_fnc_addInfamy;
			 	player setVariable ["ga_lastCartelInfamy", time, true];
			 };

		};

		if (_updateTime <= time) then {
		// Every 5 seconds send out an update on the flag.
			if (((_currentCaptureProgress < _cp) && _cpRate > 0) || ((_currentCaptureProgress > _cp) && _cpRate < 0)) then {
				_captureData set [0, _currentDataID];
				_captureData set [2, _cP];
				_flagObject setVariable ["ga_capData",_captureData,true];
				if (isNil {_flagObject getVariable "ga_last_alert"}) then {
				// Set an alert variable so multiple players don't spam the gang with notifications
					_flagObject setVariable ["ga_last_alert",serverTime,true];
				};

				if ((_flagObject getVariable ["ga_last_alert",serverTime]) < (serverTime - 90)) then {
					if !(_currentDataID isEqualTo _playersGangID) then {
						private _enemyGang = playableUnits select {_currentDataID isEqualTo (_x getVariable ["gang_data", [0]] select 0)};
						[_zoneName, "cartelcapture"] remoteExec ["life_fnc_handleMessage", _enemyGang];
						_flagObject setVariable ["ga_last_alert", serverTime, true];
					};
				};
			} else {
				_cP = _currentCaptureProgress;
			};
			_updateTime = time + 10;

			_flagObject animate ["flag_move", _cP, 0.3];
		};
	} else {
		if (_currentDataID isEqualTo _playersGangID && _currentCaptureProgress > 0.99) then {
			_title = format ["Your gang currently owns %1.", _zoneName];
			_newCartelMarkerText = format ["%1 - %2", _zoneName, _playerGangName];
		} else {
			if (serverTime < (_flagObject getVariable ["ga_capture_cooldown", serverTime - 100])) then {
				_title = format ["Capture cooldown - %1 + minutes remaining.",round (((_flagObject getVariable ["ga_capture_cooldown", serverTime - 100]) - serverTime) / 60)];
				_titleText ctrlSetText format ["%1", _title];
			} else {
				_title = format ["%1 is currently contested.", _zoneName];
			};
		};
		_titleText ctrlSetText format ["%3 (%1%2)",round (_cP * 100), "%", _title];
		_updateTime = time + 10;
	};

	if (_newCartelMarkerText isNotEqualTo _cartelMarkerText) then { _cartelMarker setMarkerText _newCartelMarkerText; };
};

private _nearbyPlayers = [];
{
	if (_x isKindOf "CAManBase") then {
		if (isNull objectParent _x && isPlayer _x) then {_nearbyPlayers pushBack _x};
	} else {
		if !(crew _x isEqualTo []) then {_nearbyPlayers append (crew _x select {isPlayer _x})};
	};
} forEach (_zoneLocation nearEntities [["CAManBase", "Car"], 60]);

private _nearbyGangs = (_nearbyPlayers select { alive _x && !(_x getVariable ["gang_data", [0]] isEqualTo 0) && !(toLower (primaryWeapon _x) in life_nonCartelGuns)
&& _x getVariable ["ga_cartCap", false] && !(_x getVariable ["ga_isBountyHunter", false]) && side _x isEqualTo civilian}) apply {_x getVariable ["gang_data", [0]] select 0};

if (_nearbyGangs isEqualTo []) then {
	_captureData = _flagObject getVariable ["ga_capData", [0, "Neutral", 0.5]];
	private _currentGangName = _captureData select 1;
	private _cartelMarker = format ["%1_cartel", _zone];
	_cartelMarker setMarkerText format ["%1 - %2", _zoneName, _currentGangName];
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_capturingCartel = false;
player setVariable ["ga_cartCap",false,true];
