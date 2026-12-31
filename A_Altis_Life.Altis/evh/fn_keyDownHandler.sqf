#include "..\macro.h"
#include "\a3\ui_f\hpp\definedikcodes.inc"

// File: fn_keyDownHandler.sqf
// Author: Tonic
// Description: Main key handler for event 'keyDown'

params [
	"_ctrl",
	"_code",
	"_shift",
	"_ctrlKey",
	"_alt"
];

if (_shift && (_code isEqualTo 74 || _code isEqualTo 25)) exitWith {
	// Disables shift + numpad minus and DLC menu
	["This feature is disabled on Asylum Servers.","basic"] spawn life_fnc_handleMessage;
	disableUserInput true;
	disableUserInput false;
	true
};

if (_code in (actionKeys "Diary") || inputAction "diary" > 0) exitWith {true};

if (visibleMap && {(_ctrlKey || _code isEqualTo 29) && !(currentChannel in [3, 4])}) exitWith {true};

private ["_veh","_locked"];
private _handled = false;
private _interactionKey = if (((count actionKeys "User10") isEqualTo 0)) then {219} else {((actionKeys "User10") select 0)};
private _mapKey = ((actionKeys "ShowMap") select 0);

// W,A,S,D plus the arrow keys and numpad equivalents, which also steer a vehicle
private _interruptionKeys = [DIK_W, DIK_A, DIK_S, DIK_D, DIK_UP, DIK_DOWN, DIK_LEFT, DIK_RIGHT, DIK_NUMPAD8, DIK_NUMPAD2, DIK_NUMPAD4, DIK_NUMPAD6];
// Keys to disable for .4 seconds prevent script spam
private _functionKeys = [4, 5, 6, 24, 15, 20, 38, 33, 34, 22];

if (life_isHealing && {_code in _interruptionKeys && !(isNull objectParent player)}) then {
	private _vehicle = objectParent player;

	if ((driver _vehicle) isEqualTo player) then {
		life_isHealing = false;
	};
};

// Lockpick minigame
private _hud_lockpick = uiNamespace getVariable ["pizza_lockpick", displayNull];
if (!isNull _hud_lockpick) then {_handled = true};

switch (true) do {

    case ((!isNull _hud_lockpick) && (_code isEqualTo DIK_W)) : {pizza_lockpick_rotate_lock = true};
    case ((!isNull _hud_lockpick) && (pizza_lockpick_rotate_pick isEqualTo 0) && (_code isEqualTo DIK_A)) : {pizza_lockpick_rotate_pick = 1};
    case ((!isNull _hud_lockpick) && (pizza_lockpick_rotate_pick isEqualTo 0) && (_code isEqualTo DIK_D)) : {pizza_lockpick_rotate_pick = 2};
    case ((!isNull _hud_lockpick) && (isNil "pizza_lockpick_picked") && (_code isEqualTo DIK_ESCAPE)) : {"pizza_lockpick" cutRsc ["Default", "plain"]};
    case ((!isNull _hud_lockpick) && (_code in (actionKeys "lookAround")) || (_code in (actionKeys "personView"))) : {_handled = false};

};

// Prevent action keys
private _allowedKeys = [1];
// Always allow earplugs(12) and admin menu(14)
{_allowedKeys append _x} forEach [actionKeys "User12", actionKeys "User14"];
if ((life_action_in_use) && !(_code in _allowedKeys) && (isNull _hud_lockpick)) exitWith {};


private _restrained = player getVariable ["ga_restrained", false];
if (life_isDowned && {!_restrained}) exitWith {true};

// Vault preventions...
if (_restrained && {((_code in (actionKeys "ShowMap")) && (call life_adminLevel) <= 1)}) exitWith {true};
if (_restrained && {_code in (actionKeys "MiniMap") || _code in (actionKeys "MiniMapToggle") || _code in (actionKeys "GetOver") || _code in (actionKeys "ReloadMagazine") || _code in (actionKeys "salute") || _code in (actionKeys "Throw") || _code in (actionKeys "GetOut") || _code in (actionKeys "Eject") || _code in (actionKeys "DefaultAction") || _code in (actionKeys "SitDown") || _code in (actionKeys "MenuSelect") || _code in (actionKeys "ForceCommandingMode") || _code in (actionKeys "PrevAction") || _code in (actionKeys "NextAction") || _code in (actionKeys "Action") || _code in (actionKeys "ActionContext") || _code in (actionKeys "OpenDLCmenu")}) exitWith {true};

