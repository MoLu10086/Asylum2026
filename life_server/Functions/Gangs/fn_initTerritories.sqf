// File: fn_initTerritories.sqf
// Author: Poseidon

private _query = format ["SELECT name, gang_id, gang_name, progress FROM territories WHERE server='%1'", ASY_Server];
private _result = [_query, 2, true] call RDB_fnc_asyncCall;
private _territories = _result;

"------------- Territories Query Request -------------" call A3Log;
format ["Territories Result: %1", _territories] call A3Log;
"-----------------------------------------------------" call A3Log;

// _supportedTerritories - Must have entered aas in db and also on the map flagobj
private _supportedTerritories = ["arms", "drug", "oil", "wongs"];

// BOOL - Og locations? - true / false
// BOOL - On peninsula - true / false
// ARRAY - Locations that may use this spot - ["arms", "drug", "oil", "wongs"]
// ARRAY - Location itself of the flag - [X, Y, Z]
private _territoriesArray = [
	[true, 	true, 	["arms", "drug", "wongs"],                          [14246,13008,0]                 ], // tower
	[true, 	true, 	["arms", "drug", "wongs"],                          [13344.8,13389.2,0]             ], // House
	[true, 	false,	["arms", "drug", "wongs"],                          [11208,8714,0]                  ], // OG
	[true, 	false, 	["arms", "drug", "wongs"],                          [8911,7477,0]                   ], // Church
	[true, 	false, 	["arms", "drug", "wongs"],                          [12295.384,8876.284,0]          ], // East
	[false,	false, 	["oil"],                                            [9622,15105,0]                  ]  // South of DP11

//[false, false, 	["oil", "wongs"],					[13593.872, 12184.563,0]		], // Admin island
//[false, false, 	["oil", "wongs"],					[13804.466, 6398.179,0]			], // Lighthouse
//[false, false, 	["arms", "drug", "oil", "wongs"],	[10412.679, 8746.276, 0.035]	], // New extra mid cap
//[false, true, 	["arms", "drug", "oil", "wongs"],	[12542.137, 13592.524, 0.032]	], // New peninsula cap
//[false, false, 	["oil", "wongs"],					[13114.422, 12618.86, 57.689]	]  // New water bunker cap
];


private _shuffleTerritories = _supportedTerritories call BIS_fnc_arrayShuffle;
private _assignedLocationMap = createHashMap;
private _ogLocationChosen = false;
private _peninsulaChosen = false;

{
	// Current result is saved in variable _x
	private _territoryName =  _x;
	private _randomLocation = [0,0,0];

	// retrieve all the allowed cartel locations
	private _tempArray = _territoriesArray select {_territoryName in (_x param [2])};

	if (_peninsulaChosen) then {
		_tempArray = _tempArray select {!(_x param [1])};
	};

	if (_x in ["drug", "arms"]) then {
		if !(_ogLocationChosen) then {
			_ogLocationChosen = true;
			_tempArray = _tempArray select {(_x param [0])};
		};
	};

	_randomLocation = selectRandom _tempArray;
	private _peninsulaLocations = (_territoriesArray select {_x param [1]});
	if (_randomLocation in _peninsulaLocations) then {
		_peninsulaChosen = true;
	};
	_territoriesArray deleteAt (_territoriesArray find _randomLocation);

	_assignedLocationMap set [_x, _randomLocation param [3, [0,0,0]]];
} forEach _shuffleTerritories;


private ["_mapMarker", "_customMarkerName", "_position", "_territoryData", "_currentRubberAmount", "_toAdd", "_players", "_areaMarker", "_flagObject", "_flagPosIdx"];

