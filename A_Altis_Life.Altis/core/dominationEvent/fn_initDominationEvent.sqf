// File: fn_initDominationEvent.sqf
// Author: ObiWoki + Fitz

params [
	["_caseType", "", [""]]
];
if (_caseType == "drawHud" && !(player getVariable ["dominationEventInited", false])) exitWith {[format ["The domination event hasn't initialized you yet, try again later!"], "warning"] call life_fnc_handleMessage;};

private _drawDomEventClient = {
	if (life_domVendorsInited) exitWith {};
	life_domVendorsInited = true;

	if (!isNil "SRV_tempGangRebel") then {
		{
			_x params ["_weaponShop","_vehicleShop","_spawnPoints"];

			[_weaponShop,'STAND'] call NPC_fnc_civRebelWeapon;
			[_weaponShop,'STAND_U1','general'] call NPC_fnc_copShops;

			[_vehicleShop,_spawnPoints,'REPAIR_VEH_KNEEL','ground'] call NPC_fnc_copVehicles;
			[_vehicleShop,_spawnPoints,'REPAIR_VEH_KNEEL','ground'] call NPC_fnc_civRebelVehicles;
		} forEach SRV_tempGangRebel;
	};


	waitUntil {uiSleep 10;(player inPolygon life_polygonDomination && (SRV_dominationEvent select 0))};

	private _statsHandle = [
		{
			if (life_dominationStatCache isNotEqualTo []) then {
				[[life_dominationStatCache], "TON_fnc_dominationStats", 2] spawn life_fnc_MP;
				life_dominationStatCache = [];
			};
		},
		[],
		15
	] call life_fnc_addPerFrameHandler;

	if (SRV_dominationEvent select 0) then {
		if !((getPlayerUID player) in SRV_dominationPlayers) then {
				SRV_dominationPlayers pushBackUnique (getPlayerUID player);
				publicVariable "SRV_dominationPlayers";
			};
		[] spawn life_fnc_dominationEventHud;
	};
};