// Ctrl+R - Repack magazines. Reload is already blocked mid-repack by the life_action_in_use check above.
if (_ctrlKey && {!_shift} && {!_alt} && {_code in (actionKeys "ReloadMagazine")}) exitWith {[] spawn life_fnc_packMags; true};

if (_code in (actionKeys ("User14"))) then {
	if ((call life_adminLevel) >= 2) then {
		if !(isNull (findDisplay 12900)) then {
			closeDialog 0;
		} else {
			createDialog "life_admin_menu";
		};
	} else {
		if ((call life_eventCoordinatorLevel) >= 1) then {
			if !(isNull (findDisplay 14900)) then {
				closeDialog 0;
			} else {
				createDialog "life_event_coordinator_menu";
			};
		};
	};
};

if (!isNull findDisplay 7300 && {!(_code in (actionKeys "User12"))}) exitWith {false};

if ((_code in _interruptionKeys) && !(isNull life_sittingChair)) then {
	[life_sittingChair] spawn life_fnc_handleChair;
};

if (_code in (actionKeys "TacticalView")) exitWith {
	//["Command mode disabled on Asylum servers.", "basic"] spawn life_fnc_handleMessage;
	true;
};

// Prevent Command Menu
{
	if (_code in actionKeys format ["CommandingMenu%1", _x]) exitWith {true};
} forEach [0,1,2,3,4,5,6,7,8,9];

if (_code in actionKeys "NavigateMenu") then {true};

if (_code in (actionKeys "Gear")) exitWith {
	if (_restrained) then {
		["You cannot access your inventory while you're restrained!", "basic"] spawn life_fnc_handleMessage;
		true;
	};
};

if (_code in (actionKeys "GetOver") && speed player > 10) exitWith {
	[] call life_fnc_jump;
	true;
};

if (_code in (actionKeys "PushToTalk") || _code in (actionKeys "PushToTalkSide")) exitWith {
	if (currentChannel in [0,1,6]) then { systemChat format ["The Asylum does not allow voice in this channel."]; true;};
};

if (_code in ((actionKeys "Diary") + (actionKeys "NetworkPlayers") + (actionKeys "forceCommandingMode") + (actionKeys "menuBack"))) exitWith {
	true;
};

if (_code isEqualTo 41 || _code in (actionKeys "SelectAll") || _code in (actionKeys "SwitchCommand")) exitWith {
	if !(life_targetTag) then {
		[] spawn{
			life_targetTag = true;
			uiSleep 5;
			life_targetTag = false;
		};
	};
	true;
};

//Hotfix for Interaction key not being able to be bound on some operation systems.
if (count (actionKeys "User10") != 0 && {(inputAction "User10" > 0)}) exitWith {
	//Interaction key (default is Left Windows, can be mapped via Controls -> Custom -> User Action 10)
	if !(life_action_in_use) then {
		[] spawn{
			private	_handle = [] spawn life_fnc_actionKeyHandler;
			waitUntil {scriptDone _handle};
			if (life_action_in_use) then {
				life_action_in_use = false;
			};
		};
	};
	true;
};

// Cooldown for action keys, so unlock, surrender and the rest cannot be spammed.
if ((_code in _functionKeys) && {scriptAvailable(0.4)}) exitWith {
	false;
};

if (_alt && _code isEqualTo 62) exitWith {
	if ((call life_adminlevel) isEqualTo 0) then {
		[] spawn{disableUserInput true; uiSleep 2; disableUserInput false; disableUserInput true; disableUserInput false;};
		_handled = true;
	};
};

