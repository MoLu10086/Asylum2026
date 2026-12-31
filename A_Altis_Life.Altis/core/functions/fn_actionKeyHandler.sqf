#include "..\..\macro.h"
if (scriptAvailable(0.5)) exitWith {};
// File: fn_actionKeyHandler.sqf
// Author: Tonic
// Description: Master action key handler, handles requests for picking up various items and interacting with other players (Cops = Cop Menu for unrestrain,escort,stop escort, arrest (if near cop hq), etc).

private "_handle";
private _curTarget = cursorObject;
if (life_action_in_use) exitWith {}; //Action is in use, exit to prevent spamming.
if (life_interrupted) exitWith {life_interrupted = false;};
if (player distance _curTarget > 20) exitWith {};
private _isWater = surfaceIsWater (getPosASL player);

if (isNull _curTarget) exitWith {
	if (_isWater) then {
		private _fish = (nearestObjects [player,["Fish_Base_F"],3]) select 0;
		if (!isNil "_fish") then {
			[_fish] call life_fnc_catchFish;
		};
	} else {
		if (playerSide isEqualTo civilian && !life_action_gathering) then {
			if (surfaceIsWater position player) then {
				_handle = [] spawn life_fnc_gatherWater;
			} else {
				_handle = [] spawn life_fnc_ga1ther;
			};
			waitUntil {scriptDone _handle};
			life_action_gathering = false;
		};
	};
};

if (_curTarget isKindOf "House_F" && {player distance _curTarget < 20}) exitWith {
	[_curTarget] call life_fnc_houseMenu;
};

if (dialog) exitWith {}; //Don't bother when a dialog is open.
if (vehicle player != player) exitWith {}; //He's in a vehicle, cancel!
life_action_in_use = true;

//Temp fail safe.
[] spawn{
	uiSleep 60;
	life_action_in_use = false;
};

// Check if it's a dead body.
if (life_inv_defib > 0 && _curTarget isKindOf "CAManBase" && !(alive _curTarget) && _curTarget getVariable ["ga_revivable", false] && !(playerSide isEqualTo west)) exitWith {
	[_curTarget] call life_fnc_revivePlayer;
};

//If target is a player then check if we can use the cop menu.
if (isPlayer _curTarget && _curTarget isKindOf "CAManBase" && player distance _curTarget < 6) then {
	if (!dialog) then {
		[_curTarget] spawn life_fnc_interactionMenu;
	};
} else {
	//OK, it wasn't a player so what is it?
	private _isVehicle = if ((_curTarget isKindOf "landVehicle") || (_curTarget isKindOf "Ship") || (_curTarget isKindOf "Air")) then {true} else {false};
	private _miscItems = ["Land_BottlePlastic_V1_F","Land_TacticalBacon_F","Land_Can_V3_F","Land_CanisterFuel_F","Land_Suitcase_F"];
	private _animalTypes = ["Salema_F","Ornate_random_F","Mackerel_F","Tuna_F","Mullet_F","CatShark_F","Turtle_F"];

	//It's a vehicle! open the vehicle interaction key!
	if (_isVehicle) then {
		if (!dialog) then {
			if (player distance _curTarget < ((boundingBox _curTarget select 1) select 0) + 2) then {
				[_curTarget] spawn life_fnc_interactionMenu;
			};
		};
	} else {
		//Is it a animal type?
		if ((typeOf _curTarget) in _animalTypes) then {
			if ((typeOf _curTarget) == "Turtle_F" && !alive _curTarget && ({player distance getMarkerPos format ["turtle_%1",_x] < 310} count [1,2,3] > 0)) then {
				_handle = [_curTarget] spawn life_fnc_catchTurtle;
				waitUntil {scriptDone _handle};
			} else {
				_handle = [_curTarget] spawn life_fnc_catchFish;
				waitUntil {scriptDone _handle};
			};
		} else {
			//OK, it wasn't a vehicle so let's see what else it could be?
			if ((typeOf _curTarget) in _miscItems) then {
				//OK, it was a misc item (food,water,etc).
				_handle = [_curTarget] spawn life_fnc_menuPickupItems;
				waitUntil {scriptDone _handle};
			};
		};
	};
};