switch (_caseType) do {
	case ("initMessages"): {
		player setVariable ["dominationEventInited", true];
		["The Domination Event can now be captured for the next hour! The gang with the longest time holding will win! Two temporary safezone Rebel Outposts have been set up near the Domination Event! <br/><br/>You can press 9 to get a teleportation to any of the safezones whilst the domination is in progress.", "dom_event_long"] spawn life_fnc_handleMessage;
		["Any cartels in the domination zone have been disabled for capture until Domination Event has been captured.", "dom_event_long"] spawn life_fnc_handleMessage;

		if (SRV_dominationEvent select 5) then {
			["Also, this is a special edition of our domination including a specialized armory and vehicle garage.", "dom_event_short"] spawn life_fnc_handleMessage;
		};

		[5, format ["Domination Event Is Ready For Capture!"]] call life_fnc_broadcast;
		[objNull, "fortressStart", true] call life_fnc_playSound;

		["initPolygon"] call life_fnc_initDominationEvent;
		["setupTrigger"] call life_fnc_initDominationEvent;

		[] call _drawDomEventClient;
	};

	case ("missedMessages"): {
		if !(SRV_dominationEvent select 0) exitWith {};
		if (player getVariable ["dominationEventInited", false]) exitWith {};
		player setVariable ["dominationEventInited", true];

		["The Domination Event can now be captured, it started whilst you were offline but you still have a chance! The gang with the longest time holding will win! Two temporary safezone Rebel Outposts have been set up near the Domination Event!", "dom_event_long"] spawn life_fnc_handleMessage;
		["You can press 9 to get a teleportation to any of the safezones whilst the domination is in progress.", "dom_event_long"] spawn life_fnc_handleMessage;

		if (SRV_dominationEvent select 5) then {
			["Also, this is a special edition of our domination including a specialized armory and vehicle garage.", "dom_event_short"] spawn life_fnc_handleMessage;
		};

		[objNull, "fortressStart", true] call life_fnc_playSound;

		{
			_x params ["_flag", "_marker","_area"];
			if ((_flag distance (getMarkerPos "domevent_zone")) < 3000) then {
				_flag hideObject true;
				_marker setMarkerAlphaLocal 0;
				_area setMarkerAlphaLocal 0;
			};
		} forEach [[arms_flag, "arms_cartel", "arms_area"], [drug_flag, "drug_cartel" ,"drug_area"], [oil_flag, "oil_cartel", "oil_area"], [wongs_flag, "wongs_cartel" ,"wongs_area"]];

		["initPolygon"] call life_fnc_initDominationEvent;
		["setupTrigger"] call life_fnc_initDominationEvent;

		[] call _drawDomEventClient;
	};

	case ("initPolygon"): {
		if !(SRV_dominationEvent select 0) exitWith {};
		life_polygonDomination = SRV_dominationEvent select 4;
		private _handlerID = (findDisplay 12 displayCtrl 51) ctrlAddEventHandler ["Draw", toString {
			for "_i" from 0 to (count life_polygonDomination) - 1 do {
				private _next = if (_i < (count life_polygonDomination) - 1) then {_i + 1} else {0};
				if !(SRV_dominationEvent select 0) exitWith {(findDisplay 12 displayCtrl 51) ctrlRemoveEventHandler ["Draw", _thisEventHandler];};
				(_this select 0) drawLine [
					(life_polygonDomination select _i),
					(life_polygonDomination select _next),
					[1,0,0,1] // red
					// 5 // Width, pending a later engine version
				];
			};
		}];
	};

	case ("setupTrigger"): {
		if !(SRV_dominationEvent select 5) exitWith {}; // no need to trigger if its not a strife domination

		private _zone = createTrigger ["EmptyDetector", getMarkerPos "gangf_rebel_c_0", false];
		_zone setTriggerArea [350, 350, 0, false];
		_zone setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		_zone setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "['triggerAction'] call life_fnc_initDominationEvent", ""];

		private _zone1 = createTrigger ["EmptyDetector", getMarkerPos "gangf_rebel_c_1", false];
		_zone1 setTriggerArea [350, 350, 0, false];
		_zone1 setTriggerActivation ["ANYPLAYER", "PRESENT", true];
		_zone1 setTriggerStatements ["((this && ((vehicle player) in thisList)) || (player in thisList))", "['triggerAction'] call life_fnc_initDominationEvent", ""];

	};

	case ("triggerAction"): {
		if !(player inPolygon life_polygonDomination) exitWith {};
		if !(isNull life_gearCheckID) exitWith {};
		life_gearCheckID =  [] spawn {
			while {true} do {
				waitUntil {uiSleep 2; !(player inPolygon life_polygonDomination)};
				private _succes = ["checkGear"] call life_fnc_dominationEventGearCheck;
				if !(_succes) exitWith {};
				["Hey you appear to have some domination gear in your inventory, head back to the domination zone or we will take it from you!!, you have 5 seconds", "dom_event_short"] spawn life_fnc_handleMessage;
				uiSleep 5;
				if !(player inPolygon life_polygonDomination) exitWith {["deleteGear"] spawn life_fnc_dominationEventGearCheck;};
			};
		};
	};

	case ("tpToSafezone"): {
		private _playerPreviousPos = getPos player;
		private _succes = false;

		// Create the progress bar
		disableSerialization;
		private _control_group = [] call life_fnc_createProgressBar;
		private _progress = _control_group controlsGroupCtrl 100;
		private _pgText = _control_group controlsGroupCtrl 200;
		life_action_in_use = true;

		// ..
		private _text = format ["Teleporting to domination ..."];
		_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
		_progress progressSetPosition 0.01;
		private _cP = 0.01;

		for "_i" from 0 to 1 step 0 do {
			uiSleep 0.15;
			_cP = _cP + 0.01;
			_progress progressSetPosition _cP;
			_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
			if !(alive player) exitWith {};
			if (player inPolygon life_polygonDomination) exitWith {["What are you trying to do here buddy, you clearly are already in the zone!", "basic"] spawn life_fnc_handleMessage;};
			if !(isNull objectParent player) exitWith {["You can't go to the domination event whilst in a vehicle! Get out of your vehicle and try again bud!", "basic"] spawn life_fnc_handleMessage;};
			if (player getVariable ["ga_restrained", false]) exitWith {["Going to the domination event is not available when you are restrained!", "basic"] spawn life_fnc_handleMessage;};
			if (player getVariable ["ga_surrendered",false]) exitWith {["Going to the domination event is not available when you are putting your hands up!", "basic"] spawn life_fnc_handleMessage;};
			if ((player distance _playerPreviousPos) > 3) exitWith {["You need to stand still if you want to be teleported to the event!", "basic"] spawn life_fnc_handleMessage;};
			if !(life_action_in_use) exitWith {["Seems you are performing an action already buddy, quit what you are doing now and we might let you teleport to domination!", "basic"] spawn life_fnc_handleMessage;};
			if (_cP >= 1) exitWith {_succes = true;};
		};
		life_action_in_use = false;
		[_control_group] call life_fnc_deleteProgressBar;

		if (_succes) then {
			["You've been teleported to the domination wargrounds, good luck soldier!", "dom_event_long"] spawn life_fnc_handleMessage;
			private _spawnPointMarker = selectRandom["gangf_rebel_c_0","gangf_rebel_c_1"];
			private _markerPos = getMarkerPos _spawnPointMarker;
			player setPos _markerPos;
		};
	};

	case ("dominationEndClient"): {
		deleteMarkerLocal "domevent_zone";
		deleteMarkerLocal "domevent_zone1";
		deleteMarkerLocal "domination_cap_1";
		deleteMarkerLocal "domination_cap_2";
		deleteMarkerLocal "domination_cap_3";
		deleteMarkerLocal "domination_cap_4";
		life_polygonDomination = [];
		if (life_dominationStatCache isNotEqualTo []) then {
			[[life_dominationStatCache], "TON_fnc_dominationStats", 2] spawn life_fnc_MP;
			life_dominationStatCache = [];
		};
	};

	case ("drawHud"): {
		[] spawn life_fnc_dominationEventHud;
	};
};