switch (_code) do {
	//Escape
	case 1: {
		if (life_action_in_use) then {
			life_action_in_use = false;
			_handled = true;
		};
		if (playerSide isEqualTo west && !isNil "life_trafficCam") then {[-1] call life_fnc_trafficCams;};
	};

	case 5: {
		if (playerSide isEqualTo west && !isNil "life_trafficCam") then {[-1] call life_fnc_trafficCams;};
	};

	// 5 key - cellphone
	case 6:	{
		if (alive player) then {
			if (_restrained && (call life_adminLevel) <= 1) then {
				["You cannot open your cell phone when you're restrained!", "basic"] spawn life_fnc_handleMessage;
			} else {
				if !(dialog) then {
					[] spawn life_fnc_cellphone;
				};
			};
		};
	};

	// 6 - Admin teleport
	case 7: {
		if (((call life_adminLevel) >= 2) && ((life_adminMode) || (player getVariable ["ga_invisOn", false])) && (isNull objectParent player)) then {
			[] call life_fnc_adminTeleportFacing;
		};
	};

	// Answer incoming phone call
	case 9: {
		if (life_phoneCallStatus isEqualTo 1) then {
			["answerPhoneCall"] spawn life_fnc_phoneCallClient;
		};
	};

	// Decline incoming phone call
	case 10: {
		if (life_phoneCallStatus isEqualTo 1) then {
			["declinePhoneCallReciever"] spawn life_fnc_phoneCallClient;
		};
	};

	// 0 key for group menu
	case 11: {
		if (isNull (findDisplay 385000)) then {
			if ((ASY_Server isEqualTo 2) && (call life_fnc_isDominationActive)) then {
				// Include APD/SRT when domination is happening
				[true] spawn life_fnc_domGroupMenu;
			} else {
				// Exclude APD from the group menu
				[false] spawn life_fnc_domGroupMenu;
			};
		};
	};

	// Holster / recall weapon.
	case 35: {
		if (!_alt && !_ctrlKey && !dialog && (isNull objectParent player)) then {
			if !((currentWeapon player) isEqualTo "") then {
				[true] spawn life_fnc_holsterWeapon;
			} else {
				[false] spawn life_fnc_holsterWeapon;
			};
		};
	};

	// J key for mini scoreboard on dom
	case 36: {
		if (SRV_dominationEvent select 0) then {
			if (isNull (findDisplay 387000)) then {
				[] spawn life_fnc_domMiniScoreMenu;
			};
		};
	};

	// L Key
	case 38: {
		// If cop run checks for turning lights on.
		if (playerSide in [west, independent] && _shift && (player isEqualTo (driver vehicle player))) then {
			if (!(isNull objectParent player) && (objectParent player != player)) then {
				if (!isNil {vehicle player getVariable "ga_lights"}) then {
					if (playerSide isEqualTo west) then {
						[vehicle player] call life_fnc_sirenLights;
					} else {
						[vehicle player] call life_fnc_medicSirenLights;
					};
					_handled = true;
				};
			};
		};
	};

	// Interaction key (default is Left Windows, can be mapped via Controls -> Custom -> User Action 10
	case _interactionKey: {
		if (!(life_action_in_use)) then { // && life_scrollDisabled (removed for now)
			[] spawn{
				private	_handle = [] spawn life_fnc_actionKeyHandler;
				waitUntil {scriptDone _handle};
				life_action_in_use = false;
			};
		};
	};

	// T Key (Trunk)
	case 20: {
		if !(isNull (findDisplay 2400)) exitWith {};

		if (!_alt && !_ctrlKey) then {
			if (vehicle player != player && alive vehicle player && !_shift) then {
				if ((vehicle player) in life_vehicles) then	{
					[vehicle player, false] spawn life_fnc_openInventory;
				} else {
					// Admin access
					if ((call life_adminLevel) >= 2) then {
						[vehicle player, true] spawn life_fnc_openInventory;
					};
				};
			} else {
				if ((cursorTarget isKindOf "Car" || cursorTarget isKindOf "Air" || cursorTarget isKindOf "Ship" || cursorTarget isKindOf "House_F" || typeOf cursorTarget in ["Land_TentA_F", "Land_TentDome_F"]) && player distance cursorTarget < 7 && vehicle player == player && alive cursorTarget) then {
					if (playerSide isEqualTo civilian) then {
						// Gang house
						if (!(life_gang_data isEqualTo []) && {(cursorTarget getVariable ["ga_house_gang", -1] isEqualTo (life_gang_data select 0))}) then {
							if ((life_gang_data select 2) <= 4) then {
								[cursorTarget, false] spawn life_fnc_openInventory;
							};
						} else {
							// Other houses
							if (cursorTarget in life_vehicles || ([cursorObject, getPlayerUID player, "accessInv"] call life_fnc_keyHolderStatus)) then {
								if ((cursorTarget getVariable ["ga_house_tax", [false]]) select 0) exitWith { ["houseTaxAccess"] call life_fnc_manageHouseTax; };

								[cursorTarget, false] spawn life_fnc_openInventory;
							} else {
								if ((call life_adminLevel) >= 2) then {
									[cursorTarget, true] spawn life_fnc_openInventory;
								};
							};
						};
					} else {
						if (cursorTarget in life_vehicles || {!(cursorTarget getVariable ["ga_locked", true])}) then {
							[cursorTarget, false] spawn life_fnc_openInventory;
						} else {
							// Admin access
							if ((call life_adminLevel) >= 2) then {
								[cursorTarget, true] spawn life_fnc_openInventory;
							};
						};
					};
				// Virtual shop menu for NPCs
				} else {
					private _object = cursorObject;
					private _asy_display = findDisplay 39500;

					if ((isNull _asy_display) && (_object isKindOf "CAManBase")) then {
						private _objectActionIDs = actionIDs _object;
						private _shopActionIndex = _objectActionIDs findIf {"life_fnc_virtualShopMenu" in ((_object actionParams _x) select 1)};
						private _hasShopAction = _shopActionIndex isNotEqualTo -1;

						if (_hasShopAction) then {
							(_object actionParams _shopActionIndex) params ["_title", "_script", "_args", "", "", "", "", "_condition", "_radius"];

							_condition = if (_condition isEqualTo "") then {"true"} else {_condition};

							if (((player distance _object) <= _radius) && {call compile _condition}) then {
								[_object, player, _shopActionIndex, _args] spawn (compile _script);
							};
						};
					};
				};
			};
		};
	};

	// F Key
	case 33: {
		if !(playerSide isEqualTo west) exitWith {};
		private _veh = vehicle player;
		if (!(isNull objectParent player) && !(isNull _veh) && (player isEqualTo (driver vehicle player)) && _shift) then {
			_handled = true;
		};
	};

	// Y Player Menu
	case 21: {
		if (!_alt && !_ctrlKey && !dialog) then {
			[] call life_fnc_p_openMenu;
		};
	};
};

