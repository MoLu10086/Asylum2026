#include "..\..\macro.h"
// File: fn_storageLocker.sqf
// Author: WitZ
// Description: Small storage lockers for players.
params [
	["_mode", "", [""]],
	["_dataArray", [], [[]]]
];

switch (_mode) do {
	case "init": {
		_dataArray params [
			["_pid", "", [""]],
			["_virt", [[], 0], [[]]],
			["_phys", [[], 0], [[]]],
			["_virtCap", 100, [0]],
			["_physCap", 100, [0]]
		];

		if (_pid != (getPlayerUID player)) exitWith {};

		waitUntil {sleep 1; !isNil "life_session_completed" && {life_session_completed}};

		if (call life_subscribed) then {
			_virtCap = 100;
			_physCap = 100;
		} else {
			_virtCap = 100;
			_physCap = 100;
		};

		life_storageLockerData = [_virt, _phys, _virtCap, _physCap];
		life_storageLockerLoaded = true;
	};

	case "open": {
		_dataArray params [
			["_npc", objNull, [objNull]]
		];

		if (isNull _npc) exitWith {};
		if (!isNull objectParent player) exitWith {};
		if (isNil "life_storageLockerLoaded" || {!life_storageLockerLoaded}) exitwith {["Your locker is not loaded yet!","basic"] spawn life_fnc_handleMessage;};
		if (scriptAvailable(5)) exitWith {["Wait a bit before attempting to open the inventory again."] spawn life_fnc_handleMessage};
		if (life_inCombat) exitWith {["You were recently near or in combat. Leave combat and try again.", "basic"] spawn life_fnc_handleMessage;};
		if (serverRestartLock) exitWith {["You cannot open your storage locker right now. Try again after the restart!", "basic"] spawn life_fnc_handleMessage;};

		life_storageLockerNPC = _npc;

		while {dialog} do {closeDialog 0};
		["TrunkMenu"] call life_fnc_createDialog;

		[_npc] spawn {
			params [
				["_npc", objNull, [objNull]]
			];

			private _vehicle = (_this select 0);
			while {!(isNull (findDisplay 4500))} do {
				uiSleep 0.25;
				if (player distance2D _npc > 5) exitWith {while {dialog} do {closeDialog 0;};};
				if (player getVariable ["ga_restrained",false]) exitWith {while {dialog} do {closeDialog 0;};};
				if (player getVariable ["ga_downed", false]) exitWith {while {dialog} do {closeDialog 0;};};
				if (!isNull(findDisplay 49)) exitWith {closeDialog 0;};
			};
		};

		// Start in virtual mode
		life_is_virtual = true;

		private _asy_display = findDisplay 4500;
		(_asy_display displayCtrl 4502) ctrlSetEventHandler ["LBDblClick", "[4502, 4505, true, !life_is_virtual] call life_fnc_doubleClickLocker;"];
		(_asy_display displayCtrl 4503) ctrlSetEventHandler ["LBDblClick", "[4503, 4506, false, !life_is_virtual] call life_fnc_doubleClickLocker;"];
		(_asy_display displayCtrl 4518) ctrlSetEventHandler ["ButtonClick", "if (life_is_virtual) then {((findDisplay 4500) displayCtrl 4518) ctrlSetText ""Switch to Virtual Inventory""; ctrlShow [4509, false]; life_is_virtual = false; [life_is_virtual] call life_fnc_refreshLocker; ctrlEnable[4518,false];	[]spawn{uiSleep 0.5;ctrlEnable[4518,true];};} else {((findDisplay 4500) displayCtrl 4518) ctrlSetText ""Switch to Physical Inventory""; ctrlShow [4509, true]; life_is_virtual = true; [life_is_virtual] call life_fnc_refreshLocker; ctrlEnable[4518,false]; []spawn{uiSleep 0.5;ctrlEnable[4518,true];};};"];
		(_asy_display displayCtrl 4519) ctrlSetEventHandler ["ButtonClick", "[life_is_virtual, true] call life_fnc_moveLocker;"];
		(_asy_display displayCtrl 4520) ctrlSetEventHandler ["ButtonClick", "[life_is_virtual, false] call life_fnc_moveLocker;"];
		(_asy_display displayCtrl 4521) ctrlSetEventHandler ["ButtonClick", ""];
		(_asy_display displayCtrl 4507) ctrlSetEventHandler ["ButtonClick", "[] call life_fnc_takeLocker; ctrlEnable[4507,false];ctrlEnable[4508,false];ctrlEnable[4522,false];ctrlEnable[4521,false];[]spawn{uiSleep 0.5; ctrlEnable[4507,true];ctrlEnable[4508,true];};"];
		(_asy_display displayCtrl 4522) ctrlSetEventHandler ["ButtonClick", ""];
		(_asy_display displayCtrl 4508) ctrlSetEventHandler ["ButtonClick", "[] call life_fnc_storeLocker; ctrlEnable[4507,false];ctrlEnable[4508,false];ctrlEnable[4522,false];ctrlEnable[4521,false];[]spawn{uiSleep 0.5; ctrlEnable[4507,true];ctrlEnable[4508,true];if !(life_is_virtual) then {ctrlEnable[4522,true];ctrlEnable[4521,true];};};"];
		(_asy_display displayCtrl 4509) ctrlSetEventHandler ["ButtonClick", "[] call life_fnc_swapLocker;"];

		((findDisplay 4500) displayCtrl 4518) ctrlSetText "Switch to Physical Inventory";
		((findDisplay 4500) displayCtrl 4507) ctrlSetText "Take";
		((findDisplay 4500) displayCtrl 4507) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4508) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4519) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4520) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4521) ctrlEnable true;
		((findDisplay 4500) displayCtrl 4522) ctrlEnable false;

		ctrlSetText [4501, format ["Storage Locker - %1", getPlayerUID player]];
		ctrlSetText [4504, format ["Weight: %1/%2", (life_storageLockerData select 0) select 1, life_storageLockerData select 2]];

		//Player Inventory Fetch Function
		private _get_inv = {
			private _array = [];
			private _val = 0;
			{
				_val = missionNamespace getVariable format ["life_inv_%1",_x];
				if ((_val) > 0) then {_array pushBack [_x, _val];};
			} forEach ([2] call life_fnc_virtItemCfg);
			_array;
		};

		[["-STORAGELOCKER-", player, (profileName), format ["opened storage locker. Virtual Inventory: %1, Physical Inventory: %2, Player Virtual Inventory: %3, Player Physical Inventory: %4, POS: %5", life_storageLockerData select 0, life_storageLockerData select 1, [] call _get_inv, getUnitLoadout player, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

		if ((currentWeapon player == "Binocular" || currentWeapon player == "Rangefinder") && (vehicle player) isEqualTo player) then {
			player action ["SwitchWeapon", player, player, 100];
			uiSleep 1;
			player switchCamera cameraView;
			player playActionNow "Gear";
		} else {
			player playActionNow "Gear";
		};

		[true] call life_fnc_refreshLocker;

		[] spawn {
			private _oldVirt = +(life_storageLockerData select 0);
			private _oldPhys = +(life_storageLockerData select 1);

			waitUntil {isNull (findDisplay 4500)};

			private _get_inv = {
				private _array = [];
				private _val = 0;
				{
					_val = missionNamespace getVariable format ["life_inv_%1", _x];
					if ((_val) > 0) then {_array pushBack [_x, _val];};
				} forEach ([2] call life_fnc_virtItemCfg);
				_array;
			};

			private _newVirt = life_storageLockerData select 0;
			private _newPhys = life_storageLockerData select 1;

			[["-STORAGELOCKER-", player, (profileName), format ["closed storage locker. Virtual change: %1, Physical change: %2, Player Virtual Inventory: %3, Player Physical Inventory: %4, POS: %5",
			[_oldVirt, _newVirt] call life_fnc_inventoryDifference, [_oldPhys, _newPhys] call life_fnc_inventoryDifference, [] call _get_inv, getUnitLoadout player, getPosATL player]], "TON_fnc_logIt", 2] spawn life_fnc_MP;

			if (life_inventoryInteraction) then {
				[["update", [player, life_storageLockerData select 0, life_storageLockerData select 1, life_storageLockerData select 2, life_storageLockerData select 4]], "TON_fnc_storageLockerSRV", false, false] spawn life_fnc_MP;
				[true] call life_fnc_saveGear;
			};
		};
	};

	default {};
};