//	File: fn_govSystemSRV.sqf
//	Author: Mr. Slick
//	Desc: Handles all gov stuff server side

params [
	["_caseType", "", [""]],
	"_govData"
];

switch (_caseType) do {

	// Called on server init
	case ("initGov"): {

		// Broadcast config
		private _queryResult = [format ["SELECT govUID, govName, govTax, govIsWeedLegal, govIsDeathPenActive, govElectionID FROM configs WHERE server='%1'", ASY_Server], 2, false] call RDB_fnc_asyncCall;
		_queryResult set [3, [_queryResult select 3, 1] call RDB_fnc_bool];
		_queryResult set [4, [_queryResult select 4, 1] call RDB_fnc_bool];

		["updateGovConfig", [_queryResult]] spawn TON_fnc_govSystemSRV;

		if (ASY_Server isNotEqualTo 1) exitWith {};

		private _govBuilding = nearestObject [(getMarkerPos "gov"), "Building"];
		_govBuilding allowDamage false;

		// Start adding taxes
		[] spawn {
			while {true} do {
				["storeTaxedMoney"] spawn TON_fnc_govSystemSRV;
				uiSleep 900;
			};
		};

		// Change governor if 7 days have passed since last election
		private _date = ([format ["SELECT DATEDIFF(NOW(), govElected) FROM configs WHERE server='%1'", ASY_Server], 2] call RDB_fnc_asyncCall) param [0, 0];
		if (_date < 7) exitWith {};

		uiSleep 900;

		// Check if we need to wipe monthly gov data
		//private _date = ([format ["SELECT DATEDIFF(NOW(), govLastMonth) FROM configs WHERE server='%1'", ASY_Server], 2] call RDB_fnc_asyncCall) param [0, 0];
		//if (_date >= 30) then {
		//	profileNamespace setVariable ["srv_previousGovernors", []];
		//	[format ["UPDATE configs SET govLastMonth=NOW() WHERE server='%1'", ASY_Server], 1] call RDB_fnc_asyncCall;
		//};

		// Prevent same gang or player from being elected
		private _previousGovernors = profileNamespace getVariable ["srv_previousGovernors", []];
		private _previousGovernorUIDs = _previousGovernors apply {_x select 0};
		private _previousGovernorGangIDs = _previousGovernors apply {_x select 2};
		private _extraText = "";

		{
			switch (true) do {
				case (_forEachIndex isEqualTo 0): {
					_extraText = _extraText + format ["AND NOT playerUID=%1 ", _x];
				};
				case (_forEachIndex isEqualTo ((count _previousGovernorUIDs) - 1)): {
					_extraText = _extraText + format ["AND NOT playerUID=%1 ", _x];
				};
				default {
					_extraText = _extraText + format ["AND NOT playerUID=%1 ", _x];
				};
			};
		} forEach _previousGovernorUIDs;

		{
			switch (true) do {
				case (_forEachIndex isEqualTo 0): {
					_extraText = _extraText + format ["AND NOT gangID=%1 ", _x];
				};
				case (_forEachIndex isEqualTo ((count _previousGovernorUIDs) - 1)): {
					_extraText = _extraText + format ["AND NOT gangID=%1 ", _x];
				};
				default {
					_extraText = _extraText + format ["AND NOT gangID=%1 ", _x];
				};
			};
		} forEach _previousGovernorGangIDs;

		// Find most voted candidate
		private _chosenCandidate = [format ["SELECT playerUID, playerName, votes, gangID FROM %1 WHERE isActive='1' %2 ORDER BY votes DESC LIMIT 1", SRV_govTable, _extraText], 2] call RDB_fnc_asyncCall;
		if (_chosenCandidate isEqualTo []) exitWith {};

		private _previousGovernors = profileNamespace getVariable ["srv_previousGovernors", []];
 		_chosenCandidate params ["_xPlayerUID", "_xPlayerName", "_voteCount", "_gangID"];

		_previousGovernors pushBack [_xPlayerUID, _xPlayerName, _gangID];

		// Every new governor, delete the oldest one in the array.
		if ((count _previousGovernors) >= 4) then {
			for "_i" from 1 to ((count _previousGovernors) - 3) do {
				_previousGovernors deleteAt 0;
			};
		};

		profileNamespace setVariable ["srv_previousGovernors", _previousGovernors];

		["newGov", [_chosenCandidate]] spawn TON_fnc_govSystemSRV;

		[format ["UPDATE %1 SET isActive='0'", SRV_govTable], 1] call RDB_fnc_asyncCall;
	 	[format ["DELETE FROM %1 WHERE isActive='0'", SRV_govTable], 1] call RDB_fnc_asyncCall;
	};

	case ("addTaxToCache"): {

		_govData params [
			["_taxToAdd", 0, [0]]
		];

		private _taxToAdd = round _taxToAdd;

		uiSleep (random 3);
		uiSleep (random 5);
		uiSleep (random 3);

		if (_taxToAdd isNotEqualTo 0) then {
			SRV_governorTaxCache = SRV_governorTaxCache + _taxToAdd;
		};
	};

	case ("addToDominationPot"): {

		_govData params [
			["_cashToAdd", 0, [0]]
		];

		private _cashToAdd = round _cashToAdd;

		if (_cashToAdd <= 0) exitWith {};

		SRV_dominationPotCache = SRV_dominationPotCache + _cashToAdd;
	};

	// Banks whatever the safezone shops rang up since the last flush; driven from the 20s domination tick and once more before payDomParticipants so closing purchases still make it.
	case ("storeDominationPot"): {

		if (SRV_dominationPotCache isEqualTo 0) exitWith {};

		private _cashToAdd = round SRV_dominationPotCache;
		SRV_dominationPotCache = 0;

		if (_cashToAdd <= 0) exitWith {};

		[format ["UPDATE gangs SET bank = bank + %1 WHERE id = '%2'", _cashToAdd, 65000], 1] call RDB_fnc_asyncCall;

		// No running total to log -- SRV_dominationPot carries it, refreshed on the same 20s tick that drives this.
		format ["-GANGBANK(SERVER)- Dom purchases deposited funds to gang. Total Change: $%1, GangID: %2", [_cashToAdd] call life_fnc_numberText, 65000] call TON_fnc_diagLog;
	};

	// Same treatment as storeDominationPot above and for the same reasons; this one runs every 20s during domination while sales are landing.
	case ("storeTaxedMoney"): {

		if (SRV_governorTaxCache isEqualTo 0) exitWith {};

		private _gangID = 50000;

		private _change = round SRV_governorTaxCache;
		SRV_governorTaxCache = 0;

		if (_change <= 0) exitWith {};

		//Governor
		[format ["UPDATE gangs SET bank = bank + %1 WHERE id = '%2'", _change, _gangID], 1] call RDB_fnc_asyncCall;

		format ["-GANGBANK(SERVER)- Gov Tax deposited funds to gang. Total Change: $%1, GangID: %2", [_change] call life_fnc_numberText, _gangID] call TON_fnc_diagLog;
	};

	case ("newGov"): {
		_govData params [
			["_newGovData", [], [[]]]
		];
		_newGovData params ["_xPlayerUID", "_xPlayerName", "_voteCount"];

		SRV_governorData set [0, _xPlayerUID];
		SRV_governorData set [1, _xPlayerName];

		["updateGovConfig", [SRV_governorData, true]] spawn TON_fnc_govSystemSRV;
		["newGovChosen", [_newGovData, true]] remoteExec ["life_fnc_govSystem", -2];

		[format ["(%1)(%2) has been elected as governor of %3 with a total of %4 votes", _xPlayerName, _xPlayerUID, worldName, _voteCount]] call A3Log;
		[format ["%1 has been elected into the Office of %2!", _xPlayerName, worldName], format ["With a total of %1 votes, %2 has completely decimated their opponents. Make Altis Great Again!", _voteCount, _xPlayerName], "the Government of Altis"] remoteExec ["life_fnc_showBroadcast", -2];
		[[0, 1, 2], format ["%1 has been chosen as governor for the Office of %2 with a total of %3 votes!", _xPlayerName, worldName, _voteCount]] remoteExecCall ["life_fnc_broadcast", -2];
	};

	// RE'd when governor makes changes
	case ("updateGovConfig"): {
		_govData params [
			["_newArray", [], [[]]],
			["_isNewGov", false, [false]]
		];

		SRV_governorData = +_newArray;
		publicVariable "SRV_governorData";

		_newArray set [3, [_newArray select 3, 0] call RDB_fnc_bool];
		_newArray set [4, [_newArray select 4, 0] call RDB_fnc_bool];
		_newArray params ["_govUID", "_govName", "_govTax", "_govWeedLegal", "_govDeathPen"];

		if (_isNewGov) then {
			private _chars = ["A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","1","2","3","4","5","6","7","8","9"];
			private _hashString = "";
			for "_i" from 1 to 15 step 1 do {
				_hashString = format ["%1%2", _hashString, selectRandom _chars];
			};
			SRV_governorData set [5, _hashString];
			publicVariable "SRV_governorData";

			[format ["UPDATE configs SET govUID='%1', govName='%2', govTax='%3', govIsWeedLegal='%4', govIsDeathPenActive='%5', govElected=NOW(), govElectionID='%6' WHERE server='%7'", _govUID, _govName, _govTax, _govWeedLegal, _govDeathPen, _hashString, ASY_Server], 1] call RDB_fnc_asyncCall;
		} else {
			[format ["UPDATE configs SET govUID='%1', govName='%2', govTax='%3', govIsWeedLegal='%4', govIsDeathPenActive='%5' WHERE server='%6'", _govUID, _govName, _govTax, _govWeedLegal, _govDeathPen, ASY_Server], 1] call RDB_fnc_asyncCall;
		};
	};

	case ("getCandidates"): {

		_govData params [
			["_playerObj", objNull, [objNull]],
			["_playerSide", sideUnknown, [civilian]]
		];

		if ((isNull _playerObj) || (_playerSide isEqualTo sideUnknown) || !(_playerSide isEqualTo civilian)) exitWith {
			if !(remoteExecutedOwner isEqualTo 0) then {
				["life_govCandidates", []] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
				["life_govCandidatesRequested", true] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
			};
		};

		private _queryResult = [format ["SELECT playerUID, playerName, policy, investment, votes FROM %1 WHERE isActive='1'", SRV_govTable], 2, true] call RDB_fnc_asyncCall;

		if !(remoteExecutedOwner isEqualTo 0) then {
			["life_govCandidates", _queryResult] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
			["life_govCandidatesRequested", true] remoteExec ["life_fnc_netSetVar", remoteExecutedOwner];
		};
	};

	// RE'd when player runs for office
	case ("runForOffice"): {

		_govData params [
			["_playerObj", objNull, [objNull]],
			["_playerData", [], [[]]],
			["_playerSide", sideUnknown, [civilian]],
			["_investedAmount", 0, [0]],
			["_policyString", "", [""]]
		];

		if ((isNull _playerObj) || (_playerData isEqualTo []) || (_investedAmount isEqualTo 0) || (_policyString isEqualTo "") || (_playerSide isNotEqualTo civilian)) exitWith {};

		_playerData params [
			["_playerName", "", [""]],
			["_playerUID", "", [""]],
			["_playerGangID", 0, [0]]
		];

		// Prevent same gang or same person from being gov, within the same month
		private _previousGovernors = profileNamespace getVariable ["srv_previousGovernors", []];
		private _govArrayIDX = _previousGovernors findIf { ((_x select 0) isEqualTo _playerUID) || ((_x select 2) isEqualTo _playerGangID) };
		if (_govArrayIDX isNotEqualTo -1) exitWith {
			if !(remoteExecutedOwner isEqualTo 0) then {
				[1, format ["You have either became a governor, or one of your gang members has this past month. To become a candidate you must wait until next month!"]] remoteExecCall ["life_fnc_broadcast", remoteExecutedOwner];
			};
		};

		[format ["INSERT INTO %6 (playerUID, playerName, policy, investment, votes, isActive, gangID) VALUES ('%1', '%2', '%3', '%4', '%5', '1', '%7')", _playerUID, _playerName, [_policyString] call RDB_fnc_mresString, _investedAmount, 0, SRV_govTable, _playerGangID], 1] spawn RDB_fnc_asyncCall;
	};

	// RE'd when player chooses a candidate
	case ("addCandidateVote"): {
		_govData params [
			["_voterObj", objNull, [objNull]],
			["_voterUID", "", [""]],
			["_candidateUID", "", [""]]
		];
		if (isNull _voterObj || _voterUID isEqualTo "" || _candidateUID isEqualTo "") exitWith {};

		uiSleep round(random(3));
		uiSleep round(random(6));

		[format ["UPDATE %1 SET votes = votes + 1 WHERE playerUID='%2'", SRV_govTable, _candidateUID], 1] call RDB_fnc_asyncCall;

		if !(remoteExecutedOwner isEqualTo 0) then {
			[1, format ["Your ballot for the next Governor election has been received. Thank you for completing your %1 civic duties!", worldName]] remoteExecCall ["life_fnc_broadcast", remoteExecutedOwner];
		};
	};
};