{
	_x params [
		"_territory",
		"_gangID",
		"_gangName",
		"_capProgress"
	];

	// Get flag object if created on map
	_flagObject = if (_territory in _supportedTerritories) then {missionNamespace getVariable format ["%1_flag", _territory]} else {nil};

	if (!isNil "_flagObject" && {!isNull _flagObject}) then {
		// fetches index to be used against _flagLocations
		// _flagPosIdx = switch (_territory) do {
		// 	case "arms": {0};
		// 	case "drug": {1};
		// 	case "oil": {2};
		// 	case "wongs": {3};
		// 	case {-1};
		// };

		// if (_flagPosIdx isEqualTo -1) then {diag_log "INIT TERRITORIES ERROR!!! - FlagPosIdx is -1"};


		// get custom name to append to the marker
		_customMarkerName = switch (_territory) do {
			case "arms": {"Arms Dealer"};
			case "drug": {"Drug Cartel"};
			case "oil": {"Oil Cartel"};
			case "wongs": {"Wong Triad"};
			default {""};
		};

		// set flag position -- arms is predetermined based off prior restart
		// if (_flagPosIdx isEqualTo 0) then {
		// 	if ((profileNamespace getVariable ["arms_loc", 0]) isEqualTo 0) then {
		// 		_position = (_flagLocations select _flagPosIdx) select 1;
		// 		profileNamespace setVariable ["arms_loc", 1];
		// 	} else {
		// 		_position = (_flagLocations select _flagPosIdx) select 0;
		// 		profileNamespace setVariable ["arms_loc", 0];
		// 	};
		// } else {
		// 	_position = selectRandom (_flagLocations select _flagPosIdx);
		// };

		//_position = selectRandom (_cartelLocations);
		//_cartelLocations deleteAt (_cartelLocations find _position);

		_position = _assignedLocationMap get _territory;
		if (isNil "_position") exitWith {};

		_flagObject setPosATL _position;
		_flagObject setVariable ["ga_capData", [_gangID, _gangName, _capProgress / 100], true];
		_flagObject setVariable ["payCooldown", -1250, true];
		_flagObject animate ["flag_move", _capProgress / 100, 20];

		if (_territory isEqualTo "oil") then {
			_currentRubberAmount = profileNamespace getVariable [format ["asy_oil_%1", ASY_Server], 0];
			_flagObject setVariable ["ga_cap_oil", _currentRubberAmount, true];
		};

		// get the map marker
		_areaMarker = format ["%1_area", _territory];
		_areaMarker setMarkerPos [_position select 0, _position select 1];
		_mapMarker = format ["%1_cartel", _territory];
		_mapMarker setMarkerPos [_position select 0, _position select 1];
		_mapMarker setMarkerText format ["%1 - %2", _customMarkerName, _gangName];

		[_gangID, _flagObject] call TON_fnc_changeGangFlag;
	};
} forEach _territories;

// Cartel Event
private _cartelEventLocations = _territoriesArray select {_x param [0]};

if ((count _cartelEventLocations) > 0) then {
	[(selectRandom _cartelEventLocations) select 3] spawn TON_fnc_cartelEvent;
};

SRV_srtPendingPayout = 0;

private _getCartelPay = {
	params [
		["_playerCount", 0, [0]],
		["_numberOfCartelsOwned", 0, [0]]
	];

	/**
		Test input:
		private _test = [
		    [15, 1], [15, 2], [15, 3], [15, 4],
		    [30, 1], [30, 2], [30, 3], [30, 4],
		    [45, 1], [45, 2], [45, 3], [45, 4],
		    [60, 1], [60, 2], [60, 3], [60, 4],
		    [75, 1], [75, 2], [75, 3], [75, 4],
		    [90, 1], [90, 2], [90, 3], [90, 4],
		    [105, 1], [105, 2], [105, 3], [105, 4],
		    [120, 1], [120, 2], [120, 3], [120, 4],
		    [130, 1], [130, 2], [130, 3], [130, 4]
		];
	*/

	/** Tweak _scaling or _maxPerPlayer adjust profitability */

	private _base = 10;
	private _scaling = 6;
	private _maxPerPlayer = 40;
	private _normalization = _maxPerPlayer ^ 2;
	private _quadraticComponent = (_playerCount ^ 2) / _normalization;
	private _rewardPerPlayer = selectMin [_maxPerPlayer, _base * (1 + _scaling * _quadraticComponent)];

	private _numberOwnedMultiplier = 1 + (1.5 / log 4) * (log _numberOfCartelsOwned);
	private _amountToPay = _playerCount * _rewardPerPlayer * _numberOwnedMultiplier;

	_amountToPay;
};

