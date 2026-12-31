//	File: fn_govSystem.sqf
//	Author: Mr. Slick
//	Desc: Handles all gov stuff client side

params [
	["_caseType", "", [""]],
	"_govData"
];

switch (_caseType) do {

	case ("initGovClient"): {
		_govData params ["_thisSelect29"];
		_thisSelect29 = if (_thisSelect29 isEqualTo []) then {[false, false, false, false, 12391021, "ASSADFT3", -2200]} else {_thisSelect29};
		_thisSelect29 params ["_isGov", "_isCandidate", "_hasVoted", "_hasPardoned", "_lastSessionID", "_lastElectionID", "_lastTimeConfigChanged"];

		private _newElection = !((SRV_governorData param [5, 0]) isEqualTo _lastElectionID);
		private _serverRestarted = !(ASY_instance_id isEqualTo _lastSessionID);
		private _isGov = ((SRV_governorData param [0, "GovUID"]) isEqualTo (getPlayerUID player));
		private _hasPardoned = switch (true) do {
			case (!_hasPardoned && _serverRestarted): {false};
			case (_hasPardoned && !_serverRestarted): {true};
			case (_hasPardoned && _serverRestarted): {false};
			default {false};
		};
		private _hasVoted = switch (true) do {
			case (!_hasVoted && _newElection): {false};
			case (_hasVoted && !_newElection): {true};
			case (_hasVoted && _newElection): {false};
			default {false};
		};
		private _isCandidate = switch (true) do {
			case (!_isCandidate && _newElection): {false};
			case (_isCandidate && !_newElection): {true};
			case (_isCandidate && _newElection): {false};
			default {false};
		};
		private _lastTimeConfigChanged = if (_serverRestarted) then {-2200} else {_lastTimeConfigChanged};

		life_govTax set [0, _isGov];
		life_govClientData = [_isGov, _isCandidate, _hasVoted, _hasPardoned, ASY_instance_id, (SRV_governorData param [5, 0]), _lastTimeConfigChanged]; // Is gov, is candidate, has voted, pardon handed out if gov, server session id, election id
	};

	case ("newGovChosen"): {
		_govData params ["_newGovData"];
		_newGovData params ["_xPlayerUID", "_xPlayerName", "_voteCount"];

		["GovMessage", [format ["%1 has been elected into Office of %2!", _xPlayerName, worldName]]] call BIS_fnc_showNotification;
	};

	case ("updateConfig"): {
		_govData params ["_updatedArray"];

		[["updateGovConfig", [_updatedArray]], "TON_fnc_govSystemSRV", 2] spawn life_fnc_MP;
		[["configChanged", [_updatedArray]], "life_fnc_govSystem", -2] spawn life_fnc_MP;
	};

	case ("payGovernor"): {
		_govData params [
			["_moneyToSend", 0, [0]]
		];

		if (_moneyToSend <= 100) exitWith {};
		if (_moneyToSend > 150000) then {_moneyToSend = 150000};

		private _chance = switch (true) do {
			case (SRV_dominationEvent select 0): {85};
			default {15};
		};

		// if random is higher than % _chance then exit and dont pay governor
		if ((random 100) >= _chance) exitWith {true};

		[["addTaxToCache", [_moneyToSend]], "TON_fnc_govSystemSRV", 2] spawn life_fnc_MP;
	};

	// Shared back end for the two split-aware cases below: the drop-chance roll and $150k cap happen here once against the full amount, since routing the remainder back through payGovernor would re-roll and re-floor just part of the payment.
	case ("payTaxSplit"): {
		_govData params [
			["_moneyToSend", 0, [0]],
			["_lottoRate", 0, [0]] // fraction of _moneyToSend to divert to the jackpot
		];

		if (_moneyToSend <= 100) exitWith {};
		if (_moneyToSend > 150000) then {_moneyToSend = 150000};

		private _chance = switch (true) do {
			case (SRV_dominationEvent select 0): {85};
			default {15};
		};

		// if random is higher than % _chance then exit and dont pay anyone
		if ((random 100) >= _chance) exitWith {};

		if (_lottoRate > 0) then {
			private _lottoCut = _moneyToSend * _lottoRate;
			_moneyToSend = _moneyToSend - _lottoCut;
			[[_lottoCut], "TON_fnc_addLottoFunds", 2] spawn life_fnc_MP;
		};

		if (_moneyToSend > 0) then {
			[["addTaxToCache", [_moneyToSend]], "TON_fnc_govSystemSRV", 2] spawn life_fnc_MP;
		};
	};

	// Actual shop sales tax -- fees, fines and garage pulls still call payGovernor directly. Inside the domination zone the rate is capped by fn_getDominationTaxRate, with the lottery's slice diverted to the jackpot.
	case ("payGovernorTax"): {
		_govData params [
			["_moneyToSend", 0, [0]]
		];

		private _lottoRate = 0;

		if ((SRV_dominationEvent select 0) && (player inPolygon (SRV_dominationEvent select 4))) then {
			([] call life_fnc_getDominationTaxRate) params ["_govShare", "_lottoShare"];

			// Scales the lottery's share of the sale price up into a share of the tax, since _moneyToSend here is the tax, not the sale price.
			private _totalRate = _govShare + _lottoShare;
			if (_totalRate > 0) then {_lottoRate = _lottoShare / _totalRate};
		};

		["payTaxSplit", [_moneyToSend, _lottoRate]] call life_fnc_govSystem;
	};

	// The whole purchase price, handed over by rebel safezone shops instead of a tax cut: governor 2%, jackpot 3%, pot 70%, remaining 25% destroyed as a money sink. Not routed through payTaxSplit, which rolls a drop chance -- this split is meant to be exact.
	case ("payDominationPot"): {
		_govData params [
			["_moneyToSend", 0, [0]]
		];

		if (_moneyToSend <= 100) exitWith {};

		// No $150k ceiling here, unlike payGovernor -- these are exact percentages of a sale, and clamping the base would break that for anything expensive.
		([] call life_fnc_getDominationTaxRate) params ["_govRate", "_lottoRate", "_potRate"];

		private _govCut   = _moneyToSend * _govRate;
		private _lottoCut = _moneyToSend * _lottoRate;
		private _potCut   = _moneyToSend * _potRate;

		if (_lottoCut > 0) then {
			[[_lottoCut], "TON_fnc_addLottoFunds", 2] spawn life_fnc_MP;
		};

		if (_potCut > 0) then {
			[["addToDominationPot", [_potCut]], "TON_fnc_govSystemSRV", 2] spawn life_fnc_MP;
		};

		if (_govCut > 0) then {
			[["addTaxToCache", [_govCut]], "TON_fnc_govSystemSRV", 2] spawn life_fnc_MP;
		};
	};

	case ("toggleGovBuildingLocks"): {
		_govData params ["_govBuilding"];
		private _isLocked = _govBuilding getVariable ["ga_locked", false];
		private _buildingName = getText (configFile >> "CfgVehicles" >> typeOf _govBuilding >> "displayName");
		private _numDoors = getNumber (configFile >> "CfgVehicles" >> typeOf _govBuilding >> "numberOfDoors");

		if (_isLocked) then {
			_isLocked = false;
			[format ["Unlocked all doors of the Governor Office", _buildingName], "basic"] spawn life_fnc_handleMessage;
		} else {
			_isLocked = true;
			[format ["Locked all doors of the Governor Office", _buildingName], "basic"] spawn life_fnc_handleMessage;
		};

		_govBuilding setVariable ["ga_locked", _isLocked, true];
		private _num = if (_isLocked) then {1} else {0};

		for "_i" from 1 to _numDoors do {
			_govBuilding setVariable [format ["bis_disabled_Door_%1", _i], _num, true];
			if (_isLocked) then {
				_govBuilding animate [format ["door_%1_rot",_i],0];
 				{ _govBuilding animate [_x, 0] } forEach (animationNames _govBuilding);
			};
		};

		private _soundFile = if (_isLocked) then {"lock"} else {"unlock"};
		private _toSend = (allPlayers - [allDeadMen]) select {(_x distance player) <= 10};
		[[player, _soundFile], "life_fnc_playSound", _toSend, false, false] spawn life_fnc_MP;
	};

	case ("configChanged"): {
		_govData params ["_updatedArray"];
		_updatedArray params ["_govUID", "_govName", "_govTax", "_govIsWeedLegal", "_govIsDeathPen", "_govElectionID"];

		// Set weed legal marker
		if (_govIsWeedLegal) then {
			"weed_1" setMarkerColorLocal "ColorGreen";
			"weed_2" setMarkerColorLocal "ColorGreen";
			"Weed_p_2" setMarkerAlphaLocal 1;
			"process_area_weed" setMarkerColorLocal "ColorGreen";
			"weed_pro_area" setMarkerColorLocal "ColorGreen";

			// hide illegal weed field zone marker
			"weed_1Circle" setMarkerAlpha 0;


		} else {
			"weed_1" setMarkerColorLocal "ColorRed";
			"weed_2" setMarkerColorLocal "ColorRed";
			"Weed_p_2" setMarkerAlphaLocal 0;
			"process_area_weed" setMarkerColorLocal "ColorRed";
			"weed_pro_area" setMarkerColorLocal "ColorRed";

			// check if marker exists before creating it
			if (getMarkerColor "weed_1Circle" == "") then {
				private _weedMarker = createMarkerLocal ["weed_1Circle", position Player];

				// set marker params
				"weed_1Circle" setMarkerShapeLocal "ELLIPSE";
				"weed_1Circle" setMarkerSize [300, 300];
				"weed_1Circle" setMarkerColorLocal "ColorRed";
				"weed_1Circle" setMarkerPosLocal (getmarkerPos "weed_1");
				"weed_1Circle" setMarkerBrush "Border";
			};

			// set the market to be visible regardless of time created
			"weed_1Circle" setMarkerAlpha 0.8;

		};

		if !(isNull life_govSpeaker) then {
			life_govSpeaker say3D ["govSpeaker", 1200];
		};

		private _weedText = if (_govIsWeedLegal) then {format ["Weed is now legal"]} else {format ["Weed is now illegal"]};
		private _deathPenText = if (_govIsDeathPen) then {format ["Death Penalty is now legal"]} else {format ["Death Penalty is now illegal"]};
		private _taxRate = format ["Tax Rate is now %1%2", _govTax, "%"];
		[format ["<t color='#FF0000'><t size='1.5'><t align='center'>Government Laws Changed<br/><br/></t></t></t>Governor %1 has changed the laws of %2!<br/><br/>%3<br/><br/>%4<br/><br/>%5", _govName, worldName, _taxRate, _weedText, _deathPenText], "shortwarning"] spawn life_fnc_handleMessage;
	};

	case ("electricChairEffects"): {
		_govData params ["_asy_dmg", "_profileName", "_asy_pos", "_chair", "_posATL", "_zCoord", "_chairDirection"];

		_asy_dmg say3D ["handcuffs", 100];

		[format ["%1 will be executed by electric chair in 10 seconds!", _profileName]] spawn life_fnc_handleMessage;

		uiSleep 10;

		_asy_dmg say3D ["elechair", 1000];

		uiSleep 17;

		for "_i" from 1 to 7 do {

			private _radius = 1;
			private _dir = _asy_dmg getDir life_electricChair;
			private _centre = getPosATL life_electricChair;
			private _pos = _centre getPos [_radius, _dir];

			private _light = "#lightpoint" createVehicleLocal _pos;
			_light setPosATL (_pos vectorAdd [0,0,10]);
			_light setLightDayLight true;
			_light setLightBrightness 300;
			_light setLightAmbient [0.05, 0.05, 0.1];
			_light setlightcolor [1, 1, 2];

			uiSleep 0.1;
			_light setLightBrightness 0;
			uiSleep (random 0.1);

			for "_i" from 0 to (3 + random 1) do {
				private _time = time + 0.1;
				_light setLightBrightness (100 + random 100);
				waituntil { time > _time };
			};

			deleteVehicle _light;

			uiSleep 2.5;
		};
	};

	case ("electricChair"): {
		// Pardon immediately
		[] call life_fnc_clearBounty;

		private _createCamera = {
			life_electricChairCamera = if (isNull life_electricChairCamera) then {"camera" camCreate (getPosATL player)} else {life_electricChairCamera};
			waitUntil {!isNull life_electricChairCamera};

			private _distance = 4;

			while {_distance > 1} do {

				if (!lineIntersects [ATLToASL (player modelToWorld [1, _distance,2]), ATLToASL (player modelToWorld [0,0,1]), player]) exitWith {};
				_distance = _distance - 0.5;
			};

			life_electricChairCamera camSetTarget (player modelToWorld [0,0,1]);
			life_electricChairCamera camSetPos (player modelToWorld [1,_distance,2]);
			life_electricChairCamera camSetFOV 0.33;
			life_electricChairCamera camSetFocus [50, 0];
			life_electricChairCamera camCommit 0;
			showCinemaBorder false;

			life_electricChairCamera cameraEffect ["internal", "back"];
		};

		private _destroyCamera = {
			life_electricChairCamera cameraEffect ["terminate", "back"];
			camDestroy life_electricChairCamera;
			life_electricChairCamera = objNull;
		};

		life_electricChairCamera = objNull;

		private _asy_dmg = player;
		private _asy_pos = (getPosATL life_electricChair);
		private _chair = life_electricChair;
		private _posATL = getPosATL life_electricChair;
		private _chairDirection = 0;
		private _zCoord = 0;

		private _hiddenObject = "Land_ClutterCutter_small_F" createVehicle _posATL;
		_hiddenObject setPosATL _posATL;
		_hiddenObject setDir ((direction _chair) - _chairDirection);

		private _headBucket = "Land_Bucket_F" createVehicle (getPos player);
		_headBucket attachTo [player,[-0.05,-0.07,0.1],"Head"];
		_headBucket setVectorUp [0,0,-1];

		player attachTo [_hiddenObject, [0, 0, _zCoord]];

		player forceAddUniform "U_C_Scientist";
		[] spawn{
			uiSleep 0.5;
			[uniform player, "setIdx", 28] call life_fnc_clothingTextures;
		};

		life_killedByElectricChair = true;

		[] spawn _createCamera;

		_asy_dmg say3D ["handcuffs", 100];

		["You will be put down like a dog, momentarily. Thank you for cooperating with your Governor!"] spawn life_fnc_handleMessage;

		private _toSend = (allPlayers - [player]) select {(_x distance player) <= 75};

		[["electricChairEffects", [player, profileName, _asy_pos, _chair, _posATL, _zCoord, _chairDirection]], "life_fnc_govSystem", _toSend, false, false] spawn life_fnc_MP;

		if (isWeaponDeployed player) then { player playMove ""; };
		_asy_dmg setPosATL _asy_pos;

		[["crew", 75, "switchMove", player], "life_fnc_handleAnim", allPlayers select {(_x distance player) <= 75}] spawn life_fnc_MP;

		uiSleep 30;

		player say3D ["elechair", 1000];

		uiSleep 21;

		for "_i" from 1 to 7 do {

			private _radius = 1;
			private _dir = player getDir life_electricChair;
			private _centre = getPosATL life_electricChair;
			private _pos = _centre getPos [_radius, _dir];

			//private _bolt = "LightningBolt" createVehicle _pos;
			//_bolt setPosATL _pos;
			//_bolt setDamage 1;

			private _light = "#lightpoint" createVehicleLocal _pos;
			_light setPosATL (_pos vectorAdd [0, 0, 10]);
			_light setLightDayLight true;
			_light setLightBrightness 300;
			_light setLightAmbient [0.05, 0.05, 0.1];
			_light setlightcolor [1, 1, 2];

			uiSleep 0.1;
			_light setLightBrightness 0;
			uiSleep (random 0.1);

			//private _lightning = (selectRandom ["lightning1_F", "lightning2_F"]) createVehicle [100, 100, 100];
			//_lightning setDir _dir;
			//_lightning setPos _pos;

			for "_i" from 0 to (3 + random 1) do {
				private _time = time + 0.1;
				_light setLightBrightness (100 + random 100);
				waitUntil { time > _time };
			};

			deleteVehicle _light;
			//deleteVehicle _lightning;

			uiSleep 2.5;
		};

		uiSleep 6;

		_asy_dmg setDamage 1;

		detach player;
		{ deleteVehicle _x } forEach [_headBucket, _hiddenObject];

		uiSleep 2;
		["You have been pardoned from prison and life.", "basic"] spawn life_fnc_handleMessage;
		["payGovernor", [5000]] spawn life_fnc_govSystem;

		uiSleep 10;
		[] spawn _destroyCamera;
		[] call life_fnc_doRespawn;
		life_killedByElectricChair = false;
		["executedelectricchair", 1] call life_fnc_statArrUpdate;
	};
};
