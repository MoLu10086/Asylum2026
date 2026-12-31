#include "..\macro.h"
#include "\a3\ui_f\hpp\definedikcodes.inc"

// File: fn_keyUpHandler.sqf
// Author: Henry
// Description: Main key handler for event 'keyUp'

params [
	"_ctrl",
	"_code",
	"_shift",
	"_ctrlKey",
	"_alt"
];

private _handled = false;
if !(isNull findDisplay 7300) exitWith {false};

if (_code in (actionKeys "NextAction") || _code in (actionKeys "PrevAction")) then {
	if !(life_show_actions) then {
		[] spawn life_fnc_enableActions;
	};
};

life_lastActiveInput = time + 305;

switch (_code) do {
	// 1 key - wanted menu
	case 2: {
		if (count (actionKeys "User16") != 0) exitWith{};
		if (playerSide isEqualTo independent && ((call life_adminLevel) <= 2)) exitWith {};
		if (playerSide isEqualTo civilian && ((call life_adminLevel) <= 2) && (life_bounty_list isEqualTo []) && (life_wantedAmount < 0)) exitWith {};
		if (!isNull (findDisplay 39500) || !isNull (findDisplay 38500)) exitWith {};
		[] call life_fnc_wantedMenu;
	};

	// 6 - Nitro
	case 7: {
		if (!_alt && !_ctrlKey) then {
			[vehicle player] spawn life_fnc_activateNitro;
		};
	};

	// 8 medic response
	case 9: {
		// check if there is a request
		if (life_medicLastRequest isNotEqualTo [objNull, "", "", ""]) then {
			// caller on debug island & corpse exists
			if (((life_medicLastRequest param [0, objNull]) distance2D (getMarkerPos "respawn_west") <= 1000) && !(isNull (life_medicLastRequest param [1, objNull]))) then {
				// accept medical request
				private _xCorpse = (life_medicLastRequest param [1, objNull]);
				private _requestID = (life_medicRequestedCorpses findIf {_xCorpse isEqualTo (_x param [1, objNull])});

				[_requestID] spawn life_fnc_acceptMedicalRequest;
			} else {
				["The last player to send a medic request is no longer in need of assistance.", "basic"] spawn life_fnc_handleMessage;
			};
		} else {
			if (playerSide isEqualTo civilian && !(life_bounty_list isEqualTo [])) then {
				if (life_arrestingBounty) then {life_arrestingBounty = false};
			};
		};
	};

	// 9 Accept event
	case 10: {
		if (playerSide isEqualTo west && !isNil "life_copEviReq") exitWith {
			if (life_inCombat) exitWith {["You were recently near or in combat. Leave combat and try again.", "basic"] spawn life_fnc_handleMessage;};
			if !(isNull objectParent player) exitWith {["Exit the vehicle first.", "basic"] spawn life_fnc_handleMessage;};
			[] spawn life_fnc_redeployMenu;
		};

		if (SRV_dominationEvent select 0 && (playerSide isEqualTo civilian || (playerSide isEqualTo west) && player getVariable ["ga_SRTActive", false])  && !(player inPolygon life_polygonDomination) && !(life_action_in_use)) then {
			["tpToSafezone"] spawn life_fnc_initDominationEvent;
		};
		if ((playerSide isEqualTo independent) || (playerSide isEqualTo west && (life_coprole in ["medic", "all"]))) then {
			if (player getVariable ["ga_SRTActive", false]) exitWith {};
			[] spawn life_fnc_medicRespondMenu;
		};
		if (!isNil "SRV_adminEvent" && !life_inEvent && !(SRV_dominationEvent select 0)) then {
			if (SRV_adminEvent select 0 && playerSide isEqualTo civilian) then {
				[["-ADMINEVENT-", player, (profileName), format ["Joined event type (%1) from original pos: %2 with gear: %3", SRV_adminEvent select 2, getPosATL player, [player] call life_fnc_fetchDeadGear]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
				// Automate this so it isnt hardcoded
				if (SRV_adminEvent select 2 isEqualTo 1) then {
					[2] spawn life_fnc_eventGunGameClient;
				};
				if (SRV_adminEvent select 2 isEqualTo 2) then {
					[] spawn life_fnc_eventBRClient;
				};
				if (SRV_adminEvent select 2 isEqualTo 4) then {
					["startEvent"] spawn life_fnc_eventGraveyardClient;
				};
				if (SRV_adminEvent select 2 isEqualTo 7) then {
					[] spawn life_fnc_eventSmirnoffJumpingClient;
				};
			};
		};
	};

	// Surrender (tab)
	case 15: {
		// Open light switchbox
		if (playerSide isEqualTo west && !_alt && !_ctrlKey && !dialog && vehicle player != player && (driver (vehicle player)) == player) then {
			private _veh = vehicle player;
			if (!(_veh getVariable ["ga_side", ""] isEqualTo "cop")) exitWith {};
			[] call life_fnc_p_openLightSwitchBox;
			_handled = true;
		} else {
			// Close light switchbox
			if (!_alt && !_ctrlKey && dialog && !((findDisplay 96000) isEqualTo displayNull)) then { closeDialog 0; _handled = true;};
			// Surrender
			if (!_alt && !_ctrlKey && !_shift && !dialog && !life_isDowned) then {
				if (player getVariable ["ga_surrendered",false]) then {
					player setVariable ["ga_surrendered",false,true];
				} else {
					[] spawn life_fnc_surrender;
				};
				_handled = true;
			};
		};
	};

	// U Key
	case 22:
	{

		// ...
		if (!_alt && !_ctrlKey) then
		{

			// ...
			if ((player getVariable ["ga_restrained", false]) || {player getVariable ["ga_downed", false]}) exitWith {["How could you possibly reach your keys right now?", "basic"] spawn life_fnc_handleMessage};

			// ...
			private _vehicle = if ((vehicle player) isEqualTo player) then {getCursorObjectParams select 0} else {vehicle player;};
			if (isNull _vehicle) exitWith {};

			// Vehicle unlocking
			if ((_vehicle isKindOf "LandVehicle") || (_vehicle isKindOf "Air") || ( _vehicle isKindOf "Ship")) exitWith
			{

				// ...
				private _locked = locked _vehicle;
				private _owners = _vehicle getVariable ["ga_vehOwners", []];
				private _player_owns_vehicle = ((_owners findIf {(getPlayerUID player) in _x}) isNotEqualTo -1);

				// ...
				if ((_player_owns_vehicle || (_vehicle in life_vehicles)) && ((player distance _vehicle) < 10)) then
				{

					// ...
					if (_locked isEqualTo 2) then
					{
						_vehicle lock 0;
						if !(local _vehicle) then {[[_vehicle, 0], "life_fnc_lockVehicle", _vehicle] spawn life_fnc_MP};
						systemChat "You have unlocked your vehicle.";
						PlaySound "unlock";
					}
					else
					{
						_vehicle lock 2;
						if !(local _vehicle) then {[[_vehicle, 2], "life_fnc_lockVehicle", _vehicle] spawn life_fnc_MP};
						systemChat "You have locked your vehicle.";
						PlaySound "car_lock";
					};

					// ...
					[_vehicle] call TON_fnc_slingAndMass;

				};

			};

			// Get cursorObject selection info
			getCursorObjectParams params ["_cursor_object", "_selection_names", "_distance"];
			if (_cursor_object isEqualTo objNull) exitWith {};

			// Look for doors in selection names
			_selection_names = _selection_names select {(_x find "door") isNotEqualTo -1};
			if (_selection_names isEqualTo []) exitWith {["You are not looking at a door.", "basic"] spawn life_fnc_handleMessage};
			if (_distance >= 3) exitWith {["You are too far away from the door.", "basic"] spawn life_fnc_handleMessage};

			// Get the door action name
			private _door_selection_name_index = _selection_names findIf {(_x find "door_") isNotEqualTo -1};
			if (_door_selection_name_index isEqualTo -1) exitWith {};
			private _door_selection_name = _selection_names select _door_selection_name_index;

			// Get the index of the door
			private _door_index = parseNumber ((_door_selection_name splitString "_") select 1);
			if (_door_index isEqualTo 0) exitWith {};

			// Check if the player is interacting with a shop door
			private _is_shop_door = (((typeOf _cursor_object) in ["Land_i_Shop_01_V1_F", "Land_i_Shop_01_V2_F", "Land_i_Shop_01_V3_F"]) && {_door_index in [1, 3]});

			// Get the door state
			private _is_door_locked = (_cursor_object getVariable [format ["bis_disabled_Door_%1", _door_index], 0]) isEqualTo 1;

			// Find animation names for the door index
			private _animation_names = animationNames _cursor_object;
			private _door_animation_names = _animation_names select {(_x find (format["door_%1", _door_index])) isNotEqualTo -1};
			if ((count _door_animation_names) isEqualTo 0) exitWith {};

			// Door animation speed multiplier (1 = normal speed)
			private _door_animation_speed_multiplier = 1;

			// Check if the player is allowed to lock or unlock the door
			if ((((_cursor_object in life_vehicles) || (_cursor_object in life_gangBuilding) || ([_cursor_object, getPlayerUID player, "accessLock"] call life_fnc_keyHolderStatus)) && (playerSide isEqualTo civilian) && !(_is_shop_door)) && !((SRV_dominationEvent select 0) && (player inPolygon life_polygonDomination))) then {

				// Check if the house to which the player has keys is overdue on taxes
				if ((_cursor_object getVariable ["ga_house_tax", [false]]) select 0) exitWith {["houseTaxAccess"] call life_fnc_manageHouseTax};

				// ...
				switch (_is_door_locked) do
				{

					// ...
					case false:
					{

						// Lock the door
						_cursor_object setVariable [format ["bis_disabled_Door_%1", _door_index], 1, true];
						{_cursor_object animate [_x, 0, _door_animation_speed_multiplier]} forEach _door_animation_names;
						systemChat "Door locked.";

					};

					// ...
					case true:
					{

						// Unlock the door
						_cursor_object setVariable [format ["bis_disabled_Door_%1", _door_index], 0, true];
						{_cursor_object animate [_x, 1, _door_animation_speed_multiplier]} forEach _door_animation_names;
						systemChat "Door unlocked.";

					};

				};

			}
			else
			{

				// Check if the player is a law enforcement officer (LT+) or paramedic
				private _isRankingCop = ((call life_copLevel) >= 4);

				// Check if the door is unlocked before trying to open, since we dont have the keys
				if ((_isRankingCop) || !(_is_door_locked)) then
				{

					// Check if the door is currently open
					private _is_door_open = (_cursor_object animationPhase (_door_animation_names select 0)) isEqualTo 1;

					// Determine the next door state (toggle)
					private _next_door_state = if (_is_door_open) then [{0}, {1}];

					// Animate the door to the next state
					{_cursor_object animate [_x, _next_door_state, _door_animation_speed_multiplier]} forEach _door_animation_names;

					// Added text for police and medics
					private _added_text = if (_isRankingCop) then {" (Player Home)"} else {""};

					// Inform the player that the door is open
					if (_is_door_open) then {systemChat format ["Door closed.%1", _added_text]} else {systemChat format ["Door opened. %1", _added_text]};

				}
				else
				{

					// Inform the player that the door is locked
					titleText ["This door is locked!", "PLAIN DOWN"];

				};

			};

		};

	};

	// F Key
	case 33: {
		if !(playerSide in [west, independent]) exitWith {};
		if !(isNull (findDisplay 2400)) exitWith {};

		private _veh = vehicle player;
		if ((player isEqualTo (driver vehicle player)) && !(isNull objectParent player) && !(isNull _veh)) then {
			if (playerSide isEqualTo west && !(_veh getVariable ["ga_side", ""] isEqualTo "cop")) exitWith {};
			if (playerSide isEqualTo independent && !(_veh getVariable ["ga_side", ""] isEqualTo "med")) exitWith {};
			//if (scriptAvailable(0.5)) exitWith {};

			if (_veh getVariable ["ga_siren", false]) then {
				titleText ["Sirens Off", "PLAIN DOWN", 0.1];
				_veh setVariable ["ga_siren", false, true];
				if !(isNull life_siren_obj) then {deleteVehicle life_siren_obj;};
				//_veh setVariable ["ga_lights", false, true];
			} else {
				titleText ["Sirens On", "PLAIN DOWN", 0.1];
				_veh setVariable ["ga_siren", true, true];
				if !(isNull life_siren_obj) then {deleteVehicle life_siren_obj};
				life_siren_obj = createVehicle ["Land_ClutterCutter_small_F", [0,0,0], [], 0, "CAN_COLLIDE"];
				life_siren_obj allowDamage false;
				life_siren_obj enableSimulation false;
				life_siren_obj attachTo [_veh, [0,1,0]];

				switch (playerSide) do {
					case west: {
						if ((typeOf _veh) in ["B_MRAP_01_F", "I_MRAP_03_F", "O_MRAP_02_F", "I_APC_Wheeled_03_cannon_F"]) then {
							[[_veh, "siren2", life_siren_obj, player],"life_fnc_copSiren",-2,false,false] spawn life_fnc_MP;
						} else {
							if !(_ctrlKey || _shift) then {
								[[_veh, "SirenWail", life_siren_obj, player],"life_fnc_copSiren",-2,false,false] spawn life_fnc_MP;
							} else {
								if (_ctrlKey) then {
									[[_veh, "SirenYelp", life_siren_obj, player],"life_fnc_copSiren",-2,false,false] spawn life_fnc_MP;
								};
								if (_shift) then {
									[[_veh, "SirenPhaser", life_siren_obj, player],"life_fnc_copSiren",-2,false,false] spawn life_fnc_MP;
								};
							};
						};
						if !(_veh getVariable ["ga_lights", false]) then {[vehicle player] call life_fnc_sirenLights;};
					};
					case independent: {
						if !(_ctrlKey || _shift) then {
							private _wailType = if (typeOf _veh in ["O_Truck_03_medical_F", "O_Truck_03_fuel_F"]) then {"medicQwail"} else {"medicWail"};
							[[_veh, _wailType, life_siren_obj, player],"life_fnc_medicSiren",-2,false,false] spawn life_fnc_MP;
						} else {
							if (_shift) then {
								[[_veh, "medicYelp", life_siren_obj, player],"life_fnc_medicSiren",-2,false,false] spawn life_fnc_MP;
							};
						};
						//[[_veh, "SirenMedic", life_siren_obj, player],"life_fnc_medicSiren",-2,false,false] spawn life_fnc_MP;
						if !(_veh getVariable ["ga_lights", false]) then {[vehicle player] call life_fnc_medicSirenLights;};
					};
					default {};
				};
			};
		};
		_handled = true;
	};

	case 211: {
		if (dialog || visibleMap) exitWith {};
		if ((call life_adminLevel) >= 2 || (call life_eventCoordinatorLevel) >= 1) then {
			if (isNull cursorObject) exitWith {["Make sure you're looking at the object you want to delete!", "basic"] spawn life_fnc_handleMessage;};

			// Delete vehicles (landVehicle, Ship, Air) and admin crates
			if ((cursorObject isKindOf "landVehicle") || (cursorObject isKindOf "Ship") || (cursorObject isKindOf "Air") || (typeOf cursorObject) isEqualTo "I_E_CargoNet_01_ammo_F" || (typeOf cursorObject) isEqualTo "B_supplyCrate_F") then {
				if ((call life_eventCoordinatorLevel) >= 1 && {(call life_adminLevel) <= 2 && !(cursorObject getVariable ["ga_adminVehicle", false])}) exitWith {["This is not an event vehicle.", "basic"] spawn life_fnc_handleMessage;};

				// Move out dead crew if there is any
				private _vehicle = CursorObject;
				if (crew _vehicle isNotEqualTo []) then {
					{
						_x moveOut _vehicle;
					} forEach (crew _vehicle);
				};

				//if vehicle has objects attached delete them
				_objects = attachedObjects CursorObject;
				{
					deleteVehicle _x;
				} forEach _objects;

				[[cursorObject, player], "TON_fnc_adminDelVeh", 2] spawn life_fnc_MP;
			};

			// Delete briefcases and placeable items (requires admin level 3+)
			if ((call life_adminLevel) >= 2) then {
				if ((typeOf cursorObject) isEqualTo "Land_Suitcase_F" || (cursorObject getVariable ["ga_placedItem", false])) then {
					deleteVehicle cursorObject;
					["Object deleted.", "basic"] spawn life_fnc_handleMessage;
				};
			};
		};
	};
};

// Tactical Ping
if (_shift && (_code isEqualTo 20)) then {
	private _cooldown = 15;
	 if (call life_copLevel >= 3 && side player == west && 40 in life_cop_talents) then {
		_cooldown = 10;
	};
	if (life_last_ping > time - _cooldown) exitWith { ["You cannot use Tactical Ping repetitively!", "basic"] spawn life_fnc_handleMessage; };
	private _pingPosition = [0,0,0];
	private _text = "ping";

	_pingPosition = lineIntersectsSurfaces [
		AGLToASL positionCameraToWorld [0,0,0],
		AGLToASL positionCameraToWorld [0,0,3000],
		objNull,
		vehicle player,
		true,
		1,
		"FIRE",
		"VIEW",
		true
	];

	switch (true) do {
		case !(isNull cursorObject): {
			_pingPosition = if (count _pingPosition isEqualTo 0) then {getPos cursorObject} else {ASLToAGL (_pingPosition select 0 select 0)};
			_text = format ["%1:", (getText (configFile >> "CfgVehicles" >> (typeOf cursorObject) >> "DisplayName"))];
		};
		case !(isNull cursorTarget): {
			_pingPosition = if (count _pingPosition isEqualTo 0) then {getPos cursorTarget} else {ASLToAGL (_pingPosition select 0 select 0)};
			_text = format ["%1:", (getText (configFile >> "CfgVehicles" >> (typeOf cursorTarget) >> "DisplayName"))];
		};
		default {
			_pingPosition = screenToWorld [0.5,0.5];
			_text = "E:"
		};
	};
	private _countPingNames = {((_x) find _text) >= 0} count life_ping_list;
	_text = if (_countPingNames >= 0) then {format ["%1(%2) ", _text, (_countPingNames + 1)]} else {format ["%1", _text]};
	private _toSend = (units group player) select {(_x distance player) <= 1000};
	[[_pingPosition, _text], "life_fnc_tacticalPing", _toSend] spawn life_fnc_MP;
	life_last_ping = time;
	_handled = true;
	playsound "TacticalPing4";
};

// Toggle paint - Shift + B
if (_shift && (_code isEqualTo 48)) then {
	if (life_inv_spraycan isEqualTo 0) exitWith {["You need a spray can to spray!"] spawn life_fnc_handleMessage};
	if !(call life_subscribed) exitWith {["Only Asylum subscribers can use this exclusive spray paint!"] spawn life_fnc_handleMessage};
	if ((life_inv_spraycan >= 1) && (isNull life_sprayObject)) exitWith {
		["createSpray", [cursorObject]] spawn life_fnc_sprayPaint;
	};
	if ((life_inv_spraycan >= 1) && !(isNull life_sprayObject)) exitWith {
		["setSpray", [life_sprayObject]] spawn life_fnc_sprayPaint;
	};
};

// 0 for group menu
if (_code isEqualTo 11) then {
	if !(isNull (findDisplay 385000)) then {
		(findDisplay 385000) closeDisplay 0;
	};
};

// J for mini dom menu
if ((_code isEqualTo 36) && (ASY_Server isEqualTo 2) && (call life_fnc_isDominationActive)) then {
	if !(isNull (findDisplay 387000)) then {
		(findDisplay 387000) closeDisplay 0;
	};
};


// Toggle medic responder menu Shift + 1
if (_shift && (_code isEqualTo 2)) then {
	if (playerSide isEqualTo independent) exitWith {[] spawn life_fnc_medicRespondMenu};
};

// Virt inv
if (_code in (actionKeys "User3")) then {
	if (!_alt && !_ctrlKey) then {
		if (player getVariable ["ga_restrained", false]) then {
			["You cannot access your inventory while you're restrained!", "basic"] spawn life_fnc_handleMessage;
		} else {
			[true, true] spawn life_fnc_inventory;
			_handled = true;
		};
	};
};

// Restraining
if (_code in (actionKeys "User4")) then {
	if ((isNull objectParent player) && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && speed player < 12 && speed cursorObject < 6 && alive cursorObject && alive player && cursorObject distance player < 3 && !(cursorObject getVariable ["ga_escorting",false]) && !(cursorObject getVariable ["ga_restrained",false])) then {
		if ((cursorObject getVariable ["ga_downed",false]) || (cursorObject getVariable ["ga_surrendered",false])) then {
			if !(player getVariable ["ga_restrained",false] || player getVariable ["ga_downed",false] || player getVariable ["ga_surrendered",false]) then {
				if ((playerSide isEqualTo west) && {side cursorObject isEqualTo west}) exitWith {["Trying to be corrupt are we?", "basic"] spawn life_fnc_handleMessage;};
				if ((playerSide isEqualTo civilian) && {life_inv_ziptie < 1}) exitWith {};
				if (playerSide isEqualTo independent) exitWith {["You're a medic. Let's leave the fuzzy handcuffs at home.", "basic"] spawn life_fnc_handleMessage;};
				if (time - life_last_restrained > 5) then {
					[cursorObject] spawn life_fnc_restrain;
					life_last_restrained = time;
				} else {
					["You cannot rapidly use the restrain action key!", "basic"] spawn life_fnc_handleMessage;
				};
			};
		};
	};
};

if (_code in (actionKeys "User8")) then {
	[] call life_fnc_radar;
};

if (_code in (actionKeys "User5")) then {
	if (isNull objectParent player) then {
		[] spawn life_fnc_autoRun;
	} else {
		[] spawn life_fnc_autoDrive;
	};
};

// Spikestrip
if (_code in (actionKeys "User9")) then {
	if (!_alt && !_ctrlKey) then {
		closeDialog 0;
		_handled = true;
		if ([false, "spikeStrip", 1] call life_fnc_handleInv) then {
			[] spawn life_fnc_spikeStrip;
		};
	};
};

// Sui vest
if (_code in (actionKeys "User15")) then {
	if (playerSide isEqualTo civilian) then {
		if (vest player in ["V_HarnessOGL_brn", "V_HarnessOGL_gry","V_HarnessOGL_ghex_F"]) then {
			if (life_clothing_store isEqualTo "") then {
				if (alive player && {playerSide isEqualTo civilian} && {!(player getVariable ["ga_downed",false])} && {!(player getVariable ["ga_restrained",false])} && {!(player getVariable ["ga_escorting",false])} && {!(player getVariable ["ga_transporting",false])}) then {
					["self"] spawn life_fnc_suicideVest;
				};
			};
		};
	};
	_handled = true;
};

// Lethals
if (_code in (actionkeys "User7")) then {
  if (playerside isEqualTo west) then {
	if ((call life_copLevel) >= 2) then {
	  private _notificationText = if (player getVariable ["ga_nonlethal", false]) then {"You have loaded lethal rounds."} else {"You have loaded non-lethal rounds."};
	  [_notificationText, "basic"] spawn life_fnc_handleMessage;
	  [] spawn life_fnc_nonLethal;
	};
  };
};

if (_code in (actionKeys "User13")) then {
	if (player distance cursorObject < 3.5) then {
		[cursorObject, false] spawn life_fnc_lockpick;
	};
	_handled = true;
};

//Wanted menu
if (_code in (actionkeys "User16")) then {
	if (playerSide isEqualTo independent && ((call life_adminLevel) <= 1)) exitWith {};
	if (playerSide isEqualTo civilian && ((call life_adminLevel) <= 1) && (life_bounty_list isEqualTo []) && (life_wantedAmount < 0)) exitWith {};
	if !(isNull (findDisplay 39500)) exitWith {};
	[] call life_fnc_wantedMenu;
};

// User17 & User18 used for view distance in keyDownHandler.sqf

// Point
if (_code in (actionkeys "User19")) then {
	player playActionNow "gestureGo"
};

// Freeze
if (_code in (actionkeys "User20")) then {
	player playActionNow "GestureFreeze"
};

// Lockpick minigame
private _hud_lockpick = uiNamespace getVariable ["pizza_lockpick", displayNull];
if (!isNull _hud_lockpick) then {_handled = true};

// Case specific
switch (true) do {

    // Lockpick mini-game
    case ((!isNull _hud_lockpick) && (_code isEqualTo DIK_W)) : {pizza_lockpick_rotate_lock = false};
    case ((!isNull _hud_lockpick) && (_code isEqualTo DIK_A)) : {if (pizza_lockpick_rotate_pick isEqualTo 1) then {pizza_lockpick_rotate_pick = 0}};
    case ((!isNull _hud_lockpick) && (_code isEqualTo DIK_D)) : {if (pizza_lockpick_rotate_pick isEqualTo 2) then {pizza_lockpick_rotate_pick = 0}};
    case ((!isNull _hud_lockpick) && (_code isEqualTo DIK_F)) : {pizza_lockpick_forced_key_flag = true};
    case ((!isNull _hud_lockpick) && (_code in (actionKeys "lookAround")) || (_code in (actionKeys "personView"))) : {_handled = false};

};

_handled;