// Loops every 5 minutes
while {true} do {
	uiSleep 300;

	// key: gang id, value: array of display names for owned cartels
	private _cartelOwners = createHashMap;

	// Update database
	{
		_flagObject = missionNamespace getVariable format ["%1_flag", _x];
		_territoryData = _flagObject getVariable ["ga_capData", [0, "Neutral", 0.5]];
		_query = format ["UPDATE territories SET gang_id='%1', gang_name='%2', progress='%3' WHERE server='%4' AND name='%5'", _territoryData select 0, _territoryData select 1, (_territoryData select 2) * 100, ASY_Server, _x];
		[_query, 1] call RDB_fnc_asyncCall;

		private _gangId = _territoryData select 0;

		private _cartelName = switch (_x) do {
			case "arms": {"Arms"};
			case "drug": {"Drug"};
			case "oil": {"Oil"};
			case "wongs": {"Wongs"};
			default {""};
		};

		if (_gangId > 0) then {
			private _cartelsOwned = _cartelOwners getOrDefault [_gangId, []];
			_cartelsOwned pushBack _cartelName;
			_cartelOwners set [_gangId, _cartelsOwned];
		};
	} forEach _supportedTerritories;

	private _playerCount = {isPlayer _x} count playableUnits;

	// Pay gangs for ownership
	{
		private _gangId = _x;
		private _ownedCartelNames = _y;

		private _numberOfCartelsOwned = count _ownedCartelNames;
		private _amountToPay = [_playerCount, _numberOfCartelsOwned] call _getCartelPay;

		private _query = format ["SELECT bank FROM gangs WHERE id='%1'", _gangId];
		private _queryResult = [_query, 2] call RDB_fnc_asyncCall;

		if (_queryResult isEqualTo []) then {
			continue;
		};

		private _currentGangBank = _queryResult select 0;
		private _updatedGangBank = _currentGangBank + _amountToPay;
		private _joinedCartelNames = _ownedCartelNames joinString ", ";

		format ["-GANGBANK(CARTEL OWNERSHIP)- %1 Cartel deposited funds to gang. Previous Gang funds: $%2, New Gang funds: $%3, Total Change: $%4, GangID: %5, Players Online: %6", _joinedCartelNames, [_currentGangBank] call life_fnc_numberText, [_updatedGangBank] call life_fnc_numberText, [_amountToPay] call life_fnc_numberText, _gangId, _playerCount] call TON_fnc_diagLog;

		private _query = format ["UPDATE gangs SET bank='%1' WHERE id='%2'", _updatedGangBank, _gangId];
		[_query, 1] call RDB_fnc_asyncCall;

		private _logHistory = format ["INSERT INTO gangbankhistory (name,playerid,type,amount,gangid) VALUES('%1','%2','1','%3','%4')", format ["%1 Cartel", _joinedCartelNames], "SERVER", _amountToPay, _gangId];
		[_logHistory, 1] call RDB_fnc_asyncCall;
	} forEach _cartelOwners;

	// SRT-neutralized cartels (owner id 64999) aren't a real gang, so their share of the payout
	// above never reaches anyone - pool it and split it among whichever cops are online instead
	private _srtCartelCount = 0;
	{
		private _flag = missionNamespace getVariable format ["%1_flag", _x];
		if (!isNull _flag && {(_flag getVariable ["ga_capData", [0, "Neutral", 0.5]]) select 0 isEqualTo 64999}) then {
			_srtCartelCount = _srtCartelCount + 1;
		};
	} forEach _supportedTerritories;

	if (_srtCartelCount > 0) then {
		private _srtAmountToPay = [_playerCount, _srtCartelCount] call _getCartelPay;
		SRV_srtPendingPayout = SRV_srtPendingPayout + _srtAmountToPay;

		private _onlineCops = allPlayers select {side _x isEqualTo west};

		if (count _onlineCops > 0) then {
			private _perCop = SRV_srtPendingPayout / (count _onlineCops);
			[2, _perCop, "SRT Cartel Payout"] remoteExec ["life_fnc_adjustMoney", _onlineCops];
			[format ["The SRT has distributed $%1 in seized cartel proceeds to %2 online officers ($%3 each).", [SRV_srtPendingPayout] call life_fnc_numberText, count _onlineCops, [_perCop] call life_fnc_numberText], "srt"] remoteExec ["life_fnc_handleMessage", _onlineCops];

			format ["-GANGBANK(SRT CARTEL PAYOUT)- Distributed $%1 among %2 online officers ($%3 each)", [SRV_srtPendingPayout] call life_fnc_numberText, count _onlineCops, [_perCop] call life_fnc_numberText] call TON_fnc_diagLog;

			SRV_srtPendingPayout = 0;
		};
	};

	// Add rubber to the oil cartel
	private _currentRubberAmount = oil_flag getVariable ["ga_cap_oil", 0];

	if (_currentRubberAmount < 100) then {
		private _toAdd = switch (true) do {
			case (_playerCount >= 70): {3};
			case (_playerCount >= 40): {2};
			default {1};
		};

		private _updatedRubberAmount = selectMin [100, _currentRubberAmount + _toAdd];

		oil_flag setVariable ["ga_cap_oil", _updatedRubberAmount, true];
		profileNamespace setVariable [format ["asy_oil_%1", ASY_Server], _updatedRubberAmount];
	};
};