if (_code in (actionKeys "User2")) then {
	if (!_alt && !_ctrlKey) then {
		if (isNull objectParent player) then {
			if !(_restrained) then {
				if (alive player) then {
					closeDialog 0;
					private _idx = (nearestObjects [player, [], 5]) findIf {!((_x getVariable ["ga_droppedItems", []]) isEqualTo [])};
					if !(_idx isEqualTo -1) then {[nearestObjects [player, [], 3] select _idx] spawn life_fnc_menuPickupItems;};
					_handled = true;
				};
			};
		};
	};
};

// Redgull && Pocket Parachute
if (_code in (actionKeys "User11")) then {
	private _pos = if (surfaceIsWater (getPosATL player)) then {getPosASL player} else {getPosATL player};

	if (!isTouchingGround (vehicle player) && _pos select 2 > 25) then {
		[] spawn life_fnc_pocketparachute;
	} else {
		if (life_inv_cocainep > 0) then {
			[] spawn life_fnc_cocaine;
		} else {
			[] spawn life_fnc_redgull;
		};
	};
	_handled = true;
};

// Virtual FAK
if (_code in (actionKeys "User6")) then {
	if (isNull objectParent player) then {
		if (life_inv_firstAidKit > 0) then {
			private _unit = switch (true) do {
				case (isPlayer cursorObject && isNull objectParent player && (player distance cursorObject <= 2) && ((damage cursorObject > 0.25) || (cursorObject getHit "legs" >= 0.5))): {cursorObject};
				case (isNull objectParent player && ((damage player > 0.25) || (player getHit "legs" >= 0.5))): {player};
				default {objNull};
			};
			if !(isNull _unit) then {
				["", "", "", _unit] spawn life_fnc_medKit;
				_handled = true;
			};
		} else {
			["You don't have a Virtual First Aid Kit to use!", "basic"] spawn life_fnc_handleMessage;
		};
	} else {
		["You can't use a FAK from within a vehicle!", "basic"] spawn life_fnc_handleMessage;
	};
};
if (_code in (actionKeys "User12")) then {
	if (life_earplugsToggle && soundVolume isEqualTo life_volume) then {
		0 fadeSound (parseNumber ((life_volume * 0.5) toFixed 2));
	} else {
		if (soundVolume < (life_volume + 0.01)) then {
			0 fadeSound 1;
		} else {
			0 fadeSound life_volume;
		};
	};
	systemChat format ["Sound volume changed to %1%2.", soundVolume * 100, "%"];
	_handled = true;
};

if (_code in (actionKeys "User17")) then {
	[] call life_fnc_toggleViewDistance;
	_handled = true;
};

_handled;
